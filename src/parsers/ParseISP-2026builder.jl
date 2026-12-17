const ISP26_BUILDER_REFTRACE = 5000
const ISP26_BUILDER_POE = 10

"""Check profile subregions, reference year, POE and calendar-year coverage."""
function _isp2026_validate_profiles(profiles, subregions, years, ref, poe, scenario, label)
    unsupported = setdiff(Set(String.(profiles.subregion)), Set(String.(subregions)))
    isempty(unsupported) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain unsupported subregions " *
            "$(sort!(collect(unsupported))) for scenario $(scenario).",
        ),
    )
    all(==(Int(ref)), profiles.reference_year) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain an unexpected reference year for scenario $(scenario).",
        ),
    )
    all(==(Int(poe)), profiles.poe) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain an unexpected POE for scenario $(scenario).",
        ),
    )
    missing_years = setdiff(Set(Int.(years)), Set(year.(profiles.date)))
    isempty(missing_years) || throw(
        ArgumentError(
            "2026 ISP $(label) traces contain no data for scenario $(scenario), " *
            "years $(sort!(collect(missing_years))), reference year $(ref), " *
            "POE $(poe), and accepted subregions.",
        ),
    )
    return nothing
end

"""Read and validate operational-demand and rooftop profiles, each only when selected.
Both share one Parquet read per subregion."""
function _isp2026_demand_profiles(
    root,
    scenarios,
    target_years,
    reference_year,
    poe,
    subregions;
    demand::Bool = true,
    rooftop::Bool = true,
    source_groups = nothing,
    stats = nothing,
)
    tables = (demand = DataFrame[], rooftop = DataFrame[])
    options = (; reference_year, poe, target_years, source_groups, stats)
    for scenario in scenarios
        raw =
            demand && rooftop ? _read_isp2026_demand_pair(root, scenario; options...) :
            demand ?
            (
                operational_demand = _read_isp2026_halfhour_family(
                    root,
                    scenario,
                    :operational_demand_trace,
                    _isp2026_demand_trace_metadata;
                    options...,
                ),
            ) :
            (
                distributed_pv = _read_isp2026_halfhour_family(
                    root,
                    scenario,
                    :distributed_pv_demand_trace,
                    _isp2026_rooftop_trace_metadata;
                    options...,
                ),
            )
        for (key, field, normalizer, label) in (
            (
                :demand,
                :operational_demand,
                _normalize_halfhour_profiles,
                "operational demand",
            ),
            (
                :rooftop,
                :distributed_pv,
                normalize_isp2026_distributed_pv_demand_profiles,
                "rooftop",
            ),
        )
            hasproperty(raw, field) || continue
            normalized = normalizer(getproperty(raw, field))
            _isp2026_validate_profiles(
                normalized,
                subregions,
                target_years,
                reference_year,
                poe,
                scenario,
                label,
            )
            push!(tables[key], normalized)
        end
    end
    ordering = [:scenario, :subregion, :date, :source_file]
    combined(parts) = isempty(parts) ? DataFrame() : sort!(vcat(parts...), ordering)
    return (demand = combined(tables.demand), rooftop = combined(tables.rooftop))
end

function _isp2026_populate_ess_lifecycle_schedules!(
    tv,
    ess,
    events,
    window::NamedTuple,
    capability_events = _empty_ess_trajectory_rows(),
)
    assets = Dict(String(row.alias) => row for row in eachrow(ess))
    ess_ids = Dict(key => Int(row.id_ess) for (key, row) in assets)
    windowed = project_event_scope(
        events,
        window,
        Dict(key => Int(row.n) for (key, row) in assets),
    )
    append_ess_n_events!(tv.ess_n, windowed, ess_ids)
    capability_keys = Set(String.(capability_events.asset_key))
    trajectories = _empty_ess_trajectory_rows()
    for event in eachrow(windowed)
        event.asset_key in capability_keys && continue
        asset = assets[event.asset_key]
        push!(
            trajectories,
            (
                event.output_order,
                event.asset_key,
                event.scenario,
                event.date,
                event.value * asset.capacity,
                event.value * asset.lmax,
                event.value * asset.emax,
            ),
        )
    end
    for batch in (
        trajectories,
        slice_ess_trajectories(
            capability_events,
            DateTime(window.dstart),
            DateTime(window.dend),
        ),
    )
        populate_ess_trajectory_schedules!(
            tv.ess_pmax,
            tv.ess_lmax,
            tv.ess_emax,
            batch,
            ess_ids,
        )
    end
    return nothing
end

function _isp2026_new_entrant_bess_keys(static_ess::DataFrame, trajectories::DataFrame)
    trajectory_keys = Set(String.(trajectories.asset_key))
    return Set(
        String(row.alias) for row in eachrow(static_ess) if
        String(row.tech) == "BESS" && String(row.alias) in trajectory_keys
    )
end

function _populate_isp_ess_lifecycle!(::Val{2026}, tv, prepared, window_inputs, window)
    lifecycle = window_inputs.storage.lifecycle
    _isp2026_populate_ess_lifecycle_schedules!(
        tv,
        prepared.ts.ess,
        lifecycle.events,
        window,
        lifecycle.capability_events,
    )
    return nothing
end

"""Return `mode` when it names a supported 2026 spatial resolution."""
function _spatial_resolution_mode(mode::Symbol)::Symbol
    mode in (:subregion, :rez) ||
        throw(ArgumentError("spatial_resolution must be :subregion or :rez; got $mode."))
    return mode
end

"""Build 2026 ISP static tables and schedules for exactly one of `years` (2026-2050) or `drange`.
Range endpoints (`Date`, `DateTime`, `dd-mm-yyyy`) select full days; blocks split at 1 July.
`tstep=30` uses interval starts through 23:30; `tstep=60` uses hourly values through 23:00.
Return `nothing`; build and write schedules one window at a time.
Schedule folders use years or `ddmmyyyy-ddmmyyyy` tags.
Demand uses all requested POEs; other selections use the first POE. `assets` selects schedules, not static rows.
Demand selection also writes area-keyed annual data-centre TWh budgets, with no static DataCentre table or operational-demand adjustment.
Electrolyser selection (included by default) writes electrolyser power limits, baseload, and monthly hydrogen-demand energy; Demand selection also writes arc-furnace load.
Gas selection (included by default) writes shared daily GJ fuel budgets using fixed source memberships and the supplied 5000/POE10 gas path for every requested weather year/POE.
Selected sources must cover each window; counts, capacities and other selected schedules remain independent.
Thermal and utility-storage buildouts use automatic Core-based reconstruction.
Named lifecycles, VRE, rooftop PV, CER, EV and network developments retain their source rules.
`generator_grouping=:identical` (default) merges identical finite thermal units at one site, with equal per-unit parameters and seasonal pmax histories.
`:none` preserves rows. Grouped counts sum member states, capacities stay per unit, and static-only builds return member lineage.
`spatial_resolution=:subregion` (default) writes one utility solar and one wind row per subregion; `:rez` splits each into existing stations, REZ rows and a subregion remainder that sum to it, adds `Generator.id_rez`, and writes to `pisp-datasets-rez` by default. `:rez` needs the Generator asset.
Hydro inflow follows `reftrace`: `5000` reads AEMO's rolling sequence; another year reads the hydrological year Table 1 pairs with it in every target year.
The regional Timeslice also follows `reftrace`. `5000` uses AEMO's published calendar. A reference year from `2011` to `2025` repeats the selected regional calendar template in every model financial year.
`timeslice` replaces AEMO's regional Timeslice trace for every selected `reftrace` with a CSV in the same format, without changing weather sources.
`net_negative_hydro_inflow=true` (default) nets negative hydro inflow rates against nearby positive inflow, conserving volume, over the whole trace for `5000` and per window otherwise; `false` keeps the source rates.
`cascade_hydro_inflow=true` (default) represents the released model's hydro cascades with separate units: a downstream storage's units receive their own inflow plus all water of the storages above (`HYDRO2026_CASCADE_DOWNSTREAM`), at their own efficiency, and their `Generator.emax` adds the storages' volumes above; `false` keeps each storage's own trace and head-storage `emax`. Switching it needs another `output_root` or `overwrite=true`.
`reallocate_negative_demand=true` (default) sets negative subregional demand to zero in `Demand_load` and `Demand_load_modelling` and takes it pro rata from the region's other subregions, keeping the regional total, and logs it; `false` keeps the source values.
Consumer reliability/commitment equivalence needs validation.
CSV defaults on, Arrow off; disable both to compute without writing dataset files. Source preparation may still write caches.
Use prepared inputs and `download_from_AEMO=false` to avoid downloads.
Every build replaces the Core outlook caches in `<downloadpath>/Auxiliary` and warns when one changes, since outputs built earlier from `downloadpath` may then be stale.
`output_root=nothing` means relative paths, not no-write. Explicit source and output roots must be separate.
`remove_trace_formats` deletes `:zip` once extracted (or cached as Parquet) and `:csv` once its Parquet copy is verified (`:parquet` is always created and retained). Deprecated `add_trace_formats` and `write_traces` are ignored with a warning (use `build_isp2026_static_datasets` for static tables only).
Schedules are written under `ODP/ref<reference_year>/schedule-<tag>`; `overwrite=false` skips windows whose files exist.
`overwrite=true` first deletes `output_root`.
Static tables cover every scenario; `scenarios` selects the schedule rows.
`output_root/Dataset.toml` records the build options and the reference years, POEs, and windows written. A build with other options, or into a root with files but no record, throws.
Existing files are reused; complete windows and reference years are skipped rather than rebuilt.
Shared schedules are reused within each window, reading existing tables once when needed."""
function build_ISP26_datasets(;
    downloadpath::AbstractString = normpath(
        @__DIR__,
        "../../",
        "data",
        "ISP26",
        "pisp-downloads",
    ),
    poe::AbstractVector{<:Integer} = [ISP26_BUILDER_POE],
    reftrace::AbstractVector{<:Integer} = [ISP26_BUILDER_REFTRACE],
    timeslice::Union{Nothing,AbstractString} = nothing,
    scenarios::AbstractVector{<:Integer} = collect(1:3),
    years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    drange::Union{Nothing,AbstractVector} = nothing,
    tstep::Int = 30,
    development_path::AbstractString = _ISP26_ODP,
    generator_grouping::Symbol = :identical,
    net_negative_hydro_inflow::Bool = true,
    cascade_hydro_inflow::Bool = true,
    reallocate_negative_demand::Bool = true,
    spatial_resolution::Symbol = :subregion,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        spatial_resolution == :rez ? "pisp-datasets-rez" : "pisp-datasets",
    ),
    assets::AbstractVector{Symbol} = collect(_isp_build_assets(Val(2026))),
    write_traces = nothing,  # deprecated: ignored with a warning
    write_csv::Bool = true,
    write_arrow::Bool = false,
    download_from_AEMO::Bool = true,
    add_trace_formats = nothing,  # deprecated: ignored with a warning
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    _warn_deprecated_write_traces(write_traces, "build_isp2026_static_datasets")
    spatial_resolution = _spatial_resolution_mode(spatial_resolution)
    spatial_resolution == :rez &&
        !(:Generator in assets) &&
        throw(
            ArgumentError(
                "spatial_resolution=:rez splits utility VRE by its traces, so it needs " *
                "the Generator asset.",
            ),
        )
    request, windows = _isp_build_request(
        2026,
        (;
            generator_grouping = _generator_grouping_mode(generator_grouping),
            spatial_resolution,
            net_negative_hydro_inflow,
            cascade_hydro_inflow,
            reallocate_negative_demand,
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
            static_id_registry = StaticIDRegistry(2026),
        ),
    )
    return build_isp_datasets(Val(2026), request, windows)
end

"""Build the seven electricity and five gas static tables and the `Electrolyser` table from prepared 2026 `downloadpath`, without weather schedules.
Automatic reconstruction and grouping follow `build_ISP26_datasets`; only `CDP4 (ODP)` is supported.
CSV defaults on, Arrow off; disable both for in-memory tables. `Auxiliary` writes remain independent.
`overwrite=true` first deletes `output_root`, as in the full builder.
`cascade_hydro_inflow` sets hydro `Generator.emax` and `spatial_resolution` sets the utility VRE rows as in `build_ISP26_datasets`.
Return `ts`, `artifacts`, `request` and edition preparation results."""
function build_isp2026_static_datasets(;
    downloadpath::AbstractString,
    development_path::AbstractString = _ISP26_ODP,
    generator_grouping::Symbol = :identical,
    cascade_hydro_inflow::Bool = true,
    spatial_resolution::Symbol = :subregion,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        spatial_resolution == :rez ? "pisp-datasets-rez" : "pisp-datasets",
    ),
    write_csv::Bool = true,
    write_arrow::Bool = false,
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    request = (;
        generator_grouping = _generator_grouping_mode(generator_grouping),
        spatial_resolution = _spatial_resolution_mode(spatial_resolution),
        cascade_hydro_inflow,
        downloadpath,
        scenarios = [scenario.id for scenario in ISP26_SCENARIOS],
        development_path,
        output_root,
        write_csv,
        write_arrow,
        overwrite,
        save_auxiliary_csv,
        static_id_registry = StaticIDRegistry(2026),
    )
    return build_isp_static_datasets(Val(2026), request)
end
