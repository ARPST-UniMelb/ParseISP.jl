module ISP2026InputPreparation

import ParseISP
using ..ISP2026FileDownloader

export prepare_isp2026_inputs

const _ISP26_STATE_DEMAND_ARCHIVE_PATTERN =
    r"^ISP_Demand_Traces_(NSW|QLD|SA|TAS|VIC)_(Slower_Growth|Step_Change|Accelerated_Transition)_POE(10|50)\.zip$"

"""Identify 30 optional state-demand archives (5 states x 3 scenarios x 2 POEs) by `_POE10`/`_POE50` suffix.
Required subregion archives lack that suffix; `TAS` alone is ambiguous between state and subregion."""
function _is_isp2026_state_demand_archive(entry::ParseISP.ISPSourceManifestEntry)
    entry isa ParseISP.ArchiveSourceManifestEntry || return false
    return occursin(_ISP26_STATE_DEMAND_ARCHIVE_PATTERN, basename(entry.archive))
end

"""Whether any local material already exists for the optional state-demand
archive `entry` (its source ZIP, an extracted member CSV, or a per-source
Parquet). Answers only absent-vs-partial; does not validate completeness."""
function _isp2026_state_demand_archive_has_local_material(
    entry::ParseISP.ArchiveSourceManifestEntry,
    root::AbstractString,
)
    isfile(joinpath(root, entry.archive)) && return true
    members = filter(ParseISP._trace_archive_member, entry.files)
    isempty(members) && return false
    paths = joinpath.(root, entry.extract_root, members)
    return any(path -> isfile(path) || ParseISP._source_trace_parquet_present(path), paths)
end

"""Return `manifest` unchanged when `download_from_AEMO = true`. Otherwise
drop only the optional ISP2026 state-demand archives that have no local
material at all. A demand build reads their `EVVPP` and `ICL` traces and reports
any that are missing."""
function _isp2026_trace_preparation_manifest(
    manifest::AbstractVector{<:ParseISP.ISPSourceManifestEntry},
    root::AbstractString;
    download_from_AEMO::Bool,
)
    download_from_AEMO && return manifest
    skipped = String[]
    selected = filter(manifest) do entry
        if _is_isp2026_state_demand_archive(entry) &&
           !_isp2026_state_demand_archive_has_local_material(entry, root)
            push!(skipped, basename(entry.archive))
            return false
        end
        return true
    end
    if !isempty(skipped)
        println(
            "Skipping $(length(skipped)) absent optional ISP2026 state demand archive(s) because download_from_AEMO=false.",
        )
    end
    return selected
end

"""Extract registered 2026 archives under `root`; retain files unless `overwrite=true` and skip unavailable target keys."""
function prepare_isp2026_inputs(
    root::AbstractString;
    reference_years = nothing,
    include_published_wind::Bool = false,
    overwrite::Bool = false,
    add_trace_formats::AbstractVector{Symbol} = [:zip, :csv, :parquet],
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    download_from_AEMO::Bool = false,
    manifest::AbstractVector{<:ParseISP.ISPSourceManifestEntry} = ParseISP.ISP26_SOURCE_MANIFEST,
)
    ParseISP._validate_trace_formats(add_trace_formats, remove_trace_formats)
    normalized_root = abspath(normpath(root))
    target =
        only(filter(t -> t.key == :isp26_outlook, ISP2026FileDownloader.isp_file_targets()))
    archive = joinpath(normalized_root, target.subdir, target.filename)
    entry = get(Dict(e.key => e for e in manifest), "isp26_outlook", nothing)
    if isfile(archive)
        ParseISP.ParseISPScrapperUtils.extract_zip(archive, normalized_root; overwrite)
    elseif entry !== nothing && !ParseISP.manifest_entry_present(entry, normalized_root)
        throw(ArgumentError("2026 ISP outlook source is missing: $(archive)."))
    end
    trace_manifest =
        _isp2026_trace_preparation_manifest(manifest, normalized_root; download_from_AEMO)
    prepare(manifest, reference_years) = ParseISP._prepare_trace_sources(
        normalized_root,
        manifest;
        add_trace_formats,
        remove_trace_formats,
        reference_years,
        overwrite,
        download_from_AEMO,
    )
    prepare(trace_manifest, reference_years)
    include_published_wind && prepare(
        filter(entry -> entry.key == "isp26_model_wind_traces", trace_manifest),
        [5000],
    )
    return normalized_root
end

end
