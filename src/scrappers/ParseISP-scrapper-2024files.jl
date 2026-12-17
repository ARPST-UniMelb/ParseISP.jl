module ISPFileDownloader

import ParseISP

using ParseISP.ParseISPScrapperUtils:
    DEFAULT_FILE_HEADERS,
    FileDownloadOptions,
    download_file,
    interactive_overwrite_prompt,
    prompt_skip_existing

export ISPFileTarget,
    FileDownloadOptions, isp_file_targets, download_isp_files, download_isp_file

const DEFAULT_FILES_OUTDIR = "scrapped/ISP_reference_files"

default_file_download_options(; outdir = DEFAULT_FILES_OUTDIR, kwargs...) =
    FileDownloadOptions(; outdir = outdir, kwargs...)

struct ISPFileTarget
    key::Symbol
    title::String
    url::String
    filename::Union{Nothing,String}
    subdir::Union{Nothing,String}
end

ISPFileTarget(
    key::Symbol,
    title::AbstractString,
    url::AbstractString;
    filename::Union{Nothing,AbstractString} = nothing,
    subdir::Union{Nothing,AbstractString} = nothing,
) = ISPFileTarget(
    key,
    String(title),
    String(url),
    filename === nothing ? nothing : String(filename),
    subdir === nothing ? nothing : String(subdir),
)

#! format: off
const ISP_FILE_TARGETS = ISPFileTarget[
    ISPFileTarget(:isp24_inputs,
        "2024 ISP Inputs and Assumptions workbook",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/2024-isp-inputs-and-assumptions-workbook.xlsx?rev=c75116cf5a834eeaa6b4ed68cff9b117&sc_lang=en";
        filename="2024-isp-inputs-and-assumptions-workbook.xlsx",
        subdir=""),
    ISPFileTarget(:iasr23_ev_workbook,
        "2023 IASR EV workbook",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2023/2023-iasr-ev-workbook.xlsx";
        filename="2023-iasr-ev-workbook.xlsx",
        subdir=""),
    ISPFileTarget(:isp24_model,
        "2024 ISP Model",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-model.zip?rev=3b35a0a57f564ec88098985782d2932c&sc_lang=en";
        filename="2024-isp-model.zip",
        subdir="zip"),
    ISPFileTarget(:isp24_model_solar_traces,
        "2024 ISP Solar traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-solar-traces.zip";
        filename="2024-isp-solar-traces.zip",
        subdir="zip/Traces"),
    ISPFileTarget(:isp24_model_wind_traces,
        "2024 ISP Wind traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-wind-traces.zip";
        filename="2024-isp-wind-traces.zip",
        subdir="zip/Traces"),
    ISPFileTarget(:isp24_model_timeslice_traces,
        "2024 ISP Timeslice traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-timeslice-traces.zip";
        filename="2024-isp-timeslice-traces.zip",
        subdir="zip/Traces"),
    ISPFileTarget(:isp24_outlook,
        "2024 ISP generation and storage outlook",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-generation-and-storage-outlook.zip?rev=986359059f934cc0bbbd94d0b5280e68&sc_lang=en";
        filename="2024-isp-generation-and-storage-outlook.zip",
        subdir="zip"),
    ISPFileTarget(:isp24_rez_boundaries_gis,
        "2024 Indicative REZ boundaries GIS data",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/indicative-rez-boundaries-2024-gis-data.kml";
        filename="indicative-rez-boundaries-2024-gis-data.kml",
        subdir=""),
    ISPFileTarget(:isp19_inputs_v13,
        "2019 input and assumptions workbook v1.3",
        "https://www.aemo.com.au/-/media/files/electricity/nem/planning_and_forecasting/inputs-assumptions-methodologies/2019/2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx?rev=b6fb3a0d7bd849eea781e99f8c89544a&sc_lang=en";
        filename="2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx",
        subdir="")
]
#! format: on

const ISP_FILE_LOOKUP = Dict(target.key => target for target in ISP_FILE_TARGETS)

isp_file_targets() = copy(ISP_FILE_TARGETS)

# The PLEXOS model package: AEMO's model zip and its solar, wind, and timeslice trace zips,
# without the per-reference-year traces.
const ISP24_MODEL_KEYS = (
    :isp24_model,
    :isp24_model_solar_traces,
    :isp24_model_wind_traces,
    :isp24_model_timeslice_traces,
)
# Model-package archives that 2024 builds read; standalone `download_ISP24_model` fetches all four.
const ISP24_BUILD_MODEL_KEYS = (:isp24_model, :isp24_model_timeslice_traces)
destination_filename(target::ISPFileTarget) =
    something(target.filename, last(split(split(target.url, '?'; limit = 2)[1], '/')))

"""Download selected 2024 targets; reuse complete sources unless `overwrite=true`. Omit failures and continue remaining targets."""
function download_isp_files(
    targets::AbstractVector{ISPFileTarget};
    options::FileDownloadOptions = default_file_download_options(),
    overwrite::Bool = false,
    data_root::Union{Nothing,AbstractString} = nothing,
    manifest::AbstractDict = ParseISP.ISP24_SOURCE_MANIFEST_BY_KEY,
    download_function::Function = download_file,
    overwrite_policy::Function = interactive_overwrite_prompt,
)
    isempty(targets) && return String[]
    saved_paths = String[]
    skip_existing = options.skip_existing
    skip_prompted = false
    nonreplace_count = 0

    for (idx, target) in enumerate(targets)
        subdir = something(target.subdir, "")
        dest_dir = isempty(subdir) ? options.outdir : joinpath(options.outdir, subdir)
        mkpath(dest_dir)
        filename = destination_filename(target)
        dest = joinpath(dest_dir, filename)

        println("[$idx/$(length(targets))] Downloading")
        println("  Title: ", target.title)
        println("  URL  : ", target.url)
        println("  File : ", dest, "\n")

        if !overwrite && isfile(dest)
            if skip_existing
                println("  ↺ Skipping file download (global no-replace enabled).\n")
                push!(saved_paths, dest)
                continue
            elseif options.confirm_overwrite && !overwrite_policy(dest)
                nonreplace_count += 1
                if nonreplace_count > 2 && !skip_prompted
                    skip_existing = prompt_skip_existing()
                    skip_prompted = true
                    if skip_existing
                        println(
                            "  ↺ Global no-replace enabled. Existing files will be kept.\n",
                        )
                        push!(saved_paths, dest)
                        continue
                    end
                end
                println("  ↺ Keeping existing file.\n")
                push!(saved_paths, dest)
                continue
            end
        end

        if !overwrite && !isfile(dest) && data_root !== nothing
            entry = get(manifest, String(target.key), nothing)
            if entry !== nothing && (
                ParseISP.manifest_entry_present(entry, data_root) ||
                ParseISP._trace_archive_parquet_present(entry, data_root)
            )
                println(
                    "  ↺ Skipping file download (manifest contents are already present).\n",
                )
                push!(saved_paths, dest)
                continue
            end
        end

        try
            download_function(target.url, dest; headers = options.file_headers)
            push!(saved_paths, dest)
            println("  ✅ Done\n")
        catch err
            @warn "  ❌ Failed to download $(target.url)" exception = err
        end

        options.throttle_seconds === nothing || sleep(options.throttle_seconds)
    end

    return saved_paths
end

"""Download `targets` under `outdir`, reusing existing files and complete `manifest` sources
under `data_root` unless `overwrite=true`; return the destination paths."""
function download_isp_targets(
    targets::AbstractVector{ISPFileTarget},
    manifest::AbstractDict;
    outdir::AbstractString,
    overwrite::Bool,
    data_root::AbstractString,
    throttle_seconds::Union{Nothing,Real},
    download_function::Function,
)
    options = default_file_download_options(
        outdir = outdir,
        confirm_overwrite = false,
        skip_existing = (!overwrite),
        throttle_seconds = throttle_seconds,
    )
    return download_isp_files(
        targets;
        options = options,
        overwrite = overwrite,
        data_root = data_root,
        manifest = manifest,
        download_function = download_function,
    )
end

"""Download the 2024 ISP workbooks, outlook, and GIS file, and the 2019 workbook Generator
commitment reads; return the destination paths. `download_ISP24_model` fetches the PLEXOS
model package. Reuse existing files and complete manifest-backed sources unless
`overwrite=true`."""
download_isp2024_files(;
    outdir::AbstractString = DEFAULT_FILES_OUTDIR,
    overwrite::Bool = false,
    data_root::AbstractString = outdir,
    throttle_seconds::Union{Nothing,Real} = nothing,
    download_function::Function = download_file,
) = download_isp_targets(
    filter(target -> !(target.key in ISP24_MODEL_KEYS), ISP_FILE_TARGETS),
    ParseISP.ISP24_SOURCE_MANIFEST_BY_KEY;
    outdir,
    overwrite,
    data_root,
    throttle_seconds,
    download_function,
)

"""Download the 2024 ISP PLEXOS model package (the model, solar, wind, and timeslice zips)
into `downloadpath`; return the destination paths. Reuse existing files and complete
manifest-backed sources unless `overwrite=true`."""
download_isp2024_model(;
    downloadpath::AbstractString = DEFAULT_FILES_OUTDIR,
    overwrite::Bool = false,
    throttle_seconds::Union{Nothing,Real} = nothing,
    download_function::Function = download_file,
) = download_isp_targets(
    filter(target -> target.key in ISP24_MODEL_KEYS, ISP_FILE_TARGETS),
    ParseISP.ISP24_SOURCE_MANIFEST_BY_KEY;
    outdir = downloadpath,
    overwrite,
    data_root = downloadpath,
    throttle_seconds,
    download_function,
)

function download_isp_file(
    key::Symbol;
    options::FileDownloadOptions = default_file_download_options(),
    overwrite::Bool = false,
    data_root::Union{Nothing,AbstractString} = nothing,
)
    target = get(ISP_FILE_LOOKUP, key) do
        error("Unknown ISP file target $(key).")
    end
    paths = download_isp_files(
        [target];
        options = options,
        overwrite = overwrite,
        data_root = data_root,
    )
    return isempty(paths) ? "" : paths[1]
end

end
