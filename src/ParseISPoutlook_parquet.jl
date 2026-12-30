const _CORE_OUTLOOK_KINDS = (:capacity, :storage_capacity, :storage_energy)

# Each edition adds methods to the three functions below.
"""Return the Core outlook kinds that one ISP edition caches."""
function _isp_core_outlook_kinds end
"""Return the cached outlook kinds of one ISP edition that are not read from Core workbooks."""
function _isp_other_outlook_kinds end
"""Read one Core outlook kind of one scenario from one ISP edition's workbooks."""
function _read_isp_core_outlook end

function _outlook_filename(edition, kind)
    kind in _isp_core_outlook_kinds(edition) ||
        kind in _isp_other_outlook_kinds(edition) ||
        throw(ArgumentError("unknown Core outlook $kind"))
    stem =
        kind === :capacity ? "CapacityOutlook" :
        kind === :storage_capacity ? "StorageCapacityOutlook" :
        kind === :storage_energy ? "StorageEnergyOutlook" :
        kind === :rez_capacity ? "REZCapacityOutlook" :
        kind === :electrolyzer_capacity ? "ElectrolyzerCapacityOutlook" :
        kind === :electrolyzer_load ? "ElectrolyzerLoadOutlook" : "Retirements"
    return "$stem$(_isp_year(edition))"
end

_outlook_parquet_path(root, edition, kind) =
    joinpath(root, "Auxiliary", _outlook_filename(edition, kind) * ".parquet")
_outlook_csv_path(root, edition, kind) =
    joinpath(root, "Auxiliary", _outlook_filename(edition, kind) * ".csv")
_outlook_dimension(kind) =
    kind === :storage_capacity ? Symbol("storage category") : :Technology
function _outlook_labels(kind)
    dimensions = if kind === :rez_capacity
        [:Region, :REZ, Symbol("REZ Name"), :Technology]
    elseif kind in (:electrolyzer_capacity, :electrolyzer_load)
        [:Region, :subregions, :Type, :Technology]
    else
        [:Region, :Subregion, _outlook_dimension(kind)]
    end
    return [:scenario_id, :scenario, :CDP, dimensions...]
end

const _RETIREMENT_OUTLOOK_COLUMNS =
    [:scenario_id, :scenario, :CDP, :Region, :Station, Symbol("IASR ID"), :date, :source]
_outlook_sort_columns(kind) =
    kind === :retirements ?
    [:scenario_id, :CDP, :Region, :Station, :date, Symbol("IASR ID")] :
    kind in _CORE_OUTLOOK_KINDS ? filter(!=(:scenario), _outlook_labels(kind)) :
    [:scenario_id, :CDP]

function _outlook_aux_metadata(edition, kind)
    _outlook_filename(edition, kind)
    return Dict{String,Any}(
        "parseisp_auxiliary" => "1",
        "parseisp_auxiliary_family" => "core_outlook",
        "parseisp_auxiliary_schema" => "1",
        "edition" => string(_isp_year(edition)),
        "table" => string(kind),
        "source_case" => kind === :retirements ? "Core + IASR + PLEXOS" : "Core",
        "unit" =>
            kind in (:storage_energy, :electrolyzer_load) ? "GWh" :
            kind === :retirements ? "date" : "MW",
    )
end

function _outlook_financial_years(columns, kind)
    columns = collect(columns)
    labels = string.(_outlook_labels(kind))
    length(columns) > length(labels) && columns[1:length(labels)] == labels ||
        throw(ArgumentError("invalid Core outlook columns for $kind"))
    years = columns[(length(labels)+1):end]
    allunique(years) || throw(ArgumentError("duplicate Core outlook financial years"))
    for label in years
        matched = match(r"^(\d{4})-(\d{2})$", label)
        matched !== nothing &&
        mod(parse(Int, matched[1]) + 1, 100) == parse(Int, matched[2]) ||
            throw(ArgumentError("invalid Core outlook financial year $label"))
    end
    return years
end

function _validate_outlook_schema(schema, kind)
    types = schema.types
    if kind === :retirements
        collect(schema.names) == _RETIREMENT_OUTLOOK_COLUMNS &&
        types[1] <: Integer &&
        all(i -> types[i] <: AbstractString, (2, 3, 4, 5, 6, 8)) &&
        types[7] === Date || throw(ArgumentError("invalid retirement outlook schema"))
        return nothing
    end
    fy = _outlook_financial_years(string.(schema.names), kind)
    nlabels = length(_outlook_labels(kind))
    types[1] <: Integer && all(t -> t <: AbstractString, types[2:nlabels]) ||
        throw(ArgumentError("invalid Core outlook identity types"))
    all(t -> t <: Union{Missing,Float64}, types[(nlabels+1):end]) ||
        throw(ArgumentError("Core outlook values must retain Float64 precision"))
    return fy
end

function _outlook_rowgroup_key(rg)
    values = map(("scenario_id", "CDP")) do column
        statistics = Parquet2.ColumnStatistics(rg[column])
        lo, hi = minimum(statistics), maximum(statistics)
        lo !== nothing && hi !== nothing && lo == hi && count(ismissing, statistics) == 0 || throw(
            ArgumentError("Core outlook row group lacks constant $column statistics"),
        )
        lo
    end
    return (Int(values[1]), String(values[2]))
end

function _outlook_parquet_dataset(path, edition, kind)
    ds = Parquet2.Dataset(path; use_mmap = _use_mmap())
    for (key, value) in _outlook_aux_metadata(edition, kind)
        get(ds.metadata, key, nothing) == value ||
            throw(ArgumentError("invalid Core outlook metadata $key in $path"))
    end
    _validate_outlook_schema(Tables.schema(ds), kind)
    seen = Set{Tuple{Int,String}}()
    for rg in Parquet2.rowgroups(ds)
        key = _outlook_rowgroup_key(rg)
        key in seen && throw(ArgumentError("duplicate Core outlook row group $key"))
        push!(seen, key)
    end
    isempty(seen) && throw(ArgumentError("empty Core outlook cache $path"))
    return ds
end

function _read_outlook_parquet(ds; scenario_ids = nothing, cdps = nothing, stats = nothing)
    requested_scenarios = isnothing(scenario_ids) ? nothing : Set(Int.(scenario_ids))
    requested_cdps = isnothing(cdps) ? nothing : Set(String.(cdps))
    selected = DataFrame[]
    found = Set{Tuple{Int,String}}()
    available = Set{Tuple{Int,String}}()
    for rg in Parquet2.rowgroups(ds)
        key = _outlook_rowgroup_key(rg)
        push!(available, key)
        stats !== nothing && (stats[:row_groups_seen] = get(stats, :row_groups_seen, 0) + 1)
        (isnothing(requested_scenarios) || key[1] in requested_scenarios) || continue
        (isnothing(requested_cdps) || key[2] in requested_cdps) || continue
        table = DataFrame(rg)
        push!(selected, table)
        push!(found, key)
        if stats !== nothing
            stats[:row_groups_loaded] = get(stats, :row_groups_loaded, 0) + 1
            stats[:source_rows_loaded] = get(stats, :source_rows_loaded, 0) + nrow(table)
        end
    end
    expected = if requested_scenarios !== nothing && requested_cdps !== nothing
        Set((scenario, cdp) for scenario in requested_scenarios for cdp in requested_cdps)
    else
        Set(
            key for key in available if
            (isnothing(requested_scenarios) || key[1] in requested_scenarios) &&
                (isnothing(requested_cdps) || key[2] in requested_cdps)
        )
    end
    isempty(found) && throw(ArgumentError("no requested Core outlook groups found"))
    found == expected ||
        throw(ArgumentError("missing Core outlook groups $(setdiff(expected, found))"))
    requested_scenarios !== nothing &&
        Set(first.(found)) != requested_scenarios &&
        throw(ArgumentError("missing requested Core outlook scenario"))
    requested_cdps !== nothing &&
        Set(last.(found)) != requested_cdps &&
        throw(ArgumentError("missing requested Core outlook CDP"))
    return vcat(selected...; cols = :setequal)
end

"""
    ParseISP.read_core_outlook_aux(root, edition, kind; scenario_ids=nothing, cdps=nothing, stats=nothing)

Read a Parquet cache from `root/Auxiliary` into a `DataFrame`. `ISP24()` and `ISP26()` support `:capacity`, `:storage_capacity`, `:storage_energy`, and `:rez_capacity`. The 2026 edition adds `:electrolyzer_capacity`, `:electrolyzer_load`, and `:retirements`.

`scenario_ids` and `cdps` default to all scenario IDs and development path labels. With both filters, every requested pair must exist. Empty selections or missing groups raise an `ArgumentError`.

A `stats` dictionary counts row groups visited and loaded, plus source rows loaded.
"""
function read_core_outlook_aux(root, edition, kind; kwargs...)
    ds = _outlook_parquet_dataset(_outlook_parquet_path(root, edition, kind), edition, kind)
    return _read_outlook_parquet(ds; kwargs...)
end

function _write_outlook_parquet(path, table, edition, kind)
    _validate_outlook_schema(Tables.schema(table), kind)
    ordered = sort(table, _outlook_sort_columns(kind))
    return _write_replacing(path) do temporary
        Parquet2.writefile(
            temporary,
            Tables.partitioner(groupby(ordered, [:scenario_id, :CDP]; sort = true));
            compression_codec = :zstd,
            compute_statistics = true,
            metadata = _outlook_aux_metadata(edition, kind),
        )
        written = _read_outlook_parquet(_outlook_parquet_dataset(temporary, edition, kind))
        isequal(written, ordered) || error("Core outlook Parquet round-trip mismatch")
        written
    end
end

_warn_auxiliary_changed(path) =
    @warn "Replaced $(path) with different content. Outputs built earlier from the same download folder may be stale; rebuild them."

_read_raw_core_outlook(root, edition, kind, scenario_id) =
    _read_isp_core_outlook(edition, root, kind, scenario_id)

"""Build one outlook table and replace its Parquet cache, and its CSV copy when `save_csv` or the
CSV exists. Warn when an existing cache was unreadable or held a different table."""
function _ensure_outlook_auxiliary(
    build_table::Function,
    root,
    edition,
    kind;
    save_csv::Bool = false,
)
    path = _outlook_parquet_path(root, edition, kind)
    csv_path = _outlook_csv_path(root, edition, kind)
    existed = isfile(path)
    old = try
        existed ? _read_outlook_parquet(_outlook_parquet_dataset(path, edition, kind)) : nothing
    catch err
        err isa ArgumentError || rethrow()
        nothing
    end
    table = _write_outlook_parquet(path, build_table(), edition, kind)
    existed && !isequal(old, table) && _warn_auxiliary_changed(path)
    if save_csv || isfile(csv_path)
        _write_replacing(temporary -> CSV.write(temporary, table), csv_path)
    end
    return path
end

function _ensure_core_outlook_table(
    root,
    edition,
    kind;
    save_csv::Bool = false,
    reader = _read_raw_core_outlook,
)
    return _ensure_outlook_auxiliary(root, edition, kind; save_csv) do
        vcat(
            (reader(root, edition, kind, scenario) for scenario = 1:3)...;
            cols = :setequal,
        )
    end
end

function ensure_core_outlook_auxiliary(root, edition; save_csv::Bool = false)
    kinds = _isp_core_outlook_kinds(edition)
    return NamedTuple{kinds}(
        Tuple(_ensure_core_outlook_table(root, edition, kind; save_csv) for kind in kinds),
    )
end

function _read_core_outlooks(
    root,
    edition;
    scenario_ids = 1:3,
    cdps = [_isp_development_path(edition)],
)
    kinds = _isp_core_outlook_kinds(edition)
    return NamedTuple{kinds}(
        Tuple(
            read_core_outlook_aux(root, edition, kind; scenario_ids, cdps) for kind in kinds
        ),
    )
end

function _outlook_wide_to_long(table, kind = :capacity)
    fy = _outlook_financial_years(names(table), kind)
    result = stack(table, fy; variable_name = :date, value_name = :value)
    result.date =
        [Date(parse(Int, first(split(label, '-'))), 7, 1) for label in result.date]
    return result
end
