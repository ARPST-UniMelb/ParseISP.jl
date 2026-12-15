"""Source-faithful 2026 ISP trace readers and utility-VRE normalisation."""

_isp2026_trace_scenario_name(scenario_id::Integer) =
    isp2026_scenario_label(Int(scenario_id))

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

function _isp2026_availability_trace_directory(
    root::AbstractString,
    source_id::Symbol;
    reference_year::Union{Nothing,Integer} = nothing,
)
    spec = source_spec(source_id, 2026)
    reference_year === nothing && return dirname(source_path(root, spec))
    reference_year > 0 ||
        throw(ArgumentError("2026 ISP reference year must be positive: $(reference_year)."))
    reference_year == 5000 && return dirname(source_path(root, spec))
    subdirectory =
        source_id === :solar_availability_traces ? "solar" :
        source_id === :wind_availability_traces ? "wind" :
        throw(
            ArgumentError(
                "2026 ISP availability trace source does not support reference-year " *
                "selection: $(source_id).",
            ),
        )
    return joinpath(root, "Traces", "$(subdirectory)_$(reference_year)")
end

function _discover_isp2026_availability_trace_files(
    root::AbstractString,
    source_id::Symbol;
    reference_year::Union{Nothing,Integer} = nothing,
    datasets = Dict{String,Parquet2.Dataset}(),
    stats = nothing,
)
    spec = source_spec(source_id, 2026)
    directory = _isp2026_availability_trace_directory(
        root,
        source_id;
        reference_year = reference_year,
    )
    parquet = _trace_parquet_path(directory)
    if isfile(parquet)
        dataset = get!(datasets, directory) do
            _trace_parquet_dataset(parquet; stats)
        end
        return joinpath.(
            directory,
            _trace_source_files(directory; metadata = dataset.metadata),
        )
    end
    return _isp2026_csv_files(directory, spec.id)
end

"""Registered RefYear5000 files of availability trace `source_id`, read from the source manifest
rather than the data root, so a build that prepares only other reference years can list them."""
function _isp2026_registered_availability_files(root::AbstractString, source_id::Symbol)
    directory = dirname(source_spec(source_id, 2026).filename_pattern)
    files = [
        joinpath(root, entry.extract_root, file) for
        entry in ISP26_SOURCE_MANIFEST if entry isa ArchiveSourceManifestEntry for
        file in entry.files if dirname(_manifest_path(entry, file)) == directory
    ]
    isempty(files) && throw(
        ArgumentError(
            "The source manifest registers no $(source_id) files in $(directory).",
        ),
    )
    return files
end

function _isp2026_availability_manifest(
    root::AbstractString,
    source_id::Symbol,
    metadata;
    reference_year::Union{Nothing,Integer} = nothing,
    files = _discover_isp2026_availability_trace_files(
        root,
        source_id;
        reference_year = reference_year,
    ),
)
    rows = NamedTuple[]
    for path in files
        parsed = metadata(path)
        reference_year !== nothing &&
            parsed.reference_year != Int(reference_year) &&
            throw(
                ArgumentError(
                    "Source $(basename(path)) encodes reference year " *
                    "$(parsed.reference_year), expected $(reference_year).",
                ),
            )
        push!(rows, merge((path = String(path), source_file = basename(path)), parsed))
    end
    return DataFrame(rows)
end

function _read_isp2026_availability_trace(
    path::AbstractString,
    label::AbstractString,
    metadata::NamedTuple;
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
)
    isfile(path) || throw(ArgumentError("$(label) file not found: $(path)."))
    raw, source_rows =
        _trace_rows_in_years(_isp2026_read_halfhour_csv(path, label), target_years)
    n = length(source_rows)
    columns =
        Pair{Symbol,Any}[:source_file=>fill(basename(path), n), :source_row=>source_rows]
    append!(columns, [key => fill(metadata[key], n) for key in keys(metadata)])
    push!(columns, :source_unit => Union{Missing,String}[missing for _ = 1:n])
    return hcat(DataFrame(columns; makeunique = false), raw; makeunique = false)
end

function _read_isp2026_availability_traces(
    root::AbstractString,
    source_id::Symbol,
    label::AbstractString,
    metadata;
    reference_year::Union{Nothing,Integer} = nothing,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    files = nothing,
    cache::Bool = files === nothing,
    stats = nothing,
)
    if reference_year == 5000
        family = source_id === :solar_availability_traces ? :solar : :wind
        read_source = function (ref, years)
            selected_files =
                files === nothing ? nothing :
                filter(p -> metadata(p).reference_year == ref, files)
            _read_isp2026_availability_traces(
                root,
                source_id,
                label,
                metadata;
                reference_year = ref,
                target_years = years,
                files = selected_files,
                stats,
            )
        end
        return cache ? _cached_isp_reftrace(read_source, root, 2026, target_years, family) :
               _compose_isp_reftrace(read_source, 2026, target_years, family)
    end
    recover(traces) =
        source_id === :wind_availability_traces && reference_year !== nothing ?
        _isp2026_use_published_wind(root, traces; stats) : traces
    datasets = Dict{String,Parquet2.Dataset}()
    paths =
        files === nothing ?
        _discover_isp2026_availability_trace_files(
            root,
            source_id;
            reference_year = reference_year,
            datasets,
            stats,
        ) : String.(files)
    if !isempty(paths) && all(path -> isfile(_trace_parquet_path(dirname(path))), paths)
        traces =
            _read_isp2026_parquet_traces(paths, metadata; target_years, stats, datasets)
        return recover(traces)
    end
    tables = [
        _read_isp2026_availability_trace(path, label, metadata(path); target_years) for
        path in paths
    ]
    isempty(tables) &&
        throw(ArgumentError("No $(source_id) trace CSV files found in: $(root)."))
    return recover(vcat(tables...))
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
            2026,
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
    scenario = _isp2026_trace_scenario_name(scenario_id)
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

function _read_isp2026_demand_pair(
    root,
    scenario;
    reference_year,
    poe,
    target_years,
    source_groups = nothing,
    stats = nothing,
)
    cache = something(source_groups, Dict{Tuple{String,Int,Int},Any}())
    operational_demand = _read_isp2026_halfhour_family(
        root,
        scenario,
        :operational_demand_trace,
        _isp2026_demand_trace_metadata;
        reference_year,
        poe,
        target_years,
        source_groups = cache,
        stats,
    )
    distributed_pv = _read_isp2026_halfhour_family(
        root,
        scenario,
        :distributed_pv_demand_trace,
        _isp2026_rooftop_trace_metadata;
        reference_year,
        poe,
        target_years,
        source_groups = cache,
        stats,
    )
    return (; operational_demand, distributed_pv)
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
    dir = normpath(directory)
    cache_key = poe === nothing ? nothing : (dir, Int(reference_year), Int(poe))
    cached =
        source_groups === nothing || cache_key === nothing ? nothing :
        get(source_groups, cache_key, nothing)
    if cached === nothing
        ds = _demand_trace_parquet_dataset(_trace_parquet_path(dir), dir; stats)
        try
            cached = (;
                metadata = ds.metadata,
                groups = _demand_trace_source_groups(
                    ds;
                    reference_year,
                    poe,
                    target_years,
                    stats,
                ),
            )
        finally
            close(ds)
        end
        if source_groups !== nothing && cache_key !== nothing
            source_groups[cache_key] = cached
        end
    end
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
        meta = _isp2026_trace_metadata_table(
            filename,
            scenario_id,
            _isp2026_trace_scenario_name(scenario_id),
            item.metadata,
            source_rows,
        )
        push!(
            tables,
            validate_source_columns(hcat(meta, trace), source_spec(source_id, 2026)),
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

function _read_isp2026_halfhour_trace(
    path::AbstractString,
    source_id::Symbol,
    scenario_id::Integer,
    metadata::NamedTuple;
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
)
    spec = source_spec(source_id, 2026)
    scenario = _isp2026_trace_scenario_name(scenario_id)
    source_file = basename(path)

    raw, source_rows = _trace_rows_in_years(
        _isp2026_read_halfhour_csv(path, "Source $(spec.id) file $(source_file)"),
        target_years,
    )

    meta_table = _isp2026_trace_metadata_table(
        source_file,
        scenario_id,
        scenario,
        metadata,
        source_rows,
    )
    table = hcat(meta_table, raw; makeunique = false)
    return validate_source_columns(table, spec)
end

function _read_isp2026_daily_value_trace(
    path::AbstractString,
    source_id::Symbol,
    scenario_id::Integer,
    metadata::NamedTuple,
)
    spec = source_spec(source_id, 2026)
    scenario = _isp2026_trace_scenario_name(scenario_id)
    source_file = basename(path)

    raw = _read_source_trace(path)
    expected = ["Year", "Month", "Day", "Value"]
    string.(names(raw)) == expected || throw(
        ArgumentError(
            "Source $(spec.id) file $(source_file) has unexpected columns for a daily-value trace: " *
            "expected $(expected), observed $(string.(names(raw))).",
        ),
    )
    _validate_unique_source_dates(raw, source_file)

    meta_table = _isp2026_trace_metadata_table(
        source_file,
        scenario_id,
        scenario,
        metadata,
        2:(nrow(raw)+1),
    )
    table = hcat(meta_table, raw; makeunique = false)
    return validate_source_columns(table, spec)
end

"""Convert distributed-PV reader output to the shared rooftop trace contract."""
function normalize_isp2026_distributed_pv_demand_profiles(table::DataFrame)
    normalized = _normalize_halfhour_profiles(table; rooftop = true)
    has_source_reference_year = hasproperty(normalized, :source_reference_year)
    identity_columns = [:scenario, :subregion, :reference_year, :poe, :date]
    area_identity_columns = [:scenario, :subregion, :reference_year, :poe]
    area_keys = Set{Tuple}()
    expected_areas = Dict{Tuple,Set{String}}()
    for row in eachrow(normalized)
        key = (Tuple(row[column] for column in identity_columns)..., String(row.area))
        key in area_keys && throw(
            ArgumentError(
                "2026 ISP rooftop traces contain duplicate area key $(key) at source row " *
                "$(row.source_row).",
            ),
        )
        push!(area_keys, key)
        identity = Tuple(row[column] for column in area_identity_columns)
        push!(get!(expected_areas, identity, Set{String}()), String(row.area))
    end

    rows = NamedTuple[]
    for group in groupby(normalized, identity_columns; sort = true)
        area_identity = Tuple(group[1, column] for column in area_identity_columns)
        expected = expected_areas[area_identity]
        observed = Set(String.(group.area))
        observed == expected || throw(
            ArgumentError(
                "2026 ISP rooftop traces have incomplete area coverage for " *
                "$(area_identity) on $(group[1, :date]): expected " *
                "$(sort!(collect(expected))), observed $(sort!(collect(observed))).",
            ),
        )
        for column in _NORMALIZED_HALF_HOUR_COLUMNS
            any(ismissing, group[!, column]) && throw(
                ArgumentError(
                    "2026 ISP rooftop trace contains a missing absolute-MW value for " *
                    "$(group[1, :subregion]) on $(group[1, :date]).",
                ),
            )
        end
        values = NamedTuple{_NORMALIZED_HALF_HOUR_COLUMNS}(
            Tuple(
                sum(Float64.(group[!, column])) for column in _NORMALIZED_HALF_HOUR_COLUMNS
            ),
        )
        areas = sort(String.(group.area))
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

"""Read selected operational-demand traces for one core scenario."""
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

const _ISP26_REGIONAL_DEMAND_COMPONENTS = ("EVVPP", "ICL")

"""Read the regional `EVVPP` and `ICL` traces of one core scenario, reference year, and POE
for `target_years`, or for every year when `target_years` is `nothing`. Rows carry the region
code in `subregion` and the component in `component`."""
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
            2026,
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
    spec = source_spec(:regional_demand_component_trace, 2026)
    scenario_code =
        uppercase(replace(_isp2026_trace_scenario_name(scenario_id), " " => "_"))
    regions = unique(String(row.nem_region) for row in ISP26_BUS_CONVENTION)
    tables = DataFrame[]
    for region in regions, component in _ISP26_REGIONAL_DEMAND_COMPONENTS
        path =
            source_path(root, spec; region, reference_year, scenario_code, poe, component)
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
        push!(
            tables,
            _read_isp2026_halfhour_trace(
                path,
                spec.id,
                scenario_id,
                metadata;
                target_years,
            ),
        )
    end
    return vcat(tables...)
end

"""Read every `dnsp_cer_trace` CSV for one core scenario."""
function read_isp2026_dnsp_cer_traces(root::AbstractString, scenario_id::Integer)
    return _read_isp2026_halfhour_family(
        root,
        scenario_id,
        :dnsp_cer_trace,
        _isp2026_dnsp_trace_metadata,
    )
end

"""Read every `gas_limit_trace` CSV for one core scenario."""
function read_isp2026_gas_limit_traces(root::AbstractString, scenario_id::Integer)
    # NOTE: The inspected gas Parquet inputs omit 2048-02-29.
    # Only if that row is absent do step-schedule consumers retain the preceding value.
    # A supplied leap-day value takes effect normally; this reader preserves source rows without filling gaps.
    # NOTE: AEMO publishes one gas-limit trace per site and scenario, only for reference year 5000 at POE10.
    # The traces have no reference-year or development-path variation, so every build reuses them.
    spec = source_spec(:gas_limit_trace, 2026)
    scenario = _isp2026_trace_scenario_name(scenario_id)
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

"""Read every `load_subtractor_trace` CSV for one core scenario."""
function read_isp2026_load_subtractor_traces(root::AbstractString, scenario_id::Integer)
    return _read_isp2026_halfhour_family(
        root,
        scenario_id,
        :load_subtractor_trace,
        _isp2026_load_subtractor_trace_metadata,
    )
end

"""Read selected distributed-PV traces for one core scenario."""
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

function _read_isp2026_parquet_traces(
    paths,
    metadata;
    target_years = nothing,
    require_full_years::Bool = true,
    stats = nothing,
    datasets = Dict{String,Parquet2.Dataset}(),
)
    tables = DataFrame[]
    for directory in unique(dirname.(paths))
        parquet = _trace_parquet_path(directory)
        ds = get!(datasets, directory) do
            _trace_parquet_dataset(parquet; stats)
        end
        stored = _read_trace_parquet(parquet; target_years, stats, dataset = ds)
        by_site = groupby(stored, [:site_id, :ref_year])
        _trace_read_stat!(stats, :grouping_passes)
        _trace_read_stat!(stats, :source_groups_indexed, length(by_site))
        for path in filter(p -> dirname(p) == directory, paths)
            filename = basename(path)
            parsed = metadata(path)
            site = replace(filename, r"_RefYear\d+\.csv$" => "")
            key = (site, parsed.reference_year)
            haskey(by_site, key) ||
                throw(ArgumentError("Trace $(filename) is absent from Parquet."))
            _trace_read_stat!(stats, :source_group_lookups)
            raw = _trace_source_table(by_site[key])
            dates = Date.(raw.Year, raw.Month, raw.Day)
            if target_years !== nothing && require_full_years
                for y in sort!(unique(Int.(target_years)))
                    expected = collect(Date(y, 1, 1):Day(1):Date(y, 12, 31))
                    filter(d -> year(d) == y, dates) == expected || throw(
                        ArgumentError(
                            "Source $(filename) does not match the required daily layout for requested year $(y).",
                        ),
                    )
                end
            end
            n = nrow(raw)
            columns = Pair{Symbol,Any}[
                :source_file=>fill(filename, n),
                :source_row=>_trace_parquet_source_rows(dates, ds.metadata, filename),
            ]
            append!(columns, [key => fill(parsed[key], n) for key in keys(parsed)])
            push!(columns, :source_unit => Union{Missing,String}[missing for _ = 1:n])
            push!(tables, hcat(DataFrame(columns), raw))
            stats !== nothing &&
                (stats[:source_rows_retained] = get(stats, :source_rows_retained, 0) + n)
        end
    end
    return vcat(tables...)
end
