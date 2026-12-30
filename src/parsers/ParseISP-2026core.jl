"""Core capacity outlook technology whose MW the 2026 ISP rooftop PV traces follow."""
const ISP26_ROOFTOP_PV_CORE_TECHNOLOGY = "Rooftop and other small-scale solar"

# Static RTPV capacity is scenario-independent, so it takes the first Core financial year
# of Accelerated Transition, the scenario with the most rooftop PV over the horizon.
const _ISP26_RTPV_STATIC_SCENARIO = 3
const _ISP26_RTPV_STATIC_FINANCIAL_YEAR = 2025

function _isp2026_prepared_build(static_tables, root, registry, seasonal_ratings)
    return (
        static_tables = static_tables,
        histories = (
            generator_initial_n = Dict(
                String(row.asset_key) => Int(row.n) for
                row in eachrow(static_tables.generator.rows)
            ),
            generator_seasonal_ratings = rename(
                seasonal_ratings,
                Symbol("IASR ID") => :asset_key,
            ),
        ),
        edition_inputs = (; root, paths = (; traces_dir = joinpath(root, "Traces"))),
        context = (edition = ISP26(), static_id_registry = registry),
        supplemental = (
            gas = static_tables.gas,
            network = static_tables.network,
            generator = static_tables.generator,
            storage = static_tables.storage,
        ),
    )
end

_isp_scenario_labels(::ISP26) = Dict(s.id => s.label for s in ISP26_SCENARIOS)
_isp_build_assets(::ISP26) = (_ISP_BUILD_ASSETS..., :Gas, :Electrolyser)
_isp_static_fields(::ISP26) = fieldnames(ParseISPtimeStatic)
# NOTE: AEMO publishes the regional EVVPP and ICL traces for POE10 and POE50 only, so POE90
# has no Demand_load, Demand_icl, or EVVPP profile.
const _ISP26_POE10_POE50_TABLES =
    (:dem_load, :dem_icl, :evvpp_load, :evvpp_energy, :evvpp_lmax)
function _isp_request_tables(::ISP26, tables, poes)
    :dem_load_modelling in tables &&
        90 in poes &&
        @warn(
            "2026 ISP EVVPP is not supported for POE90: AEMO publishes no POE90 regional " *
            "EVVPP or ICL traces, so POE90 writes only Demand_load_modelling_poe90_sched."
        )
    return any(in((10, 50)), poes) ? collect(tables) :
           setdiff(tables, _ISP26_POE10_POE50_TABLES)
end
_isp_poe_tables(::ISP26, poe, tables) =
    poe in (10, 50) ? collect(tables) : setdiff(tables, (:dem_load, :dem_icl, :evvpp_load))
_isp_development_path(::ISP26) = _ISP26_ODP
# FY 2026-27 to 2049-50, after the base year and through the Core and PLEXOS horizon.
_isp_schedule_bounds(::ISP26) = (DateTime(2026, 7, 1), DateTime(2050, 7, 1))

function _validate_isp_static(::ISP26, ts::ParseISPtimeStatic)
    validate_static_outputs(ts)
    allunique(ts.ess.alias) || throw(ArgumentError("2026 ISP ESS aliases are not unique."))
    return nothing
end

function _populate_isp_ess_lifecycle!(::ISP26, tv, prepared, window)
    capability_events = prepared.edition_inputs.ess_capability_events
    assets = Dict(String(row.alias) => row for row in eachrow(prepared.ts.ess))
    ess_ids = Dict(key => Int(row.id_ess) for (key, row) in assets)
    windowed = project_event_scope(
        prepared.histories.ess_events,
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

function prepare_isp_build(::ISP26, request::NamedTuple, windows::AbstractVector)
    root = abspath(normpath(request.downloadpath))
    full = !isempty(windows)
    years = full ? sort!(unique(vcat([w.calendar_years for w in windows]...))) : Int[]
    financial_years =
        full ? sort!(unique(vcat([w.financial_year_starts for w in windows]...))) : Int[]
    if full
        _prepare_isp_build_inputs(ISP26(), root, request, years)
        _prepare_isp2026_published_wind(
            root,
            ISP26_SOURCE_MANIFEST_BY_KEY["isp26_model_wind_traces"],
            request,
            years,
        )
    end
    # TODO: Support alternative 2026 ISP Core development paths and buildouts.
    request.development_path == _ISP26_ODP || throw(
        ArgumentError(
            "2026 ISP static preparation requires the literal development path " *
            "$(repr(_ISP26_ODP)); got $(repr(request.development_path)).",
        ),
    )
    isempty(request.scenarios) && throw(ArgumentError("scenarios must not be empty."))
    foreach(isp2026_scenario_label, request.scenarios)
    isdir(root) || throw(ArgumentError("2026 ISP input root does not exist: $(root)."))
    ensure_core_outlook_auxiliary(root, ISP26(); save_csv = request.save_auxiliary_csv)
    core_outlooks = _read_core_outlooks(root, ISP26())
    static_sources =
        full ?
        _prepare_isp2026_utility_vre_static_sources(
            root,
            request.scenarios,
            years;
            core_outlooks = core_outlooks,
            financial_year_starts = financial_years,
        ) : _isp2026_prepare_static_sources(root; core_outlooks = core_outlooks)
    # Static tables cover every scenario, so builds of any `scenarios` share them;
    # `_write_isp_data` keeps only the requested scenarios in schedules.
    static_tables = _isp2026_prepare_static_tables(
        root,
        static_sources;
        scenarios = [scenario.id for scenario in ISP26_SCENARIOS],
        static_id_registry = request.static_id_registry,
        cascade_hydro_inflow = get(request, :cascade_hydro_inflow, true),
        spatial_resolution = get(request, :spatial_resolution, :subregion),
    )
    registry = static_tables.static_id_registry
    prepared = _isp2026_prepared_build(
        static_tables,
        root,
        registry,
        static_sources.named_seasonal_ratings,
    )
    full || return prepared
    inputs_workbook = static_sources.workbooks.inputs
    named_inventory = filter(:source_section => ==(:named_asset), static_sources.catalogue)
    named_capacity = static_sources.named_capacity
    _ensure_isp2026_retirements_aux(
        root;
        save_csv = request.save_auxiliary_csv,
        reader = _ -> static_tables.generator.retirements,
    )
    retirements = read_core_outlook_aux(
        root,
        ISP26(),
        :retirements;
        scenario_ids = request.scenarios,
        cdps = [request.development_path],
    )
    # REZ-resolution utility-VRE rows follow their traces, as their aggregate does, so
    # their stations take no seasonal ratings or retirement events.
    standard_generators = _isp2026_without_rez_pieces(
        static_tables.generator.rows,
        static_tables.generator.rez_pieces,
    )
    source_order = Dict(
        String(row.asset_key) => Int(row.output_order) for
        row in eachrow(standard_generators)
    )
    generator_events = _combine_identity_rows(
        _build_isp2026_generator_commissioning_events(
            named_inventory,
            named_capacity,
            request.scenarios,
        ),
        _build_isp2026_generator_retirement_events(
            retirements,
            source_order,
            request.scenarios;
            development_path = request.development_path,
        ),
        build_isp2026_thermal_odp_generator_n_events(
            static_tables.generator.integerisation;
            scenarios = request.scenarios,
            candidate_identities = static_tables.generator.candidate_identities,
            canonical_asset_keys = [
                String(row.asset_key) for
                row in eachrow(static_tables.generator.rows) if
                row.n == 0 && row.investment === true
            ],
        ),
    )
    ess_records = static_tables.storage.retirement_records
    ess_events = static_tables.storage.events
    technology_seasonal = read_isp2026_technology_seasonal_ratings(inputs_workbook)
    candidates = select(
        filter(_isp2026_is_thermal_new_entrant, static_tables.generator.property_catalogue),
        :asset_key,
        :technology,
        :unit_size_mw,
        :region,
    )
    seasonal = _prepare_isp_seasonal_schedules(
        root,
        ISP26(),
        request,
        windows,
        static_tables,
        _ISP26_BUS_NEM_REGION;
        candidates,
        technology = technology_seasonal,
        member_ratings = prepared.histories.generator_seasonal_ratings,
        retirements = ess_records,
        named_technologies = _ISP26_ESS_NEW_RELIABILITY_KEYS,
    ) do calendar, scenarios, dstart, dend
        build_isp2026_generator_seasonal_pmax_events(
            standard_generators,
            named_inventory,
            static_sources.named_seasonal_ratings,
            calendar,
            scenarios,
            dstart,
            dend,
        )
    end
    dsp = nothing
    evvpp_selected = any(in(_ISP26_POE10_POE50_TABLES), request.effective_tables)
    ev_sources =
        :der_pred in request.effective_tables || evvpp_selected ?
        _build_isp2026_ev_inputs(root, inputs_workbook) : nothing
    ev =
        :der_pred in request.effective_tables ?
        merge(
            ev_sources,
            (; traces = _read_isp2026_ev_traces(root, request.scenarios, years)),
        ) : nothing
    if :der_pred in request.effective_tables
        dsp = _build_isp2026_dsp_inputs(inputs_workbook)
    end
    hydro =
        any(f -> f in request.effective_tables, (:gen_inflow, :ess_inflow)) ?
        read_isp2026_hydro_inflow_sources(
            root,
            request.scenarios;
            tstep = request.tstep,
            net_negative_hydro_inflow = get(request, :net_negative_hydro_inflow, true),
            cascade_hydro_inflow = get(request, :cascade_hydro_inflow, true),
            climate_scalars = request.climate_factor_hydro_inflow ?
                              read_isp2024_hydro_climate_scalars(root) : nothing,
            reference_years = request.reftrace,
        ) : nothing
    if hydro !== nothing
        # A reference year 5000 range must start inside the released inflow traces; years
        # keep their bounds. Other reference years rearrange a whole hydrological year onto
        # every target year, so any window is covered.
        for window in windows
            5000 in request.reftrace &&
                window.key isa AbstractString &&
                _isp2026_hydro_require_window_start(hydro, window)
        end
    end
    ess_trajectories = if :ESS in request.assets && !isempty(windows)
        utility = _utility_storage_schedules(
            static_tables.storage.new_entrant_storage_trajectories,
        )
        coordinated = build_isp2026_coordinated_cer_trajectories(
            static_sources.core_storage_capacity,
            static_sources.core_storage_energy,
            static_tables.bus,
            static_tables.storage.coordinated_cer_properties.maximum_state_of_charge,
        )
        (
            trajectories = vcat(coordinated, utility; cols = :setequal),
            capacity_keys = _isp2026_new_entrant_bess_keys(
                static_tables.storage.rows,
                utility,
            ),
        )
    else
        nothing
    end
    electrolyser =
        any(
            in(request.effective_tables),
            (:electrolyser_lmax, :electrolyser_load, :electrolyser_energy),
        ) ?
        _isp2026_electrolyser_schedules(
            root,
            inputs_workbook,
            static_tables.hydrogen.rows,
            static_sources.core_electrolyzer_capacity,
            request.scenarios,
            financial_years,
        ) : (;)
    edition_inputs = merge(
        prepared.edition_inputs,
        (;
            years,
            financial_years,
            static_sources,
            rooftop_capacity = :Generator in request.assets ?
                               rooftop_pv_capacity_targets(
                core_outlooks.capacity,
                ISP26_ROOFTOP_PV_CORE_TECHNOLOGY,
            ) : DataFrame(),
            named_capacity,
            ess_records,
            dsp,
            ev,
            ev_sources = evvpp_selected ? ev_sources : nothing,
            data_centre_energy = :data_centre_energy in request.effective_tables ?
                                 read_isp2026_data_centre_forecasts(inputs_workbook) :
                                 nothing,
            hydro,
            gas_limits = :gas_offtake_limit in request.effective_tables ?
                         load_isp2026_gas_limit_inputs(root, request.scenarios, windows) : nothing,
            electrolyser...,
            dem_furnace = :dem_furnace in request.effective_tables ?
                          _isp2026_furnace_load(
                read_isp2026_hydrogen_inputs(inputs_workbook),
                financial_years,
            ) : nothing,
            ess_trajectories,
            seasonal,
            vre_sources_by_reference_year = Dict{Int,Any}(),
            evvpp_lmax = Dict{Int,Dict{Tuple{Int,String,Int},Float64}}(),
            vre_retirements = _isp_retirement_lookup(retirements),
            offshore_limits = _isp_offshore_build_limits(root, ISP26(), request.scenarios),
        ),
    )
    return merge(
        prepared,
        (
            histories = merge(prepared.histories, (; generator_events, ess_events)),
            edition_inputs = edition_inputs,
        ),
    )
end

function bind_isp_projection_inputs(
    ::ISP26,
    prepared::NamedTuple,
    ts::ParseISPtimeStatic,
    artifacts::NamedTuple,
)
    edition_inputs = prepared.edition_inputs
    _isp2026_hydro_require_complete_groups(ts)
    common = _bind_isp_schedules(ISP26(), prepared, ts)
    demand_ids = common.demand_ids
    evvpp =
        edition_inputs.ev_sources === nothing ? nothing :
        _isp2026_bind_evvpp_inputs(edition_inputs.ev_sources, ts)
    bound = merge(
        common,
        (;
            evvpp,
            icl_ids = demand_ids[in(Set(ts.dem.id_dem[ts.dem.icl])).(demand_ids.id_dem), :],
            vre_pieces = _isp2026_bind_vre_pieces(
                prepared.static_tables.generator.rez_pieces,
                artifacts.generator_ids,
            ),
            ess_capability_events = _isp2026_ess_capability_events(
                edition_inputs.ess_records,
                transform(ts.ess, :id_ess => :output_order),
                edition_inputs.named_capacity,
            ),
        ),
    )
    return merge(prepared, (; ts, artifacts, edition_inputs = bound))
end

_isp_ess_trajectories(::ISP26, inputs, window) = inputs.ess_trajectories
_window_generator_counts(::ISP26, prepared) = prepared.histories.generator_initial_n
_window_line_events(::ISP26, prepared, scenarios, window, resolver) =
    build_line_capacity_schedule_events(
        keys(prepared.artifacts.line_ids),
        scenarios,
        window.dstart,
        window.dend,
        resolver,
    )

function _isp_weather_profiles(
    ::ISP26,
    prepared,
    request,
    reference_year,
    window,
    poe,
    generator_selected,
)
    edition_inputs = prepared.edition_inputs
    demand = DataFrame()
    rooftop = DataFrame()
    demand_selected = any(in((:dem_load, :dem_load_modelling)), request.effective_tables)
    rooftop_selected = generator_selected
    if demand_selected || rooftop_selected
        (; demand, rooftop) = _isp2026_demand_profiles(
            edition_inputs.root,
            request.scenarios,
            window.calendar_years,
            reference_year,
            poe,
            edition_inputs.subregions;
            demand = demand_selected,
            rooftop = rooftop_selected,
            source_groups = get(prepared, :demand_source_groups, nothing),
        )
    end
    tables = _isp_poe_tables(ISP26(), poe, request.effective_tables)
    components = (demand = DataFrame(), evvpp = DataFrame(), icl = DataFrame())
    if any(in((:dem_load, :dem_icl, :evvpp_load)), tables)
        regional = vcat(
            [
                read_isp2026_regional_demand_components(
                    edition_inputs.root,
                    scenario;
                    reference_year,
                    poe,
                    target_years = window.calendar_years,
                ) for scenario in request.scenarios
            ]...,
        )
        components =
            _isp2026_split_demand_components(demand, regional, edition_inputs.evvpp)
    end
    # NOTE: AEMO's SESA `OPSO_MODELLING_PVLITE` traces hold negative demand, which no other
    # 2026 ISP subregion or region has. Each table is re-allocated after the EVVPP split, so
    # `Demand_load` starts from the source values.
    if get(request, :reallocate_negative_demand, true)
        labels = (; reference_year, poe, window = get(window, :key, nothing))
        :dem_load in tables && _isp2026_reallocate_negative_demand!(
            components.demand;
            table = :dem_load,
            labels...,
        )
        if :dem_load_modelling in tables
            demand = copy(demand)
            _isp2026_reallocate_negative_demand!(
                demand;
                table = :dem_load_modelling,
                labels...,
            )
        end
    end
    evvpp_lmax =
        poe == first(request.effective_poes) && :evvpp_lmax in tables ?
        get!(
            () -> _isp2026_evvpp_lmax(
                edition_inputs.root,
                request.scenarios,
                reference_year,
                edition_inputs.financial_years,
                edition_inputs.evvpp,
            ),
            edition_inputs.evvpp_lmax,
            reference_year,
        ) : Dict{Tuple{Int,String,Int},Float64}()
    utility = (;)
    if generator_selected
        prepare_vre_sources(years, financial_year_starts) =
            _prepare_isp2026_utility_vre_source_inputs(
                edition_inputs.root,
                request.scenarios,
                reference_year,
                years;
                static_sources = edition_inputs.static_sources,
                financial_year_starts,
            )
        # Reference year 5000 selects trace files by target year; other reference years
        # list the same files for every window, so they are prepared once per build.
        vre_sources =
            reference_year == 5000 ?
            prepare_vre_sources(window.calendar_years, window.financial_year_starts) :
            get!(
                () -> prepare_vre_sources(
                    edition_inputs.years,
                    edition_inputs.financial_years,
                ),
                edition_inputs.vre_sources_by_reference_year,
                reference_year,
            )
        utility = load_isp2026_utility_vre_schedule_inputs(
            edition_inputs.root,
            prepared.ts,
            request.scenarios;
            reference_year,
            target_years = window.calendar_years,
            vre_sources = vre_sources,
            financial_year_starts = window.financial_year_starts,
            offshore_limits = edition_inputs.offshore_limits,
        )
    end
    return (
        demand_profile = components.demand,
        demand_modelling_profile = demand,
        evvpp_profile = components.evvpp,
        icl_profile = components.icl,
        evvpp_lmax,
        rooftop_profiles = rooftop,
        utility_vre = utility,
    )
end
