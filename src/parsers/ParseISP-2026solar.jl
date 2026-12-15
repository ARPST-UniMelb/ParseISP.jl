"""Source-faithful reader for the 2026 ISP separate solar availability trace archive."""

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

"""Discover every solar availability trace CSV released in the archive (no cap, no first-file fallback)."""
discover_isp2026_solar_trace_files(
    root::AbstractString;
    reference_year::Union{Nothing,Integer} = nothing,
) = _discover_isp2026_availability_trace_files(
    root,
    :solar_availability_traces;
    reference_year = reference_year,
)

"""Read discovered 2026 solar availability traces, preserving asset/technology identity.
Stream only `target_years` when supplied; otherwise retain all source years."""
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
