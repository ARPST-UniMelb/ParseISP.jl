const _ISP26_GENERATOR_FIELDS = (
    tech = ("Technology Type", "Technology", :technology_type, :tech),
    pmax = ("Maximum capacity (MW)", :maximum_capacity_mw, :pmax),
    pmin = (
        "Minimum Stable Limit",
        "Minimum Continuous Operating Level",
        "Min Stable Level (MW)",
        :minimum_stable_level,
        :pmin,
    ),
    rup = ("Max Ramp Up (MW/min)", :max_ramp_up, :rup),
    rdw = ("Max Ramp Down (MW/min)", :max_ramp_down, :rdw),
    co2 = (
        "Scope 1 Emissions (kg/MWh)",
        "Scope 1 emissions intensity (kg/MWh as-gen)",
        :scope_1_emissions,
        :co2,
    ),
)

# NOTE: The 2026 workbook mislabels Newport (NPS) and Torrens Island B
# (TORRB1-4) as `CCGT - Steam Turbine` (Summary Mapping E127, E166:E169).
# A combined cycle uses gas-turbine exhaust to raise steam. These units burn gas
# in boilers and have no gas turbines; the 2024 workbook and 2026 maintenance
# category (O127, O166:O169) call them `Gas-powered steam turbine`.
# IASR IDs distinguish these `ST`/`GPST` units from real CCGT steam stages
# sharing the 2026 technology label.
# https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-inputs-and-assumptions-workbook.xlsm
const _ISP26_STANDALONE_GAS_STEAM_IDS = Set(("NPS", "TORRB1", "TORRB2", "TORRB3", "TORRB4"))

const _ISP26_RELIABILITY_PROPERTIES = (
    fullout = ("Full outage (% of time)", :fullout),
    partialout = ("Partial outage (% of time)", :partialout),
    derate = ("Partial Outage Derating Factor (%)", :derate),
    mttrfull = ("Full outage MTTR (hrs)", :mttrfull),
    mttrpart = ("Partial outage MTTR (hrs)", :mttrpart),
)

const ISP26_VRE_CROSSWALK = (
    (
        odp_technology = "Utility-scale solar",
        inventory_technology = "Large scale Solar PV",
        schedule_technology = :solar,
        fuel = "Solar",
        prefix = "LSPV",
    ),
    (
        odp_technology = "Wind",
        inventory_technology = "Wind",
        schedule_technology = :wind,
        fuel = "Wind",
        prefix = "WIND",
    ),
    # The shared model has one wind aggregate, so offshore outlook rows use the
    # same schedule family.
    (
        odp_technology = "Offshore wind",
        inventory_technology = nothing,
        schedule_technology = :wind,
        fuel = "Wind",
        prefix = "WIND",
    ),
)

"""Return a 2026 station's `PROPERTIES_BY_STATION` entry through the 2024 ISP spelling in
`ISP24_STATION_BY_ISP26_HYDRO_STATION`, or `nothing` when `stations` has no entry for it."""
_isp2026_generator_station_properties(
    name,
    stations::AbstractDict = PROPERTIES_BY_STATION,
) = _generator_station_properties(
    get(ISP24_STATION_BY_ISP26_HYDRO_STATION, String(name), String(name)),
    stations,
)

"""Return the 2024 ISP (category, turbine) for a 2026 station the workbook labels `Hydro`."""
function _isp2026_hydro_classification(station_name, key)
    name = String(station_name)
    entry = _isp2026_generator_station_properties(name)
    entry === nothing && throw(
        ArgumentError(
            "2026 ISP Generator `$(key)` hydro station `$(name)` has no 2024 ISP " *
            "category; add it to `PROPERTIES_BY_STATION` or `ISP24_STATION_BY_ISP26_HYDRO_STATION`.",
        ),
    )
    return entry.tech, get(HYDRO2026_TURBINE_OVERRIDES, name, entry.type)
end

_isp2026_tables(::Nothing) = DataFrame[]
_isp2026_tables(table::DataFrame) = DataFrame[table]
_isp2026_tables(tables::AbstractVector) = DataFrame[tables...]

function _isp2026_reliability_values(reliability, summary_mapping, inventory_keys)
    reliability === nothing && return Dict{String,NamedTuple}()
    summary_mapping === nothing && throw(
        ArgumentError(
            "Reliability tables require `summary_mapping`: their keys are fuel/property, not IASR ID.",
        ),
    )

    mapping_index = _isp2026_index(
        summary_mapping,
        :isp2026_generator_summary_mapping,
        ("IASR ID / DLT names", "IASR ID"),
    )
    mapping_category = _isp_column(
        summary_mapping,
        ("Forced outage rate",),
        :isp2026_generator_summary_mapping;
        required = true,
    )

    reliability_index = Dict{Tuple{String,String},Tuple{DataFrame,Int,Symbol}}()
    for (table_number, table) in enumerate(_isp2026_tables(reliability))
        source_label = Symbol("isp2026_generator_reliability_$(table_number)")
        fuel_column = _isp_column(table, ("Fuel type",), source_label; required = true)
        property_column = _isp_column(table, ("Property",), source_label; required = true)
        year_column = _isp_column(
            table,
            ("2025-26", Symbol("2025-26")),
            :isp2026_generator_reliability;
            required = true,
        )
        for row in axes(table, 1)
            fuel = _isp2026_key(table[row, fuel_column], table, row, source_label)
            property = _isp2026_key(table[row, property_column], table, row, source_label)
            key = (fuel, property)
            haskey(reliability_index, key) && throw(
                ArgumentError(
                    "Source $(source_label) repeats fuel/property `$(fuel)/$(property)` at $(_isp_source_row(reliability_index[key][1], reliability_index[key][2])) and $(_isp_source_row(table, row)).",
                ),
            )
            reliability_index[key] = (table, row, year_column)
        end
    end

    result = Dict{String,NamedTuple}()
    categories = Dict{String,NamedTuple}()
    for key in inventory_keys
        haskey(mapping_index, key) || throw(
            ArgumentError(
                "Source :isp2026_generator_summary_mapping has no IASR ID `$(key)`.",
            ),
        )
        mapping_row = mapping_index[key]
        category = _isp_optional_text(summary_mapping[mapping_row, mapping_category])
        category === missing && throw(
            ArgumentError(
                "Source :isp2026_generator_summary_mapping has no Forced outage rate for IASR ID `$(key)` at $(_isp_source_row(summary_mapping, mapping_row)).",
            ),
        )
        result[key] = get!(categories, String(category)) do
            map(_ISP26_RELIABILITY_PROPERTIES) do (property, field)
                lookup = get(reliability_index, (String(category), property), nothing)
                lookup === nothing && throw(
                    ArgumentError(
                        "No reliability row for IASR ID `$(key)`, category `$(category)`, property `$(property)`.",
                    ),
                )
                table, row, year_column = lookup
                _isp_number(
                    table[row, year_column],
                    table,
                    row,
                    :isp2026_generator_reliability,
                    field,
                )
            end
        end
    end
    return result
end

function _isp2026_is_thermal_new_entrant(asset)
    asset.source_section == :new_entrant_asset || return false
    asset.investment === true || return false
    return lowercase(String(asset.fuel)) in
           ("gas", "coal", "biomass", "diesel", "liquid fuel")
end

function _isp2026_vre_inventory_crosswalk(inventory_technology)
    index = findfirst(
        entry -> entry.inventory_technology == String(inventory_technology),
        ISP26_VRE_CROSSWALK,
    )
    index === nothing && return nothing
    return ISP26_VRE_CROSSWALK[index]
end

function _isp2026_generator_vre_partition(inventory::DataFrame, core_capacity)
    inventory_source = :isp2026_named_asset_inventory
    tech_column = _isp_column(
        inventory,
        _ISP26_GENERATOR_FIELDS.tech,
        inventory_source;
        required = true,
    )
    subregion_column =
        _isp_column(inventory, ("Sub-region",), inventory_source; required = true)
    status_column = _isp_column(inventory, ("Status",), inventory_source; required = true)
    iasr_column =
        _isp_column(inventory, _ISP26_IASR_COLUMNS, inventory_source; required = true)

    # ODP defines aggregate identities, including subregions without existing VRE.
    odp_schedule_tech = Dict(
        entry.odp_technology => entry.schedule_technology for entry in ISP26_VRE_CROSSWALK
    )
    all_buckets = Set{Tuple{String,Symbol}}()
    for table in values(core_capacity)
        for row in axes(table, 1)
            technology = _isp_optional_text(table[row, :Technology])
            technology === missing && continue
            schedule_technology = get(odp_schedule_tech, String(technology), nothing)
            schedule_technology === nothing && continue
            subregion = _isp_optional_text(table[row, :Subregion])
            subregion === missing && continue
            push!(all_buckets, (String(subregion), schedule_technology))
        end
    end

    vre_aliases = Set{String}()
    existing_capacity = Dict{Tuple{String,Symbol},Float64}()
    for row in axes(inventory, 1)
        technology = _isp_optional_text(inventory[row, tech_column])
        crosswalk =
            technology === missing ? nothing : _isp2026_vre_inventory_crosswalk(technology)
        crosswalk === nothing && continue
        key = _isp2026_key(inventory[row, iasr_column], inventory, row, inventory_source)
        subregion = _isp_optional_text(inventory[row, subregion_column])
        subregion === missing && throw(
            ArgumentError(
                "VRE generator `$(key)` at $(_isp_source_row(inventory, row)) has no `Sub-region`.",
            ),
        )
        bucket = (String(subregion), crosswalk.schedule_technology)
        # Require an aggregate destination before omitting source units,
        # preventing silent capacity loss.
        bucket in all_buckets || throw(
            ArgumentError(
                "VRE generator `$(key)` at $(_isp_source_row(inventory, row)) has no `CDP4 (ODP)` aggregate in any core_capacity scenario for subregion `$(subregion)`, technology `$(crosswalk.odp_technology)`; resolve the mapping before excluding this source row.",
            ),
        )
        push!(vre_aliases, key)
        status = _isp_optional_text(inventory[row, status_column])
        status == "Existing" || continue
        capacity_mw = _isp2026_value(
            inventory,
            row,
            _ISP26_GENERATOR_FIELDS.pmax,
            inventory_source,
            :pmax,
        )
        capacity_mw === missing && continue
        existing_capacity[bucket] = get(existing_capacity, bucket, 0.0) + capacity_mw
    end

    return (; vre_aliases, all_buckets, existing_capacity)
end

function _build_isp2026_generator_static_rows(
    inventory::DataFrame;
    emissions::Union{Nothing,DataFrame} = nothing,
    reliability = nothing,
    summary_mapping::Union{Nothing,DataFrame} = nothing,
    operation = nothing,
    fixed_opex::Union{Nothing,DataFrame} = nothing,
    variable_opex::Union{Nothing,DataFrame} = nothing,
    heat_rates::Union{Nothing,DataFrame} = nothing,
    auxiliary::Union{Nothing,DataFrame} = nothing,
    fuel_price::Union{Nothing,DataFrame} = nothing,
    ess_iasr_ids = nothing,
    identity_catalogue::DataFrame,
    min_up_down_time::Union{Nothing,AbstractDict{String,Float64}} = nothing,
    missing_fields::Union{Nothing,AbstractDict} = nothing,
    excluded_keys = nothing,
)
    inventory_source = :isp2026_named_asset_inventory
    inventory_index = _isp2026_index(inventory, inventory_source)
    inventory_keys = Set(keys(inventory_index))
    # VRE units remain in the source tables, so those rows are not orphans.
    # Row selection omits them; the normaliser appends one aggregate row per bucket.
    excluded = excluded_keys === nothing ? Set{String}() : Set(String.(excluded_keys))
    row_keys = setdiff(inventory_keys, excluded)
    identity_index = _isp2026_identity_index(
        identity_catalogue,
        row_keys,
        "2026 ISP Generator static rows",
    )

    function property_source(
        table,
        source,
        columns = nothing;
        keys = ("IASR ID",),
        required = false,
    )
        table === nothing && return nothing
        index = _isp2026_index(table, source, keys)
        column =
            columns === nothing ? nothing : _isp_column(table, columns, source; required)
        for (key, row) in index
            key in inventory_keys || throw(
                ArgumentError(
                    "Source $(source) has orphan IASR ID `$(key)` at $(_isp_source_row(table, row)); it is absent from the generation inventory.",
                ),
            )
        end
        return (; table, source, column, index)
    end
    properties = (
        cfom = property_source(
            fixed_opex,
            :isp2026_generator_fixed_opex,
            ("Fixed OPEX\n(\$/kW/year)4",),
        ),
        cvom = property_source(
            variable_opex,
            :isp2026_generator_variable_opex,
            ("Variable OPEX\n(\$/MWh sent out)1,4",),
        ),
        hrate = property_source(
            heat_rates,
            :isp2026_generator_heat_rates,
            ("Heat rate (GJ/MWh)",),
        ),
        aux = property_source(
            auxiliary,
            :isp2026_generator_auxiliary_load,
            ("Auxiliary load (% of generation)",),
        ),
        cfuel = property_source(
            fuel_price,
            :isp2026_generator_fuel_price,
            ("2025-26",);
            keys = ("Generator",),
        ),
        co2 = property_source(
            emissions,
            :isp2026_generator_emissions_intensity,
            _ISP26_GENERATOR_FIELDS.co2;
            keys = _ISP26_IASR_COLUMNS,
            required = true,
        ),
    )
    reliability_values = _isp2026_reliability_values(reliability, summary_mapping, row_keys)
    operations = map(enumerate(_isp2026_tables(operation))) do (i, table)
        source = Symbol("isp2026_generator_operation_$(i)")
        property_source(table, source; keys = _ISP26_IASR_COLUMNS)
    end
    ess_keys = ess_iasr_ids === nothing ? Set{String}() : Set(String.(ess_iasr_ids))
    unknown_ess = setdiff(ess_keys, inventory_keys)
    isempty(unknown_ess) || throw(
        ArgumentError(
            "ESS ownership has IASR IDs absent from the inventory: $(sort!(collect(unknown_ess))).",
        ),
    )

    selected_keys = sort!(collect(setdiff(row_keys, ess_keys)))
    rows = NamedTuple[]
    for (output_order, key) in enumerate(selected_keys)
        inventory_row = inventory_index[key]
        asset = identity_catalogue[identity_index[key], :]
        label = "2026 ISP Generator `$(key)`"
        reliability_value = get(reliability_values, key, nothing)
        unknown = Symbol[]

        operation_value(field) = begin
            value = missing
            for op in operations
                source_row = get(op.index, key, nothing)
                source_row === nothing && continue
                overlay = _isp2026_value(
                    op.table,
                    source_row,
                    getproperty(_ISP26_GENERATOR_FIELDS, field),
                    :isp2026_generator_operation,
                    field,
                )
                if value === missing
                    value = overlay
                elseif overlay !== missing && !isequal(value, overlay)
                    throw(
                        ArgumentError(
                            "Conflicting `$(field)` values for IASR ID at $(_isp_source_row(inventory, inventory_row)) and isp2026_generator_operation.",
                        ),
                    )
                end
            end
            return value
        end

        identity_text(field) = _isp2026_identity_text(asset, field, label)
        station_name = identity_text(:name)
        fuel = identity_text(:fuel)
        tech = identity_text(:technology)
        hydro_turbine = nothing
        if tech == "Hydro"
            tech, hydro_turbine = _isp2026_hydro_classification(station_name, key)
        end
        catalogue_capacity = _isp2026_identity_number(asset, :static_capacity_mw, label)
        commitment_time =
            min_up_down_time === nothing ? missing :
            _generator_commitment_time!(
                unknown,
                get(min_up_down_time, station_name, missing),
            )

        source_value(field) = begin
            property = getproperty(properties, field)
            (property === nothing || property.column === nothing) && return missing
            source_row = get(property.index, key, nothing)
            source_row === nothing && return missing
            table = property.table
            return _isp_number(
                table[source_row, property.column],
                table,
                source_row,
                property.source,
                field,
            )
        end
        fom_value = source_value(:cfom)
        vom_value = source_value(:cvom)
        heat_rate_value = source_value(:hrate)
        fuel_cost_value = source_value(:cfuel)
        # SRMC follows the workbook's heat-rate * fuel-cost + VOM formula.
        srmc_value =
            heat_rate_value === missing ||
            fuel_cost_value === missing ||
            vom_value === missing ? missing : heat_rate_value * fuel_cost_value + vom_value

        # `not found` reliability values follow the shared zero-before-`forate` convention.
        reliability_field(field) = _generator_value_or_default!(
            unknown,
            field,
            reliability_value === nothing ? missing : getproperty(reliability_value, field),
        )
        fullout = reliability_field(:fullout)
        partialout = reliability_field(:partialout)
        derate = reliability_field(:derate)
        mttrfull = reliability_field(:mttrfull)
        mttrpart = reliability_field(:mttrpart)
        # TODO: source native 2026 minimum-stable-level values where the summary reports `not found`.
        pmin = _generator_pmin!(
            unknown,
            fuel,
            tech,
            operation_value(:pmin),
            catalogue_capacity,
        )
        # NOTE: `Assumed sufficiently high` is a ramp that does not limit dispatch
        # (`Max Ramp Rates`, row 4); it reads as the no-limit rate for that direction only.
        # NOTE: The 2026 workbook lists OsborneGT with `Max Ramp Down (MW/min)` = 0.0
        # (Max Ramp Rates and Existing Gen Data Summary), so it takes its ramp up rate.
        # https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-inputs-and-assumptions-workbook.xlsm
        ramps = _generator_ramps(operation_value(:rup), operation_value(:rdw))
        append!(unknown, ramps.unknown)
        co2 = _generator_value_or_default!(unknown, :co2, source_value(:co2))
        compatibility =
            _generator_compatibility_values(fuel, tech, catalogue_capacity, srmc_value)
        # Hydro `type` carries the turbine, as in 2024 ISP, not a copy of `tech`.
        raw_type = hydro_turbine === nothing ? String(tech) : hydro_turbine
        physical = _generator_physical_labels(
            tech,
            raw_type;
            standalone_gas_steam = key in _ISP26_STANDALONE_GAS_STEAM_IDS,
        )
        investment = _isp2026_investment(asset, label)
        missing_fields === nothing || (missing_fields[key] = unknown)
        push!(
            rows,
            (;
                output_order,
                asset_key = key,
                name = station_name,
                alias = key,
                fuel,
                fuel_backup = sort!([
                    backup for
                    (backup, members) in GAS2026_BACKUP_FUEL_GENERATORS if key in members
                ]),
                tech = physical.tech,
                type = physical.type,
                capacity = catalogue_capacity,
                fullout,
                partialout,
                derate,
                mttrfull,
                mttrpart,
                id_bus = missing,
                pmin,
                pmax = catalogue_capacity,
                rup = ramps.rup,
                rdw = ramps.rdw,
                investment,
                compatibility.active,
                cvar = srmc_value,
                cfuel = fuel_cost_value,
                cvom = vom_value,
                fom_per_kw_year = fom_value,
                co2,
                compatibility.slope,
                hrate = heat_rate_value,
                aux = source_value(:aux),
                compatibility.pfrmax,
                compatibility.g,
                compatibility.inertia,
                compatibility.ffr,
                compatibility.pfr,
                compatibility.res2,
                compatibility.res3,
                compatibility.powerfactor,
                latitude = missing,
                longitude = missing,
                n = missing,
                compatibility.contingency,
                # Both commitment columns use the single 2024 station assumption.
                down_time = commitment_time,
                up_time = commitment_time,
                compatibility.last_state,
                compatibility.last_state_period,
                compatibility.last_state_output,
                compatibility.start_up_cost,
                compatibility.shut_down_cost,
                compatibility.start_up_time,
                compatibility.shut_down_time,
                subregion = identity_text(:subregion),
            ),
        )
    end
    if isempty(rows)
        return DataFrame(
            [
                field => (field == :subregion ? Union{Missing,String}[] : Any[]) for
                field in (_GENERATOR_NORMALIZED_COLUMNS..., :subregion)
            ];
            makeunique = false,
        )
    end
    return DataFrame(rows)
end

function normalize_isp2026_generator_rows(
    inventory::DataFrame,
    core_capacity::AbstractDict{<:Integer,<:DataFrame};
    sources = nothing,
    ess_iasr_ids = nothing,
    identity_catalogue::DataFrame,
    missing_fields::Union{Nothing,AbstractDict} = nothing,
    bus_rows = nothing,
    bus_ids = nothing,
    new_entrant_auxiliary = nothing,
)::NamedTuple
    _isp2026_validate_odp_tables(core_capacity, "core_capacity")
    vre = _isp2026_generator_vre_partition(inventory, core_capacity)
    # `sources` holds the `read_isp2026_generator_sources` tables, one per keyword.
    static = _build_isp2026_generator_static_rows(
        inventory;
        something(sources, (;))...,
        ess_iasr_ids,
        identity_catalogue,
        missing_fields,
        excluded_keys = vre.vre_aliases,
    )

    thermal_candidates = sort(
        [
            row for
            row in eachrow(identity_catalogue) if _isp2026_is_thermal_new_entrant(row)
        ];
        by = row -> String(row.asset_key),
    )
    for asset in thermal_candidates
        unknown = Symbol[]
        row = _thermal_new_entrant_generator_row(asset, nrow(static) + 1; unknown)
        missing_fields === nothing || (missing_fields[String(asset.asset_key)] = unknown)
        subregion = _isp2026_identity_text(
            asset,
            :subregion,
            "2026 ISP Generator `$(asset.asset_key)`",
        )
        row = merge(row, (; subregion))
        push!(static, row; cols = :setequal, promote = true)
    end

    # Continue the named/candidate output sequence for aggregate rows.
    for bucket in sort!(collect(vre.all_buckets))
        subregion, schedule_technology = bucket
        # There is one shared wind identity. Use the onshore crosswalk row for
        # its published ODP technology label; offshore capacity is folded into
        # this same aggregate before schedule population.
        crosswalk = only(
            filter(
                entry ->
                    entry.schedule_technology == schedule_technology &&
                    entry.inventory_technology !== nothing,
                ISP26_VRE_CROSSWALK,
            ),
        )
        name = "$(crosswalk.prefix)_$(subregion)"
        existing_mw = get(vre.existing_capacity, bucket, 0.0)
        # NOTE: Core base-year CSA utility-scale solar is 13.6 MW above the IASR
        # existing assets. That gap is not buildable capacity; its source is unidentified.
        # NOTE: aggregate rows carry no unit reliability/economic source values.
        # The shared VRE builder owns the inherited fixed zero/one/no-limit ramp
        # compatibility fields used by both ISP editions.
        # TODO: replace these inherited aggregate conventions with cited 2026
        # VRE property sources when they are published.
        # NOTE: The aggregate takes the IASR new-entrant auxiliary load of its technology,
        # because new-entrant capacity outgrows the existing units over the planning
        # horizon. Existing units have a lower value (solar 0.374%, wind 0.891%). Offshore
        # wind in this aggregate has a higher value (4%).
        # TODO: Split each aggregate into existing and new-entrant rows, so that each row
        # takes its own IASR auxiliary load. The split must place existing-unit retirements
        # inside the ODP outlook, which gives one total per subregion and technology.
        aux =
            new_entrant_auxiliary === nothing ? missing :
            _isp2026_lookup(new_entrant_auxiliary, crosswalk.inventory_technology, 2)
        row = build_vre_generator_row(
            nrow(static) + 1,
            name,
            crosswalk.fuel,
            crosswalk.odp_technology,
            existing_mw;
            aux,
        )
        row = merge(row, (; subregion))
        push!(static, row; cols = :setequal, promote = true)
    end

    rows =
        bus_rows === nothing ? static :
        _isp2026_static_generator_rows(static, bus_rows, bus_ids)
    return (; rows)
end

"""Build the 2026 Generator identity rows: every canonical source identity and every derived
projection row, with the derived row's fields where both name a key."""
function _isp2026_generator_identity_rows(
    canonical_catalogue::DataFrame,
    derived_generator_rows::DataFrame,
    bus_rows::DataFrame,
    bus_ids_preview,
)
    _require_columns(
        canonical_catalogue,
        (:asset_key, :name, :technology, :fuel, :subregion, :investment),
        "2026 canonical Generator identity catalogue",
    )
    _require_columns(
        derived_generator_rows,
        (:asset_key, :name, :tech, :type, :fuel, :investment, :id_bus),
        "2026 derived Generator projection rows",
    )
    _require_columns(
        bus_rows,
        (:name, :output_order),
        "2026 Generator identity Bus convention",
    )
    bus_by_id =
        Dict(Int(bus_ids_preview[String(row.name)]) => row for row in eachrow(bus_rows))
    canonical_rows = NamedTuple[]
    for row in eachrow(canonical_catalogue)
        _isp2026_is_storage_identity(row.technology) && continue
        subregion = row.subregion
        haskey(bus_ids_preview, subregion) || throw(
            ArgumentError(
                "2026 canonical Generator $(repr(row.asset_key)) references unknown Bus $(repr(subregion)).",
            ),
        )
        push!(
            canonical_rows,
            (
                asset_key = row.asset_key,
                name = row.name,
                tech = row.technology,
                type = row.technology,
                fuel = row.fuel,
                investment = row.investment,
                id_bus = bus_ids_preview[subregion],
            ),
        )
    end
    records_by_key = Dict{String,NamedTuple}()
    for (rows, provenance) in (
        (canonical_rows, "canonical source"),
        (eachrow(derived_generator_rows), "derived projection"),
    )
        canonical = provenance == "canonical source"
        for row in rows
            _, _, _, _, bus_order, name, asset_key = _static_sort_key(
                row,
                bus_by_id;
                asset = "2026 Generator identity ($(provenance))",
                fields = (:tech, :type, :fuel),
            )
            signature = (Int(row.investment), bus_order, name)
            previous = get(records_by_key, asset_key, nothing)
            previous === nothing ||
                previous.signature == signature ||
                throw(
                    ArgumentError(
                        "Conflicting 2026 Generator identity metadata for $(repr(asset_key)): " *
                        "$(previous.provenance) $(previous.signature) versus $(provenance) $(signature).",
                    ),
                )
            if previous === nothing || !canonical
                records_by_key[asset_key] = (;
                    signature,
                    provenance,
                    row = (;
                        asset_key,
                        name,
                        tech = String(row.tech),
                        type = String(row.type),
                        fuel = String(row.fuel),
                        investment = Bool(row.investment),
                        id_bus = Int(row.id_bus),
                    ),
                )
            end
        end
    end
    return DataFrame([record.row for record in values(records_by_key)])
end

_isp2026_is_utility_vre(name::AbstractString) =
    startswith(name, "LSPV_") || startswith(name, "WIND_")

function _isp2026_static_generator_rows(generator_rows::DataFrame, bus_rows, bus_ids)
    rows = copy(generator_rows, copycols = true)
    bus_by_name = Dict(String(row.name) => row for row in eachrow(bus_rows))
    id_bus = Int[]
    latitude = Float64[]
    longitude = Float64[]
    for row in eachrow(rows)
        name = String(row.name)
        is_utility_vre = _isp2026_is_utility_vre(name)
        value = row.subregion
        value === missing && throw(
            ArgumentError(
                "2026 ISP Generator `$(name)` has no canonical `subregion` value.",
            ),
        )
        subregion = String(value)
        haskey(bus_by_name, subregion) || throw(
            ArgumentError(
                "2026 ISP Generator `$(name)` references unknown Bus `$(subregion)`.",
            ),
        )
        bus = bus_by_name[subregion]
        push!(id_bus, Int(bus_ids[subregion]))
        # As in 2024, VRE uses Bus coordinates; named units use station
        # coordinates with a zero fallback.
        coordinate = if is_utility_vre
            (bus.latitude, bus.longitude)
        else
            station = _isp2026_generator_station_properties(name)
            station === nothing ? (0.0, 0.0) : (station.latitude, station.longitude)
        end
        push!(latitude, Float64(coordinate[1]))
        push!(longitude, Float64(coordinate[2]))
    end
    rows[!, :id_bus] = id_bus
    rows[!, :latitude] = latitude
    rows[!, :longitude] = longitude
    rows[!, :n] = map(eachrow(rows)) do row
        n = coalesce(row.n, 1)
        n isa Integer && (n > 0 || (n == 0 && row.investment === true)) || throw(
            ArgumentError(
                "2026 ISP Generator $(repr(row.asset_key)) has invalid structural n $(repr(row.n)).",
            ),
        )
        Int(n)
    end
    select!(rows, Not(:subregion))
    return rows
end

"""Return canonical-catalogue 2026 unit evidence; each existing row is one IASR-ID unit, so `n = 1` rows are verified partitions.
Candidates represent one source-sized investment archetype; curated coordinates, otherwise the catalogued station, establish sites."""
function _isp2026_generator_unit_evidence(
    rows::DataFrame,
    catalogue::DataFrame;
    missing_fields::AbstractDict = Dict{String,Vector{Symbol}}(),
    stations::AbstractDict = PROPERTIES_BY_STATION,
)
    catalogue_by_key = Dict(String(row.asset_key) => row for row in eachrow(catalogue))
    records = NamedTuple[]
    details = Dict{String,NamedTuple}()
    for row in eachrow(rows)
        key = String(row.asset_key)
        asset = get(catalogue_by_key, key, nothing)
        candidate = row.investment === true && row.n == 0
        station = asset === nothing ? String(row.name) : String(asset.name)
        properties =
            candidate ? nothing : _isp2026_generator_station_properties(station, stations)
        # Units of one catalogued IASR station share its site when no coordinates are curated.
        site = _generator_unit_site(
            2026,
            station,
            properties;
            shared = !candidate && asset !== nothing,
        )
        capacity_ref =
            asset === nothing ? "" :
            candidate ? "new_entrant_maximum_capacity:$(asset.new_capacity_source_row)" :
            "maximum_capacity:$(asset.capacity_source_row)"
        source_ref =
            asset === nothing ? "isp2026:generator:$(key)" :
            "isp2026:summary_mapping:$(asset.source_row)|$(capacity_ref)"
        _push_generator_unit_evidence!(
            records,
            details,
            row;
            site,
            investment = candidate,
            partition = row.n == 1 ? :verified : :unit_partition_unverified,
            unit_count = row.n,
            source_ref,
            unknown_parameters = get(missing_fields, key, Symbol[]),
        )
    end
    return (unit_evidence = _generator_unit_evidence_frame(records), details = details)
end
