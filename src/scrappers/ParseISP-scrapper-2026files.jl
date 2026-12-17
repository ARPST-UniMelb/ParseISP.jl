module ISP2026FileDownloader

import ParseISP

using ParseISP.ParseISPScrapperUtils: download_file

const ISPFileTarget = ParseISP.ISPFileDownloader.ISPFileTarget

const DEFAULT_FILES_OUTDIR = "scrapped/ISP_reference_files"

#! format: off
# Published RefYear5000 solar and wind profiles provide composition references.
# The published wind profiles also supply every reference year's inputs for three wind sites.
# Model-side families retain official 5000 sources under the explicit family policy.
const ISP_FILE_TARGETS = ISPFileTarget[
    ISPFileTarget(:isp26_inputs,
        "2026 ISP Inputs and Assumptions workbook",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-inputs-and-assumptions-workbook.xlsm";
        filename="2026-isp-inputs-and-assumptions-workbook.xlsm",
        subdir=""),
    ISPFileTarget(:isp26_ev_support,
        "2025 IASR EV workbook referenced by the final 2026 ISP workbook",
        "https://aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2024/2025-iasr-scenarios/final-docs/AEMO-2025-IASR-EV-workbook";
        filename="aemo-2025-iasr-ev-workbook.xlsx",
        subdir=""),
    ISPFileTarget(:isp26_outlook,
        "2026 ISP generation and storage outlook",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-generation-and-storage-outlook.zip";
        filename="2026-isp-generation-and-storage-outlook.zip",
        subdir="zip"),
    ISPFileTarget(:isp26_rez_boundaries_gis,
        "2026 Indicative REZ boundaries GIS data",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/indicative-rez-boundaries-2026-gis-data.kmz";
        filename="indicative-rez-boundaries-2026-gis-data.kmz",
        subdir=""),
    ISPFileTarget(:isp26_subregional_boundaries_gis,
        "2026 Indicative subregional boundaries GIS data",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/indicative-subregional-boundaries-2026-gis-data.kmz";
        filename="indicative-subregional-boundaries-2026-gis-data.kmz",
        subdir=""),
    ISPFileTarget(:isp26_model,
        "2026 ISP Model",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-model.zip";
        filename="2026-isp-model.zip",
        subdir="zip"),
    ISPFileTarget(:isp26_model_solar_traces,
        "2026 ISP Solar traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-solar-traces.zip";
        filename="2026-isp-solar-traces.zip",
        subdir="zip/Traces"),
    ISPFileTarget(:isp26_model_wind_traces,
        "2026 ISP Wind traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-wind-traces.zip";
        filename="2026-isp-wind-traces.zip",
        subdir="zip/Traces"),
    ISPFileTarget(:isp26_model_hydro_traces,
        "2026 ISP Hydro traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-hydro-traces.zip";
        filename="2026-isp-hydro-traces.zip",
        subdir="zip/Traces"),
    ISPFileTarget(:isp26_model_timeslice_traces,
        "2026 ISP Timeslice traces",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-timeslice-traces.zip";
        filename="2026-isp-timeslice-traces.zip",
        subdir="zip/Traces"),
    # 2026 ISP publishes no minimum up/down-time worksheet. Keep the
    # historical workbooks beside the 2026 inputs because Generator
    # commitment assumptions reuse the 2024 ISP source precedence.
    ISPFileTarget(:isp24_inputs,
        "2024 ISP Inputs and Assumptions workbook",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/2024-isp-inputs-and-assumptions-workbook.xlsx";
        filename="2024-isp-inputs-and-assumptions-workbook.xlsx",
        subdir=""),
    ISPFileTarget(:isp19_inputs_v13,
        "2019 input and assumptions workbook v1.3",
        "https://www.aemo.com.au/-/media/files/electricity/nem/planning_and_forecasting/inputs-assumptions-methodologies/2019/2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx";
        filename="2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx",
        subdir=""),
]
#! format: on

isp_file_targets() = copy(ISP_FILE_TARGETS)

# The PLEXOS model package: AEMO's `/isp-model/` zips, without the per-reference-year traces.
const ISP26_MODEL_KEYS = (
    :isp26_model,
    :isp26_model_hydro_traces,
    :isp26_model_solar_traces,
    :isp26_model_wind_traces,
    :isp26_model_timeslice_traces,
)
# Model-package archives that 2026 builds read (`RefYear5000` solar is composed from
# per-reference-year archives); standalone `download_ISP26_model` fetches all five.
const ISP26_BUILD_MODEL_KEYS = (
    :isp26_model,
    :isp26_model_hydro_traces,
    :isp26_model_wind_traces,
    :isp26_model_timeslice_traces,
)

"""Download the 2026 ISP workbooks, outlook, and GIS files, and the historical workbooks
Generator commitment reads; return the destination paths. `download_ISP26_model` fetches the
PLEXOS model package. Reuse existing files and complete manifest-backed sources unless
`overwrite=true`."""
download_isp2026_files(;
    outdir::AbstractString = DEFAULT_FILES_OUTDIR,
    overwrite::Bool = false,
    data_root::AbstractString = outdir,
    throttle_seconds::Union{Nothing,Real} = nothing,
    download_function::Function = download_file,
) = ParseISP.ISPFileDownloader.download_isp_targets(
    filter(target -> !(target.key in ISP26_MODEL_KEYS), ISP_FILE_TARGETS),
    ParseISP.ISP26_SOURCE_MANIFEST_BY_KEY;
    outdir,
    overwrite,
    data_root,
    throttle_seconds,
    download_function,
)

"""Download the 2026 ISP PLEXOS model package (the model, hydro, solar, wind, and timeslice
zips) into `downloadpath`; return the destination paths. Reuse existing files and complete
manifest-backed sources unless `overwrite=true`."""
download_isp2026_model(;
    downloadpath::AbstractString = DEFAULT_FILES_OUTDIR,
    overwrite::Bool = false,
    throttle_seconds::Union{Nothing,Real} = nothing,
    download_function::Function = download_file,
) = ParseISP.ISPFileDownloader.download_isp_targets(
    filter(target -> target.key in ISP26_MODEL_KEYS, ISP_FILE_TARGETS),
    ParseISP.ISP26_SOURCE_MANIFEST_BY_KEY;
    outdir = downloadpath,
    overwrite,
    data_root = downloadpath,
    throttle_seconds,
    download_function,
)

end
