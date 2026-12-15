"""Read the five 2024 battery and pumped-storage source tables."""
function read_isp2024_storage_sources(inputs_workbook::ISP2024InputsWorkbook)::NamedTuple
    return (
        bess_properties = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_BESS_PROPERTIES_SOURCE,
        ),
        pumped_storage_properties = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_PUMPED_STORAGE_PROPERTIES_SOURCE,
        ),
        bess_capacity = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_BESS_MAX_CAPACITY_SOURCE,
        ),
        bess_mapping = _isp2024_summary_mapping_table(inputs_workbook, "B314:AB370"),
        new_reliability = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_NEW_GENERATOR_RELIABILITY_SOURCE,
        ),
    )
end

# `PARAMETERS_BY_PUMPED_STORAGE` storage name => column label prefix in the IASR `Pumped hydro properties` table,
# whose labels carry footnote digits such as `Kidston3`.
const _ISP24_PUMPED_STORAGE_LABELS = Dict(
    "Snowy 2.0" => "Snowy 2.0",
    "Tumut 3" => "Lower Tumut",
    "Wivenhoe" => "Wivenhoe",
    "Shoalhaven" => "Shoalhaven",
    "Kidston " => "Kidston",
    "Cethana" => "Cethana",
    "Borumba" => "Borumba",
)

"""
Return the efficiency, generation and pump capacity (MW), and energy (MWh) of one pumped
storage from the IASR `Pumped hydro properties` table. Charge and discharge efficiency are each
the square root of the published pumping (round-trip) efficiency, and energy is generation
capacity times storage hours. Pump capacity is the IASR value where published (Kidston),
Tumut 3's `PARAMETERS_BY_PUMPED_STORAGE` value, otherwise the station's summed PLEXOS `Pump Load` from
`pump_mw_by_station`, falling back to installed capacity.
"""
function _isp2024_pumped_storage_values(
    table::DataFrame,
    name::AbstractString,
    pump_mw_by_station::AbstractDict{String,Float64},
)::NamedTuple
    labels = [coalesce(string(value), "") for value in collect(table[1, :])]
    column = only(
        findall(label -> startswith(label, _ISP24_PUMPED_STORAGE_LABELS[name]), labels),
    )
    value(property) = table[
        only(
            findall(
                label -> startswith(string(label), property),
                coalesce.(table.Property, ""),
            ),
        ),
        column,
    ]
    # NOTE: The 2024 ISP PLEXOS models put all of Borumba's and Cethana's loss on charging
    # (76% charge, 100% discharge on their `Battery` objects). The round trip matches the
    # workbook, so ParseISP keeps the even split.
    efficiency =
        _storage_symmetric_leg_efficiency(Float64(value("Pumping efficiency")) / 100)
    if name == "Tumut 3"
        # NOTE: The IASR table gives Lower Tumut no installed or storage capacity, so its
        # capacities and energy come from `PARAMETERS_BY_PUMPED_STORAGE`.
        return (
            efficiency = efficiency,
            generation_mw = Float64(ParseISP.PARAMETERS_BY_PUMPED_STORAGE[name][4]),
            pump_mw = Float64(ParseISP.PARAMETERS_BY_PUMPED_STORAGE[name][3]),
            energy_mwh = Float64(ParseISP.PARAMETERS_BY_PUMPED_STORAGE[name][5]),
        )
    end
    capacity = value("Installed capacity")
    generation_mw, pump_mw = if capacity isa Number
        # NOTE: The IASR gives Snowy 2.0, Wivenhoe and Shoalhaven one installed capacity and
        # no pump capacity, so pumping is the sum of the station units' PLEXOS `Pump Load`
        # (units from `_ISP_PHES_PLEXOS_PUMP_UNITS`). The sources disagree for Snowy 2.0:
        # `Network Capability!B33` allows up to 2,200 MW pumping load after HumeLink, while
        # PLEXOS gives 6 x 333 MW. For Wivenhoe (PLEXOS 480 MW against 570 MW generation) the IASR is
        # silent; Shoalhaven's 240 MW agrees. PLEXOS models Borumba and Cethana as `Battery`
        # objects whose one `Max Power` sets both charge and discharge, so a station outside
        # `_ISP_PHES_PLEXOS_PUMP_UNITS` pumps at its installed capacity.
        # TODO: List these IASR and PLEXOS pump-capacity differences on the documentation
        # page for IASR and PLEXOS model disagreements.
        Float64(capacity), get(pump_mw_by_station, name, Float64(capacity))
    else
        # Kidston publishes `250 (generation)\n325 (pump)`.
        text = string(capacity)
        parse(Float64, match(r"([\d.]+)\s*\(generation\)", text)[1]),
        parse(Float64, match(r"([\d.]+)\s*\(pump\)", text)[1])
    end
    return (
        efficiency = efficiency,
        generation_mw = generation_mw,
        pump_mw = pump_mw,
        energy_mwh = generation_mw * Float64(value("Storage capacity")),
    )
end

"""Normalise 2024 storage rows and count events using explicit pumped-storage rows."""
function normalize_isp2024_storage_rows(
    sources::NamedTuple,
    buses::DataFrame,
    pumped_storage::DataFrame;
    pump_load_mw::AbstractDict{String,Float64},
)::NamedTuple
    bess_properties = sources.bess_properties
    pumped_storage_properties = sources.pumped_storage_properties
    bess_capacity = sources.bess_capacity
    bess_mapping = sources.bess_mapping
    new_reliability = sources.new_reliability
    convention = _ESS_REDUCED_STORAGE_CONVENTION


    bess_mapping = bess_mapping[3:end, :]
    property_columns = [
        Symbol(replace(value, "All " => "")) for
        value in bess_mapping[!, Symbol("VOM (\$/MWh sent-out)")]
    ]
    charge_properties = first(
        eachrow(filter(:Property => ==("Charge efficiency (utility)"), bess_properties)),
    )
    discharge_properties = first(
        eachrow(filter(:Property => ==("Discharge efficiency (utility)"), bess_properties)),
    )
    minimum_soc = bess_properties[
        findfirst(==("Allowable min state of charge"), bess_properties.Property),
        Symbol("Battery storage (2hrs storage)"),
    ]

    bess_rows = DataFrame(id_ess = 1:nrow(bess_capacity))
    bess_rows[!, :name] = bess_capacity[!, :Storage]
    bess_rows[!, :alias] = [
        ParseISP.databess[bess_capacity[!, :Storage][k]][2] for
        k = 1:length(bess_capacity[!, :Storage])
    ]
    bess_rows[!, :tech] = ["BESS" for k = 1:nrow(bess_capacity)]
    bess_rows[!, :type] = ["SHALLOW" for k = 1:nrow(bess_capacity)]
    bess_rows[!, :capacity] = bess_capacity[!, Symbol("Installed capacity (MW)")]
    bess_rows[!, :id_bus] = Int64.([
        buses[
            buses[!, :name] .== bess_mapping[
                bess_mapping[!, :Batteries] .== k,
                Symbol("Sub-region"),
            ][1],
            :id_bus,
        ][1] for k in bess_capacity[!, :Storage]
    ])
    bess_rows[!, :ch_eff] =
        round.(
            [charge_properties[property_columns[k]] for k = 1:nrow(bess_capacity)],
            digits = 4,
        ) ./ 100
    bess_rows[!, :dch_eff] =
        round.(
            [discharge_properties[property_columns[k]] for k = 1:nrow(bess_capacity)],
            digits = 4,
        ) ./ 100
    bess_rows[!, :eini] = fill(minimum_soc, nrow(bess_capacity))
    bess_rows[!, :emin] = fill(minimum_soc, nrow(bess_capacity))
    bess_rows[!, :emax] = bess_capacity[!, Symbol("Energy (MWh)")]
    bess_rows[!, :pmax] = bess_capacity[!, Symbol("Installed capacity (MW)")]
    bess_rows[!, :lmax] = bess_capacity[!, Symbol("Installed capacity (MW)")]
    bess_rows[!, :fullout] = [new_reliability[8, 2]/100 for k = 1:nrow(bess_capacity)]
    bess_rows[!, :mttrfull] = [new_reliability[8, 4] for k = 1:nrow(bess_capacity)]
    bess_rows[!, :longitude] =
        [ParseISP.databess[k][1][2] for k in bess_capacity[!, :Storage]]
    bess_rows[!, :latitude] =
        [ParseISP.databess[k][1][1] for k in bess_capacity[!, :Storage]]
    bess_rows[!, :n] = Int64.(bess_capacity[!, Symbol("Project status")] .== "Existing")

    pumped_storage_rows = DataFrame(
        id_ess = (nrow(bess_capacity)+1):(nrow(bess_capacity)+nrow(pumped_storage)),
    )
    pumped_storage_rows[!, :name] = string.(pumped_storage[!, :Generator])
    pumped_storage_rows[!, :alias] =
        [ParseISP.PARAMETERS_BY_PUMPED_STORAGE[k][8] for k in pumped_storage[!, :Generator]]
    pumped_storage_rows[!, :tech] = ["PS" for k = 1:nrow(pumped_storage)]
    pumped_storage_rows[!, :type] =
        [ParseISP.PARAMETERS_BY_PUMPED_STORAGE[k][9] for k in pumped_storage[!, :Generator]]
    pump_mw_by_station = Dict(
        station => sum(pump_load_mw[unit] for unit in units) for
        (station, units) in _ISP_PHES_PLEXOS_PUMP_UNITS
    )
    ps_values = [
        _isp2024_pumped_storage_values(pumped_storage_properties, k, pump_mw_by_station) for k in pumped_storage[!, :Generator]
    ]
    pumped_storage_rows[!, :capacity] = [max(v.generation_mw, v.pump_mw) for v in ps_values]
    pumped_storage_rows[!, :id_bus] = Int64.(pumped_storage[!, :id_bus])
    pumped_storage_rows[!, :ch_eff] = [v.efficiency for v in ps_values]
    pumped_storage_rows[!, :dch_eff] = [v.efficiency for v in ps_values]
    pumped_storage_rows[!, :eini] =
        [_PUMPED_HYDRO_STORED_ENERGY_PERCENT for k in pumped_storage[!, :Generator]]
    pumped_storage_rows[!, :emin] =
        [_PUMPED_HYDRO_STORED_ENERGY_PERCENT for k in pumped_storage[!, :Generator]]
    pumped_storage_rows[!, :emax] = [v.energy_mwh for v in ps_values]
    pumped_storage_rows[!, :pmax] = [v.generation_mw for v in ps_values]
    pumped_storage_rows[!, :lmax] = [v.pump_mw for v in ps_values]
    pumped_storage_rows[!, :fullout] =
        [new_reliability[15, 2]/100 for k = 1:nrow(pumped_storage)]
    pumped_storage_rows[!, :mttrfull] =
        [new_reliability[15, 4] for k = 1:nrow(pumped_storage)]
    pumped_storage_rows[!, :longitude] =
        [ParseISP.PARAMETERS_BY_PUMPED_STORAGE[k][7] for k in pumped_storage[!, :Generator]]
    pumped_storage_rows[!, :latitude] =
        [ParseISP.PARAMETERS_BY_PUMPED_STORAGE[k][6] for k in pumped_storage[!, :Generator]]
    pumped_storage_rows[!, :n] =
        Int64.(pumped_storage[!, Symbol("Commissioning date")] .< DateTime(2024, 1, 1))

    defaults = (
        investment = false,
        active = Int(convention.active),
        pmin = convention.minimum_power_mw,
        lmin = convention.minimum_load_mw,
        partialout = Int(convention.partialout),
        contingency = Int(convention.contingency),
    )
    for (frame, class) in (
        (bess_rows, _ESS_CLASS_CONVENTIONS.battery),
        (pumped_storage_rows, _ESS_CLASS_CONVENTIONS.pumped_hydro),
    )
        for (field, value) in pairs(merge(defaults, class))
            frame[!, field] = fill(
                value isa Bool && field != :investment ? Int(value) : value,
                nrow(frame),
            )
        end
        select!(frame, :id_ess, _ESS_NORMALIZED_COLUMNS[3:end]...)
    end

    # NOTE: Cethana is written with `active = 0`. Automatic 2024 builds replace this row with
    # the PLEXOS candidate `BOTN - Cethana - 20h`; manual builds keep it inactive.
    cethana = _isp2024_pumped_storage_values(
        pumped_storage_properties,
        "Cethana",
        pump_mw_by_station,
    )
    push!(
        pumped_storage_rows,
        merge(
            defaults,
            _ESS_CLASS_CONVENTIONS.pumped_hydro,
            (
                id_ess = maximum(pumped_storage_rows.id_ess) + 1,
                name = "Cethana",
                alias = ParseISP.PARAMETERS_BY_PUMPED_STORAGE["Cethana"][end-1],
                tech = "PS",
                type = ParseISP.PARAMETERS_BY_PUMPED_STORAGE["Cethana"][end],
                capacity = max(cethana.generation_mw, cethana.pump_mw),
                active = 0,
                id_bus = 10,
                ch_eff = cethana.efficiency,
                dch_eff = cethana.efficiency,
                eini = _PUMPED_HYDRO_STORED_ENERGY_PERCENT,
                emin = _PUMPED_HYDRO_STORED_ENERGY_PERCENT,
                emax = cethana.energy_mwh,
                pmax = cethana.generation_mw,
                lmax = cethana.pump_mw,
                fullout = new_reliability[15, 2]/100,
                mttrfull = new_reliability[15, 4],
                longitude = ParseISP.PARAMETERS_BY_PUMPED_STORAGE["Cethana"][7],
                latitude = ParseISP.PARAMETERS_BY_PUMPED_STORAGE["Cethana"][6],
                n = 1,
            ),
        ),
    )

    all_ess = vcat(bess_rows, pumped_storage_rows)
    ess_rows = select(all_ess, Not(:id_ess))
    insertcols!(
        ess_rows,
        1,
        :output_order => Int.(all_ess.id_ess),
        :asset_key => String.(all_ess.name),
        :source_row => Union{Missing,Int}[missing for _ = 1:nrow(all_ess)],
    )
    ess_events = _empty_identity_events()
    for k = 1:nrow(bess_capacity)
        if bess_capacity[k, Symbol("Project status")] != "Existing"
            for sc in keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)
                commissioning_date =
                    bess_capacity[k, Symbol("Indicative commissioning date")]
                push!(
                    ess_events,
                    _identity_event(
                        bess_rows[k, :id_ess],
                        bess_rows[k, :name],
                        sc,
                        DateTime(
                            Dates.year(commissioning_date),
                            Dates.month(commissioning_date),
                            1,
                            0,
                            0,
                            0,
                        ),
                        1,
                        :commissioning,
                    ),
                )
            end
        end
    end

    for k = 1:nrow(pumped_storage_rows)
        if pumped_storage_rows[k, :name] == "Cethana"
            continue
        end
        commissioning_date = pumped_storage[k, Symbol("Commissioning date")]
        if commissioning_date >= DateTime(2024, 1, 1)
            for sc in keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)
                push!(
                    ess_events,
                    _identity_event(
                        pumped_storage_rows[k, :id_ess],
                        pumped_storage_rows[k, :name],
                        sc,
                        DateTime(
                            Dates.year(commissioning_date),
                            Dates.month(commissioning_date),
                            1,
                            0,
                            0,
                            0,
                        ),
                        1,
                        :commissioning,
                    ),
                )
            end
        end
    end
    return (rows = ess_rows, n_events = ess_events)
end

"""Read the VPP column of the 2024 IASR battery `Storage properties` table. Efficiencies and
`max_soc` are fractions; `min_soc_percent` stays in percent, the unit of `eini` and `emin`."""
function _isp2024_vpp_properties(bess_properties::DataFrame)::NamedTuple
    column = only(
        filter(name -> startswith(name, "Virtual Power Plants"), names(bess_properties)),
    )
    percent(label) = Float64(
        only(
            bess_properties[startswith.(String.(bess_properties.Property), label), column],
        ),
    )
    # NOTE: The IASR gives VPPs only an aggregated round-trip efficiency; charge and discharge
    # each take its square root.
    efficiency = _storage_symmetric_leg_efficiency(
        percent("Round trip efficiency (aggregated)") / 100,
    )
    return (
        ch_eff = efficiency,
        dch_eff = efficiency,
        max_soc = percent("Allowable max state of charge") / 100,
        min_soc_percent = percent("Allowable min state of charge"),
    )
end

"""Build coordinated-CER storage rows from the 2024 ISP VPP capacity and energy outlooks.
`emax` is the outlook energy limited to the allowable maximum state of charge."""
function _build_isp2024_vpp_rows(
    buses::DataFrame,
    storage_capacity_outlook::DataFrame,
    storage_energy_outlook::DataFrame,
    properties::NamedTuple,
)
    sc = collect(keys(ParseISP.ISP24_SCENARIO_ID_BY_NAME))[2]
    capacity = filter(
        row ->
            row.scenario == sc &&
            row.CDP == "CDP14" &&
            row[Symbol("storage category")] == "Coordinated CER storage",
        storage_capacity_outlook,
    )
    energy = filter(
        row ->
            row.scenario == sc &&
            row.CDP == "CDP14" &&
            row.Technology == "Coordinated CER storage",
        storage_energy_outlook,
    )
    power_by_bus = Dict(
        group.Subregion[1] => first(eachrow(group)) for
        group in groupby(capacity, :Subregion; sort = false)
    )
    energy_by_bus = Dict(
        group.Subregion[1] => first(eachrow(group)) for
        group in groupby(energy, :Subregion; sort = false)
    )
    row_properties = (
        charge_efficiency = properties.ch_eff,
        discharge_efficiency = properties.dch_eff,
        minimum_state_of_charge = Float64(properties.min_soc_percent) / 100,
        fullout = _ESS_REDUCED_STORAGE_CONVENTION.fullout,
        mttrfull_hours = _ESS_REDUCED_STORAGE_CONVENTION.mttrfull_hours,
    )
    vpp_rows = NamedTuple[]
    vpp_class = _ESS_CLASS_CONVENTIONS.vpp
    for st in keys(ParseISP.COORDINATES_BY_BUS)
        bus_id = buses[buses[!, :name] .== st, :id_bus][1]
        data_cap = power_by_bus[st][Symbol("2024-25")]
        data_ene = energy_by_bus[st][Symbol("2024-25")] * 1000 * properties.max_soc
        bus = (
            longitude = ParseISP.COORDINATES_BY_BUS[st][2],
            latitude = ParseISP.COORDINATES_BY_BUS[st][1],
        )
        fields = _storage_ess_row_fields(
            "VPP_CER_$(st)",
            row_properties,
            data_cap,
            data_cap,
            data_ene,
            bus,
            bus_id;
            tech = "BESS",
            type = "SHALLOW",
            class = vpp_class,
            investment = false,
            initial_energy_percent = properties.min_soc_percent,
        )
        push!(
            vpp_rows,
            merge(
                (output_order = length(vpp_rows) + 1,),
                fields,
                (emin = properties.min_soc_percent, source_row = missing),
            ),
        )
    end
    return select!(
        DataFrame(vpp_rows),
        Not(:emax_nom, :emax_derating_ann, :emax_derating_const),
    )
end

function _build_isp2024_vpp_trajectories(
    probs::DataFrame,
    storage_capacity_outlook::DataFrame,
    storage_energy_outlook::DataFrame,
    max_soc::Real,
)
    trajectories = DataFrame(
        output_order = Int[],
        asset_key = String[],
        scenario = Int[],
        date = DateTime[],
        pmax = Union{Missing,Float64}[],
        lmax = Union{Missing,Float64}[],
        emax = Union{Missing,Float64}[],
        source_row = Union{Missing,Int}[],
    )
    identity_count = length(keys(ParseISP.COORDINATES_BY_BUS))
    outlooks = Dict{Int,NamedTuple}()
    for p = 1:nrow(probs)
        scid = probs[p, :scenario][1]
        dstart = probs[p, :dstart]
        yr = Dates.year(dstart)
        ms = Dates.month(dstart)

        yr = ms < 7 ? yr - 1 : yr
        power_by_bus, energy_by_bus = get!(outlooks, Int(scid)) do
            capacity = filter(
                row ->
                    row.scenario_id == scid &&
                    row.CDP == "CDP14" &&
                    row[Symbol("storage category")] == "Coordinated CER storage",
                storage_capacity_outlook,
            )
            energy = filter(
                row ->
                    row.scenario_id == scid &&
                    row.CDP == "CDP14" &&
                    row.Technology == "Coordinated CER storage",
                storage_energy_outlook,
            )
            (
                power = Dict(
                    group.Subregion[1] => first(eachrow(group)) for
                    group in groupby(capacity, :Subregion; sort = false)
                ),
                energy = Dict(
                    group.Subregion[1] => first(eachrow(group)) for
                    group in groupby(energy, :Subregion; sort = false)
                ),
            )
        end
        financial_year = Symbol("$(yr)-$(string(yr+1)[3:end])")
        for (st_index, st) in enumerate(keys(ParseISP.COORDINATES_BY_BUS))
            data_cap = power_by_bus[st][financial_year]
            data_ene = energy_by_bus[st][financial_year] * 1000 * max_soc

            push!(
                trajectories,
                (
                    output_order = (p - 1) * identity_count + st_index,
                    asset_key = "VPP_CER_$(st)",
                    scenario = Int(scid),
                    date = dstart,
                    pmax = Float64(data_cap),
                    lmax = Float64(data_cap),
                    emax = Float64(data_ene),
                    source_row = missing,
                ),
            )
        end
    end
    return trajectories
end


"""Materialise Additional fixed batteries from IASR identities, nominal power, energy and properties."""
function build_isp2024_additional_bess_rows(
    capacity,
    mapping,
    properties,
    reliability,
    seasonal,
    buses;
    output_order_start::Integer = 1,
)
    rows = NamedTuple[]
    for source in eachrow(mapping)
        isequal(source[2], "Battery Storage") || continue
        name = String(source[1])
        installed = only(filter(:Project => ==(name), capacity))
        source_ids = unique(String.(seasonal.asset_key[seasonal.station .== name]))
        key = only(source_ids)
        bus = only(filter(:name => ==(String(source[4])), buses))
        property = Symbol(replace(String(source[24]), "All " => ""))
        value(label) = Float64(only(properties[properties.Property .== label, property]))
        minimum_soc = value("Allowable min state of charge")
        physical = (
            charge_efficiency = round(value("Charge efficiency (utility)"), digits = 4) / 100,
            discharge_efficiency = round(
                value("Discharge efficiency (utility)"),
                digits = 4,
            ) / 100,
            minimum_state_of_charge = minimum_soc / 100,
            fullout = Float64(reliability[8, 2]) / 100,
            mttrfull_hours = Float64(reliability[8, 4]),
        )
        # NOTE: ParseISP uses the mapped bus coordinates as a subregional proxy, not a physical site.
        # NOTE: SHALLOW and investment=false follow ParseISP's existing fixed named-BESS convention, not source duration labels.
        fields = _storage_ess_row_fields(
            key,
            physical,
            Float64(installed[Symbol("Installed capacity (MW)")]),
            Float64(installed[Symbol("Installed capacity (MW)")]),
            Float64(installed[Symbol("Energy (MWh)")]),
            bus,
            Int(bus.id_bus);
            name,
            tech = "BESS",
            type = "SHALLOW",
            investment = false,
            class = _ESS_CLASS_CONVENTIONS.battery,
        )
        push!(
            rows,
            merge(
                (output_order = output_order_start + length(rows),),
                fields,
                (eini = Float64(minimum_soc), n = 0, source_row = missing),
            ),
        )
    end
    return DataFrame(rows)
end

function _isp2024_additional_bess_inputs(
    root,
    inputs_workbook,
    storage_sources,
    seasonal,
    buses;
    scenarios,
    output_order_start,
)
    capacity = read_xlsx_with_header(
        inputs_workbook,
        source_spec(:maximum_capacity_additional, 2024),
    )
    mapping = _isp2024_summary_mapping_table(inputs_workbook, "B372:AB387")
    rows = build_isp2024_additional_bess_rows(
        capacity,
        mapping,
        storage_sources.bess_properties,
        storage_sources.new_reliability,
        seasonal,
        buses;
        output_order_start,
    )
    models = _isp2024_named_storage_models(root)
    events = build_isp2024_additional_bess_events(rows, capacity, models, scenarios)
    return (; rows, events)
end

function build_isp2024_additional_bess_events(rows, capacity, models, scenarios)
    events = _empty_identity_events()
    for row in eachrow(rows)
        name = String(row.name)
        key = String(row.asset_key)
        source = only(filter(:Project => ==(name), capacity))
        commissioning = DateTime(source[Symbol("Indicative commissioning date")])
        units = models[key].properties["Units"]
        retirement = minimum(
            DateTime(r.date_from) for r in units if r.value == 0 &&
                r.date_from !== nothing &&
                DateTime(r.date_from) > commissioning
        )
        # NOTE: IASR gives commissioning dates and closure years; fixed PLEXOS Units supply exact retirement dates.
        for scenario in scenarios
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    key,
                    Int(scenario),
                    commissioning,
                    1,
                    :commissioning,
                ),
            )
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    key,
                    Int(scenario),
                    retirement,
                    0,
                    :retirement,
                ),
            )
        end
    end
    return events
end

function _isp2024_ess_seasonal_members(ess, seasonal; source_stations = String[])
    members =
        DataFrame(asset_key = String[], member_asset_key = String[], region = String[])
    for owner in eachrow(ess)
        source = unique(
            select(
                filter(:station => ==(String(owner.name)), seasonal),
                :asset_key,
                :region,
            ),
        )
        for row in eachrow(source)
            push!(
                members,
                (String(owner.asset_key), String(row.asset_key), String(row.region)),
            )
        end
    end
    expected = Set(
        String(row.asset_key) for row in eachrow(seasonal) if row.source_section ==
        :seasonal_ratings_existing_committed_and_anticipated_batteries ||
            String(row.station) in source_stations
    )
    missing_members = setdiff(expected, Set(members.member_asset_key))
    isempty(missing_members) || throw(
        ArgumentError(
            "2024 rated ESS members have no output owner: $(sort!(collect(missing_members))).",
        ),
    )
    return members
end
