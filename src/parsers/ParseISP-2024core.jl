
function _isp2024_demand_static_rows()
    return build_demand_identity_rows(
        keys(ParseISP.NAME_BY_BUS);
        voll_per_mwh = _ISP24_DEMAND_VOLL_PER_MWH,
    )
end

"""Core capacity outlook technology whose MW the 2024 ISP rooftop PV traces follow."""
const ISP24_ROOFTOP_PV_CORE_TECHNOLOGY = "Distributed PV"

# Static RTPV capacity is scenario-independent, so it takes the first Core financial year
# of Green Energy Exports, the scenario with the most rooftop PV.
const _ISP24_RTPV_STATIC_SCENARIO = 3
const _ISP24_RTPV_STATIC_FINANCIAL_YEAR = 2023

function _isp2024_prepared_build(
    paths::NamedTuple;
    id_registry::StaticIDRegistry = StaticIDRegistry(2024),
    core_outlooks = nothing,
    scenarios = sort!(collect(keys(ISP24_SCENARIO_NAME_BY_ID))),
    automatic_new_entrants::Bool = true,
)
    id_registry.edition == 2024 ||
        throw(ArgumentError("static-ID registry edition mismatch"))
    model_root = dirname(paths.model_dir)
    if core_outlooks === nothing
        ensure_core_outlook_auxiliary(model_root, 2024)
        core_outlooks = _read_core_outlooks(model_root, 2024)
    end
    # Raw workbook reads. Every table below is built from them.
    workbooks = (
        inputs = read_isp2024_inputs_workbook(paths.inputs_workbook),
        isp2019_inputs = read_isp2019_inputs_workbook(paths.isp2019_inputs_workbook),
    )
    bus_rows = mark_reference_buses!(_build_isp2024_bus_rows(), workbooks.inputs, 2024)
    demand_rows = _isp2024_demand_static_rows()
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
        edition = 2024,
        scenarios,
    )
    line_buildout_events = line_dates.buildout_events
    network = merge(network, (; line_dates.revisions))
    generator_sources =
        read_isp2024_generator_sources(workbooks.inputs, workbooks.isp2019_inputs)
    unit_capacity = _isp_generator_unit_capacity(
        model_root,
        2024,
        Set(String.(generator_sources.named_seasonal_ratings.asset_key)),
        scenarios,
        _isp_schedule_bounds(Val(2024))...,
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
        pump_load_mw = _isp_read_model_pump_loads(_isp_model_path(model_root, 2024, 2)),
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
        complete_trajectories =
            _new_entrant_storage_trajectories_from_reconstruction(reconstruction)
        # Static IDs cover every candidate of all three scenarios' PLEXOS models.
        storage_identity_rows = build_isp2024_utility_storage_ess_rows(
            _new_entrant_storage_identity_stubs(utility_storage_sources.candidates),
            utility_storage_sources,
            bus_rows,
            bus_ids,
        )
        rows = build_isp2024_utility_storage_ess_rows(
            complete_trajectories,
            utility_storage_sources,
            bus_rows,
            bus_ids,
        )
        storage_trajectories = select(
            complete_trajectories,
            :output_order,
            :asset_key,
            :scenario,
            :date,
            :pmax,
            :lmax,
            :emax,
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
    rooftop_rows = build_rooftop_generator_rows(
        buses,
        rooftop_pv_static_capacity(
            rooftop_pv_capacity_targets(
                core_outlooks.capacity,
                ISP24_ROOFTOP_PV_CORE_TECHNOLOGY,
            ),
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
        bounds = _isp_schedule_bounds(Val(2024))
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
        fy_edition_start = financial_year_start_year(first(_isp_schedule_bounds(Val(2024))))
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
            named_seasonal_ratings = named_seasonal,
            generator_seasonal_ratings = generator_seasonal,
            technology_seasonal_ratings = technology_seasonal,
            vpp_properties = vpp_properties,
            storage_trajectories = storage_trajectories,
        ),
        context = (edition = 2024, static_id_registry = id_registry),
        supplemental = (thermal_odp = thermal_odp, storage_odp = storage_odp),
    )
end

function _isp2024_demand_trace_table(
    profilespath::AbstractString,
    source_spec,
    refyear::Integer,
    poe::Integer,
    subregion,
    scenario_id::Integer;
    target_years = nothing,
    source_groups = Dict(),
    stats = nothing,
)
    scenario = ParseISP.ISP24_SCENARIO_NAME_BY_ID[scenario_id]
    trace_path = ParseISP.source_path(
        profilespath,
        source_spec;
        subregion = subregion,
        scenario = scenario,
        reference_year = refyear,
        scenario_code = ParseISP.ISP24_DEMAND_LABEL_BY_SCENARIO[scenario],
        poe = poe,
    )
    directory = normpath(dirname(trace_path))
    parquet = _trace_parquet_path(directory)
    if isfile(parquet)
        cached = get!(source_groups, (directory, Int(refyear), Int(poe))) do
            ds = _demand_trace_parquet_dataset(parquet, directory; stats)
            try
                groups = _demand_trace_source_groups(
                    ds;
                    reference_year = refyear,
                    poe,
                    target_years,
                    stats,
                )
                (; metadata = ds.metadata, groups)
            finally
                close(ds)
            end
        end
        (; trace, source_rows) = _demand_trace_parquet_file(
            cached.metadata,
            cached.groups,
            basename(trace_path);
            stats,
        )
    else
        trace, source_rows = _trace_rows_in_years(
            ParseISP.read_csv_source(trace_path, source_spec),
            target_years,
        )
    end
    n = nrow(trace)
    return hcat(
        DataFrame(
            source_file = fill(basename(trace_path), n),
            source_row = Int.(source_rows),
            scenario_id = fill(Int(scenario_id), n),
            reference_year = fill(Int(refyear), n),
            subregion = fill(String(subregion), n),
            poe = fill(Int(poe), n),
        ),
        rename!(trace[:, 1:length(_TRACE_PARQUET_COLUMNS)], _TRACE_PARQUET_COLUMNS),
    )
end

function _isp2024_normalized_profiles(
    profilespath::AbstractString,
    source_spec,
    refyear::Integer,
    poe::Integer;
    rooftop::Bool = false,
    scenario_ids = unique(Int.(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID))),
    target_years = nothing,
    source_groups = Dict(),
    stats = nothing,
)
    read(ref, subregion, scenario_id, years) = _isp2024_demand_trace_table(
        profilespath,
        source_spec,
        ref,
        poe,
        subregion,
        scenario_id;
        target_years = years,
        source_groups,
        stats,
    )
    composed = Dict{Int,GroupedDataFrame}()
    profiles = nothing
    for subregion in keys(ParseISP.NAME_BY_BUS), scenario_id in scenario_ids
        table = if refyear == 4006
            groups = get!(composed, Int(scenario_id)) do
                synthetic = _cached_isp_reftrace(
                    normpath(profilespath, ".."),
                    2024,
                    target_years,
                    rooftop ? :rooftop_pv : :demand;
                    scenario = scenario_id,
                    poe,
                ) do ref, years
                    vcat(
                        [
                            read(ref, region, scenario_id, years) for
                            region in keys(ParseISP.NAME_BY_BUS)
                        ]...,
                    )
                end
                groupby(synthetic, :subregion)
            end
            DataFrame(groups[(String(subregion),)])
        else
            read(refyear, subregion, scenario_id, target_years)
        end
        rooftop && (table.area = fill(missing, nrow(table)))
        normalized = _normalize_halfhour_profiles(table; rooftop)
        if profiles === nothing
            profiles = normalized
        else
            append!(profiles, normalized; cols = :setequal)
        end
    end
    return profiles === nothing ? DataFrame() : profiles
end

_isp2024_line_capacity_events(network, scenarios, dstart, dend, resolver) =
    build_line_capacity_schedule_events(
        vcat(String.(network.lines.line_key), String.(network.investments.line_key)),
        scenarios,
        dstart,
        dend,
        resolver,
    )

_isp_scenario_labels(::Val{2024}) = ISP24_SCENARIO_NAME_BY_ID
_isp_development_path(::Val{2024}) = "CDP14"
# FY 2024-25 to 2051-52, based on the supported year through the Core and PLEXOS horizon.
_isp_schedule_bounds(::Val{2024}) = (DateTime(2024, 7, 1), DateTime(2052, 7, 1))
_validate_isp_static(::Val{2024}, ts::ParseISPtimeStatic) = validate_static_outputs(ts)
_populate_isp_ess_lifecycle!(::Val{2024}, tv, prepared, window_inputs, window) = nothing
function prepare_isp_build(::Val{2024}, request::NamedTuple, windows::AbstractVector)
    request.development_path == "CDP14" ||
        throw(ArgumentError("2024 ISP requires development path CDP14."))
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
    if full
        request.download_from_AEMO &&
            ISPdatabuilder.download_isp_assets(; data_root = root, include_traces = false)
        extract_downloads(;
            data_root = root,
            overwrite = false,
            manifest = _isp_selected_source_manifest(ISP24_SOURCE_MANIFEST, request),
            add_trace_formats = request.add_trace_formats,
            remove_trace_formats = request.remove_trace_formats,
            download_from_AEMO = request.download_from_AEMO,
            reference_years = _isp_reftrace_extraction_years(
                2024,
                root,
                sort!(unique(vcat([w.calendar_years for w in windows]...))),
                request,
            ),
        )
    end
    ensure_core_outlook_auxiliary(root, 2024; save_csv = request.save_auxiliary_csv)
    paths = isp2024_source_paths(root = root)
    prepared = _isp2024_prepared_build(
        paths;
        id_registry = registry,
        core_outlooks = _read_core_outlooks(root, 2024),
        # Static tables cover every scenario (the default); `_write_isp_data` keeps only
        # the requested scenarios in schedules.
        automatic_new_entrants = manual_sources === nothing,
    )
    full || return merge(
        prepared,
        (edition_inputs = merge(prepared.edition_inputs, (; manual_sources)),),
    )
    (; static_tables, histories, supplemental) = prepared
    edition_inputs = prepared.edition_inputs
    ratings = edition_inputs.generator_seasonal_ratings
    rate_generators = ratings !== nothing && :gen_pmax in request.effective_tables
    rate_storage = ratings !== nothing && :ess_pmax in request.effective_tables
    storage_stock = if rate_storage
        _new_entrant_storage_trajectories_from_reconstruction(
            supplemental.storage_odp.reconstruction,
        )
    end
    seasonal = _prepare_isp_timeslice_schedules(
        paths.traces_dir,
        2024,
        request,
        windows,
        static_tables.network,
        AREA_BY_BUS,
    ) do calendar, schedule_start, schedule_end, boundaries
        generator_pmax_events = _empty_identity_events(Float64)
        if rate_generators
            named_events = build_isp2024_generator_seasonal_pmax_events(
                static_tables.generator.rows,
                ratings,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
            )
            candidates = _thermal_candidate_seasonal_pmax_events(
                static_tables.generator.rows,
                supplemental.thermal_odp.properties,
                edition_inputs.technology_seasonal_ratings,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
                boundaries,
            )
            generator_pmax_events = _combine_identity_rows(named_events, candidates)
        end
        storage_pmax_events = nothing
        if rate_storage
            ess_retirements = DataFrame(
                member_asset_key = String[],
                scenario = Int[],
                date = DateTime[],
            )
            member_events = _member_seasonal_pmax_events(
                static_tables.storage.rows,
                static_tables.storage.seasonal_members,
                edition_inputs.named_seasonal_ratings,
                ess_retirements,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
                boundaries,
            )
            stock_events = _storage_stock_seasonal_pmax_events(
                storage_stock,
                edition_inputs.technology_seasonal_ratings,
                Dict("BOTN - Cethana - 20h" => "BOTN - Cethana"),
                AREA_BY_BUS,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
                boundaries,
            )
            storage_pmax_events = _combine_identity_rows(member_events, stock_events)
        end
        return (; generator_pmax_events, storage_pmax_events)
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
    vre_capacity_by_fy =
        vre_model === nothing ? Dict{Tuple{Int,String,Int},Float64}() :
        vre_model.capacity_by_fy
    vre_stations = vre_model === nothing ? nothing : vre_model.stations
    dsp = nothing
    ev = nothing
    hydro = nothing
    if request.write_traces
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
            )
        end
    end
    return merge(
        prepared,
        (
            edition_inputs = merge(
                edition_inputs,
                (;
                    dsp,
                    ev,
                    hydro,
                    manual_sources,
                    seasonal,
                    vre_retirements,
                    vre_capacity_by_fy,
                    vre_stations,
                ),
            ),
        ),
    )
end

function bind_isp_projection_inputs(
    ::Val{2024},
    prepared::NamedTuple,
    ts::ParseISPtimeStatic,
    artifacts::NamedTuple,
)
    edition_inputs = prepared.edition_inputs
    schedule_static =
        hasproperty(prepared.static_result, :source_ts) ? prepared.static_result.source_ts :
        ts
    demand_ids, subregions = demand_schedule_ids(schedule_static)
    rooftop_ids = rooftop_schedule_ids(schedule_static, subregions)
    dsp =
        edition_inputs.dsp === nothing ? nothing :
        merge(
            edition_inputs.dsp,
            (
                allocations = reference_bus_allocations(schedule_static.bus),
                der_ids = dsp_der_ids(schedule_static, prepared.static_tables.der.dsp_rows),
            ),
        )
    ev =
        edition_inputs.ev === nothing ? nothing :
        _isp2024_bind_ev_inputs(edition_inputs.ev, schedule_static)
    bound = merge(edition_inputs, (; schedule_static, demand_ids, rooftop_ids, dsp, ev))
    hasproperty(prepared.static_result, :manual_history) &&
        (bound = merge(bound, (manual_history = prepared.static_result.manual_history,)))
    edition_inputs.hydro === nothing || (
        bound = merge(
            bound,
            (
                hydro = _isp2024_bind_hydro_inflow_inputs(
                    edition_inputs.hydro,
                    schedule_static,
                ),
            ),
        )
    )
    return merge(prepared, (; ts, artifacts, edition_inputs = bound))
end

function prepare_isp_window_inputs(
    ::Val{2024},
    prepared::NamedTuple,
    window::NamedTuple,
    request::NamedTuple,
    reference_year::Integer,
)
    edition_inputs = prepared.edition_inputs
    inputs = edition_inputs.seasonal[reference_year]
    ts = edition_inputs.schedule_static
    artifacts = prepared.artifacts
    histories = prepared.histories
    scenarios = Set(request.scenarios)
    selected(rows) = rows[in.(rows.scenario, Ref(scenarios)), :]
    generator = if :Generator in request.assets
        static_counts = Dict(row.id_gen => row.n for row in eachrow(ts.gen))
        initial = Dict(
            key => get(histories.generator_initial_n, key, static_counts[id]) for
            (key, id) in artifacts.generator_ids
        )
        n_events =
            project_event_scope(selected(histories.generator_events), window, initial)
        pmax_events = _window_generator_events(
            selected(inputs.generator_pmax_events),
            ts.gen,
            artifacts.generator_ids,
            window.dstart,
            window.dend,
            :pmax,
        )
        capacity_events = _window_generator_events(
            selected(histories.generator_capacity_events),
            ts.gen,
            artifacts.generator_ids,
            window.dstart,
            window.dend,
            :capacity,
        )
        (; n_events, pmax_events, capacity_events)
    else
        (
            n_events = _empty_identity_events(),
            pmax_events = _empty_identity_events(Float64),
            capacity_events = _empty_identity_events(Float64),
        )
    end
    line =
        :Line in request.assets ?
        _isp2024_line_capacity_events(
            prepared.static_tables.network,
            request.scenarios,
            window.dstart,
            window.dend,
            inputs.line_resolver,
        ) : _empty_line_capacity_events()
    trajectories = _empty_ess_trajectory_rows()
    capacity_keys = Set{String}()
    if :ESS in request.assets
        capacity_keys = Set(String.(edition_inputs.storage_trajectories.asset_key))
        coordinated = _build_isp2024_vpp_trajectories(
            window.problem,
            edition_inputs.core_outlooks.storage_capacity,
            edition_inputs.core_outlooks.storage_energy,
            edition_inputs.vpp_properties.max_soc,
        )
        full_trajectories =
            vcat(coordinated, edition_inputs.storage_trajectories; cols = :union)
        trajectories = seed_ess_trajectory_window_starts(
            slice_ess_trajectories(full_trajectories, window.dstart, window.dend),
            full_trajectories,
            ts.ess,
            request.scenarios,
            window.dstart;
            asset_keys = capacity_keys,
        )
    end
    seasonal =
        inputs.storage_pmax_events !== nothing ?
        project_event_scope(selected(inputs.storage_pmax_events), window, 0.0) :
        _empty_identity_events(Float64)
    storage = (
        pmax_events = seasonal,
        capacity_events = _empty_identity_events(Float64),
        n_events = project_event_scope(
            selected(histories.ess_events),
            window,
            # ISP 2024 ESS event keys mix names and aliases, so map them through `ess_ids`.
            let counts = Dict(Int(row.id_ess) => Int(row.n) for row in eachrow(ts.ess))
                Dict(key => counts[Int(id)] for (key, id) in artifacts.ess_ids)
            end,
        ),
        trajectories = trajectories,
        capacity_trajectories = filter(row -> row.asset_key in capacity_keys, trajectories),
    )
    # Inflow follows the reference year, so `prepare_isp_weather` builds it.
    hydro = (
        generator = schema_to_dataframe(MOD_GEN_INFLOW),
        storage = schema_to_dataframe(MOD_ESS_INFLOW),
    )
    dsp =
        !(:DER in request.assets) || edition_inputs.dsp === nothing ? nothing :
        prepare_dsp_window_inputs(
            edition_inputs.dsp.availability,
            edition_inputs.dsp.allocations,
            edition_inputs.dsp.der_ids,
            edition_inputs.dsp.dates,
            window;
            scenarios = request.scenarios,
        )
    return (; line, generator, storage, dsp, ev = edition_inputs.ev, hydro)
end

"""Build one window's Generator and ESS inflow for `reference_year`, or `nothing` when no
inflow table is selected or no hydro inputs were read."""
function _isp2024_weather_hydro(edition_inputs, request, reference_year, window)
    edition_inputs.hydro === nothing && return nothing
    generator_selected = :gen_inflow in request.effective_tables
    storage_selected = :ess_inflow in request.effective_tables
    generator_selected || storage_selected || return nothing
    ts = edition_inputs.schedule_static
    return (
        generator = generator_selected ?
                    build_isp2024_generator_hydro_inflow(
            window.problem,
            ts,
            edition_inputs.hydro;
            reference_year,
        ) : nothing,
        storage = storage_selected ?
                  build_isp2024_ess_hydro_inflow(
            window.problem,
            ts,
            edition_inputs.hydro;
            reference_year,
        ) : nothing,
    )
end

function prepare_isp_weather(
    ::Val{2024},
    prepared::NamedTuple,
    request::NamedTuple,
    reference_year::Integer,
    window::NamedTuple,
    poe::Integer,
)
    edition_inputs = prepared.edition_inputs
    paths = edition_inputs.paths
    demand = DataFrame()
    rooftop = DataFrame()
    utility = (;)
    source_groups = something(get(prepared, :demand_source_groups, nothing), Dict())
    generator_selected =
        poe == first(request.effective_poes) && :Generator in request.assets
    if :dem_load in request.effective_tables
        demand = _isp2024_normalized_profiles(
            paths.traces_dir,
            ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
            reference_year,
            poe;
            scenario_ids = request.scenarios,
            target_years = window.calendar_years,
            source_groups,
        )
    end
    if generator_selected
        if request.write_traces
            rooftop = _isp2024_normalized_profiles(
                paths.traces_dir,
                ISP24_DISTRIBUTED_PV_TRACE_SOURCE,
                reference_year,
                poe;
                rooftop = true,
                scenario_ids = request.scenarios,
                target_years = window.calendar_years,
                source_groups,
            )
        end
        config = ParseISPtimeConfig()
        config.problem = window.problem
        utility = _isp2024_normalized_utility_vre_inputs(
            config,
            prepared.artifacts.generator_ids,
            paths,
            edition_inputs.workbooks.inputs,
            reference_year,
            edition_inputs.core_outlooks;
            read_profiles = request.write_traces,
            existing_capacity_by_fy = edition_inputs.vre_capacity_by_fy,
            stations = edition_inputs.vre_stations,
        )
    end
    return (
        enabled = request.write_traces,
        capacity_enabled = generator_selected,
        demand_profile = demand,
        rooftop_profiles = rooftop,
        rooftop_capacity = generator_selected ?
                           rooftop_pv_capacity_targets(
            edition_inputs.core_outlooks.capacity,
            ISP24_ROOFTOP_PV_CORE_TECHNOLOGY,
        ) : DataFrame(),
        utility_vre = utility,
        hydro = poe == first(request.effective_poes) ?
                _isp2024_weather_hydro(edition_inputs, request, reference_year, window) :
                nothing,
    )
end

function _isp2024_normalized_utility_vre_inputs(
    tc::ParseISPtimeConfig,
    generator_ids::AbstractDict,
    paths::NamedTuple,
    inputs_workbook::ISP2024InputsWorkbook,
    refyear::Integer,
    core_outlooks;
    read_profiles::Bool = true,
    existing_capacity_by_fy::AbstractDict,
    stations::AbstractDataFrame,
)
    normalized = [
        _isp2024_normalize_utility_vre(
            tc.problem,
            inputs_workbook,
            paths.traces_dir;
            config...,
            refyear,
            read_profiles,
            stations,
        ) for
        config in (_ISP24_UTILITY_VRE_CONFIG.solar, _ISP24_UTILITY_VRE_CONFIG.wind)
    ]
    aggregate_ids = _utility_vre_aggregate_ids(generator_ids)
    targets = _isp2024_vre_targets(
        core_outlooks,
        read_xlsx_with_header(inputs_workbook, ISP24_RENEWABLE_ENERGY_ZONES_SOURCE),
        aggregate_ids,
        sort!(unique(Int.(tc.problem.scenario))),
    )
    return (
        aggregate_ids = aggregate_ids,
        existing_assets = vcat(
            (n.existing_assets for n in normalized)...;
            cols = :setequal,
        ),
        existing_capacity_by_fy = existing_capacity_by_fy,
        subregion_targets = targets.subregion_targets,
        rez_targets = targets.rez_targets,
        profiles = vcat((n.profiles for n in normalized)...; cols = :setequal),
    )
end
