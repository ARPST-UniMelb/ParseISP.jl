
"""Core capacity outlook technology whose MW the 2024 ISP rooftop PV traces follow."""
const ISP24_ROOFTOP_PV_CORE_TECHNOLOGY = "Distributed PV"

# Static RTPV capacity is scenario-independent, so it takes the first Core financial year
# of Green Energy Exports, the scenario with the most rooftop PV.
const _ISP24_RTPV_STATIC_SCENARIO = 3
const _ISP24_RTPV_STATIC_FINANCIAL_YEAR = 2023

function _isp2024_prepared_build(
    paths::NamedTuple;
    id_registry::StaticIDRegistry = StaticIDRegistry(ISP24()),
    core_outlooks = nothing,
    scenarios = sort!(collect(keys(ISP24_SCENARIO_NAME_BY_ID))),
    automatic_new_entrants::Bool = true,
)
    model_root = dirname(paths.model_dir)
    if core_outlooks === nothing
        ensure_core_outlook_auxiliary(model_root, ISP24())
        core_outlooks = _read_core_outlooks(model_root, ISP24())
    end
    # Raw workbook reads. Every table below is built from them.
    workbooks = (
        inputs = read_isp2024_inputs_workbook(paths.inputs_workbook),
        isp2019_inputs = read_isp2019_inputs_workbook(paths.isp2019_inputs_workbook),
    )
    bus_rows = mark_reference_buses!(_build_isp2024_bus_rows(), workbooks.inputs, 2024)
    demand_rows = build_demand_identity_rows(
        bus_rows;
        voll_by_area = read_value_of_customer_reliability(workbooks.inputs, 2024),
        price_cap_per_mwh = _ISP24_MARKET_PRICE_CAP_PER_MWH,
    )
    buses = schema_to_dataframe(MOD_BUS)
    populate_bus_output!(buses, bus_rows, id_registry)
    bus_ids = Dict(String(row.name) => Int(row.id_bus) for row in eachrow(buses))

    network_sources = read_isp2024_network_sources(workbooks.inputs)
    network = normalize_isp2024_line_inputs(network_sources, buses)
    investment_lines = _build_isp2024_line_investment_rows(buses, workbooks.inputs)
    line_timings = Dict(
        scenario_id => read_isp2024_core_timings(model_root, scenario_id) for
        scenario_id in scenarios
    )
    model_lines = isp2024_model_lines(investment_lines)
    line_dates = resolve_model_line_dates(
        merge_line_buildout_events(
            build_isp2024_committed_line_buildout_events(
                network_sources.committed_projects,
                investment_lines,
                scenarios,
            ),
            build_isp2024_line_buildout_events(line_timings, investment_lines),
        ),
        network.revisions,
        investment_lines,
        model_lines;
        root = model_root,
        edition = ISP24(),
        scenarios,
    )
    line_buildout_events = line_dates.buildout_events
    network = merge(network, (; line_dates.revisions))
    generator_sources =
        read_isp2024_generator_sources(workbooks.inputs, workbooks.isp2019_inputs)
    unit_capacity = _isp_generator_unit_capacity(
        model_root,
        ISP24(),
        Set(String.(generator_sources.named_seasonal_ratings.asset_key)),
        scenarios,
        _isp_schedule_bounds(ISP24())...,
    )
    # NOTE: The IASR `CCGT Unit Max Capacity` sheet gives Darling Downs DDPS1_GT1 121.5 MW
    # and DDPS1_ST 280 MW; the 2024 PLEXOS models give DDPS1_GT1 280 MW and DDPS1_ST
    # 121.5 MW. ParseISP keeps the IASR unit capacities and reads PLEXOS for other units.
    iasr_units = generator_sources.ccgt_unit_capacity
    generator = normalize_isp2024_generator_rows(
        generator_sources,
        buses;
        unit_capacity = merge(unit_capacity.static, iasr_units),
    )
    named_generator_keys = String.(generator.rows.asset_key)
    thermal_units =
        Set(generator.generator_stations.unit[generator.generator_stations.thermal])
    named_seasonal =
        automatic_new_entrants ? generator_sources.named_seasonal_ratings : nothing
    generator_seasonal_keys =
        named_seasonal === nothing ? nothing :
        _isp2024_seasonal_station_keys(named_seasonal, generator_sources, generator)
    generator_seasonal =
        named_seasonal === nothing ? nothing :
        normalize_isp2024_generator_seasonal_ratings(
            named_seasonal,
            generator.rows,
            generator_seasonal_keys,
        )
    technology_seasonal =
        automatic_new_entrants ?
        read_isp2024_technology_seasonal_ratings(workbooks.inputs) : nothing
    storage_sources = read_isp2024_storage_sources(workbooks.inputs)
    # `Pump Load` is the same in all three 2024 ISP PLEXOS models, so ParseISP reads Step
    # Change (scenario 2).
    storage = normalize_isp2024_storage_rows(
        storage_sources,
        buses,
        generator.pumped_storage_stations;
        pump_load_mw = _isp_read_model_pump_loads(_isp_model_path(model_root, ISP24(), 2)),
    )
    if automatic_new_entrants
        additional = _isp2024_additional_bess_inputs(
            model_root,
            workbooks.inputs,
            storage_sources,
            named_seasonal,
            buses;
            scenarios,
            output_order_start = maximum(storage.rows.output_order) + 1,
        )
        storage = merge(
            storage,
            (
                rows = vcat(storage.rows, additional.rows; cols = :union),
                n_events = _combine_identity_rows(storage.n_events, additional.events),
            ),
        )
    end
    generator_events = _combine_identity_rows(
        _build_isp2024_generator_commissioning_events(
            generator.generator_stations,
            model_root,
        ),
        _build_isp2024_generator_retirement_events(
            model_root,
            generator.rows,
            generator_sources.retirements,
            scenarios,
        ),
    )
    # Future generators start at zero units, before the aggregate rows join; the
    # commissioning events above add their units.
    future_generators = Set(_isp2024_future_generators(generator.generator_stations))
    generator.rows.n[in.(generator.rows.asset_key, Ref(future_generators))] .= 0
    generator_initial_n =
        Dict(String(row.asset_key) => Int(row.n) for row in eachrow(generator.rows))
    thermal_odp =
        automatic_new_entrants ?
        build_isp2024_thermal_odp_inputs(
            workbooks.inputs,
            core_outlooks.capacity,
            model_root,
            scenarios;
            buses,
        ) : nothing
    storage_odp = nothing
    storage_identity_rows = DataFrame(asset_key = String[])
    storage_trajectories = _empty_ess_trajectory_rows()
    if automatic_new_entrants
        # NOTE: The 2024 PLEXOS models offer Cethana as the build candidate
        # `BOTN - Cethana - 20h`, which reconstruction emits, so the inactive IASR
        # placeholder row is removed here. Manual builds keep the placeholder.
        cethana = findall(==("Cethana"), storage.rows.asset_key)
        length(cethana) == 1 || throw(
            ArgumentError("2024 storage rows must hold exactly one Cethana placeholder."),
        )
        deleteat!(storage.rows, cethana)
        utility_storage_sources = build_isp2024_utility_storage_sources(
            model_root,
            workbooks.inputs,
            core_outlooks.storage_capacity,
            core_outlooks.storage_energy;
            scenarios,
        )
        reconstruction = build_isp2024_new_entrant_storage_reconstruction(
            utility_storage_sources.residuals,
            utility_storage_sources.candidates;
            options = utility_storage_sources.options,
        )
        storage_trajectories =
            _new_entrant_storage_trajectories_from_reconstruction(reconstruction)
        # Static IDs cover every candidate of all three scenarios' PLEXOS models.
        storage_identity_rows = build_isp2024_utility_storage_ess_rows(
            _new_entrant_storage_identity_stubs(utility_storage_sources.candidates),
            utility_storage_sources,
            bus_rows,
            bus_ids,
        )
        rows = build_isp2024_utility_storage_ess_rows(
            storage_trajectories,
            utility_storage_sources,
            bus_rows,
            bus_ids,
        )
        storage = merge(storage, (rows = vcat(storage.rows, rows; cols = :union),))
        storage_odp = (; utility_storage_sources, reconstruction)
        generator = merge(
            generator,
            (
                rows = _combine_identity_rows(generator.rows, thermal_odp.rows),
                unit_evidence = vcat(
                    generator.unit_evidence,
                    thermal_odp.unit_evidence;
                    cols = :setequal,
                ),
                unit_evidence_details = merge(
                    generator.unit_evidence_details,
                    thermal_odp.details,
                ),
            ),
        )
        merge!(
            generator_initial_n,
            Dict(String(row.asset_key) => 0 for row in eachrow(thermal_odp.rows)),
        )
        generator_events = _combine_identity_rows(generator_events, thermal_odp.n_events)
    end
    rooftop_capacity = rooftop_pv_capacity_targets(
        core_outlooks.capacity,
        ISP24_ROOFTOP_PV_CORE_TECHNOLOGY,
    )
    rooftop_rows = build_rooftop_generator_rows(
        buses,
        rooftop_pv_static_capacity(
            rooftop_capacity,
            _ISP24_RTPV_STATIC_SCENARIO,
            _ISP24_RTPV_STATIC_FINANCIAL_YEAR,
        ),
    )
    existing_source =
        read_xlsx_with_header(workbooks.inputs, ISP24_EXISTING_GENERATORS_SOURCE)
    new_entrant_summary = read_xlsx_cells(
        workbooks.inputs,
        source_spec(:new_entrant_data_summary_generators, 2024),
    )
    solar_rows = _build_isp2024_vre_aggregate_rows(
        buses,
        existing_source[occursin.("olar", coalesce.(existing_source[!, 2], "")), :],
        ParseISP.LARGE_SOLAR_BUS_ORDER,
        :solar;
        aux = _isp2024_new_entrant_auxiliary_load(
            new_entrant_summary,
            "Large scale Solar PV",
        ),
    )
    wind_rows = _build_isp2024_vre_aggregate_rows(
        buses,
        existing_source[occursin.("ind", coalesce.(existing_source[!, 2], "")), :],
        ParseISP.LARGE_WIND_BUS_ORDER,
        :wind;
        aux = _isp2024_new_entrant_auxiliary_load(new_entrant_summary, "Wind"),
    )
    utility_rows = _combine_identity_rows(solar_rows, wind_rows)
    rooftop_evidence = _generator_aggregate_unit_evidence(rooftop_rows, "isp2024:rooftop")
    utility_evidence = _generator_aggregate_unit_evidence(utility_rows, "isp2024:utility")
    vpp_properties = _isp2024_vpp_properties(storage_sources.bess_properties)
    coordinated_rows = _build_isp2024_vpp_rows(
        buses,
        core_outlooks.storage_capacity,
        core_outlooks.storage_energy,
        vpp_properties,
    )

    # Seed dated PLEXOS nameplate changes from the static installed power.
    generator_capacity_events = filter(
        :asset_key => key -> key in thermal_units && !haskey(iasr_units, key),
        unit_capacity.events,
    )
    if automatic_new_entrants
        bounds = _isp_schedule_bounds(ISP24())
        nominal = Dict(
            String(row.asset_key) => Float64(row.capacity) for
            row in eachrow(generator.rows)
        )
        scope = DataFrame([
            (asset_key = key, scenario = Int(scenario)) for key in named_generator_keys
            for scenario in scenarios
        ])
        generator_capacity_events = project_lifecycle_events(
            generator_capacity_events,
            scope,
            (dstart = first(bounds), dend = last(bounds));
            initial_values = Dict(
                (key, Int(scenario)) => nominal[key] for key in named_generator_keys for
                scenario in scenarios
            ),
        )
    end
    ess_members =
        automatic_new_entrants ?
        _isp2024_ess_seasonal_members(
            storage.rows,
            named_seasonal;
            source_stations = vcat(
                String.(generator.pumped_storage_stations.Generator),
                String.(additional.rows.name),
            ),
        ) : nothing
    if automatic_new_entrants
        # Static pmax uses FY2024-25, the first scheduled financial year.
        fy_edition_start = financial_year_start_year(first(_isp_schedule_bounds(ISP24())))
        _current_seasonal_pmax!(
            generator.rows,
            _seasonal_rating_indexes(generator_seasonal),
            fy_edition_start,
        )
        _current_seasonal_pmax!(
            storage.rows,
            _seasonal_rating_indexes(
                _ess_owner_seasonal_ratings(named_seasonal, ess_members),
            ),
            fy_edition_start,
        )
    end
    generator_rows = _combine_identity_rows(generator.rows, rooftop_rows, utility_rows)
    ess_rows = vcat(storage.rows, coordinated_rows; cols = :union)
    static_tables = (
        bus = bus_rows,
        demand = demand_rows,
        network = (
            lines = network.rows,
            investments = investment_lines,
            capacity_states = network.capacity_states,
            revisions = network.revisions,
            buildout_events = line_buildout_events,
        ),
        generator = (
            rows = _static_sort_generator_rows(generator_rows, bus_rows, bus_ids),
            identity_rows = _static_identity_rows(
                generator_rows,
                thermal_odp === nothing ? DataFrame(asset_key = String[]) :
                thermal_odp.identity_rows,
            ),
            unit_evidence = sort!(
                vcat(
                    generator.unit_evidence,
                    rooftop_evidence.unit_evidence,
                    utility_evidence.unit_evidence,
                ),
                :member_asset_key,
            ),
            unit_evidence_details = merge(
                generator.unit_evidence_details,
                rooftop_evidence.details,
                utility_evidence.details,
            ),
        ),
        storage = (
            seasonal_members = ess_members,
            new_entrant_storage_trajectories = storage_trajectories,
            rows = _static_sort_ess_rows(ess_rows, bus_rows, bus_ids),
            identity_rows = _static_identity_rows(ess_rows, storage_identity_rows),
        ),
        der = (
            dsp_rows = dsp_der_bands(ISP24_DSP_PRICE_BANDS),
            dsp_buses = bus_rows.name[bus_rows.ref],
            ev_rows = build_ev_der_identity_rows(demand_rows, ISP24_DSP_PRICE_BANDS),
        ),
    )
    return (
        static_tables = static_tables,
        histories = (
            generator_initial_n = generator_initial_n,
            generator_events = generator_events,
            generator_capacity_events = generator_capacity_events,
            generator_seasonal_ratings = something(generator_seasonal, missing),
            ess_events = storage.n_events,
        ),
        edition_inputs = (
            paths = paths,
            workbooks = workbooks,
            core_outlooks = core_outlooks,
            rooftop_capacity = rooftop_capacity,
            named_seasonal_ratings = named_seasonal,
            generator_seasonal_ratings = generator_seasonal,
            technology_seasonal_ratings = technology_seasonal,
            vpp_properties = vpp_properties,
            storage_trajectories = _utility_storage_schedules(storage_trajectories),
        ),
        context = (edition = ISP24(), static_id_registry = id_registry),
        supplemental = (thermal_odp = thermal_odp, storage_odp = storage_odp),
    )
end

_isp_scenario_labels(::ISP24) = ISP24_SCENARIO_NAME_BY_ID
_isp_development_path(::ISP24) = _ISP24_ODP
# FY 2024-25 to 2051-52, based on the supported year through the Core and PLEXOS horizon.
_isp_schedule_bounds(::ISP24) = (DateTime(2024, 7, 1), DateTime(2052, 7, 1))
_validate_isp_static(::ISP24, ts::ParseISPtimeStatic) = validate_static_outputs(ts)
function _populate_isp_ess_lifecycle!(::ISP24, tv, prepared, window)
    # The event keys mix names and aliases, so map them through the static ESS IDs.
    counts = Dict(
        Int(row.id_ess) => Int(row.n) for
        row in eachrow(prepared.edition_inputs.schedule_static.ess)
    )
    ess_ids = prepared.artifacts.ess_ids
    initial = Dict(key => counts[Int(id)] for (key, id) in ess_ids)
    # The histories span every scenario, so keep the window's.
    events =
        filter(:scenario => in(Set(window.problem.scenario)), prepared.histories.ess_events)
    append_ess_n_events!(tv.ess_n, project_event_scope(events, window, initial), ess_ids)
    return nothing
end
function prepare_isp_build(::ISP24, request::NamedTuple, windows::AbstractVector)
    request.development_path == _ISP24_ODP ||
        throw(ArgumentError("2024 ISP requires development path $(_ISP24_ODP)."))
    isempty(request.scenarios) && throw(ArgumentError("scenarios must not be empty."))
    all(scenario -> haskey(ISP24_SCENARIO_NAME_BY_ID, scenario), request.scenarios) ||
        throw(ArgumentError("Unknown 2024 ISP scenario."))
    registry = request.static_id_registry
    request.buildout_filepath === nothing &&
        !isempty(request.sc_buildouts) &&
        throw(ArgumentError("sc_buildouts requires buildout_filepath."))
    manual_sources =
        request.buildout_filepath !== nothing ?
        merge(
            _manual_buildout_sources(
                request.buildout_filepath;
                scenarios = request.scenarios,
                sc_buildouts = request.sc_buildouts,
                sheetname = isempty(request.sc_buildouts) ? "buildout_1" : nothing,
            ),
            (scenarios = request.scenarios, defaults = ISP24_MANUAL_BUILDOUT_DEFAULTS),
        ) : nothing
    root = abspath(normpath(request.downloadpath))
    full = !isempty(windows)
    years = full ? sort!(unique(vcat([w.calendar_years for w in windows]...))) : Int[]
    full && _prepare_isp_build_inputs(ISP24(), root, request, years)
    ensure_core_outlook_auxiliary(root, ISP24(); save_csv = request.save_auxiliary_csv)
    paths = isp2024_source_paths(root = root)
    prepared = _isp2024_prepared_build(
        paths;
        id_registry = registry,
        core_outlooks = _read_core_outlooks(root, ISP24()),
        # Static tables cover every scenario (the default); `_write_isp_data` keeps only
        # the requested scenarios in schedules.
        automatic_new_entrants = manual_sources === nothing,
    )
    full || return merge(
        prepared,
        (edition_inputs = merge(prepared.edition_inputs, (; manual_sources)),),
    )
    (; static_tables, edition_inputs, supplemental) = prepared
    seasonal = _prepare_isp_seasonal_schedules(
        paths.traces_dir,
        ISP24(),
        request,
        windows,
        static_tables,
        AREA_BY_BUS;
        candidates = manual_sources === nothing ? supplemental.thermal_odp.properties :
                     nothing,
        technology = edition_inputs.technology_seasonal_ratings,
        member_ratings = edition_inputs.named_seasonal_ratings,
        named_technologies = Dict("BOTN - Cethana - 20h" => "BOTN - Cethana"),
    ) do calendar, scenarios, dstart, dend
        build_isp2024_generator_seasonal_pmax_events(
            static_tables.generator.rows,
            edition_inputs.generator_seasonal_ratings,
            calendar,
            scenarios,
            dstart,
            dend,
        )
    end
    vre_model =
        :Generator in request.assets ?
        _isp2024_vre_model_inputs(
            root,
            edition_inputs.workbooks.inputs,
            request.scenarios,
            sort!(unique(vcat([w.financial_year_starts for w in windows]...))),
        ) : nothing
    vre_retirements =
        vre_model === nothing ? Dict{Tuple{Int,String},DateTime}() :
        _isp_retirement_lookup(vre_model.retirements)
    dsp = nothing
    ev = nothing
    hydro = nothing
    if :DER in request.assets
        dsp = _build_isp2024_dsp_inputs(edition_inputs.workbooks.inputs)
        ev = _build_isp2024_ev_inputs(paths, edition_inputs.workbooks.inputs)
    end
    if :Generator in request.assets || :ESS in request.assets
        hydro = read_isp2024_hydro_inflow_sources(
            paths,
            edition_inputs.workbooks.inputs;
            scenarios = request.scenarios,
            reference_years = request.reftrace,
            request.climate_factor_hydro_inflow,
        )
    end
    return merge(
        prepared,
        (
            edition_inputs = merge(
                edition_inputs,
                (; dsp, ev, hydro, manual_sources, seasonal, vre_retirements, vre_model),
            ),
        ),
    )
end

function bind_isp_projection_inputs(
    ::ISP24,
    prepared::NamedTuple,
    ts::ParseISPtimeStatic,
    artifacts::NamedTuple,
)
    source = get(prepared.static_result, :source_ts, ts)
    bound = _bind_isp_schedules(ISP24(), prepared, source)
    if hasproperty(prepared.static_result, :manual_history)
        bound = merge(bound, (manual_history = prepared.static_result.manual_history,))
    end
    return merge(prepared, (; ts, artifacts, edition_inputs = bound))
end

function _isp_ess_trajectories(::ISP24, inputs, window)
    coordinated = _build_isp2024_vpp_trajectories(
        window.problem,
        inputs.core_outlooks.storage_capacity,
        inputs.core_outlooks.storage_energy,
        inputs.vpp_properties.max_soc,
    )
    return (
        trajectories = vcat(coordinated, inputs.storage_trajectories; cols = :union),
        capacity_keys = Set(String.(inputs.storage_trajectories.asset_key)),
    )
end

function _window_generator_counts(::ISP24, prepared)
    counts = Dict(
        row.id_gen => row.n for row in eachrow(prepared.edition_inputs.schedule_static.gen)
    )
    return Dict(
        key => get(prepared.histories.generator_initial_n, key, counts[id]) for
        (key, id) in prepared.artifacts.generator_ids
    )
end

function _window_line_events(::ISP24, prepared, scenarios, window, resolver)
    (; lines, investments) = prepared.static_tables.network
    return build_line_capacity_schedule_events(
        vcat(String.(lines.line_key), String.(investments.line_key)),
        scenarios,
        window.dstart,
        window.dend,
        resolver,
    )
end

function _isp_weather_profiles(
    ::ISP24,
    prepared,
    request,
    reference_year,
    window,
    poe,
    generator_selected,
)
    inputs = prepared.edition_inputs
    source_groups = something(get(prepared, :demand_source_groups, nothing), Dict())
    profiles(source; rooftop = false) = _isp2024_demand_profiles(
        inputs.paths.traces_dir,
        source,
        reference_year,
        poe;
        rooftop,
        scenario_ids = request.scenarios,
        target_years = window.calendar_years,
        source_groups,
    )
    return (
        demand_profile = :dem_load in request.effective_tables ?
                         profiles(ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE) : DataFrame(),
        rooftop_profiles = generator_selected ?
                           profiles(ISP24_DISTRIBUTED_PV_TRACE_SOURCE; rooftop = true) :
                           DataFrame(),
        utility_vre = generator_selected ?
                      _isp2024_normalized_utility_vre_inputs(
            prepared,
            window.problem,
            reference_year,
        ) : (;),
    )
end
