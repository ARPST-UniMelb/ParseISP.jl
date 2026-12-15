"""Source-faithful reader for the 2026 ISP separate wind availability trace archive."""

function _isp2026_wind_trace_filename_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^(.+)_RefYear(\d+)\.csv$",
        "`<asset>_RefYear<year>.csv` wind availability trace",
    )
    return (asset = String(m.captures[1]), reference_year = parse(Int, m.captures[2]))
end

"""Discover every wind availability trace CSV released in the archive (no cap, no first-file fallback)."""
discover_isp2026_wind_trace_files(
    root::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
) = _discover_isp2026_availability_trace_files(
    root,
    :wind_availability_traces;
    reference_year = reference_year,
)

"""Read discovered 2026 wind availability traces, preserving asset identity.
Stream only `target_years` when supplied; otherwise retain all source years."""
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
           any(year -> !isfile(_isp_reftrace_cache_path(root, 2026, :wind, year)), years)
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
    clock = _isp_reftrace(Val(2026)).families.wind.clock
    source_year = first(
        year for year in _ISP26_PUBLISHED_WIND_YEARS if
        _isp_reftrace_selector(2026, Date(year, 7, 1), clock) == weather_year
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
