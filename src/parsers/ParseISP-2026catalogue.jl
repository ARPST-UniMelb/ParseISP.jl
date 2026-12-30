const _ISP26_IASR_COLUMNS = ("IASR ID", "IASR ID / DLT names", :iasr_id)
const _ISP26_GENERATOR_FUTURE_STATUSES =
    Set(["Committed", "Anticipated", "Additional policy-supported project"])

_isp2026_future_asset_keys(catalogue::DataFrame) = Set(
    String(row.asset_key) for
    row in eachrow(catalogue) if row.source_section == :named_asset &&
        !ismissing(row.status) &&
        row.status in _ISP26_GENERATOR_FUTURE_STATUSES
)

function _isp2026_key(value, table, row, source_label)
    key = _isp_optional_text(value)
    key === missing && throw(
        ArgumentError(
            "Source $(source_label) has a missing IASR ID at $(_isp_source_row(table, row)).",
        ),
    )
    return String(key)
end

function _isp2026_value(table, row, candidates, source_label, field)
    column = _isp_column(table, candidates, source_label)
    column === nothing && return missing
    return _isp_number(table[row, column], table, row, source_label, field)
end

function _isp2026_index(table, source_label, candidates = _ISP26_IASR_COLUMNS)
    key_column = _isp_column(table, candidates, source_label; required = true)
    index = Dict{String,Int}()
    for row in axes(table, 1)
        key = _isp2026_key(table[row, key_column], table, row, source_label)
        haskey(index, key) && throw(
            ArgumentError(
                "Source $(source_label) repeats IASR ID `$(key)` at $(_isp_source_row(table, index[key])) and $(_isp_source_row(table, row)).",
            ),
        )
        index[key] = row
    end
    return index
end

function _isp2026_identity_index(catalogue::DataFrame, required_keys, label)
    _require_columns(
        catalogue,
        (:asset_key, :name, :fuel, :technology, :subregion, :asset_role, :investment),
        label,
    )
    index = _isp2026_index(
        catalogue,
        :isp2026_summary_mapping_catalogue,
        (:asset_key, "IASR ID", "IASR ID / DLT names"),
    )
    missing_keys = setdiff(required_keys, Set(Base.keys(index)))
    isempty(missing_keys) || throw(
        ArgumentError(
            "$(label) is missing canonical asset identities: $(sort!(collect(missing_keys))).",
        ),
    )
    return index
end

function _isp2026_identity_text(asset, field, label)
    value = _isp_optional_text(asset[field])
    value === missing && throw(ArgumentError("$(label) has no canonical `$(field)` value."))
    return value
end

_isp2026_identity_number(asset, field, label) =
    _finite_value(asset[field], "$(label) canonical `$(field)`"; allow_missing = true)

function _isp2026_investment(asset, label)
    value = asset.investment
    value isa Bool || throw(
        ArgumentError(
            "$(label) has non-Boolean canonical investment value $(repr(value)).",
        ),
    )
    return value
end

function normalize_isp2026_asset_catalogue(
    named::DataFrame,
    candidates::DataFrame,
    rez::DataFrame,
)
    for (table, section) in ((named, :named_asset), (candidates, :new_entrant_asset))
        all(==(section), table.source_section) || throw(
            ArgumentError(
                "Summary Mapping $(section) input contains a different source section.",
            ),
        )
    end
    catalogue = vcat(named, candidates; cols = :setequal)
    catalogue[!, Symbol("IASR ID")] = copy(catalogue[!, Symbol("IASR ID / DLT names")])
    catalogue = _isp2026_static_canonical_inventory(catalogue)
    _isp2026_index(catalogue, :isp2026_summary_mapping)
    catalogue.output_order = collect(1:nrow(catalogue))
    for (field, column) in (
        :asset_key => "IASR ID",
        :name => "Power Station",
        :technology => "Technology Type",
        :fuel => "Fuel type",
        :region => "Region",
        :subregion => "Sub-region",
        :rez_location => "REZ Location",
        :rez_id => "REZ ID",
        :status => "Status",
        :regional_build_cost_zone => "Regional build cost zone",
    )
        catalogue[!, field] = [_isp_optional_text(value) for value in catalogue[!, column]]
    end
    regions = Dict(bus.name => bus.nem_region for bus in ISP26_BUS_CONVENTION)
    rez_ids = union(Set(String.(rez.ID)), Set(keys(_ISP26_REZ_SPLIT_PARENTS)))
    # Summary Mapping publishes these regional non-REZ candidates outside the REZ table.
    non_rez = Dict(
        "N0" => ("NSW", "New South Wales Non-REZ"),
        "V0" => ("VIC", "Victorian Non-REZ"),
    )
    for row in eachrow(catalogue)
        context = "Summary Mapping IASR ID $(repr(row.asset_key)) at source row $(row.source_row)"
        for field in (:name, :technology, :fuel, :region, :subregion, :status)
            ismissing(row[field]) && throw(ArgumentError("$(context) has no $(field)."))
        end
        get(regions, row.subregion, nothing) == row.region || throw(
            ArgumentError(
                "$(context) has invalid region/subregion $(repr(row.region))/$(repr(row.subregion)).",
            ),
        )
        statuses =
            row.source_section == :new_entrant_asset ? ("New Entrant",) :
            ("Existing", "Committed", "Anticipated", "Additional policy-supported project")
        row.status in statuses || throw(
            ArgumentError(
                "$(context) has unexpected $(row.source_section) status $(repr(row.status)).",
            ),
        )
        if !ismissing(row.rez_id) && row.rez_id != "Not Applicable"
            if haskey(non_rez, row.rez_id)
                isequal((row.region, row.rez_location), non_rez[row.rez_id]) || throw(
                    ArgumentError(
                        "$(context) has conflicting non-REZ identity $(repr(row.rez_id)).",
                    ),
                )
            elseif !(row.rez_id in rez_ids)
                throw(ArgumentError("$(context) has unknown REZ ID $(repr(row.rez_id))."))
            end
        end
    end
    catalogue.asset_role = [
        section == :new_entrant_asset ? :optimisable : :exogenous for
        section in catalogue.source_section
    ]
    catalogue.investment = catalogue.asset_role .== :optimisable
    return catalogue
end

"""Read the canonical generation/storage catalogue, excluding the separate CER/electrolyser sections."""
function build_isp2026_asset_catalogue(
    inputs_workbook::ISP2026InputsWorkbook;
    named = read_isp2026_summary_mapping_section(
        inputs_workbook,
        :summary_mapping_named_assets,
    ),
)
    return normalize_isp2026_asset_catalogue(
        named,
        read_isp2026_summary_mapping_section(
            inputs_workbook,
            :summary_mapping_new_entrant_assets,
        ),
        read_isp2026_renewable_energy_zones(inputs_workbook),
    )
end

function _isp2026_static_reconcile_capacity(inventory, capacity)
    result = copy(capacity, copycols = true)
    key_column = _isp_column(
        result,
        _ISP26_IASR_COLUMNS,
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    inventory_key_column = _isp_column(
        inventory,
        _ISP26_IASR_COLUMNS,
        :isp2026_named_asset_inventory;
        required = true,
    )
    inventory_keys = Set(String.(inventory[!, inventory_key_column]))
    for row in axes(result, 1)
        key = _isp_optional_text(result[row, key_column])
        key === missing && continue
        String(key) in inventory_keys && continue

        # NOTE: Maximum capacity row 599 (`QEJP - Borumba`, station `_`) is
        # Summary Mapping row 595 (`Borumba Pumped Hydro`, Anticipated).
        if String(key) == "QEJP - Borumba" && "Borumba Pumped Hydro" in inventory_keys
            result[row, key_column] = "Borumba Pumped Hydro"
            continue
        end
        throw(
            ArgumentError(
                "Source isp2026_generator_maximum_capacity has orphan IASR ID `$(key)` at $(_isp_source_row(result, row)); no accepted inventory identity matches it.",
            ),
        )
    end
    return result
end

"""Use installed MW for Existing/Additional assets; use the seasonal envelope for
Committed/Anticipated assets."""
function _isp2026_core_accounting_capacity(status, installed, envelope)
    installed isa Real && isfinite(installed) && installed >= 0 || throw(
        ArgumentError("Named asset has invalid installed capacity $(repr(installed))."),
    )
    envelope isa Real && isfinite(envelope) && envelope >= 0 ||
        throw(ArgumentError("Named asset has invalid seasonal envelope $(repr(envelope))."))
    status in ("Existing", "Additional policy-supported project") &&
        return Float64(installed)
    status in ("Committed", "Anticipated") && return Float64(envelope)
    throw(
        ArgumentError(
            "Unsupported named-asset status for Core accounting: $(repr(status)).",
        ),
    )
end

function enrich_isp2026_named_capacity(catalogue::DataFrame, capacity::DataFrame)
    named = filter(:source_section => ==(:named_asset), catalogue)
    named_index = _isp2026_index(named, :isp2026_summary_mapping)
    capacity_index = _isp2026_index(capacity, :isp2026_generator_maximum_capacity)
    for (key, row) in named_index
        haskey(capacity_index, key) || throw(
            ArgumentError(
                "Summary Mapping IASR ID $(repr(key)) at source row $(named.source_row[row]) has no Maximum capacity row.",
            ),
        )
    end
    result = copy(catalogue)
    for field in (
        :capacity_source_row,
        :source_installed_capacity_mw,
        :seasonal_max_capacity_mw,
        :seasonal_source_row,
        :static_capacity_mw,
        :seasonal_envelope_mw,
        :core_accounting_capacity_mw,
        :installed_capacity_mw,
        :storage_capacity_mwh,
        :commissioning_date,
    )
        type = field == :capacity_source_row ? Union{Missing,Int} : Any
        result[!, field] = Vector{type}(missing, nrow(result))
    end
    for (index, row) in enumerate(eachrow(result))
        row.source_section == :named_asset || continue
        source_index = capacity_index[row.asset_key]
        result[index, :capacity_source_row] = capacity.source_row[source_index]
        result[index, :source_installed_capacity_mw] =
            capacity[source_index, :source_installed_capacity_mw]
        for field in (
            :seasonal_max_capacity_mw,
            :seasonal_source_row,
            :static_capacity_mw,
            :seasonal_envelope_mw,
        )
            result[index, field] = capacity[source_index, field]
        end
        result[index, :core_accounting_capacity_mw] = _isp2026_core_accounting_capacity(
            row.status,
            capacity[source_index, :source_installed_capacity_mw],
            capacity[source_index, :seasonal_envelope_mw],
        )
        result[index, :commissioning_date] = capacity[source_index, "Commissioning date"]
        for (field, column) in (
            (:installed_capacity_mw, "Installed capacity (MW)"),
            (:storage_capacity_mwh, "Storage Capacity (MWh)"),
        )
            value = _isp_number(
                capacity[source_index, column],
                capacity,
                source_index,
                :isp2026_generator_maximum_capacity,
                field,
            )
            if ismissing(value)
                field == :installed_capacity_mw && throw(
                    ArgumentError(
                        "Maximum capacity IASR ID $(repr(row.asset_key)) at source row $(result.capacity_source_row[index]) has no installed MW.",
                    ),
                )
            elseif value < 0
                throw(
                    ArgumentError(
                        "Maximum capacity IASR ID $(repr(row.asset_key)) at source row $(result.capacity_source_row[index]) has negative $(field).",
                    ),
                )
            end
            result[index, field] = value
        end
    end
    return result
end

function _isp2026_candidate_property_source(table, key_column, source_label)
    table === nothing && return nothing
    index = Dict{String,Vector{Int}}()
    # Workbook lookups ignore case; repeated keys remain visible to the uniqueness check.
    for row in axes(table, 1)
        key = table[row, key_column]
        ismissing(key) && continue
        push!(get!(index, lowercase(strip(String(key))), Int[]), row)
    end
    return (; table, index, source_label)
end

function _isp2026_candidate_property_row(lookup, key, asset)
    context = "Summary Mapping candidate $(repr(asset.asset_key)) at source row $(asset.source_row)"
    key isa AbstractString && !isempty(strip(key)) || throw(
        ArgumentError(
            "$(context) has no valid $(lookup.source_label) mapping key: $(repr(key)).",
        ),
    )
    matches = get(lookup.index, lowercase(strip(String(key))), Int[])
    length(matches) == 1 || throw(
        ArgumentError(
            "$(context) maps $(repr(key)) to $(length(matches)) $(lookup.source_label) rows: $(lookup.table.source_row[matches]).",
        ),
    )
    return lookup.table[only(matches), :]
end

function enrich_isp2026_candidate_properties(
    catalogue::DataFrame,
    capacity::DataFrame,
    emissions::DataFrame,
    reliability::DataFrame,
    storage::DataFrame;
    new_entrant_data_summary::Union{Nothing,DataFrame} = nothing,
    new_gpg_minimum_stable_level::Union{Nothing,DataFrame} = nothing,
    new_generator_max_ramp_rates::Union{Nothing,DataFrame} = nothing,
)
    result = copy(catalogue)
    lookups = (
        capacity = _isp2026_candidate_property_source(
            capacity,
            "Technology Type",
            :new_entrant_maximum_capacity,
        ),
        emissions = _isp2026_candidate_property_source(
            emissions,
            "Technology",
            :new_entrant_emissions_intensity,
        ),
        reliability = _isp2026_candidate_property_source(
            reliability,
            "Fuel type",
            :generator_reliability_new_entrants,
        ),
        data_summary = _isp2026_candidate_property_source(
            new_entrant_data_summary,
            "IASR ID",
            :new_entrant_data_summary,
        ),
        minimum = _isp2026_candidate_property_source(
            new_gpg_minimum_stable_level,
            "Technology",
            :new_gpg_minimum_stable_level,
        ),
        ramps = _isp2026_candidate_property_source(
            new_generator_max_ramp_rates,
            "Technology",
            :new_generator_max_ramp_rates,
        ),
        storage = _isp2026_candidate_property_source(
            storage,
            :join_key,
            :storage_properties,
        ),
    )
    number(lookup, row, column, field) =
        _isp_number(row[column], lookup.table, row.source_row, lookup.source_label, field)
    named_phes_keys =
        isempty(storage) ? Set{String}() :
        Set(
            lowercase(strip(String(row.join_key))) for row in eachrow(storage) if
            row.source_family === :new_entrant_pumped_hydro_storage_properties
        )
    fields = (
        :unit_size_mw,
        :plant_size_mw,
        :new_capacity_source_row,
        :emissions_kg_per_mwh,
        :fullout,
        :partialout,
        :derate,
        :mttrfull,
        :mttrpart,
        :storage_source_row,
        :storage_source_family,
        :duration_hours,
        :charge_efficiency,
        :discharge_efficiency,
        :maximum_state_of_charge,
        :minimum_state_of_charge,
        :round_trip_efficiency,
        :annual_degradation,
        :new_entrant_maximum_capacity_mw,
        :new_entrant_fom,
        :new_entrant_vom,
        :new_entrant_heat_rate,
        :new_entrant_auxiliary_load,
        :new_entrant_fuel_cost,
        :new_entrant_emissions_kg_per_mwh,
        :new_entrant_srmc,
        :technical_life_years,
        :new_entrant_pmin,
        :new_entrant_rup,
        :new_entrant_rdw,
    )
    for field in fields
        result[!, field] = Any[missing for _ in axes(result, 1)]
    end
    for (index, asset) in enumerate(eachrow(catalogue))
        asset.source_section == :new_entrant_asset || continue
        capacity_row =
            _isp2026_candidate_property_row(lookups.capacity, asset.technology, asset)
        unit, units, plant = (
            capacity_row["Unit size (MW)"],
            capacity_row["Number of units"],
            capacity_row["Total plant size (MW)"],
        )
        unit isa Real &&
        isfinite(unit) &&
        unit > 0 &&
        units isa Integer &&
        units > 0 &&
        plant isa Real &&
        isfinite(plant) &&
        isapprox(unit * units, plant; atol = _MW_MWH_TOLERANCE) || throw(
            ArgumentError(
                "Candidate $(repr(asset.asset_key)) has inconsistent unit/plant sizes at Maximum capacity source row $(capacity_row.source_row).",
            ),
        )
        result[index, :unit_size_mw] = Float64(unit)
        result[index, :plant_size_mw] = Float64(plant)
        result[index, :new_capacity_source_row] = capacity_row.source_row

        if new_entrant_data_summary !== nothing
            summary_row = _isp2026_candidate_property_row(
                lookups.data_summary,
                asset.asset_key,
                asset,
            )
            for (field, column) in (
                (:new_entrant_maximum_capacity_mw, "Maximum capacity (MW)"),
                (:new_entrant_fom, "FOM (\$/kW/annum)"),
                (:new_entrant_vom, "VOM \n(\$/MWh sent-out)"),
                (:new_entrant_heat_rate, "Heat rate\n(GJ/MWh HHV s.o.)"),
                (:new_entrant_auxiliary_load, "Auxiliary load (% of nameplate capacity)"),
                (:new_entrant_fuel_cost, "Fuel cost (\$/GJ)1"),
                (:new_entrant_emissions_kg_per_mwh, "Scope 1 Emissions (kg/MWh)"),
                (:new_entrant_srmc, "SRMC (\$/MWh)"),
            )
                result[index, field] =
                    number(lookups.data_summary, summary_row, column, field)
            end
            technical_life_column = Symbol("Technical life (years)")
            if hasproperty(summary_row, technical_life_column)
                result[index, :technical_life_years] = number(
                    lookups.data_summary,
                    summary_row,
                    technical_life_column,
                    :technical_life_years,
                )
            end
        end

        emission =
            _isp2026_candidate_property_row(lookups.emissions, asset.technology, asset)
        result[index, :emissions_kg_per_mwh] =
            emission["Scope 1 emissions intensity (kg/MWh as-gen)"]
        for (field, mapping, column) in (
            (:fullout, "Forced outage rate", "Full outage (% of time)"),
            (:partialout, "Partial outage (% of time)", "Partial outage (% of time)"),
            (:derate, "Partial outage (% of time)", "Partial Outage Derating Factor (%)"),
            (:mttrfull, "Mean time to repair", "Full outage MTTR (hrs)"),
            (:mttrpart, "Partial outage", "Partial outage MTTR (hrs)"),
        )
            property =
                _isp2026_candidate_property_row(lookups.reliability, asset[mapping], asset)
            result[index, field] = property[column]
        end
        if new_gpg_minimum_stable_level !== nothing
            property =
                _isp2026_candidate_property_row(lookups.minimum, asset.technology, asset)
            fraction = number(
                lookups.minimum,
                property,
                "Min Stable Level (% of nameplate)",
                :new_entrant_pmin,
            )
            result[index, :new_entrant_pmin] = fraction * Float64(unit)
        end
        if new_generator_max_ramp_rates !== nothing
            property =
                _isp2026_candidate_property_row(lookups.ramps, asset.technology, asset)
            for (field, column) in (
                (:new_entrant_rup, "Max Ramp Up (MW/min)"),
                (:new_entrant_rdw, "Max Ramp Down (MW/min)"),
            )
                result[index, field] = number(lookups.ramps, property, column, field)
            end
        end
        technology = lowercase(asset.technology)
        if startswith(technology, "battery storage") ||
           startswith(technology, "pumped hydro") ||
           technology == "distributed resources batteries"
            storage_key = asset.technology
            if startswith(technology, "pumped hydro") &&
               lowercase(strip(String(asset.asset_key))) in named_phes_keys
                storage_key = asset.asset_key
            end
            property = _isp2026_candidate_property_row(lookups.storage, storage_key, asset)
            result[index, :storage_source_row] = property.source_row
            result[index, :storage_source_family] = property.source_family
            for field in (
                :duration_hours,
                :charge_efficiency,
                :discharge_efficiency,
                :maximum_state_of_charge,
                :minimum_state_of_charge,
                :round_trip_efficiency,
                :annual_degradation,
            )
                result[index, field] = property[field]
            end
        end
    end
    return result
end

"""Return named thermal IASR ID => installed MW from the 2026 PLEXOS models, for each unit
they model as one PLEXOS unit."""
function _isp2026_thermal_unit_capacity(root::AbstractString, catalogue::DataFrame)
    thermal = Set(
        String(row.asset_key) for
        row in eachrow(catalogue) if row.source_section == :named_asset &&
            _generator_fuel_key(row.fuel) in _GENERATOR_THERMAL_FUELS
    )
    # NOTE: The 2026 PLEXOS models date no thermal `Max Capacity` change, so no scenario
    # reads capacity events.
    plexos = _isp_generator_unit_capacity(
        root,
        ISP26(),
        thermal,
        Int[],
        _isp_schedule_bounds(ISP26())...,
    )
    # NOTE: Dubbo GT is the one thermal unit whose PLEXOS installed MW differs from the IASR:
    # `Maximum capacity!G651` gives 57 MW, and the 2026 PLEXOS models give `Max Capacity`
    # 180 MW and `Units` 1 from 2025-07-01, as its `Seasonal ratings` reach 180 MW from
    # FY2032-33 and the Core outlook counts it. LONSDALE, PTSTAN1_1, and PTSTAN1_2 are 18
    # PLEXOS engines each whose rounded `Max Capacity` sums to 20.196 and 28.296 MW, against
    # the IASR's 20.2 and 28.3 MW, so they keep the IASR value.
    return Dict(name => mw for (name, mw) in plexos.static if plexos.unit_count[name] == 1)
end

"""Build the asset catalogue with named-asset capacity, and the normalized capacity it used."""
function _isp2026_named_capacity_catalogue(
    inputs_workbook::ISP2026InputsWorkbook;
    named = read_isp2026_summary_mapping_section(
        inputs_workbook,
        :summary_mapping_named_assets,
    ),
    raw_capacity = read_isp2026_generator_maximum_capacity(inputs_workbook),
    model_root = nothing,
)
    catalogue = build_isp2026_asset_catalogue(inputs_workbook; named)
    canonical_capacity = _isp2026_static_reconcile_capacity(catalogue, raw_capacity)
    seasonal = read_isp2026_generator_seasonal_ratings(inputs_workbook)
    capacity = normalize_isp2026_generator_maximum_capacity_source(
        canonical_capacity,
        seasonal,
        canonical_capacity;
        unit_capacity = model_root === nothing ? Dict{String,Float64}() :
                        _isp2026_thermal_unit_capacity(model_root, catalogue),
    )
    return (
        catalogue = enrich_isp2026_named_capacity(catalogue, capacity),
        named_capacity = capacity,
        named_seasonal_ratings = seasonal,
    )
end

build_isp2026_asset_properties(inputs_workbook::ISP2026InputsWorkbook) =
    build_isp2026_asset_properties(
        inputs_workbook,
        _isp2026_named_capacity_catalogue(inputs_workbook).catalogue,
    )

function build_isp2026_asset_properties(
    inputs_workbook::ISP2026InputsWorkbook,
    catalogue::DataFrame;
    storage = normalize_isp2026_ess_sources(
        read_isp2026_battery_storage_properties(inputs_workbook),
        read_isp2026_existing_pumped_hydro_storage_properties(inputs_workbook),
        read_isp2026_new_entrant_pumped_hydro_storage_properties(inputs_workbook),
    ),
    new_reliability = read_isp2026_generator_reliability_new_entrants(inputs_workbook),
)
    return enrich_isp2026_candidate_properties(
        catalogue,
        read_isp2026_new_entrant_maximum_capacity(inputs_workbook),
        read_isp2026_new_entrant_emissions_intensity(inputs_workbook),
        new_reliability,
        storage,
        new_entrant_data_summary = build_isp2026_new_entrant_economics(inputs_workbook),
        new_gpg_minimum_stable_level = read_isp2026_new_gpg_minimum_stable_level(
            inputs_workbook,
        ),
        new_generator_max_ramp_rates = read_isp2026_new_generator_max_ramp_rates(
            inputs_workbook,
        ),
    )
end
