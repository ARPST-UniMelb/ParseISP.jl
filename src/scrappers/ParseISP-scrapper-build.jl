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

export download_isp_assets,
    extract_downloads,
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

function maybe_throttle(throttle_seconds::Union{Nothing,Real})
    throttle_seconds !== nothing && return throttle_seconds
    throttle_env = get(ENV, "ISP_DOWNLOAD_THROTTLE", "")
    return isempty(throttle_env) ? nothing : parse(Float64, throttle_env)
end

"""Download ISP reference files/traces under `data_root`; return downloaded paths and options in a named tuple."""
function download_isp_assets(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    confirm_overwrite::Bool = true,
    skip_existing::Bool = true,
    overwrite::Bool = false,
    throttle_seconds::Union{Nothing,Real} = nothing,
    include_traces::Bool = true,
)
    dirs = data_dirs(data_root)
    traces_options = FileDownloadOptions(
        outdir = dirs.trace_zip_root,
        confirm_overwrite = confirm_overwrite,
        skip_existing = skip_existing,
        throttle_seconds = maybe_throttle(throttle_seconds),
    )
    files_options = FileDownloadOptions(
        outdir = dirs.root,
        confirm_overwrite = confirm_overwrite,
        skip_existing = skip_existing,
    )
    files_options_zip = FileDownloadOptions(
        outdir = dirs.zip_root,
        confirm_overwrite = confirm_overwrite,
        skip_existing = skip_existing,
    )

    isp24_inputs_path = download_isp_file(
        :isp24_inputs;
        options = files_options,
        overwrite = overwrite,
        data_root = dirs.root,
    )
    iasr23_ev_workbook_path = download_isp_file(
        :iasr23_ev_workbook;
        options = files_options,
        overwrite = overwrite,
        data_root = dirs.root,
    )
    isp19_inputs_path = download_isp_file(
        :isp19_inputs_v13;
        options = files_options,
        overwrite = overwrite,
        data_root = dirs.root,
    )
    isp24_model_path = if include_traces
        download_isp_file(
            :isp24_model;
            options = files_options_zip,
            overwrite = overwrite,
            data_root = dirs.root,
        )
    end
    # Line capacity schedules read the Timeslice trace, so it is fetched even without traces.
    isp24_timeslice_path = download_isp_file(
        :isp24_timeslice;
        options = files_options,
        overwrite = overwrite,
        data_root = dirs.root,
    )
    isp24_outlook_path = download_isp_file(
        :isp24_outlook;
        options = files_options_zip,
        overwrite = overwrite,
        data_root = dirs.root,
    )
    isp24_rez_boundaries_path = download_isp_file(
        :isp24_rez_boundaries_gis;
        options = files_options,
        overwrite = overwrite,
        data_root = dirs.root,
    )
    downloaded_traces =
        include_traces ?
        download_isp24_traces(
            options = traces_options,
            overwrite = overwrite,
            data_root = dirs.root,
        ) : String[]

    downloaded_files =
        [isp24_inputs_path, iasr23_ev_workbook_path, isp24_outlook_path, isp19_inputs_path]
    include_traces && insert!(downloaded_files, 3, isp24_model_path)
    isempty(isp24_rez_boundaries_path) || push!(downloaded_files, isp24_rez_boundaries_path)
    isempty(isp24_timeslice_path) || push!(downloaded_traces, isp24_timeslice_path)

    @info(
        "Downloaded $(length(downloaded_files)) ISP reference files to $(files_options.outdir)"
    )
    @info(
        "Downloaded $(length(downloaded_traces)) ISP trace files to $(traces_options.outdir)"
    )

    return (
        files = downloaded_files,
        iasr23_ev_workbook = iasr23_ev_workbook_path,
        traces = downloaded_traces,
        options = (
            files = files_options,
            zip_files = files_options_zip,
            trace = traces_options,
        ),
        dirs = dirs,
    )
end

"""Extract ordinary source archives and prepare trace representations under `data_root`."""
function extract_downloads(;
    data_root::AbstractString = DEFAULT_DATA_ROOT,
    overwrite::Bool = false,
    quiet::Bool = true,
    manifest::Union{Nothing,AbstractVector{<:ParseISP.ISPSourceManifestEntry}} = nothing,
    extract_traces::Bool = true,
    add_trace_formats::AbstractVector{Symbol} = [:zip, :csv, :parquet],
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    download_from_AEMO::Bool = false,
    reference_years = nothing,
)
    ParseISP._validate_trace_formats(add_trace_formats, remove_trace_formats)
    dirs = data_dirs(data_root)
    is_trace_archive =
        archive ->
            manifest !== nothing && any(
                entry ->
                    entry isa ParseISP.ArchiveSourceManifestEntry &&
                    normpath(dirs.root, entry.archive) == archive &&
                    any(f -> "traces" in lowercase.(splitpath(f)), entry.files),
                manifest,
            )
    file_dirs =
        isdir(dirs.zip_root) ?
        ParseISPScrapperUtils.extract_all_zips(
            dirs.zip_root,
            dirs.files_dest;
            overwrite,
            quiet,
            exclude = is_trace_archive,
        ) : String[]
    trace_dirs = if !extract_traces
        String[]
    elseif manifest === nothing
        ParseISP._extract_trace_archives(
            dirs.trace_zip_root,
            dirs.traces_dest;
            add_trace_formats,
            remove_trace_formats,
            overwrite,
            quiet,
        )
    else
        ParseISP._prepare_trace_sources(
            dirs.root,
            manifest;
            add_trace_formats,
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
    confirm_overwrite::Bool = true,
    skip_existing::Bool = true,
    throttle_seconds::Union{Nothing,Real} = nothing,
    overwrite_extracts::Bool = false,
    save_auxiliary_csv::Bool = false,
    quiet_extracts::Bool = true,
    download_files::Bool = true,
    add_trace_formats::AbstractVector{Symbol} = [:zip, :csv, :parquet],
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
)
    ParseISP._validate_trace_formats(add_trace_formats, remove_trace_formats; build = true)
    downloads =
        download_files ?
        download_isp_assets(;
            data_root = data_root,
            confirm_overwrite = confirm_overwrite,
            skip_existing = skip_existing,
            throttle_seconds = throttle_seconds,
            include_traces = false,
        ) : nothing
    extraction = extract_downloads(;
        data_root = data_root,
        overwrite = overwrite_extracts,
        quiet = quiet_extracts,
        add_trace_formats,
        remove_trace_formats,
        download_from_AEMO = download_files,
        manifest = ParseISP.ISP24_SOURCE_MANIFEST,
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
