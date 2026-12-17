module ISPdatabuilder

using ParseISP
using ParseISP.ISPTraceDownloader
using ParseISP.ISPFileDownloader
using ParseISP.ParseISPScrapperUtils
using DataFrames
using DataFrames: Not
using Dates
using Dates: Date, DateFormat
using Tables
using CSV

export extract_downloads,
    build_capacity_outlook_aux,
    build_isp2026_capacity_outlook_aux,
    build_isp2026_storage_capacity_outlook_aux,
    build_isp2026_storage_energy_outlook_aux,
    build_isp2026_electrolyzer_capacity_outlook_aux,
    build_isp2026_electrolyzer_load_outlook_aux,
    build_isp2026_retirements_aux,
    build_storage_outlook_aux,
    build_rez_capacity_aux,
    build_pipeline

const DEFAULT_DATA_ROOT = normpath(@__DIR__, "..", "..", "data", "ISP24", "pisp-downloads")

function data_dirs(data_root::AbstractString = DEFAULT_DATA_ROOT)
    root = normpath(data_root)
    return (
        root = root,
        zip_root = normpath(root, "zip"),
        trace_zip_root = normpath(root, "zip", "Traces"),
        files_dest = root,
        traces_dest = normpath(root, "Traces"),
        outlook_core = normpath(root, "Core"),
        outlook_aux = normpath(root, "Auxiliary"),
    )
end

"""Extract ordinary source archives and prepare trace representations under `data_root`."""
function extract_downloads(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    overwrite::Bool = false,
    quiet::Bool = true,
    manifest::Union{Nothing,AbstractVector{<:ParseISP.ISPSourceManifestEntry}} = nothing,
    extract_traces::Bool = true,
    add_trace_formats = nothing,  # deprecated: ignored with a warning
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    download_from_AEMO::Bool = false,
    reference_years = nothing,
)
    ParseISP._validate_trace_formats(remove_trace_formats; add_trace_formats)
    dirs = data_dirs(data_root)
    file_dirs = if manifest === nothing
        isdir(dirs.zip_root) ?
        ParseISPScrapperUtils.extract_all_zips(
            dirs.zip_root,
            dirs.files_dest;
            overwrite,
            quiet,
        ) : String[]
    else
        extracted = String[]
        for entry in manifest
            entry isa ParseISP.ArchiveSourceManifestEntry || continue
            startswith(entry.archive, "zip/Traces/") && continue
            any(f -> "traces" in lowercase.(splitpath(f)), entry.files) && continue
            dest =
                isempty(entry.extract_root) ? dirs.root :
                normpath(dirs.root, entry.extract_root)
            members =
                overwrite ? entry.files :
                filter(f -> !isfile(joinpath(dest, f)), entry.files)
            if !isempty(members)
                archive = normpath(dirs.root, entry.archive)
                isfile(archive) || throw(
                    ArgumentError(
                        "Required source archive is missing: $(joinpath(dirs.root, entry.archive)).",
                    ),
                )
                ParseISPScrapperUtils.extract_zip_members(
                    archive,
                    dest,
                    members;
                    overwrite,
                    quiet,
                )
            end
            push!(extracted, dest)
        end
        extracted
    end
    trace_dirs = if !extract_traces
        String[]
    elseif manifest === nothing
        ParseISP._extract_trace_archives(
            dirs.trace_zip_root,
            dirs.traces_dest;
            remove_trace_formats,
            overwrite,
            quiet,
        )
    else
        ParseISP._prepare_trace_sources(
            dirs.root,
            manifest;
            remove_trace_formats,
            overwrite,
            quiet,
            download_from_AEMO,
            reference_years,
        )
    end
    return (; file_dirs, trace_dirs, dirs)
end

function build_capacity_outlook_aux(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    save_auxiliary_csv::Bool = false,
)
    return ParseISP._ensure_core_outlook_table(
        data_root,
        2024,
        :capacity;
        save_csv = save_auxiliary_csv,
    )
end

build_isp2026_capacity_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    2026,
    :capacity;
    save_csv = save_auxiliary_csv,
)

build_isp2026_storage_capacity_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    2026,
    :storage_capacity;
    save_csv = save_auxiliary_csv,
)

build_isp2026_storage_energy_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    2026,
    :storage_energy;
    save_csv = save_auxiliary_csv,
)

"""Cache the wide 2026 ISP Core Electrolyzer Capacity outlook, retaining every CDP."""
build_isp2026_electrolyzer_capacity_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    2026,
    :electrolyzer_capacity;
    save_csv = save_auxiliary_csv,
)

"""Cache the wide 2026 ISP Core Electrolyzer Load outlook, retaining every CDP."""
build_isp2026_electrolyzer_load_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    2026,
    :electrolyzer_load;
    save_csv = save_auxiliary_csv,
)

"""Write CDP4 per-unit retirements to `Auxiliary/Retirements2026.parquet` with `source="core"`/`"iasr"`.
Match Core `Retirements` station-MW reductions exactly to IASR unit capacities; use released PLEXOS Units dates, falling back to 1 July for Core.
IASR-only stations absent from Core require exact PLEXOS dates and replicate across ODP scenarios; storage uses the separate ESS mechanism."""
function build_isp2026_retirements_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
)
    path =
        ParseISP._ensure_isp2026_retirements_aux(data_root; save_csv = save_auxiliary_csv)
    return (
        condensed_path = path,
        condensed = ParseISP.read_core_outlook_aux(data_root, 2026, :retirements),
    )
end

function build_storage_outlook_aux(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    save_auxiliary_csv::Bool = false,
)
    capacity = ParseISP._ensure_core_outlook_table(
        data_root,
        2024,
        :storage_capacity;
        save_csv = save_auxiliary_csv,
    )
    energy = ParseISP._ensure_core_outlook_table(
        data_root,
        2024,
        :storage_energy;
        save_csv = save_auxiliary_csv,
    )
    return (capacity_path = capacity, energy_path = energy)
end

function build_rez_capacity_aux(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    save_auxiliary_csv::Bool = false,
)
    return ParseISP._ensure_core_outlook_table(
        data_root,
        2024,
        :rez_capacity;
        save_csv = save_auxiliary_csv,
    )
end

"""Download assets, extract archives and build auxiliary outlooks."""
function build_pipeline(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    throttle_seconds::Union{Nothing,Real} = nothing,
    overwrite_extracts::Bool = false,
    save_auxiliary_csv::Bool = false,
    quiet_extracts::Bool = true,
    download_files::Bool = true,
    add_trace_formats = nothing,  # deprecated: ignored with a warning
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
)
    ParseISP._validate_trace_formats(remove_trace_formats; add_trace_formats)
    manifest = filter(
        entry ->
            !(entry isa ParseISP.ArchiveSourceManifestEntry) ||
            ParseISP._isp_build_model_archive_included(entry.key),
        ParseISP.ISP24_SOURCE_MANIFEST,
    )
    downloads =
        download_files ?
        ParseISP._download_isp_build_sources(
            Val(2024),
            data_root,
            manifest;
            throttle_seconds,
        ) : nothing
    extraction = extract_downloads(;
        data_root = data_root,
        overwrite = overwrite_extracts,
        quiet = quiet_extracts,
        remove_trace_formats,
        download_from_AEMO = download_files,
        manifest,
    )
    capacity = build_capacity_outlook_aux(; data_root, save_auxiliary_csv)
    storage = build_storage_outlook_aux(; data_root, save_auxiliary_csv)
    rez_aux = build_rez_capacity_aux(; data_root, save_auxiliary_csv)

    return (
        downloads = downloads,
        extraction = extraction,
        capacity_outlook = capacity,
        storage_outlook = storage,
        rez_capacity = rez_aux,
    )
end

end
