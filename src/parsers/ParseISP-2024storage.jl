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
Return the efficiency, generation and pump capacity (MW), and energy (MWh) of one pumped storage from the IASR `Pumped hydro properties` table. Pump capacity is the IASR value where published (Kidston), Tumut 3's `PARAMETERS_BY_PUMPED_STORAGE` value, otherwise the station's summed PLEXOS `Pump Load`, falling back to installed capacity.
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

function normalize_isp2024_storage_rows(
    sources::NamedTuple,
    buses::DataFrame,
    pumped_storage::DataFrame;
    pump_load_mw::AbstractDict{String,Float64},
)::NamedTuple
    (; bess_properties, pumped_storage_properties, bess_capacity, new_reliability) = sources
    convention = _ESS_REDUCED_STORAGE_CONVENTION
    bess_mapping = sources.bess_mapping[3:end, :]
    property_columns = [
        Symbol(replace(value, "All " => "")) for
        value in bess_mapping[!, Symbol("VOM (\$/MWh sent-out)")]
    ]
    property_row(name) = first(eachrow(filter(:Property => ==(name), bess_properties)))
    charge_properties = property_row("Charge efficiency (utility)")
    discharge_properties = property_row("Discharge efficiency (utility)")
    minimum_soc = bess_properties[
        findfirst(==("Allowable min state of charge"), bess_properties.Property),
        Symbol("Battery storage (2hrs storage)"),
    ]
    bus_id = Dict(String(row.name) => Int64(row.id_bus) for row in eachrow(buses))
    installed = Symbol("Installed capacity (MW)")
    bess_rows = DataFrame([
        (
            id_ess = k,
            name = row.Storage,
            alias = ParseISP.databess[row.Storage][2],
            tech = "BESS",
            type = "SHALLOW",
            capacity = row[installed],
            id_bus = bus_id[bess_mapping[
                bess_mapping[!, :Batteries] .== row.Storage,
                Symbol("Sub-region"),
            ][1]],
            ch_eff = round(charge_properties[property_columns[k]], digits = 4) / 100,
            dch_eff = round(discharge_properties[property_columns[k]], digits = 4) / 100,
            eini = minimum_soc,
            emin = minimum_soc,
            emax = row[Symbol("Energy (MWh)")],
            pmax = row[installed],
            lmax = row[installed],
            fullout = new_reliability[8, 2] / 100,
            mttrfull = new_reliability[8, 4],
            longitude = ParseISP.databess[row.Storage][1][2],
            latitude = ParseISP.databess[row.Storage][1][1],
            n = Int64(row[Symbol("Project status")] == "Existing"),
        ) for (k, row) in enumerate(eachrow(bess_capacity))
    ])

    pump_mw_by_station = Dict(
        station => sum(pump_load_mw[unit] for unit in units) for
        (station, units) in _ISP_PHES_PLEXOS_PUMP_UNITS
    )
    function pumped_storage_row(id_ess, station, id_bus, n)
        parameters = ParseISP.PARAMETERS_BY_PUMPED_STORAGE[station]
        values = _isp2024_pumped_storage_values(
            pumped_storage_properties,
            station,
            pump_mw_by_station,
        )
        return (;
            id_ess,
            name = String(station),
            alias = parameters[8],
            tech = "PS",
            type = parameters[9],
            capacity = max(values.generation_mw, values.pump_mw),
            id_bus,
            ch_eff = values.efficiency,
            dch_eff = values.efficiency,
            eini = _PUMPED_HYDRO_STORED_ENERGY_PERCENT,
            emin = _PUMPED_HYDRO_STORED_ENERGY_PERCENT,
            emax = values.energy_mwh,
            pmax = values.generation_mw,
            lmax = values.pump_mw,
            fullout = new_reliability[15, 2] / 100,
            mttrfull = new_reliability[15, 4],
            longitude = parameters[7],
            latitude = parameters[6],
            n,
        )
    end
    pumped_storage_rows = DataFrame([
        pumped_storage_row(
            nrow(bess_rows) + k,
            row.Generator,
            Int64(row.id_bus),
            Int64(row[Symbol("Commissioning date")] < DateTime(2024, 1, 1)),
        ) for (k, row) in enumerate(eachrow(pumped_storage))
    ])
    # NOTE: Cethana is written with `active = 0`. Automatic 2024 builds replace this row with
    # the PLEXOS candidate `BOTN - Cethana - 20h`; manual builds keep it inactive.
    push!(
        pumped_storage_rows,
        pumped_storage_row(nrow(bess_rows) + nrow(pumped_storage) + 1, "Cethana", 10, 1),
    )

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
    pumped_storage_rows[end, :active] = 0

    all_ess = vcat(bess_rows, pumped_storage_rows)
    ess_rows = select(all_ess, Not(:id_ess))
    insertcols!(
        ess_rows,
        1,
        :output_order => Int.(all_ess.id_ess),
        :asset_key => String.(all_ess.name),
        :source_row => Union{Missing,Int}[missing for _ = 1:nrow(all_ess)],
    )
    ess_events = _build_isp2024_ess_commissioning_events(
        bess_rows,
        bess_capacity,
        pumped_storage_rows,
        pumped_storage,
    )
    return (rows = ess_rows, n_events = ess_events)
end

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
