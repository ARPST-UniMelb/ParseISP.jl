# Cethana's reliability label omits the storage-duration suffix used by Storage properties.
#! format: off
const _ISP26_ESS_NEW_RELIABILITY_KEYS = Dict(
    "BOTN - Cethana - 20h" => "BOTN - Cethana",
)
#! format: on

# Lower Tumut has no 2026 duration; derive it from the 2024 Tumut 3 energy
# (60000 MWh) and 2026 capacity.
# TODO: replace this fallback when a native 2026 Lower Tumut duration or energy source is available.
const _ISP26_LOWER_TUMUT_2024_EMAX_MWH = 60000.0

# NOTE: Storage properties footnote 2: "Tumut 3 only has 600MW of Pump Capacity
# (200MW x3 of 6 units)". The same 600 MW is the 2024 ISP Tumut 3 pump capacity.
const _ISP26_TUMUT3_PUMP_CAPACITY_MW = 600.0

# NOTE: the workbook labels Tumut 3 `Hydro`, so 2026 ISP builds it as six generators.
# As in 2024 ISP, ParseISP treats it as one pumped-hydro ESS instead.
const _ISP26_TUMUT3_STATION = "Tumut 3"

# Inventory station names whose Storage properties row is spelled differently.
const _ISP26_PHES_PROPERTY_STATIONS =
    Dict("Borumba Pumped Hydro" => "Borumba", _ISP26_TUMUT3_STATION => "Lower Tumut")

# Map 2026 pumped-hydro names to the 2024 `PARAMETERS_BY_PUMPED_STORAGE` keys that carry the ESS `type`.
#! format: off
const _ISP26_PHES_2024_TYPE_KEYS = Dict(
    "Snowy 2.0"             => "Snowy 2.0",
    "Lower Tumut"           => "Tumut 3",
    "Wivenhoe"              => "Wivenhoe",
    "Shoalhaven"            => "Shoalhaven",
    "Kidston"               => "Kidston ",
    "Borumba"               => "Borumba",
    "BOTN - Cethana - 20h"  => "Cethana",
)
#! format: on

# Static aggregate ESS rows use the Step Change first-modelled-year baseline;
# schedules carry scenario/FY values.
const ISP26_ESS_STATIC_BASELINE_SCENARIO = 2

function _read_isp2026_storage_table(
    inputs_workbook::ISP2026InputsWorkbook,
    spec::XlsxSourceSpec;
    header_labels,
    units = nothing,
    header_rows::Integer = 1,
)
    cells = read_xlsx_cells(inputs_workbook, spec)
    size(cells, 2) == length(spec.columns) || throw(
        ArgumentError(
            "Source $(spec.id) returned $(size(cells, 2)) columns; expected $(length(spec.columns)).",
        ),
    )
    size(cells, 1) > header_rows || throw(
        ArgumentError(
            "Source $(spec.id) has no data rows after $(header_rows) header row(s).",
        ),
    )
    header_label(value) = replace(_isp2026_header_text(value), r"(?:[0-9¹²³⁴⁵]+)$" => "")

    for column in axes(cells, 2)
        observed = header_label(cells[1, column])
        expected = header_label(header_labels[column])
        observed == expected || throw(
            ArgumentError(
                "Source $(spec.id) has an unexpected header in column $(column): " *
                "expected `$(header_labels[column])`, observed `$(cells[1, column])`.",
            ),
        )
    end
    if units !== nothing
        for column in axes(cells, 2)
            observed = lowercase(_isp2026_header_text(cells[2, column]))
            expected = lowercase(string(units[column]))
            observed == expected || throw(
                ArgumentError(
                    "Source $(spec.id) has an unexpected unit in column $(column): " *
                    "expected `$(units[column])`, observed `$(cells[2, column])`.",
                ),
            )
        end
    end

    return _isp2026_table_data_rows(cells, spec, header_rows)
end

"""Read `Storage properties!B4:J13`, including its header and units rows."""
function read_isp2026_battery_storage_properties(inputs_workbook::ISP2026InputsWorkbook)
    return _read_isp2026_storage_table(
        inputs_workbook,
        source_spec(:battery_storage_properties, 2026);
        header_labels = [
            "Technology",
            "Maximum power",
            "Energy capacity",
            "Charge efficiency",
            "Discharge efficiency",
            "Allowable max state of charge",
            "Allowable min state of charge",
            "Round trip efficiency",
            "Annual degradation",
        ],
        units = ["", "MW", "Hours", "%", "%", "%", "%", "%", "%"],
        header_rows = 2,
    )
end

"""Read `Storage properties!B23:E30` for existing, committed, and anticipated pumped hydro."""
function read_isp2026_existing_pumped_hydro_storage_properties(
    inputs_workbook::ISP2026InputsWorkbook,
)
    return _read_isp2026_storage_table(
        inputs_workbook,
        source_spec(:existing_pumped_hydro_storage_properties, 2026);
        header_labels = [
            "Power Station",
            "Installed capacity (MW)",
            "Storage capacity (hours)",
            "Pumping efficiency (%)",
        ],
    )
end

"""Read `Storage properties!G23:J27` for new-entrant pumped hydro."""
function read_isp2026_new_entrant_pumped_hydro_storage_properties(
    inputs_workbook::ISP2026InputsWorkbook,
)
    return _read_isp2026_storage_table(
        inputs_workbook,
        source_spec(:new_entrant_pumped_hydro_storage_properties, 2026);
        header_labels = [
            "Power Station / Technology",
            "Installed capacity (MW)",
            "Storage capacity (hours)",
            "Pumping efficiency (%)",
        ],
    )
end

function _isp2026_ess_reliability_values(
    reliability,
    source_family,
    join_key,
    technology,
    convention,
)
    defaults = (fullout = convention.fullout, mttrfull_hours = convention.mttrfull_hours)
    reliability === nothing && return defaults
    existing =
        source_family === :existing_pumped_hydro_storage_properties &&
        technology == "Pumped Hydro"
    key =
        if source_family === :battery_storage_properties &&
           startswith(join_key, "Battery storage (")
            join_key
        elseif existing
            "Hydro"
        elseif source_family === :new_entrant_pumped_hydro_storage_properties &&
               technology == "Pumped Hydro"
            get(_ISP26_ESS_NEW_RELIABILITY_KEYS, join_key, join_key)
        else
            # The reliability source has no generic compressed-air/VPP row.
            return defaults
        end
    table = existing ? reliability.outage_rates : reliability.new_entrants
    source =
        existing ? :isp2026_generator_reliability_outage_rates :
        :isp2026_generator_reliability_new_entrants
    fuel_column = _isp_column(table, ("Fuel type",), source; required = true)
    key_rows = findall(value -> _isp2026_header_text(value) == key, table[!, fuel_column])
    property_column =
        existing ? _isp_column(table, ("Property",), source; required = true) : nothing
    year_column =
        existing ? _isp_column(table, ("2025-26",), source; required = true) : nothing
    fullout, mttrfull_hours =
        map(("Full outage (% of time)", "Full outage MTTR (hrs)")) do field
            matches =
                existing ?
                filter(
                    row -> _isp2026_header_text(table[row, property_column]) == field,
                    key_rows,
                ) : key_rows
            length(matches) == 1 || throw(
                ArgumentError(
                    existing ?
                    "Source $(source) has $(length(matches)) `$(field)` rows for fuel type `$(key)`; ESS matching requires exactly one source row." :
                    "Source $(source) has $(length(matches)) reliability rows for `$(key)`; ESS matching requires exactly one source row.",
                ),
            )
            row = only(matches)
            value_column =
                existing ? year_column :
                _isp_column(table, (field,), source; required = true)
            _isp2026_storage_number(
                table[row, value_column],
                field,
                hasproperty(table, :source_row) ? table[row, :source_row] : row,
            )
        end
    return (; fullout, mttrfull_hours)
end

_isp2026_storage_number(value, field, source_row; allow_missing = false) = _finite_value(
    value,
    "2026 ISP storage $(field) at source row $(source_row)";
    allow_missing,
)

function _isp2026_storage_fraction(value, field, source_row; allow_missing = false)
    number = _isp2026_storage_number(value, field, source_row; allow_missing)
    ismissing(number) && return missing
    0.0 <= number <= 100.0 || throw(
        ArgumentError(
            "2026 ISP storage $(field) percentage must be between 0 and 100 at source row $(source_row).",
        ),
    )
    return number / 100.0
end

"""Normalize the three storage-property sections into ESS source evidence.

Percent fields become fractions and MW × hours becomes MWh. Lower Tumut uses the documented 2024 energy fallback when its 2026 duration is blank.
"""
function normalize_isp2026_ess_sources(
    battery::DataFrame,
    pumped_hydro_existing::DataFrame,
    pumped_hydro_new::DataFrame;
    reliability = nothing,
)::DataFrame
    evidence = DataFrame(
        output_order = Int[],
        source_family = Symbol[],
        source_row = Int[],
        # `join_key` is the raw source-cell text this row is looked up by within
        # its own source family: a battery technology-class label (shared by
        # every station of that class) or a named PHES station. It has no
        # relationship to a physical unit's own identity — that comes from the
        # inventory's IASR ID, resolved later in `normalize_isp2026_storage_rows`.
        join_key = String[],
        technology = String[],
        power_mw = Float64[],
        duration_hours = Union{Missing,Float64}[],
        energy_mwh = Union{Missing,Float64}[],
        charge_efficiency = Float64[],
        discharge_efficiency = Float64[],
        maximum_state_of_charge = Union{Missing,Float64}[],
        minimum_state_of_charge = Union{Missing,Float64}[],
        round_trip_efficiency = Union{Missing,Float64}[],
        annual_degradation = Union{Missing,Float64}[],
        fullout = Float64[],
        mttrfull_hours = Float64[],
    )
    convention = _ESS_REDUCED_STORAGE_CONVENTION

    for (source_family, table, name_column) in (
        (:battery_storage_properties, battery, Symbol("Technology")),
        (
            :existing_pumped_hydro_storage_properties,
            pumped_hydro_existing,
            Symbol("Power Station"),
        ),
        (
            :new_entrant_pumped_hydro_storage_properties,
            pumped_hydro_new,
            Symbol("Power Station / Technology"),
        ),
    )
        is_battery = source_family === :battery_storage_properties
        power_column = is_battery ? "Maximum power (MW)" : "Installed capacity (MW)"
        duration_column =
            is_battery ? "Energy capacity (hours)" : "Storage capacity (hours)"
        for row in eachrow(table)
            source_row = Int(row.source_row)
            join_key = _isp_optional_text(row[name_column])
            join_key === missing && throw(
                ArgumentError(
                    "Missing 2026 ISP storage $(is_battery ? "technology" : "power station") at source row $(source_row).",
                ),
            )
            power = _isp2026_storage_number(
                row[power_column],
                is_battery ? "maximum power" : "installed capacity",
                source_row,
            )
            duration = _isp2026_storage_number(
                row[duration_column],
                "duration",
                source_row;
                allow_missing = true,
            )
            if !is_battery && join_key == "Lower Tumut" && ismissing(duration)
                duration = _ISP26_LOWER_TUMUT_2024_EMAX_MWH / power
            end
            technology = is_battery ? join_key : "Pumped Hydro"
            reliability_values = _isp2026_ess_reliability_values(
                reliability,
                source_family,
                join_key,
                technology,
                convention,
            )
            if is_battery
                charge, discharge, max_soc, min_soc, round_trip, degradation = map((
                    ("Charge efficiency (%)", "charge efficiency", false),
                    ("Discharge efficiency (%)", "discharge efficiency", false),
                    ("Allowable max state of charge (%)", "maximum state of charge", false),
                    ("Allowable min state of charge (%)", "minimum state of charge", false),
                    ("Round trip efficiency (%)", "round-trip efficiency", false),
                    ("Annual degradation (%)", "annual degradation", true),
                )) do (column, label, allow_missing)
                    _isp2026_storage_fraction(
                        row[Symbol(column)],
                        label,
                        source_row;
                        allow_missing,
                    )
                end
            else
                # NOTE: the workbook publishes one pumping efficiency per pumped-hydro asset.
                # As in 2024 ISP (`PARAMETERS_BY_PUMPED_STORAGE`), it is read as round-trip and split evenly
                # into charge and discharge.
                # NOTE: The 2026 ISP PLEXOS models have a lower round-trip efficiency than the
                # workbook for all pumped hydro that they model as `Battery` objects. Borumba
                # (`QEJP - Borumba`), Phoenix, and every new 10 h, 24 h, and 48 h option (such as
                # `CNSW Pumped Hydro - 10h`) use 75% charge and 99% discharge efficiency, a 74.25%
                # round trip against the workbook's 76%. New-entrant Cethana
                # (`BOTN - Cethana - 20h`) uses 79% and 99%, a 78.21% round trip against 80%.
                # ParseISP keeps the workbook round trip. The schemes PLEXOS models as
                # `Generator` objects use a `Pump Efficiency` equal to the workbook value.
                # Listed on the docs page `2026 ISP: Known issues in AEMO inputs`.
                charge =
                    discharge = _storage_symmetric_leg_efficiency(
                        _isp2026_storage_fraction(
                            row[Symbol("Pumping efficiency (%)")],
                            "pumping efficiency",
                            source_row,
                        ),
                    )
                max_soc = min_soc = round_trip = degradation = missing
            end
            push!(
                evidence,
                (
                    output_order = 0,
                    source_family,
                    source_row,
                    join_key,
                    technology,
                    power_mw = power,
                    duration_hours = duration,
                    energy_mwh = ismissing(duration) ? missing : power * duration,
                    charge_efficiency = charge,
                    discharge_efficiency = discharge,
                    maximum_state_of_charge = max_soc,
                    minimum_state_of_charge = min_soc,
                    round_trip_efficiency = round_trip,
                    annual_degradation = degradation,
                    fullout = reliability_values.fullout,
                    mttrfull_hours = reliability_values.mttrfull_hours,
                ),
            )
        end
    end

    sort!(evidence, [:join_key, :source_family, :source_row])
    evidence.output_order .= eachindex(evidence.output_order)
    seen = Dict{String,Int}()
    for row in eachrow(evidence)
        haskey(seen, row.join_key) && throw(
            ArgumentError(
                "Duplicate 2026 ISP storage identity `$(row.join_key)` at source rows " *
                "$(seen[row.join_key]) and $(row.source_row).",
            ),
        )
        seen[row.join_key] = row.source_row
        ismissing(row.duration_hours) && throw(
            ArgumentError(
                "Missing storage duration for 2026 ISP storage asset `$(row.join_key)` " *
                "at source row $(row.source_row).",
            ),
        )
    end
    return evidence
end

function _isp2026_core_scheme_energy_mwh(
    core_capacity,
    core_energy,
    subregion::AbstractString,
    duration_hours::Real,
    power_mw::Real,
)
    category = _ISP26_UTILITY_STORAGE_CATEGORIES[storage_depth(duration_hours)]
    fy_column = Symbol(first(_ISP26_FY_2026_2050))
    function lookup(table, candidates, source_label)
        selected = select_isp2026_odp(table)
        category_column = _isp_column(selected, candidates, source_label; required = true)
        rows = selected[
            (String.(selected.Subregion) .== String(subregion)) .& (String.(
                selected[!, category_column],
            ) .== category),
            :,
        ]
        return nrow(rows) == 1 ? rows[1, fy_column] : nothing
    end
    power_value =
        lookup(core_capacity, ("storage category",), :core_storage_capacity_outlook)
    energy_value = lookup(core_energy, ("Technology",), :core_storage_energy_outlook)
    (power_value === nothing || energy_value === nothing) && return nothing
    (power_value === missing || energy_value === missing) && return nothing
    isapprox(Float64(power_value), Float64(power_mw); atol = _MW_MWH_TOLERANCE) ||
        return nothing
    return Float64(energy_value) * 1000.0
end

"""Collapse PHES power owners only when the scheme owns the complete named Core baseline bucket.
Sum member power, count Core scheme energy once; without that ownership proof retain member projections."""
function _isp2026_aggregate_named_phes_rows(
    rows::DataFrame,
    properties_by_station::AbstractDict;
    bus_ids,
    core_storage_capacity,
    core_storage_energy,
)::DataFrame
    isempty(rows) && return rows
    subregion_by_id = Dict(Int(id) => String(name) for (name, id) in bus_ids)
    phes_members = Dict(
        String(first(group).name) => group for
        group in groupby(rows, [:tech, :name]; sort = false) if
        String(first(group).tech) == "PS"
    )
    result = DataFrame[]
    processed = Set{String}()
    for row_index in axes(rows, 1)
        row = rows[row_index, :]
        is_phes = String(row.tech) == "PS"
        owner_key = is_phes ? String(row.name) : String(row.asset_key)
        owner_key in processed && continue
        push!(processed, owner_key)
        member_rows =
            is_phes ? DataFrame(phes_members[owner_key]) : rows[row_index:row_index, :]
        # Tumut 3 is absent from the Core storage outlook, so it is collapsed from its
        # Storage properties row (`Lower Tumut`) and the footnoted pump capacity.
        if is_phes && owner_key == _ISP26_TUMUT3_STATION
            properties = properties_by_station[_ISP26_PHES_PROPERTY_STATIONS[owner_key]]
            power_mw = properties.power_mw
            load_mw = _ISP26_TUMUT3_PUMP_CAPACITY_MW
            energy_mwh = properties.energy_mwh
        elseif !is_phes || nrow(member_rows) == 1
            push!(result, member_rows)
            continue
        else
            properties = get(properties_by_station, owner_key, nothing)
            if properties === nothing
                push!(result, member_rows)
                continue
            end
            power_mw = sum(Float64.(member_rows.capacity))
            subregion = get(subregion_by_id, Int(first(member_rows).id_bus), nothing)
            subregion === nothing && throw(
                ArgumentError(
                    "2026 ISP PHES scheme `$(owner_key)` references an unknown Bus ID.",
                ),
            )
            core_energy = _isp2026_core_scheme_energy_mwh(
                core_storage_capacity,
                core_storage_energy,
                subregion,
                Float64(properties.duration_hours),
                power_mw,
            )
            if core_energy === nothing
                push!(result, member_rows)
                continue
            end
            load_mw = sum(Float64.(member_rows.lmax))
            energy_mwh = core_energy
        end
        member = member_rows[1:1, :]
        member[1, :asset_key] = owner_key
        member[1, :name] = owner_key
        member[1, :alias] = owner_key
        member[1, :capacity] = power_mw
        member[1, :pmax] = power_mw
        member[1, :lmax] = load_mw
        member[1, :emax] = energy_mwh
        # A scheme's members share one IASR status, so the scheme keeps their unit count.
        member[1, :n] = only(unique(member_rows.n))
        push!(result, member)
    end
    return vcat(result...; cols = :setequal)
end

function normalize_isp2026_storage_rows(
    inventory,
    evidence,
    bus_rows,
    bus_ids,
    ;
    pump_load_mw::AbstractDict{String,Float64},
    identity_catalogue::DataFrame,
    core_storage_capacity::DataFrame,
    core_storage_energy::DataFrame,
)
    battery_by_technology = Dict(
        String(row.join_key) => row for
        row in eachrow(evidence) if row.source_family === :battery_storage_properties
    )
    phes_by_station = Dict(
        String(row.join_key) => row for
        row in eachrow(evidence) if row.source_family in (
            :existing_pumped_hydro_storage_properties,
            :new_entrant_pumped_hydro_storage_properties,
        )
    )
    bus_by_name = Dict(String(row.name) => row for row in eachrow(bus_rows))
    key_column = _isp_column(
        inventory,
        _ISP26_IASR_COLUMNS,
        :isp2026_named_asset_inventory;
        required = true,
    )
    identity_index = _isp2026_identity_index(
        identity_catalogue,
        Set(String.(inventory[!, key_column])),
        "2026 ISP ESS output identities",
    )
    rows = NamedTuple[]
    for (output_order, inventory_row) in enumerate(eachrow(inventory))
        asset_key = String(inventory_row[key_column])
        asset = identity_catalogue[identity_index[asset_key], :]
        label = "2026 ISP ESS `$(asset_key)`"
        technology = _isp2026_identity_text(asset, :technology, label)
        is_battery = startswith(technology, "Battery storage")
        is_phes = occursin("Pumped Hydro", technology)
        (is_battery || is_phes) || continue

        station = _isp2026_identity_text(asset, :name, label)
        subregion = _isp2026_identity_text(asset, :subregion, label)
        haskey(bus_by_name, subregion) || throw(
            ArgumentError(
                "2026 ISP ESS `$(station)` references unknown Bus `$(subregion)`.",
            ),
        )
        bus = bus_by_name[subregion]
        properties = if is_battery
            get(battery_by_technology, technology, nothing)
        else
            get(phes_by_station, get(_ISP26_PHES_PROPERTY_STATIONS, station, station), nothing)
        end
        properties === nothing && throw(
            ArgumentError(
                "2026 ISP ESS `$(station)` has no storage-properties identity for `$(technology)`.",
            ),
        )

        power = _isp2026_identity_number(asset, :installed_capacity_mw, label)
        energy = _isp2026_identity_number(asset, :storage_capacity_mwh, label)
        power === missing && (power = properties.power_mw)
        power === missing &&
            throw(ArgumentError("2026 ISP ESS `$(station)` has no storage power."))
        energy === missing && (energy = properties.energy_mwh)
        energy === missing &&
            throw(ArgumentError("2026 ISP ESS `$(station)` has no storage energy."))

        class =
            is_battery ? _ESS_CLASS_CONVENTIONS.battery :
            _ESS_CLASS_CONVENTIONS.pumped_hydro
        ess_type =
            is_battery ? uppercase(string(storage_depth(energy / power))) :
            (
                haskey(_ISP26_PHES_2024_TYPE_KEYS, properties.join_key) ?
                String(
                    PARAMETERS_BY_PUMPED_STORAGE[_ISP26_PHES_2024_TYPE_KEYS[properties.join_key]][9],
                ) : "DEEP"
            )
        minimum_soc = is_battery ? something(properties.minimum_state_of_charge, 0.0) : 0.0
        # Asset role is section identity, not property-source provenance: every row
        # built here comes from the named/fixed Existing Gen Data Summary inventory.
        investment = _isp2026_investment(asset, label)
        # NOTE: The IASR gives each scheme one installed capacity and no pump capacity
        # except Tumut 3, so each member unit in `_ISP_PHES_PLEXOS_PUMP_UNITS` pumps at its
        # PLEXOS `Pump Load`. The IASR gives no pump load for Kidston (PLEXOS 325 MW against
        # 250 MW generation), Wivenhoe (480 MW against 570 MW), and Shoalhaven (240 MW against
        # 247 MW). The 250 MW of Kidston in `Storage properties!C28` is its installed capacity,
        # not a pump load. The sources disagree for Snowy 2.0 (`Network capability!K16` allows
        # up to 2,200 MW pumping load after HumeLink, PLEXOS 6 x 333 MW). PLEXOS models
        # Borumba, Phoenix and new-entrant Cethana as `Battery` objects whose one `Max Power`
        # sets both charge and discharge, so they and every other unlisted member pump at
        # generation capacity.
        # Listed on the docs page `2026 ISP: Known issues in AEMO inputs`.
        load = is_phes ? get(pump_load_mw, asset_key, Float64(power)) : power
        fields = _storage_ess_row_fields(
            asset_key,
            properties,
            power,
            load,
            energy,
            bus,
            Int(bus_ids[subregion]);
            name = station,
            tech = is_battery ? "BESS" : "PS",
            type = ess_type,
            class,
            investment,
            minimum_soc = Float64(minimum_soc),
        )
        push!(rows, merge((; output_order), fields))
    end
    unmatched = setdiff(keys(pump_load_mw), (String(row.asset_key) for row in rows))
    isempty(unmatched) || throw(
        ArgumentError(
            "2026 ISP PLEXOS pump-load units $(sort(collect(unmatched))) match no IASR unit.",
        ),
    )
    named_rows = DataFrame(rows)
    named_rows.n[in.(
        named_rows.asset_key,
        Ref(_isp2026_future_asset_keys(identity_catalogue)),
    )] .= 0
    result = _isp2026_aggregate_named_phes_rows(
        named_rows,
        phes_by_station;
        bus_ids,
        core_storage_capacity,
        core_storage_energy,
    )
    bus_order = Dict(
        Int(bus_ids[String(bus.name)]) => Int(bus.output_order) for
        bus in eachrow(bus_rows)
    )
    perm = sortperm(
        collect(eachrow(result));
        by = row -> (row.tech, bus_order[Int(row.id_bus)], row.name, row.asset_key),
    )
    result = result[perm, :]
    result.output_order = collect(1:nrow(result))
    _validate_identity_rows(result, _ESS_NORMALIZED_COLUMNS, "2026 ISP ESS rows")
    return result
end

function _isp2026_new_entrant_bess_keys(static_ess::DataFrame, trajectories::DataFrame)
    trajectory_keys = Set(String.(trajectories.asset_key))
    return Set(
        String(row.alias) for row in eachrow(static_ess) if
        String(row.tech) == "BESS" && String(row.alias) in trajectory_keys
    )
end
