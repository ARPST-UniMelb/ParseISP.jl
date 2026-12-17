"""Build 2024 ISP static tables and schedules for exactly one of `years` (2024-2052) or `drange`.
Range endpoints (`Date`, `DateTime`, `dd-mm-yyyy`) select full days; blocks split at 1 July.
`tstep=30` uses interval starts through 23:30; `tstep=60` uses hourly values through 23:00.
Return `nothing`; build and write schedules one window at a time.
Schedule folders use years or `ddmmyyyy-ddmmyyyy` tags.
Demand uses all requested POEs; other selections use the first POE. `assets` selects schedules, not static rows.
Selected sources must cover each window; counts, capacities and other selected schedules remain independent.
Optional `buildout_filepath` uses 2024 manual defaults; VRE reconstruction is unchanged.
Manual counts take effect on 1 January of `year`; use `buildout_1` or a complete `sc_buildouts` mapping.
Thermal and utility-storage New Entrants use Core-based reconstruction when no manual workbook is supplied.
Progressive Change NNSW/CQ medium storage uses the documented BESS4/BESS8 allocation approximation.
`generator_grouping=:identical` (default) groups verified identical finite thermal units; `:none` preserves rows.
Grouped counts sum member states; capacity stays per unit. Consumer reliability/commitment equivalence needs validation.
CSV defaults on, Arrow off; disable both to compute without writing dataset files. Source preparation may still write caches.
Use prepared inputs and `download_from_AEMO=false` to avoid downloads.
Every build replaces the Core outlook caches in `<downloadpath>/Auxiliary` and warns when one changes, since outputs built earlier from `downloadpath` may then be stale.
`output_root=nothing` means relative paths, not no-write. Explicit source and output roots must be separate.
`remove_trace_formats` deletes `:zip` once extracted (or cached as Parquet) and `:csv` once its Parquet copy is verified (`:parquet` is always created and retained). Deprecated `add_trace_formats` and `write_traces` are ignored with a warning (use `build_isp2024_static_datasets` for static tables only).
Schedules are written under `ODP/ref<reference_year>/schedule-<tag>`; `overwrite=false` skips windows whose files exist.
`overwrite=true` first deletes `output_root`.
Static tables cover every scenario; `scenarios` selects the schedule rows.
`output_root/Dataset.toml` records the build options and the reference years, POEs, and windows written. A build with other options, or into a root with files but no record, throws.
The regional Timeslice follows `reftrace`. `4006` uses AEMO's published calendar. A reference year from `2011` to `2023` repeats the selected regional calendar template in every model financial year.
`timeslice` replaces AEMO's regional Timeslice trace for every selected `reftrace` with a CSV in the same format, without changing weather sources.
Existing files are reused; complete windows and reference years are skipped rather than rebuilt.
Shared schedules are reused within each window, reading existing tables once when needed."""
function build_ISP24_datasets(;
    downloadpath::AbstractString = normpath(
        @__DIR__,
        "../../",
        "data",
        "ISP24",
        "pisp-downloads",
    ),
    poe::AbstractVector{<:Integer} = [10],
    reftrace::AbstractVector{<:Integer} = [4006],
    timeslice::Union{Nothing,AbstractString} = nothing,
    scenarios::AbstractVector{<:Integer} = collect(
        keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID),
    ),
    years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    drange::Union{Nothing,AbstractVector} = nothing,
    tstep::Int = 30,
    development_path::AbstractString = "CDP14",
    buildout_filepath::Union{Nothing,AbstractString} = nothing,
    sc_buildouts::Dict{Int,String} = Dict{Int,String}(),
    generator_grouping::Symbol = :identical,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        "pisp-datasets",
    ),
    assets::AbstractVector{Symbol} = collect(_ISP_BUILD_ASSETS),
    write_traces = nothing,  # deprecated: ignored with a warning
    write_csv::Bool = true,
    write_arrow::Bool = false,
    download_from_AEMO::Bool = true,
    add_trace_formats = nothing,  # deprecated: ignored with a warning
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    _warn_deprecated_write_traces(write_traces, "build_isp2024_static_datasets")
    request, windows = _isp_build_request(
        2024,
        (;
            generator_grouping = _generator_grouping_mode(generator_grouping),
            downloadpath,
            poe,
            reftrace,
            timeslice,
            years,
            drange,
            output_root,
            write_csv,
            write_arrow,
            download_from_AEMO,
            add_trace_formats,
            remove_trace_formats,
            overwrite,
            save_auxiliary_csv,
            scenarios,
            development_path,
            assets,
            tstep,
            static_id_registry = StaticIDRegistry(2024),
            buildout_filepath,
            sc_buildouts,
        ),
    )
    return build_isp_datasets(Val(2024), request, windows)
end

"""Build the six 2024 static tables from prepared `downloadpath`, without weather schedules.
Manual workbooks and grouping follow `build_ISP24_datasets`; only `CDP14` is supported.
CSV defaults on, Arrow off; disable both for in-memory tables. `Auxiliary` writes remain independent.
`overwrite=true` first deletes `output_root`, as in the full builder.
Return `ts`, `artifacts`, `request` and edition preparation results."""
function build_isp2024_static_datasets(;
    downloadpath::AbstractString,
    scenarios::AbstractVector{<:Integer} = collect(keys(ISP24_SCENARIO_NAME_BY_ID)),
    development_path::AbstractString = "CDP14",
    buildout_filepath::Union{Nothing,AbstractString} = nothing,
    sc_buildouts::Dict{Int,String} = Dict{Int,String}(),
    generator_grouping::Symbol = :identical,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        "pisp-datasets",
    ),
    write_csv::Bool = true,
    write_arrow::Bool = false,
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    request = (;
        generator_grouping = _generator_grouping_mode(generator_grouping),
        downloadpath,
        scenarios = Int.(scenarios),
        development_path,
        output_root,
        write_csv,
        write_arrow,
        overwrite,
        save_auxiliary_csv,
        static_id_registry = StaticIDRegistry(2024),
        buildout_filepath,
        sc_buildouts,
    )
    return build_isp_static_datasets(Val(2024), request)
end
