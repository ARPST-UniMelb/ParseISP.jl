function _isp2026_prepare_static_sources(root::AbstractString; core_outlooks = nothing)
    inputs_workbook = read_isp2026_inputs_workbook(
        source_path(root, source_spec(:generator_maximum_capacity, 2026)),
    )
    named =
        read_isp2026_summary_mapping_section(inputs_workbook, :summary_mapping_named_assets)
    raw_capacity = read_isp2026_generator_maximum_capacity(inputs_workbook)
    (; catalogue, named_capacity, named_seasonal_ratings) =
        _isp2026_named_capacity_catalogue(
            inputs_workbook;
            named,
            raw_capacity,
            model_root = root,
        )
    reliability = (
        outage_rates = read_isp2026_generator_reliability_outage_rates(inputs_workbook),
        new_entrants = read_isp2026_generator_reliability_new_entrants(inputs_workbook),
    )
    battery = read_isp2026_battery_storage_properties(inputs_workbook)
    storage_evidence = normalize_isp2026_ess_sources(
        battery,
        read_isp2026_existing_pumped_hydro_storage_properties(inputs_workbook),
        read_isp2026_new_entrant_pumped_hydro_storage_properties(inputs_workbook);
        reliability,
    )
    if core_outlooks === nothing
        ensure_core_outlook_auxiliary(root, ISP26())
        core_outlooks = _read_core_outlooks(root, ISP26())
    end
    core_tables = map((
        core_capacity = core_outlooks.capacity,
        core_storage_capacity = core_outlooks.storage_capacity,
        core_storage_energy = core_outlooks.storage_energy,
        core_rez_capacity = core_outlooks.rez_capacity,
    )) do table
        Dict(Int(scenario) => filter(:scenario_id => ==(scenario), table) for scenario = 1:3)
    end
    return (;
        # Raw workbook reads. Every table below is built from them.
        workbooks = (
            inputs = inputs_workbook,
            core = Dict(
                scenario_id => read_isp2026_core_workbook(root, scenario_id) for
                scenario_id = 1:3
            ),
        ),
        inventory = build_isp2026_named_asset_inventory(named, raw_capacity),
        # Summary Mapping owns identity. Keep the derived summary separately for
        # the retained aggregate-VRE value and partition path.
        catalogue = catalogue,
        named_capacity = named_capacity,
        named_seasonal_ratings = named_seasonal_ratings,
        reliability = reliability,
        storage = (; battery, evidence = storage_evidence),
        property_catalogue = build_isp2026_asset_properties(
            inputs_workbook,
            catalogue;
            storage = storage_evidence,
            new_reliability = reliability.new_entrants,
        ),
        core_tables...,
        core_electrolyzer_capacity = core_outlooks.electrolyzer_capacity,
    )
end

function _isp2026_static_canonical_inventory(inventory::DataFrame)
    result = copy(inventory, copycols = true)

    subregion_column = Symbol("Sub-region")
    station_column = Symbol("Power Station")
    iasr_id_column = Symbol("IASR ID")

    _require_columns(
        result,
        (subregion_column, station_column, iasr_id_column),
        "2026 ISP Generator inventory",
    )

    csnw_rows = findall(
        value -> !ismissing(value) && strip(String(value)) == "CSNW",
        result[!, subregion_column],
    )

    # NOTE: Only Glanmire Solar Farm has the released `CSNW` typo; the 2026 model
    # and outlook use `CNSW`.
    for row in csnw_rows
        iasr_id = strip(String(result[row, iasr_id_column]))
        station = strip(String(result[row, station_column]))

        iasr_id == "Glanmire Solar Farm" && station == "Glanmire Solar Farm" || throw(
            ArgumentError(
                "Unexpected 2026 ISP `CSNW` for IASR ID `$(iasr_id)` (`$(station)`); only Glanmire Solar Farm has this source inconsistency.",
            ),
        )
    end

    length(csnw_rows) > 1 && throw(
        ArgumentError(
            "Expected one Glanmire Solar Farm `CSNW` row; found $(length(csnw_rows)).",
        ),
    )
    result[csnw_rows, subregion_column] .= "CNSW"

    # NOTE: Relabel the source's Tumut 3 `Hydro` as pumped hydro, moving it from
    # Generator to ESS as in 2024.
    technology_column = Symbol("Technology Type")
    if hasproperty(result, technology_column)
        for row in axes(result, 1)
            station = result[row, station_column]
            !ismissing(station) && strip(String(station)) == _ISP26_TUMUT3_STATION ||
                continue
            result[row, technology_column] = "Pumped Hydro"
        end
    end

    return result
end

function _isp2026_prepare_static_tables(
    root::AbstractString,
    static_sources;
    scenarios::AbstractVector{<:Integer},
    static_id_registry::StaticIDRegistry,
    cascade_hydro_inflow::Bool,
    spatial_resolution::Symbol = :subregion,
)
    inputs_workbook = static_sources.workbooks.inputs
    bus_rows = mark_reference_buses!(_build_isp2026_bus_rows(), inputs_workbook, 2026)
    bus_ids_preview = bus_output_ids(bus_rows, static_id_registry)
    demand_rows = build_demand_identity_rows(
        bus_rows;
        voll_by_area = read_value_of_customer_reliability(inputs_workbook, 2026),
        price_cap_per_mwh = _ISP26_MARKET_PRICE_CAP_PER_MWH,
    )
    # Demand_icl carries each region's ICL on the demand row of its reference-node Bus.
    demand_rows.icl = in.(demand_rows.bus_name, Ref(Set(bus_rows.name[bus_rows.ref])))
    inventory = _isp2026_static_canonical_inventory(static_sources.inventory)
    named_capacity = static_sources.named_capacity
    generator_sources = read_isp2026_generator_sources(
        inputs_workbook,
        source_path(root, ISP24_GENERATOR_MIN_UP_DOWN_SOURCE),
        source_path(root, ISP19_GENERATOR_MIN_UP_SOURCE);
        reliability = static_sources.reliability.outage_rates,
    )
    canonical_catalogue = static_sources.catalogue
    # Static Generator construction needs the same canonical candidate properties
    # used by the gas integerisation table, while named rows retain their IASR
    # capacity normalisation and lifecycle metadata.
    property_catalogue = static_sources.property_catalogue
    ess_iasr_ids = Set(
        String(row[Symbol("IASR ID")]) for row in eachrow(inventory) if
        _isp2026_is_storage_identity(row[Symbol("Technology Type")])
    )
    core_capacity = Dict(
        Int(scenario_id) => select_isp2026_odp(source) for
        (scenario_id, source) in static_sources.core_capacity
    )
    keys_by_scenario = [
        Set((String(row.Subregion), String(row.Technology)) for row in eachrow(table))
        for table in values(core_capacity)
    ]
    all(
        keys_by_scenario[index] == keys_by_scenario[1] for
        index in eachindex(keys_by_scenario)
    ) || throw(
        ArgumentError(
            "2026 ISP core ODP tables do not share one (Subregion, Technology) identity set.",
        ),
    )
    core_odp(kind) = Dict(
        Int(scenario) => select_isp2026_odp(
            read_isp2026_core_outlook(static_sources.workbooks.core[scenario], kind),
        ) for scenario in keys(core_capacity)
    )
    core_dispatchable_built = core_odp(:dispatchable_built)
    core_dispatchable_retired = core_odp(:dispatchable_retired)
    thermal_retirements = _read_isp2026_retirement_outlook(root, static_sources)
    thermal_candidate_identities = Dict{Tuple{Int,String,String},String}()
    thermal_integerisation = build_isp2026_thermal_odp_integerisation_table(
        property_catalogue,
        core_capacity;
        retirements = thermal_retirements,
        dispatchable_built = core_dispatchable_built,
        dispatchable_retired = core_dispatchable_retired,
        candidate_identities = thermal_candidate_identities,
    )
    generator_missing_fields = Dict{String,Vector{Symbol}}()
    generator_result = normalize_isp2026_generator_rows(
        inventory,
        core_capacity;
        sources = generator_sources,
        ess_iasr_ids = ess_iasr_ids,
        identity_catalogue = property_catalogue,
        missing_fields = generator_missing_fields,
        bus_rows = bus_rows,
        bus_ids = bus_ids_preview,
        new_entrant_auxiliary = _isp2026_lookup_table(
            read_xlsx_cells(
                inputs_workbook,
                source_spec(:auxiliary_new_entrant_auxiliary_load, 2026),
            ),
        ),
    )
    generators = generator_result.rows
    is_vre = [_isp2026_is_utility_vre(String(row.name)) for row in eachrow(generators)]
    base_generators = generators[.!is_vre, :]
    utility_vre_generators = generators[is_vre, :]
    # Every resolution lists the REZ pieces of every scenario, so their keys and IDs do not
    # depend on the request.
    vre_pieces = _isp2026_utility_vre_pieces(
        root,
        static_sources,
        String.(utility_vre_generators.asset_key),
        1:3,
    )
    rez_vre_generators = _isp2026_rez_vre_generator_rows(
        utility_vre_generators,
        vre_pieces,
        canonical_catalogue,
    )
    rez_pieces = nothing
    if spatial_resolution == :rez
        rez_pieces = vre_pieces
        utility_vre_generators = rez_vre_generators
    end
    rooftop_capacity = rooftop_pv_static_capacity(
        rooftop_pv_capacity_targets(
            static_sources.core_capacity[_ISP26_RTPV_STATIC_SCENARIO],
            ISP26_ROOFTOP_PV_CORE_TECHNOLOGY,
        ),
        _ISP26_RTPV_STATIC_SCENARIO,
        _ISP26_RTPV_STATIC_FINANCIAL_YEAR,
    )
    rooftop_rows = build_rooftop_generator_rows(
        [
            (
                name = String(bus.name),
                id_bus = Int(bus_ids_preview[String(bus.name)]),
                latitude = Float64(bus.latitude),
                longitude = Float64(bus.longitude),
            ) for bus in eachrow(sort(bus_rows, :output_order))
        ],
        rooftop_capacity,
    )
    _isp2026_hydro_storage_emax!(
        base_generators,
        _isp_model_path(root, ISP26(), ISP26_ESS_STATIC_BASELINE_SCENARIO);
        workbook_mwh = Dict(
            String(row.asset_key) => Float64(row.storage_capacity_mwh) for
            row in eachrow(property_catalogue) if
            row.source_section == :named_asset && !ismissing(row.storage_capacity_mwh)
        ),
        # Largest annual `MaxEnergyYear` energy over every row of the file, GWh to MWh.
        annual_max_mwh = Dict(
            String(first(group.constraint)) => 1000 * maximum(group.annual_energy_gwh) for
            group in groupby(
                _isp2026_hydro_annual_limits(root, [ISP26_ESS_STATIC_BASELINE_SCENARIO]).annual,
                :constraint,
            )
        ),
        cascade_hydro_inflow,
    )
    # Unit evidence reads the IASR unit count, before future rows start at 0.
    generator_evidence = (
        _isp2026_generator_unit_evidence(
            base_generators,
            property_catalogue;
            missing_fields = generator_missing_fields,
        ),
        _generator_aggregate_unit_evidence(rooftop_rows, "isp2026:rooftop"),
        _generator_aggregate_unit_evidence(utility_vre_generators, "isp2026:utility"),
    )
    future_assets = _isp2026_future_asset_keys(property_catalogue)
    base_generators.n[in.(base_generators.asset_key, Ref(future_assets))] .= 0
    rooftop_rows.emax = zeros(nrow(rooftop_rows))
    utility_vre_generators.emax = zeros(nrow(utility_vre_generators))
    all_generators =
        vcat(base_generators, rooftop_rows, utility_vre_generators; cols = :setequal)
    # REZ-resolution utility-VRE station rows follow their traces and take no rating.
    piece_keys = rez_pieces === nothing ? Set{String}() : Set(String.(rez_pieces.asset_key))
    non_piece_rows = .!in.(String.(all_generators.asset_key), Ref(piece_keys))
    _current_seasonal_pmax!(
        view(all_generators, non_piece_rows, :),
        _isp2026_generator_seasonal_rating_indexes(static_sources.named_seasonal_ratings),
        financial_year_start_year(first(_isp_schedule_bounds(ISP26())));
        key = :alias,
    )
    rez_vre_keys = Set(vre_pieces.asset_key[vre_pieces.kind .== :rez])
    generator_identity_rows = _isp2026_generator_identity_rows(
        canonical_catalogue,
        vcat(
            _isp2026_without_rez_pieces(all_generators, rez_pieces),
            rez_vre_generators[in.(rez_vre_generators.asset_key, Ref(rez_vre_keys)), :];
            cols = :union,
        ),
        bus_rows,
        bus_ids_preview,
    )
    sorted_generators =
        _static_sort_generator_rows(all_generators, bus_rows, bus_ids_preview)

    network_sources = read_isp2026_network_sources(inputs_workbook)
    line_inputs = normalize_isp2026_line_inputs(
        network_sources.capability,
        network_sources.reliability,
    )
    line_counts = network_sources.circuit_counts
    assign_line_circuit_counts!(line_inputs.rows, line_counts.counts)
    augmentation_options = normalize_isp2026_line_augmentation_options(
        read_isp2026_flow_path_augmentation_options(inputs_workbook),
    )
    line_investments = build_isp2026_line_augmentation_mapping(augmentation_options)
    # Dated committed/anticipated baseline revisions, committed builds, and ODP buildout
    # events for the augmentation Lines above feed the effective-capacity resolver.
    committed_projects = network_sources.committed_projects
    line_capacity_revisions = vcat(
        normalize_line_capacity_revisions(
            network_sources.uplift,
            committed_projects;
            revisions = _ISP26_LINE_CAPACITY_REVISIONS,
            count_deltas = merge(line_counts.post, _ISP26_COMMITTED_COUNT_DELTAS),
        ),
        vni_sips_expiry_revision("BASE_WNV_SNSW"),
    )
    core_timings = Dict{Int,DataFrame}(
        scenario_id => read_isp2026_core_timings(core) for
        (scenario_id, core) in static_sources.workbooks.core
    )
    model_lines = isp2026_model_lines(augmentation_options)
    line_dates = resolve_model_line_dates(
        merge_line_buildout_events(
            build_isp2026_committed_line_buildout_events(
                committed_projects,
                augmentation_options,
                keys(core_timings),
            ),
            build_isp2026_line_buildout_events(
                core_timings,
                augmentation_options,
                Set(String.(line_investments.line_key)),
            ),
        ),
        line_capacity_revisions,
        line_investments,
        model_lines;
        root,
        edition = ISP26(),
        scenarios = keys(core_timings),
    )
    line_buildout_events = line_dates.buildout_events
    line_capacity_revisions = line_dates.revisions
    (; battery, evidence) = static_sources.storage
    baseline_storage_capacity =
        static_sources.core_storage_capacity[ISP26_ESS_STATIC_BASELINE_SCENARIO]
    baseline_storage_energy =
        static_sources.core_storage_energy[ISP26_ESS_STATIC_BASELINE_SCENARIO]
    seasonal_ratings = read_isp2026_seasonal_ratings(inputs_workbook)
    named_ess_rows = normalize_isp2026_storage_rows(
        inventory,
        evidence,
        bus_rows,
        bus_ids_preview,
        pump_load_mw = _isp_read_model_pump_loads(
            _isp_model_path(root, ISP26(), ISP26_ESS_STATIC_BASELINE_SCENARIO),
        ),
        identity_catalogue = filter(
            :source_section => ==(:named_asset),
            property_catalogue,
        ),
        core_storage_capacity = baseline_storage_capacity,
        core_storage_energy = baseline_storage_energy,
    )

    named_utility_storage =
        isp2026_named_utility_storage(inventory, named_ess_rows, evidence, bus_ids_preview)
    retirement_records =
        _isp2026_ess_retirement_records(root, named_ess_rows, named_capacity, scenarios)
    retirement_events =
        _isp2026_ess_retirement_events(retirement_records, named_ess_rows, named_capacity)
    utility_storage_events = _combine_identity_rows(
        build_isp2026_ess_commissioning_events(inventory, named_capacity, scenarios),
        retirement_events,
    )
    utility_storage_events =
        _isp2026_apply_core_scheme_event_overrides(utility_storage_events, inventory)
    # Commissioning events exist only for the requested scenarios, so residuals
    # must use the same scenarios.
    requested_storage_capacity =
        Dict(s => static_sources.core_storage_capacity[s] for s in scenarios)
    requested_storage_energy =
        Dict(s => static_sources.core_storage_energy[s] for s in scenarios)
    utility_storage_residuals = build_isp2026_utility_storage_residuals(
        requested_storage_capacity,
        requested_storage_energy,
        bus_rows,
        named_utility_storage,
        utility_storage_events,
        seasonal_ratings = seasonal_ratings,
        member_retirement_records = retirement_records,
    )
    new_entrant_storage_reconstruction = build_isp2026_new_entrant_storage_reconstruction(
        utility_storage_residuals,
        property_catalogue,
        options = isp2026_new_entrant_storage_options(scenarios),
    )
    new_entrant_storage_trajectories =
        _new_entrant_storage_trajectories_from_reconstruction(
            new_entrant_storage_reconstruction,
        )
    # Static IDs cover every option of every scenario, so a build of other scenarios gives
    # each key the same ID.
    all_storage_options = isp2026_new_entrant_storage_options(
        sort!(
            unique(
                s for option in ISP26_NEW_ENTRANT_STORAGE_OPTIONS for s in option.scenarios
            ),
        ),
    )
    storage_identity_rows = build_isp2026_utility_storage_ess_rows(
        _new_entrant_storage_identity_stubs(all_storage_options),
        evidence,
        bus_rows,
        bus_ids_preview,
    )
    # Every resolution lists the REZ children, so their keys and IDs do not depend on the request.
    rez_by_key = Dict(
        String(row.asset_key) => String(row.rez_id) for
        row in eachrow(property_catalogue) if
        !ismissing(row.rez_id) && row.rez_id != "Not Applicable"
    )
    all_storage_options.rez =
        [get(rez_by_key, key, missing) for key in all_storage_options.candidate_asset_key]
    storage_identity_rows = vcat(
        storage_identity_rows,
        build_isp2026_utility_storage_ess_rows(
            _new_entrant_storage_identity_stubs(all_storage_options; location = :rez),
            evidence,
            bus_rows,
            bus_ids_preview,
        );
        cols = :setequal,
    )
    storage_rez_ids = nothing
    if spatial_resolution == :rez
        options = isp2026_new_entrant_storage_options(scenarios)
        options.rez = [get(rez_by_key, key, missing) for key in options.candidate_asset_key]
        (; trajectories, rez_ids) = _new_entrant_storage_rez_trajectories(
            new_entrant_storage_trajectories,
            options,
            _isp2026_core_rez_storage(static_sources.core_rez_capacity, scenarios),
            _isp2026_named_rez_storage(
                requested_storage_capacity,
                requested_storage_energy,
                bus_rows,
                named_utility_storage,
                utility_storage_events,
                rez_by_key;
                seasonal_ratings,
                member_retirement_records = retirement_records,
            ),
        )
        new_entrant_storage_trajectories = trajectories
        storage_rez_ids = merge(
            rez_ids,
            Dict(
                key => rez_by_key[key] for
                key in String.(named_ess_rows.asset_key) if haskey(rez_by_key, key)
            ),
        )
    end
    utility_storage_rows = build_isp2026_utility_storage_ess_rows(
        new_entrant_storage_trajectories,
        evidence,
        bus_rows,
        bus_ids_preview,
    )

    coordinated_cer_properties =
        _isp2026_vpp_ess_properties(battery, "Coordinated CER"; evidence)
    coordinated_cer_rows = build_isp2026_coordinated_cer_ess_rows(
        battery,
        baseline_storage_capacity,
        baseline_storage_energy,
        bus_rows,
        bus_ids_preview;
        properties = coordinated_cer_properties,
    )

    ess_rows =
        vcat(named_ess_rows, coordinated_cer_rows, utility_storage_rows; cols = :setequal)
    ess_rows = _static_sort_ess_rows(ess_rows, bus_rows, bus_ids_preview)
    operational_seasonal =
        rename(static_sources.named_seasonal_ratings, Symbol("IASR ID") => :asset_key)
    seasonal_members =
        _isp2026_ess_seasonal_members(ess_rows, inventory, operational_seasonal)
    _current_seasonal_pmax!(
        ess_rows,
        _seasonal_rating_indexes(
            _ess_owner_seasonal_ratings(operational_seasonal, seasonal_members),
        ),
        financial_year_start_year(first(_isp_schedule_bounds(ISP26()))),
    )
    _validate_identity_rows(ess_rows, _ESS_NORMALIZED_COLUMNS, "2026 ISP ESS rows")

    dsp_rows = dsp_der_bands(ISP26_DSP_PRICE_BANDS)
    ev_rows = build_ev_der_identity_rows(demand_rows, ISP26_DSP_PRICE_BANDS)

    static_tables = (
        gas = normalize_isp2026_gas_sources(read_isp2026_gas_sources(inputs_workbook)),
        hydrogen = _isp2026_hydrogen_static_tables(root, scenarios),
        bus = bus_rows,
        demand = demand_rows,
        evvpp = build_evvpp_identity_rows(sort(bus_rows, :output_order).name),
        network = (
            lines = line_inputs.rows,
            investments = line_investments,
            capacity_states = vcat(
                line_inputs.capacity_states,
                build_option_capacity_states(
                    line_investments,
                    _ISP26_OPTION_SEASONAL_INCREASES,
                ),
            ),
            buildout_events = line_buildout_events,
            revisions = line_capacity_revisions,
        ),
        generator = (
            rows = sorted_generators,
            identity_rows = generator_identity_rows,
            source_catalogue = canonical_catalogue,
            property_catalogue = property_catalogue,
            source_inventory = static_sources.inventory,
            integerisation = thermal_integerisation,
            retirements = thermal_retirements,
            candidate_identities = thermal_candidate_identities,
            unit_evidence = sort!(
                vcat((part.unit_evidence for part in generator_evidence)...),
                :member_asset_key,
            ),
            unit_evidence_details = merge((part.details for part in generator_evidence)...),
            rez_pieces,
        ),
        storage = (
            retirement_records = retirement_records,
            events = utility_storage_events,
            seasonal_members = seasonal_members,
            rows = ess_rows,
            identity_rows = _static_identity_rows(ess_rows, storage_identity_rows),
            utility_storage_residuals = utility_storage_residuals,
            new_entrant_storage_reconstruction = new_entrant_storage_reconstruction,
            new_entrant_storage_trajectories = new_entrant_storage_trajectories,
            rez_ids = storage_rez_ids,
            coordinated_cer_properties = coordinated_cer_properties,
        ),
        der = (
            dsp_rows = dsp_rows,
            dsp_buses = bus_rows.name[bus_rows.ref],
            ev_rows = ev_rows,
        ),
    )
    return merge(static_tables, (; static_id_registry))
end
