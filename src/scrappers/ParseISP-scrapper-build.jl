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

"""
    extract_downloads(; <keyword arguments>)

Extract ISP archives and prepare Parquet traces. Return source and trace destinations (`file_dirs`, `trace_dirs`) and directory paths (`dirs`) as a named tuple.

# Arguments

- `data_root` defaults to `data/ISP24/pisp-downloads` under the package root.
- `manifest=nothing` selects local `zip/` and `zip/Traces/` archives. A manifest restricts extraction to listed members.
- `overwrite=false` keeps extracts. Even with `true`, ParseISP can skip complete extracts and reuse trace Parquet files.
- `quiet=true` suppresses extractor output where supported.
- `extract_traces=true` prepares traces. Use `false` for ordinary archives only.
- `download_from_AEMO=false` requires local inputs. With a manifest, `true` permits downloading missing trace archives.
- `reference_years=nothing` includes all years. With a manifest, listed years select whole demand and availability archives for conversion.
- `remove_trace_formats=Symbol[]` keeps raw traces. `:zip` deletes archives after extraction or caching. Before deleting CSVs (`:csv`), ParseISP verifies new Parquet files but trusts existing caches without comparison.

ParseISP warns and ignores deprecated `add_trace_formats` values other than `nothing`.
"""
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
        ISP24(),
        :capacity;
        save_csv = save_auxiliary_csv,
    )
end

"""
    build_isp2026_capacity_outlook_aux(; data_root, save_auxiliary_csv=false)

Cache 2026 Core generation capacity (MW) from workbooks under `data_root` for all scenarios and development paths. Return the path to `Auxiliary/CapacityOutlook2026.parquet`.

Each call replaces the cache and warns on changes. Existing CSVs refresh automatically. `save_auxiliary_csv=true` creates missing copies.
"""
build_isp2026_capacity_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    ISP26(),
    :capacity;
    save_csv = save_auxiliary_csv,
)

"""
    build_isp2026_storage_capacity_outlook_aux(; data_root, save_auxiliary_csv=false)

Cache 2026 Core storage power (MW) for all scenarios and development paths in `Auxiliary/StorageCapacityOutlook2026.parquet` and return its path. See `build_isp2026_capacity_outlook_aux` for cache and CSV behaviour.
"""
build_isp2026_storage_capacity_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    ISP26(),
    :storage_capacity;
    save_csv = save_auxiliary_csv,
)

"""
    build_isp2026_storage_energy_outlook_aux(; data_root, save_auxiliary_csv=false)

Cache 2026 Core storage energy (GWh) for all scenarios and development paths in `Auxiliary/StorageEnergyOutlook2026.parquet` and return its path. See `build_isp2026_capacity_outlook_aux` for cache and CSV behaviour.
"""
build_isp2026_storage_energy_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    ISP26(),
    :storage_energy;
    save_csv = save_auxiliary_csv,
)

"""
    build_isp2026_electrolyzer_capacity_outlook_aux(; data_root, save_auxiliary_csv=false)

Cache 2026 Core electrolyser capacity (MW) for all scenarios and development paths in `Auxiliary/ElectrolyzerCapacityOutlook2026.parquet` and return its path. See `build_isp2026_capacity_outlook_aux` for cache and CSV behaviour.
"""
build_isp2026_electrolyzer_capacity_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    ISP26(),
    :electrolyzer_capacity;
    save_csv = save_auxiliary_csv,
)

"""
    build_isp2026_electrolyzer_load_outlook_aux(; data_root, save_auxiliary_csv=false)

Cache 2026 Core electrolyser load (GWh) for all scenarios and development paths in `Auxiliary/ElectrolyzerLoadOutlook2026.parquet` and return its path. See `build_isp2026_capacity_outlook_aux` for cache and CSV behaviour.
"""
build_isp2026_electrolyzer_load_outlook_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
) = ParseISP._ensure_core_outlook_table(
    data_root,
    ISP26(),
    :electrolyzer_load;
    save_csv = save_auxiliary_csv,
)

"""
    build_isp2026_retirements_aux(; data_root, save_auxiliary_csv=false)

Refresh 2026 CDP4 (ODP) generator retirement dates from `data_root`.
Return a named tuple with `condensed_path` pointing to `Auxiliary/Retirements2026.parquet` and `condensed` holding the table.

Cache changes trigger a warning. Existing CSV copies always refresh. `save_auxiliary_csv=true` creates missing copies.

# Extended help

For `source="core"`, station MW reductions must match IASR unit capacities exactly. Dates come from PLEXOS Units where available, otherwise 1 July. IASR-only stations (`source="iasr"`) need exact PLEXOS dates and repeat in each ODP scenario. Storage retirements use the separate ESS mechanism.
"""
function build_isp2026_retirements_aux(;
    data_root::AbstractString,
    save_auxiliary_csv::Bool = false,
)
    path =
        ParseISP._ensure_isp2026_retirements_aux(data_root; save_csv = save_auxiliary_csv)
    return (
        condensed_path = path,
        condensed = ParseISP.read_core_outlook_aux(data_root, ISP26(), :retirements),
    )
end

function build_storage_outlook_aux(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    save_auxiliary_csv::Bool = false,
)
    capacity = ParseISP._ensure_core_outlook_table(
        data_root,
        ISP24(),
        :storage_capacity;
        save_csv = save_auxiliary_csv,
    )
    energy = ParseISP._ensure_core_outlook_table(
        data_root,
        ISP24(),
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
        ISP24(),
        :rez_capacity;
        save_csv = save_auxiliary_csv,
    )
end

"""
    build_pipeline(; <keyword arguments>)

Prepare 2024 ISP inputs and refresh Core outlook caches. Use `build_datasets` for static tables and schedules.

Return a named tuple of `downloads` (paths or `nothing`), `extraction` (directories), and cache paths (`capacity_outlook`, `storage_outlook`, and `rez_capacity`).

# Arguments

- `data_root` defaults to `data/ISP24/pisp-downloads` under the package root.
- `download_files=true` fetches missing sources. Use `false` with local inputs.
- `throttle_seconds=nothing` adds no pause. A number sets the pause in seconds after each asset or model download attempt.
- `overwrite_extracts=false` keeps extracts. Even `true` reuses existing trace Parquet files.
- `quiet_extracts=true` suppresses extractor output where supported.
- `remove_trace_formats=Symbol[]` keeps raw traces. `:zip` deletes archives after extraction or caching. Before deleting CSVs (`:csv`), ParseISP verifies new Parquet files but trusts existing caches without comparison.
- `save_auxiliary_csv=false` refreshes existing CSVs. `true` also creates missing copies. Parquet outlooks in `Auxiliary/` always refresh.

ParseISP warns and ignores deprecated `add_trace_formats` values other than `nothing`.
"""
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
            ISP24(),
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
