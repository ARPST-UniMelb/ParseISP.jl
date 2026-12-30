function _isp2026_availability_trace_directory(
    root::AbstractString,
    source_id::Symbol;
    reference_year::Union{Nothing,Integer} = nothing,
)
    spec = source_spec(source_id, 2026)
    if reference_year !== nothing && reference_year <= 0
        throw(ArgumentError("2026 ISP reference year must be positive: $(reference_year)."))
    end
    if reference_year === nothing || reference_year == 5000
        return dirname(source_path(root, spec))
    end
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

function _isp2026_availability_frame(
    source_file,
    source_rows,
    metadata::NamedTuple,
    raw::DataFrame,
)
    n = length(source_rows)
    columns = Pair{Symbol,Any}[:source_file=>fill(source_file, n), :source_row=>source_rows]
    append!(columns, [key => fill(metadata[key], n) for key in keys(metadata)])
    push!(columns, :source_unit => Union{Missing,String}[missing for _ = 1:n])
    return hcat(DataFrame(columns; makeunique = false), raw; makeunique = false)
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
    return _isp2026_availability_frame(basename(path), source_rows, metadata, raw)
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
        return cache ?
               _cached_isp_reftrace(read_source, root, ISP26(), target_years, family) :
               _compose_isp_reftrace(read_source, ISP26(), target_years, family)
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

function _read_isp2026_parquet_traces(
    paths,
    metadata;
    target_years = nothing,
    require_full_years::Bool = true,
    stats = nothing,
    datasets = Dict{String,Parquet2.Dataset}(),
)
    expected_by_year =
        target_years !== nothing && require_full_years ?
        [
            (y, collect(Date(y, 1, 1):Day(1):Date(y, 12, 31))) for
            y in sort!(unique(Int.(target_years)))
        ] : nothing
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
            if expected_by_year !== nothing
                for (y, expected) in expected_by_year
                    filter(d -> year(d) == y, dates) == expected || throw(
                        ArgumentError(
                            "Source $(filename) does not match the required daily layout for requested year $(y).",
                        ),
                    )
                end
            end
            n = nrow(raw)
            push!(
                tables,
                _isp2026_availability_frame(
                    filename,
                    _trace_parquet_source_rows(dates, ds.metadata, filename),
                    parsed,
                    raw,
                ),
            )
            stats !== nothing &&
                (stats[:source_rows_retained] = get(stats, :source_rows_retained, 0) + n)
        end
    end
    return vcat(tables...)
end

# NOTE: The trace-kind token in `<asset>_<kind>_RefYear<year>.csv` names the
#   modelled resource class behind the availability shape, never a capacity:
#
#   SAT  single-axis tracking solar PV
#   FFP  fixed flat plate solar PV
#   CST  concentrated solar thermal
#   WH   onshore wind, high resource-quality tranche (inferred)
#   WM   onshore wind, medium resource-quality tranche (inferred)
#   WFX  offshore wind, fixed-bottom (inferred)
#   WFL  offshore wind, floating (inferred)
#
#   A filename without a kind token is an existing project's own trace.
#   Sources: the solar classes come from
#   2025-inputs-assumptions-and-scenarios-report.pdf, and the high/medium
#   onshore wind resource-quality tranches (ranked by mesoscale wind resource
#   at turbine hub height) from 2025-isp-methodology.pdf, "Aggregate REZ wind
#   generation profiles". The expansions marked (inferred) are not taken from
#   an AEMO glossary.
function _isp2026_solar_trace_filename_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^(.+)_(SAT|FFP|CST)_RefYear(\d+)\.csv$",
        "`<asset>_<technology>_RefYear<year>.csv` solar availability trace",
    )
    return (
        asset = String(m.captures[1]),
        technology = String(m.captures[2]),
        reference_year = parse(Int, m.captures[3]),
    )
end

"""List 2026 solar availability CSV paths under `root`, including Parquet-only traces, whose CSV file does not exist. `reference_year=nothing` or `5000` selects the model directory. Historical years select their own directories."""
discover_isp2026_solar_trace_files(
    root::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
) = _discover_isp2026_availability_trace_files(
    root,
    :solar_availability_traces;
    reference_year = reference_year,
)

"""
    ParseISP.read_isp2026_solar_availability_traces(root; reference_year=nothing, target_years=nothing,
        files=nothing, cache=files === nothing, stats=nothing)

Return 2026 solar availability by asset and technology. Defaults cover all published model years. Use `files` for specific paths and `target_years` for calendar years.

A historical `reference_year` selects that year's weather. For `reference_year=5000`, specify `target_years` to compose historical traces. `cache=true` saves and reuses each composed year. A `stats` dictionary records read counts.
"""
read_isp2026_solar_availability_traces(
    root::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    files = nothing,
    cache::Bool = files === nothing,
    stats = nothing,
) = _read_isp2026_availability_traces(
    root,
    :solar_availability_traces,
    "2026 ISP solar availability trace",
    _isp2026_solar_trace_filename_metadata;
    reference_year = reference_year,
    target_years = target_years,
    files = files,
    cache = cache,
    stats = stats,
)

function _isp2026_wind_trace_filename_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^(.+)_RefYear(\d+)\.csv$",
        "`<asset>_RefYear<year>.csv` wind availability trace",
    )
    return (asset = String(m.captures[1]), reference_year = parse(Int, m.captures[2]))
end

"""List 2026 wind availability CSV paths under `root`, including Parquet-only traces, whose CSV file does not exist. `reference_year=nothing` or `5000` selects the model directory. Historical years select their own directories."""
discover_isp2026_wind_trace_files(
    root::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
) = _discover_isp2026_availability_trace_files(
    root,
    :wind_availability_traces;
    reference_year = reference_year,
)

"""
    ParseISP.read_isp2026_wind_availability_traces(root; reference_year=nothing, target_years=nothing,
        files=nothing, cache=files === nothing, stats=nothing)

Return 2026 wind availability by asset. Defaults cover all published model years. Use `files` for specific paths and `target_years` for calendar years.

A historical `reference_year` selects that year's weather. Bell Bay, Carmodys Hill, and Hexham use matching published RefYear5000 blocks. For `reference_year=5000`, specify `target_years` to compose historical traces. `cache=true` saves and reuses each composed year. A `stats` dictionary records read counts.
"""
read_isp2026_wind_availability_traces(
    root::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    files = nothing,
    cache::Bool = files === nothing,
    stats = nothing,
) = _read_isp2026_availability_traces(
    root,
    :wind_availability_traces,
    "2026 ISP wind availability trace",
    _isp2026_wind_trace_filename_metadata;
    reference_year = reference_year,
    target_years = target_years,
    files = files,
    cache = cache,
    stats = stats,
)

const _ISP26_PUBLISHED_WIND_SITES = ("Bell_Bay", "Carmodys_Hill", "Hexham")
# Financial years, from 1 July, that the released RefYear5000 wind files cover.
const _ISP26_PUBLISHED_WIND_YEARS = 2026:2050

function _isp2026_published_wind_needed(root, years, request)
    :gen_pmax in request.effective_tables || return false
    return any(!=(5000), request.reftrace) ||
           any(year -> !isfile(_isp_reftrace_cache_path(root, ISP26(), :wind, year)), years)
end

function _isp2026_use_published_wind(root, historical; stats)
    # NOTE: For these sites, no ordering of the published single-year traces reproduces the
    # released PLEXOS RefYear5000 file, which follows the Table 1 weather years. Each
    # weather year therefore takes its first Table 1 block of that file, by calendar date.
    # Every repeat of a weather year's block holds the same values, 29 February included.
    replace_rows = in.(historical.asset, Ref(_ISP26_PUBLISHED_WIND_SITES))
    any(replace_rows) || return historical
    rows = historical[replace_rows, :]
    weather_year = only(unique(rows.reference_year))
    clock = _isp_reftrace(ISP26()).families.wind.clock
    source_year = first(
        year for year in _ISP26_PUBLISHED_WIND_YEARS if
        _isp_reftrace_selector(ISP26(), Date(year, 7, 1), clock) == weather_year
    )
    sources = map(Date.(rows.Year, rows.Month, rows.Day)) do date
        date + Year(source_year - financial_year_start_year(date))
    end
    metadata = _isp2026_wind_trace_filename_metadata
    sites = Set(rows.asset)
    paths = filter(
        _isp2026_registered_availability_files(root, :wind_availability_traces),
    ) do path
        metadata(path).asset in sites
    end
    published = if all(path -> isfile(_trace_parquet_path(dirname(path))), paths)
        _read_isp2026_parquet_traces(
            paths,
            metadata;
            target_years = unique(year.(sources)),
            require_full_years = false,
            stats,
        )
    else
        read_isp2026_wind_availability_traces(root; files = paths, stats)
    end
    wanted = DataFrame(
        row = axes(rows, 1),
        asset = rows.asset,
        Year = year.(sources),
        Month = month.(sources),
        Day = day.(sources),
    )
    selected = innerjoin(
        wanted,
        published;
        on = [:asset, :Year, :Month, :Day],
        validate = (false, true),
    )
    nrow(selected) == nrow(rows) || throw(
        ArgumentError("Published 2026 wind profiles do not cover all required site-dates."),
    )
    sort!(selected, :row)
    selected.Year, selected.Month, selected.Day = rows.Year, rows.Month, rows.Day
    selected.reference_year .= weather_year
    return vcat(historical[.!replace_rows, :], select!(selected, Not(:row)))
end

function _prepare_isp2026_published_wind(
    root::AbstractString,
    archive::ArchiveSourceManifestEntry,
    request::NamedTuple,
    years::AbstractVector{<:Integer},
)
    _isp2026_published_wind_needed(root, years, request) || return nothing
    _prepare_trace_sources(
        root,
        [archive];
        remove_trace_formats = request.remove_trace_formats,
        reference_years = [5000],
        overwrite = false,
        download_from_AEMO = request.download_from_AEMO,
    )
    return nothing
end
