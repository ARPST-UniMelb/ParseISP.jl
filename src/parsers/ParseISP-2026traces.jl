function _isp2026_trace_discover(
    root::AbstractString,
    spec::CsvSourceSpec,
    scenario::AbstractString,
)
    resolved = resolve_source_pattern(spec.filename_pattern; scenario = scenario)
    return _isp2026_csv_files(joinpath(root, dirname(resolved)), spec.id)
end

function _isp2026_prepared_trace_discover(
    root::AbstractString,
    source_id::Symbol,
    scenario::AbstractString,
    reference_year::Integer;
    poe::Union{Nothing,Integer} = nothing,
    source_groups = nothing,
)
    source_id in (:operational_demand_trace, :distributed_pv_demand_trace) || throw(
        ArgumentError(
            "2026 ISP prepared trace layout does not support source $(source_id).",
        ),
    )
    traces_root = joinpath(root, "Traces")
    isdir(traces_root) ||
        throw(ArgumentError("2026 ISP prepared trace directory not found: $(traces_root)."))
    directories = _demand_trace_directories(traces_root, ("_$(scenario)",))
    files = String[]
    reference_token = "_RefYear_$(reference_year)_"
    # NOTE: AEMO's 2026 subregional traces do not match AEMO's own equation,
    # `OPSO_MODELLING_PVLITE = OPSO_MODELLING + PV_TOT`, except in Tasmania, which has only one
    # subregion. The regional traces match it. The equation is at `ISP26_PAGE_URL`, and its terms
    # are defined on p. 64 of the Electricity Demand Forecasting Methodology. In GG, the equation
    # gives 1,374 MW and AEMO's `OPSO_MODELLING_PVLITE` is 1,674 MW (2035 average, Step Change,
    # POE50, reference year 2017). We use `OPSO_MODELLING_PVLITE` and `PV_TOT`, as AEMO's PLEXOS
    # models do.
    # NOTE: Demand archives also hold a subregion-total `PV_TOT` file, but rooftop PV reads only the `_Area<n>_` files, which sum to it and match the area-only `RefYear_5000` model traces.
    is_family_match(filename) =
        source_id === :operational_demand_trace ?
        occursin(reference_token, filename) &&
        !occursin(r"_Area\d+_", filename) &&
        endswith(filename, "_OPSO_MODELLING_PVLITE.csv") :
        occursin(reference_token, filename) &&
        occursin(r"_Area\d+_RefYear_\d+_.+_PV_TOT\.csv$", filename)
    for directory in directories
        cache_key =
            source_groups === nothing || poe === nothing ? nothing :
            (directory, Int(reference_year), Int(poe))
        filenames =
            cache_key !== nothing && haskey(source_groups, cache_key) ?
            _trace_source_files(directory; metadata = source_groups[cache_key].metadata) :
            _trace_source_files(directory)
        for filename in filenames
            is_family_match(filename) && push!(files, joinpath(directory, filename))
        end
    end
    isempty(files) && throw(
        ArgumentError(
            "No $(source_id) trace files found for scenario $(scenario) and " *
            "reference year $(reference_year) in: $(traces_root).",
        ),
    )
    return sort!(files)
end

function _isp2026_model_trace_discover(
    root::AbstractString,
    source_id::Symbol,
    scenario::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
    poe::Union{Nothing,Integer} = nothing,
    source_groups = nothing,
)
    if reference_year !== nothing && reference_year <= 0
        throw(ArgumentError("2026 ISP reference year must be positive: $(reference_year)."))
    end
    if reference_year === nothing || reference_year == 5000
        return _isp2026_trace_discover(root, source_spec(source_id, 2026), scenario)
    end
    return _isp2026_prepared_trace_discover(
        root,
        source_id,
        scenario,
        Int(reference_year);
        poe,
        source_groups,
    )
end

function _read_isp2026_halfhour_family(
    root::AbstractString,
    scenario_id::Integer,
    source_id::Symbol,
    metadata;
    reference_year::Union{Nothing,Integer} = nothing,
    poe::Union{Nothing,Integer} = nothing,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    source_groups = nothing,
    stats = nothing,
)
    if reference_year == 5000 &&
       source_id in (:operational_demand_trace, :distributed_pv_demand_trace)
        family = source_id === :operational_demand_trace ? :demand : :rooftop_pv
        return _cached_isp_reftrace(
            root,
            ISP26(),
            target_years,
            family;
            scenario = scenario_id,
            poe,
        ) do ref, years
            _read_isp2026_halfhour_family(
                root,
                scenario_id,
                source_id,
                metadata;
                reference_year = ref,
                poe,
                target_years = years,
            )
        end
    end
    historical_demand =
        reference_year !== nothing &&
        reference_year != 5000 &&
        source_id in (:operational_demand_trace, :distributed_pv_demand_trace)
    cache =
        historical_demand && poe !== nothing ?
        something(source_groups, Dict{Tuple{String,Int,Int},Any}()) : nothing
    scenario = isp2026_scenario_label(Int(scenario_id))
    if cache !== nothing
        for directory in
            _demand_trace_directories(joinpath(root, "Traces"), ("_$(scenario)",))
            _demand_trace_source_groups_batch!(
                cache,
                directory,
                ((Int(reference_year), Int(poe)),);
                target_years,
                stats,
            )
        end
    end
    files = _isp2026_model_trace_discover(
        root,
        source_id,
        scenario;
        reference_year = reference_year,
        poe,
        source_groups = cache,
    )
    selected = [(path = path, metadata = metadata(path)) for path in files]
    if reference_year !== nothing && reference_year != 5000
        scenario_token = uppercase(replace(scenario, " " => "_"))
        all(item -> occursin("_$(scenario_token)_POE", basename(item.path)), selected) ||
            throw(
                ArgumentError(
                    "Source filenames do not match scenario $(scenario) for reference year $(reference_year): $(files).",
                ),
            )
    end
    if reference_year !== nothing
        selected =
            filter(item -> item.metadata.reference_year == Int(reference_year), selected)
        isempty(selected) && throw(
            ArgumentError(
                "No $(source_id) trace CSV files found for scenario $(scenario) and " *
                "reference year $(reference_year).",
            ),
        )
    end
    if poe !== nothing
        selected = filter(item -> item.metadata.poe == Int(poe), selected)
        isempty(selected) && throw(
            ArgumentError(
                "No $(source_id) trace CSV files found for scenario $(scenario), " *
                "reference year $(something(reference_year, "any")), and POE $(poe).",
            ),
        )
    end
    tables = DataFrame[]
    for directory in unique(dirname(item.path) for item in selected)
        sources = filter(item -> dirname(item.path) == directory, selected)
        parquet = _trace_parquet_path(directory)
        if historical_demand && isfile(parquet)
            push!(
                tables,
                _read_isp2026_demand_parquet(
                    directory,
                    sources,
                    source_id,
                    scenario_id;
                    reference_year,
                    poe,
                    target_years,
                    source_groups = cache,
                    stats,
                ),
            )
        else
            append!(
                tables,
                [
                    _read_isp2026_halfhour_trace(
                        item.path,
                        source_id,
                        scenario_id,
                        item.metadata;
                        target_years,
                    ) for item in sources
                ],
            )
        end
    end
    return vcat(tables...)
end

function _read_isp2026_demand_parquet(
    directory,
    sources,
    source_id,
    scenario_id;
    reference_year,
    poe,
    target_years,
    source_groups = nothing,
    stats = nothing,
)
    cached = _demand_trace_groups(
        directory,
        reference_year,
        poe,
        target_years,
        source_groups,
        stats,
    )
    parquet_metadata, by_source = cached.metadata, cached.groups
    tables = DataFrame[]
    for item in sources
        filename = basename(item.path)
        (; parquet_rows, trace, dates, origin, source_rows) =
            _demand_trace_parquet_file(parquet_metadata, by_source, filename; stats)
        dimensions = _demand_trace_filename(directory, filename)
        for key in keys(dimensions)
            all(value -> isequal(value, dimensions[key]), parquet_rows[!, key]) ||
                throw(ArgumentError("Inconsistent demand dimension $(key) in $(filename)."))
        end
        ending = Date(parquet_metadata["file_end:"*filename])
        expected =
            target_years === nothing ? collect(origin:Day(1):ending) :
            vcat(
                [
                    collect(Date(y, 1, 1):Day(1):Date(y, 12, 31)) for
                    y in sort!(unique(Int.(target_years)))
                ]...,
            )
        dates == expected && all(date -> origin <= date <= ending, dates) || throw(
            ArgumentError(
                "Demand trace $(filename) has incomplete requested date coverage.",
            ),
        )
        push!(
            tables,
            _isp2026_scenario_trace_frame(
                filename,
                source_id,
                scenario_id,
                item.metadata,
                source_rows,
                trace,
            ),
        )
    end
    return vcat(tables...)
end

function _isp2026_trace_metadata_table(
    source_file,
    scenario_id,
    scenario,
    metadata::NamedTuple,
    source_rows,
)
    n = length(source_rows)
    columns = Pair{Symbol,Any}[
        :source_file=>fill(source_file, n),
        :source_row=>Int.(source_rows),
        :scenario_id=>fill(Int(scenario_id), n),
        :scenario=>fill(scenario, n),
    ]
    for key in keys(metadata)
        push!(columns, key => fill(metadata[key], n))
    end
    return DataFrame(columns; makeunique = false)
end

function _isp2026_scenario_trace_frame(
    source_file,
    source_id::Symbol,
    scenario_id::Integer,
    metadata::NamedTuple,
    source_rows,
    raw,
)
    meta = _isp2026_trace_metadata_table(
        source_file,
        scenario_id,
        isp2026_scenario_label(Int(scenario_id)),
        metadata,
        source_rows,
    )
    return validate_source_columns(
        hcat(meta, raw; makeunique = false),
        source_spec(source_id, 2026),
    )
end

function _read_isp2026_halfhour_trace(
    path::AbstractString,
    source_id::Symbol,
    scenario_id::Integer,
    metadata::NamedTuple;
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
)
    spec = source_spec(source_id, 2026)
    source_file = basename(path)
    raw, source_rows = _trace_rows_in_years(
        _isp2026_read_halfhour_csv(path, "Source $(spec.id) file $(source_file)"),
        target_years,
    )
    return _isp2026_scenario_trace_frame(
        source_file,
        source_id,
        scenario_id,
        metadata,
        source_rows,
        raw,
    )
end

"""Read a per-day trace whose columns are `Year, Month, Day` and one value column, with one
row per date."""
function _read_isp2026_day_columns(path, source_file, label)
    raw = _read_source_trace(path)
    observed = string.(names(raw))
    (length(observed) == 4 && observed[1:3] == ["Year", "Month", "Day"]) || throw(
        ArgumentError(
            "Source $(source_file) has unexpected columns for a $(label) trace: expected " *
            "Year, Month, Day and one value column, observed $(observed).",
        ),
    )
    _validate_unique_source_dates(raw, source_file)
    return raw
end

function _read_isp2026_daily_value_trace(
    path::AbstractString,
    source_id::Symbol,
    scenario_id::Integer,
    metadata::NamedTuple,
)
    spec = source_spec(source_id, 2026)
    source_file = basename(path)
    raw = _read_isp2026_day_columns(path, source_file, "$(spec.id) daily-value")
    return _isp2026_scenario_trace_frame(
        source_file,
        source_id,
        scenario_id,
        metadata,
        2:(nrow(raw)+1),
        raw,
    )
end

function _isp2026_demand_trace_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^(.+)_RefYear_(\d+)_.+_POE(\d+)_OPSO_MODELLING_PVLITE\.csv$",
        "operational-demand trace",
    )
    return (
        reference_year = parse(Int, m.captures[2]),
        subregion = String(last(split(m.captures[1], '_'))),
        poe = parse(Int, m.captures[3]),
    )
end

function _isp2026_rooftop_trace_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^(.+)_(Area\d+)_RefYear_(\d+)_.+_POE(\d+)_PV_TOT\.csv$",
        "distributed-PV trace",
    )
    return (
        reference_year = parse(Int, m.captures[3]),
        subregion = String(last(split(m.captures[1], '_'))),
        area = String(m.captures[2]),
        poe = parse(Int, m.captures[4]),
    )
end

# DNSP filenames can carry legacy scenario text; folder-derived scenario metadata is authoritative.
function _isp2026_dnsp_trace_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^([A-Za-z0-9]+)_(.+)_RefYear_(\d+)_.+_LV_(C1|CER_LIMIT)\.csv$",
        "DNSP CER trace",
    )
    return (
        reference_year = parse(Int, m.captures[3]),
        subregion = String(m.captures[1]),
        dnsp_token = String(m.captures[2]),
        trace_class = String(m.captures[4]),
    )
end

function _isp2026_load_subtractor_trace_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^LS_([A-Za-z]+)_(Solar|Wind)_.+_RefYear(\d+)\.csv$",
        "load-subtractor trace",
    )
    return (
        reference_year = parse(Int, m.captures[3]),
        region = String(m.captures[1]),
        technology = String(m.captures[2]),
    )
end

function _isp2026_gas_trace_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^GPG_Limit_.+?__(.+)_GPG_Limit_TJ_(\d+)_POE(\d+)\.csv$",
        "gas-limit trace",
    )
    return (
        reference_year = parse(Int, m.captures[2]),
        gas_region = String(m.captures[1]),
        poe = parse(Int, m.captures[3]),
        source_unit = "TJ",
    )
end

function _isp2026_validate_profiles(profiles, subregions, years, ref, poe, scenario, label)
    unsupported = setdiff(Set(String.(profiles.subregion)), Set(String.(subregions)))
    isempty(unsupported) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain unsupported subregions " *
            "$(sort!(collect(unsupported))) for scenario $(scenario).",
        ),
    )
    all(==(Int(ref)), profiles.reference_year) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain an unexpected reference year for scenario $(scenario).",
        ),
    )
    all(==(Int(poe)), profiles.poe) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain an unexpected POE for scenario $(scenario).",
        ),
    )
    missing_years = setdiff(Set(Int.(years)), Set(year.(profiles.date)))
    isempty(missing_years) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain no data for scenario $(scenario), " *
            "years $(sort!(collect(missing_years))), reference year $(ref), " *
            "POE $(poe), and accepted subregions.",
        ),
    )
    return nothing
end

"""Read and validate operational-demand and rooftop profiles, each only when selected.
Both share one Parquet read per subregion."""
function _isp2026_demand_profiles(
    root,
    scenarios,
    target_years,
    reference_year,
    poe,
    subregions;
    demand::Bool,
    rooftop::Bool,
    source_groups = nothing,
    stats = nothing,
)
    tables = (demand = DataFrame[], rooftop = DataFrame[])
    for scenario in scenarios
        cache = something(source_groups, Dict{Tuple{String,Int,Int},Any}())
        for (key, selected, source_id, metadata, normalizer, label) in (
            (
                :demand,
                demand,
                :operational_demand_trace,
                _isp2026_demand_trace_metadata,
                _normalize_halfhour_profiles,
                "operational demand",
            ),
            (
                :rooftop,
                rooftop,
                :distributed_pv_demand_trace,
                _isp2026_rooftop_trace_metadata,
                normalize_isp2026_distributed_pv_demand_profiles,
                "rooftop",
            ),
        )
            selected || continue
            table = _read_isp2026_halfhour_family(
                root,
                scenario,
                source_id,
                metadata;
                reference_year,
                poe,
                target_years,
                source_groups = cache,
                stats,
            )
            normalized = normalizer(table)
            _isp2026_validate_profiles(
                normalized,
                subregions,
                target_years,
                reference_year,
                poe,
                scenario,
                label,
            )
            push!(tables[key], normalized)
        end
    end
    ordering = [:scenario, :subregion, :date, :source_file]
    combined(parts) = isempty(parts) ? DataFrame() : sort!(vcat(parts...), ordering)
    return (demand = combined(tables.demand), rooftop = combined(tables.rooftop))
end

"""
    ParseISP.read_isp2026_operational_demand_traces(root, scenario_id;
        reference_year=nothing, poe=nothing, target_years=nothing)

Return half-hourly operational demand for one 2026 Core scenario. By default, read model traces. Filter by probability of exceedance (`poe`) and calendar year (`target_years`).

A historical `reference_year` selects prepared demand traces. For `reference_year=5000`, supply `target_years` to compose and cache annual profiles.
"""
function read_isp2026_operational_demand_traces(
    root::AbstractString,
    scenario_id::Integer;
    reference_year::Union{Nothing,Integer} = nothing,
    poe::Union{Nothing,Integer} = nothing,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
)
    return _read_isp2026_halfhour_family(
        root,
        scenario_id,
        :operational_demand_trace,
        _isp2026_demand_trace_metadata,
        reference_year = reference_year,
        poe = poe,
        target_years = target_years,
    )
end

"""
    ParseISP.read_isp2026_distributed_pv_demand_traces(root, scenario_id;
        reference_year=nothing, poe=nothing, target_years=nothing)

Return half-hourly distributed PV for one 2026 Core scenario. Filter model traces (default) or historical `reference_year` traces by probability of exceedance (`poe`) and calendar year (`target_years`).

`reference_year=5000` requires `target_years` to compose the rolling sequence. POEs share a cached profile per scenario and calendar year. A supplied `poe` sets the `poe` and `source_file` labels.
"""
function read_isp2026_distributed_pv_demand_traces(
    root::AbstractString,
    scenario_id::Integer;
    reference_year::Union{Nothing,Integer} = nothing,
    poe::Union{Nothing,Integer} = nothing,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
)
    return _read_isp2026_halfhour_family(
        root,
        scenario_id,
        :distributed_pv_demand_trace,
        _isp2026_rooftop_trace_metadata,
        reference_year = reference_year,
        poe = poe,
        target_years = target_years,
    )
end

function normalize_isp2026_distributed_pv_demand_profiles(table::DataFrame)
    normalized = _normalize_halfhour_profiles(table; rooftop = true)
    has_source_reference_year = hasproperty(normalized, :source_reference_year)
    identity_columns = [:scenario, :subregion, :reference_year, :poe, :date]
    area_identity_columns = [:scenario, :subregion, :reference_year, :poe]
    expected_areas = Dict(
        Tuple(g[1, c] for c in area_identity_columns) => Set(String.(g.area)) for
        g in groupby(normalized, area_identity_columns)
    )

    rows = NamedTuple[]
    for group in groupby(normalized, identity_columns; sort = true)
        areas = sort!(String.(group.area))
        area_identity = Tuple(group[1, c] for c in area_identity_columns)
        allunique(areas) || throw(
            ArgumentError(
                "2026 ISP rooftop traces contain duplicate area key for " *
                "$(area_identity) on $(group[1, :date]): $(areas).",
            ),
        )
        expected = expected_areas[area_identity]
        Set(areas) == expected || throw(
            ArgumentError(
                "2026 ISP rooftop traces have incomplete area coverage for " *
                "$(area_identity) on $(group[1, :date]): expected " *
                "$(sort!(collect(expected))), observed $(areas).",
            ),
        )
        sums = ntuple(length(_NORMALIZED_HALF_HOUR_COLUMNS)) do i
            col = group[!, _NORMALIZED_HALF_HOUR_COLUMNS[i]]
            any(ismissing, col) && throw(
                ArgumentError(
                    "2026 ISP rooftop trace contains a missing absolute-MW value for " *
                    "$(group[1, :subregion]) on $(group[1, :date]).",
                ),
            )
            sum(Float64, col)
        end
        values = NamedTuple{_NORMALIZED_HALF_HOUR_COLUMNS}(sums)
        identity = (
            source_file = join(sort(String.(group.source_file)), "+"),
            source_row = minimum(Int.(group.source_row)),
            scenario = Int(group[1, :scenario]),
            subregion = String(group[1, :subregion]),
            reference_year = Int(group[1, :reference_year]),
            poe = Int(group[1, :poe]),
            date = Date(group[1, :date]),
            area = length(areas) == 1 ? only(areas) : "ALL",
        )
        has_source_reference_year && (
            identity = merge(
                identity,
                (source_reference_year = Int(group[1, :source_reference_year]),),
            )
        )
        push!(rows, merge(identity, values))
    end
    return DataFrame(rows)
end

const _ISP26_REGIONAL_DEMAND_COMPONENTS = ("EVVPP", "ICL")

# NOTE: AEMO's regional `EV` trace is the same in all 23 reference years and in POE10 and POE50,
# so one file per region and scenario serves every build. This includes POE90, for which AEMO
# publishes no regional traces.
const _ISP26_EV_TRACE = (reference_year = 2011, poe = 50)

function _read_isp2026_regional_component(
    root::AbstractString,
    scenario_id::Integer,
    region::AbstractString,
    component::AbstractString;
    reference_year::Integer,
    poe::Integer,
    target_years,
)
    spec = source_spec(:regional_demand_component_trace, 2026)
    scenario_code = uppercase(replace(isp2026_scenario_label(Int(scenario_id)), " " => "_"))
    path = source_path(root, spec; region, reference_year, scenario_code, poe, component)
    _source_trace_present(path) || throw(
        ArgumentError(
            "Missing 2026 ISP regional demand trace $(basename(path)); prepare the " *
            "regional demand archives with `download_from_AEMO = true`.",
        ),
    )
    metadata = (
        subregion = region,
        component = component,
        reference_year = Int(reference_year),
        poe = Int(poe),
    )
    return _read_isp2026_halfhour_trace(path, spec.id, scenario_id, metadata; target_years)
end

_isp2026_nem_regions() = unique(String(row.nem_region) for row in ISP26_BUS_CONVENTION)

"""Return the regional `EV` traces (MW) of 2026 Core `scenarios` as half-hour profiles, with
the region in `subregion`."""
function _read_isp2026_ev_traces(root::AbstractString, scenarios, target_years)::DataFrame
    tables = [
        _read_isp2026_regional_component(
            root,
            scenario,
            region,
            "EV";
            _ISP26_EV_TRACE...,
            target_years,
        ) for scenario in scenarios for region in _isp2026_nem_regions()
    ]
    return _normalize_halfhour_profiles(vcat(tables...))
end

"""
    ParseISP.read_isp2026_regional_demand_components(root, scenario_id;
        reference_year, poe, target_years=nothing)

Return regional `EVVPP` and `ICL` traces for one 2026 Core scenario and POE. `subregion` identifies the region and `component` the trace.

With a historical `reference_year`, omit `target_years` to read all calendar years. `reference_year=5000` requires `target_years` for composition and caching.
"""
function read_isp2026_regional_demand_components(
    root::AbstractString,
    scenario_id::Integer;
    reference_year::Integer,
    poe::Integer,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
)
    if reference_year == 5000
        return _cached_isp_reftrace(
            root,
            ISP26(),
            target_years,
            :regional_demand;
            scenario = scenario_id,
            poe,
        ) do ref, years
            read_isp2026_regional_demand_components(
                root,
                scenario_id;
                reference_year = ref,
                poe,
                target_years = years,
            )
        end
    end
    tables = [
        _read_isp2026_regional_component(
            root,
            scenario_id,
            region,
            component;
            reference_year,
            poe,
            target_years,
        ) for region in _isp2026_nem_regions() for
        component in _ISP26_REGIONAL_DEMAND_COMPONENTS
    ]
    return vcat(tables...)
end

function read_isp2026_dnsp_cer_traces(root::AbstractString, scenario_id::Integer)
    return _read_isp2026_halfhour_family(
        root,
        scenario_id,
        :dnsp_cer_trace,
        _isp2026_dnsp_trace_metadata,
    )
end

"""Read daily gas limits (TJ) from CSV or Parquet for one 2026 Core scenario. Preserve date gaps and each filename's reference year and POE."""
function read_isp2026_gas_limit_traces(root::AbstractString, scenario_id::Integer)
    # NOTE: The inspected gas Parquet inputs omit 2048-02-29.
    # Only if that row is absent do step-schedule consumers retain the preceding value.
    # A supplied leap-day value takes effect normally; this reader preserves source rows without filling gaps.
    # NOTE: AEMO publishes one gas-limit trace per site and scenario, only for reference year 5000 at POE10.
    # The traces have no reference-year or development-path variation, so every build reuses them.
    spec = source_spec(:gas_limit_trace, 2026)
    scenario = isp2026_scenario_label(Int(scenario_id))
    files = _isp2026_trace_discover(root, spec, scenario)
    tables = [
        _read_isp2026_daily_value_trace(
            path,
            spec.id,
            scenario_id,
            _isp2026_gas_trace_metadata(path),
        ) for path in files
    ]
    return vcat(tables...)
end

function read_isp2026_load_subtractor_traces(root::AbstractString, scenario_id::Integer)
    return _read_isp2026_halfhour_family(
        root,
        scenario_id,
        :load_subtractor_trace,
        _isp2026_load_subtractor_trace_metadata,
    )
end
