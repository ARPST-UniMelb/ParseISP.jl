include("scrappers/ParseISP-scrapper-utils.jl")
include("scrappers/ParseISP-scrapper-traces.jl")
include("scrappers/ParseISP-scrapper-2024files.jl")
include("scrappers/ParseISP-scrapper-report-core.jl")
include("scrappers/ParseISP-scrapper-2024reports.jl")
include("scrappers/ParseISP-scrapper-2026reports.jl")
include("scrappers/ParseISP-scrapper-2026files.jl")
include("scrappers/ParseISP-scrapper-build.jl")
using .ISPdatabuilder:
    build_pipeline,
    extract_downloads,
    build_isp2026_capacity_outlook_aux,
    build_isp2026_storage_capacity_outlook_aux,
    build_isp2026_storage_energy_outlook_aux,
    build_isp2026_electrolyzer_capacity_outlook_aux,
    build_isp2026_electrolyzer_load_outlook_aux,
    build_isp2026_retirements_aux

"""
    download_reports(edition::ISPEdition; kwargs...)
    download_reports(; edition::ISPEdition, kwargs...)

Download AEMO report PDFs for `ISP24()` or `ISP26()`. Warn and continue on failure. Return `nothing`.

# Arguments

- `outdir` defaults to `data/pisp-reports` (2024) or `data/ISP26/pisp-reports` (2026), relative to the working directory.
- `overwrite=false` keeps existing files without validation. `true` replaces them.
- `throttle_seconds=nothing` adds no pause. A non-negative number sets the pause in seconds after each successful download.
"""
download_reports(; edition::ISPEdition, kwargs...) = download_reports(edition; kwargs...)
download_reports(::ISP24; kwargs...) = ISP2024ReportDownloader.download_reports(; kwargs...)
download_reports(::ISP26; kwargs...) = ISP2026ReportDownloader.download_reports(; kwargs...)

"""
    download_assets(edition::ISPEdition; kwargs...)
    download_assets(; edition::ISPEdition, kwargs...)

Download `ISP24()` or `ISP26()` inputs, EV workbooks, generation and storage outlooks, and boundary files. Downloads include the 2019 workbook and, for 2026, the 2024 workbook, which Generator commitment reads. See `download_model` for PLEXOS archives.

Return destination paths, including reused files and archives available only as extracts. Warn and omit failed downloads.

# Arguments

- `outdir="scrapped/ISP_reference_files"` holds workbooks and boundary files, with the outlook archive in `outdir/zip`.
- `data_root=outdir` locates extracted sources.
- `overwrite=false` reuses files and complete local sources. `true` downloads everything again.
- `throttle_seconds=nothing` adds no pause. A non-negative number sets the pause in seconds after each attempt.
- `download_function` defaults to the package downloader. A custom `f(url, path; headers)` must write `path`.
"""
download_assets(; edition::ISPEdition, kwargs...) = download_assets(edition; kwargs...)
download_assets(::ISP24; kwargs...) = ISPFileDownloader.download_isp2024_files(; kwargs...)
download_assets(::ISP26; kwargs...) =
    ISP2026FileDownloader.download_isp2026_files(; kwargs...)

"""
    download_model(edition::ISPEdition; kwargs...)
    download_model(; edition::ISPEdition, kwargs...)

Download the 2024 (`ISP24()`) or 2026 (`ISP26()`) AEMO PLEXOS model to `zip/` and solar, wind, and Timeslice archives to `zip/Traces/`. `ISP26()` also downloads the hydro archive.

Return archive paths even when only extracted files or Parquet caches remain. Warn and omit failed downloads.

# Arguments

- `downloadpath="scrapped/ISP_reference_files"` contains `zip/`.
- `overwrite=false` reuses archives and complete local sources. `true` downloads all archives again.
- `throttle_seconds=nothing` adds no pause. A non-negative number sets the pause in seconds after each attempt.
- `download_function` defaults to the package downloader. A custom `f(url, path; headers)` must write `path`.
"""
download_model(; edition::ISPEdition, kwargs...) = download_model(edition; kwargs...)
download_model(::ISP24; kwargs...) = ISPFileDownloader.download_isp2024_model(; kwargs...)
download_model(::ISP26; kwargs...) =
    ISP2026FileDownloader.download_isp2026_model(; kwargs...)

"""
    download_ISP24_reports(; kwargs...)

Deprecated. Use `download_reports(ISP24(); ...)`. See `?download_reports` for keywords.
"""
download_ISP24_reports(; kwargs...) =
    _deprecated(:download_ISP24_reports, download_reports, ISP24(); kwargs...)
"""
    download_ISP26_reports(; kwargs...)

Deprecated. Use `download_reports(ISP26(); ...)`. See `?download_reports` for keywords.
"""
download_ISP26_reports(; kwargs...) =
    _deprecated(:download_ISP26_reports, download_reports, ISP26(); kwargs...)
"""
    download_isp2024_assets(; kwargs...)

Deprecated. Use `download_assets(ISP24(); ...)`. See `?download_assets` for keywords.
"""
download_isp2024_assets(; kwargs...) =
    _deprecated(:download_isp2024_assets, download_assets, ISP24(); kwargs...)
"""
    download_isp2026_assets(; kwargs...)

Deprecated. Use `download_assets(ISP26(); ...)`. See `?download_assets` for keywords.
"""
download_isp2026_assets(; kwargs...) =
    _deprecated(:download_isp2026_assets, download_assets, ISP26(); kwargs...)
"""
    download_ISP24_model(; kwargs...)

Deprecated. Use `download_model(ISP24(); ...)`. See `?download_model` for keywords.
"""
download_ISP24_model(; kwargs...) =
    _deprecated(:download_ISP24_model, download_model, ISP24(); kwargs...)
"""
    download_ISP26_model(; kwargs...)

Deprecated. Use `download_model(ISP26(); ...)`. See `?download_model` for keywords.
"""
download_ISP26_model(; kwargs...) =
    _deprecated(:download_ISP26_model, download_model, ISP26(); kwargs...)

export build_pipeline,
    extract_downloads,
    build_isp2026_capacity_outlook_aux,
    build_isp2026_storage_capacity_outlook_aux,
    build_isp2026_storage_energy_outlook_aux,
    build_isp2026_electrolyzer_capacity_outlook_aux,
    build_isp2026_electrolyzer_load_outlook_aux,
    build_isp2026_retirements_aux,
    download_ISP24_reports,
    download_ISP26_reports,
    download_ISP24_model,
    download_ISP26_model,
    download_isp2024_assets,
    download_isp2026_assets
