_isp2026_demand_static_rows() = build_demand_identity_rows(
    getfield.(_isp2026_ordered_buses(), :name);
    voll_per_mwh = _ISP26_DEMAND_VOLL_PER_MWH,
)

_isp2026_ordered_buses() = sort(collect(ISP26_BUS_CONVENTION); by = row -> row.output_order)

"""Build normalized 2026 ISP Bus rows from `ISP26_BUS_CONVENTION`."""
function _isp2026_static_bus_rows()
    rows = _empty_bus_rows()
    for row in _isp2026_ordered_buses()
        push!(
            rows,
            (
                output_order = row.output_order,
                name = row.name,
                alias = row.alias,
                active = row.active,
                latitude = row.latitude,
                longitude = row.longitude,
                id_area = row.id_area,
                source_row = missing,
            ),
        )
    end
    return rows
end

"""Read the 2026 inputs and assumptions workbook in one open. The result is what every
`read_isp2026_*` inputs-workbook reader takes."""
read_isp2026_inputs_workbook(path::AbstractString; tables::Symbol = :used) =
    ISP2026InputsWorkbook(
        _read_edition_workbook(2026, path, _ISP26_INPUTS_WORKBOOK; tables),
    )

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
        ensure_core_outlook_auxiliary(root, 2026)
        core_outlooks = _read_core_outlooks(root, 2026)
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

"""Validate a 2026 ISP static-build request and resolve its input root."""

function _validate_isp2026_static_request(
    input_root::AbstractString,
    scenarios::AbstractVector{<:Integer},
    development_path::AbstractString,
)
    # TODO: Support alternative 2026 ISP Core development paths and buildouts.
    development_path == _ISP26_ODP || throw(
        ArgumentError(
            "2026 ISP static preparation requires the literal development path " *
            "$(repr(_ISP26_ODP)); got $(repr(development_path)).",
        ),
    )
    isempty(scenarios) && throw(ArgumentError("scenarios must not be empty."))
    foreach(isp2026_scenario_label, scenarios)

    root = abspath(normpath(input_root))
    isdir(root) || throw(ArgumentError("2026 ISP input root does not exist: $(root)."))
    return root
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

_isp2026_is_storage_identity(technology) = begin
    text = String(technology)
    startswith(text, "Battery storage") || occursin("Pumped Hydro", text)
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

function _isp2026_static_core_capacity(source_tables::AbstractDict)
    tables = Dict(
        Int(scenario_id) => select_isp2026_odp(source) for
        (scenario_id, source) in source_tables
    )
    keys_by_scenario = [
        Set((String(row.Subregion), String(row.Technology)) for row in eachrow(table))
        for table in values(tables)
    ]
    all(
        keys_by_scenario[index] == keys_by_scenario[1] for
        index in eachindex(keys_by_scenario)
    ) || throw(
        ArgumentError(
            "2026 ISP core ODP tables do not share one (Subregion, Technology) identity set.",
        ),
    )
    return tables
end

function _isp2026_static_bus_for_subregion(bus_ids, subregion)
    key = String(subregion)
    haskey(bus_ids, key) ||
        throw(ArgumentError("2026 ISP static asset references missing Bus `$(key)`."))
    return Int(bus_ids[key])
end

_isp2026_is_utility_vre(name::AbstractString) =
    startswith(name, "LSPV_") || startswith(name, "WIND_")

"""Return Core `Large-scale storage` MW per `(scenario, financial_year_start, REZ)`."""
function _isp2026_core_rez_storage(core_rez_capacity::AbstractDict, scenarios)
    result = Dict{Tuple{Int,Int,String},Float64}()
    for scenario in scenarios
        table = select_isp2026_odp(core_rez_capacity[scenario])
        table = table[String.(table.Technology) .== "Large-scale storage", :]
        for column in _core_outlook_fy_columns(table, "Core REZ storage outlook")
            fy = parse(Int, first(split(String(column), "-")))
            for row in axes(table, 1)
                result[(Int(scenario), fy, String(table[row, :REZ]))] = _core_outlook_mw(
                    table[row, column],
                    table,
                    row,
                    "Core REZ storage outlook",
                    :capacity_mw,
                )
            end
        end
    end
    return result
end

"""Return named storage MW per `(scenario, financial_year_start, REZ)` for the `named` assets
with a REZ in `rez_by_key`, from each asset's own Core residual contribution."""
function _isp2026_named_rez_storage(
    core_capacity,
    core_energy,
    bus_rows,
    named::DataFrame,
    events,
    rez_by_key::AbstractDict;
    seasonal_ratings,
    member_retirement_records,
)
    result = Dict{Tuple{Int,Int,String},Float64}()
    for index in axes(named, 1)
        rez = get(rez_by_key, String(named.asset_key[index]), nothing)
        rez === nothing && continue
        for row in eachrow(
            build_isp2026_utility_storage_residuals(
                core_capacity,
                core_energy,
                bus_rows,
                named[index:index, :],
                events;
                seasonal_ratings,
                member_retirement_records,
            ),
        )
            row.subregion == named.subregion[index] &&
            row.depth == named.core_accounting_depth[index] || continue
            key = (
                Int(row.scenario),
                parse(Int, first(split(String(row.financial_year), "-"))),
                rez,
            )
            result[key] = get(result, key, 0.0) + Float64(row.named_power)
        end
    end
    return result
end

"""Return the Generator `rows` other than the REZ-resolution `pieces` rows."""
_isp2026_without_rez_pieces(rows::DataFrame, ::Nothing) = rows
_isp2026_without_rez_pieces(rows::DataFrame, pieces::DataFrame) =
    rows[.!in.(String.(rows.asset_key), Ref(Set(String.(pieces.asset_key)))), :]

"""Replace each utility-VRE aggregate row with its REZ-resolution `pieces` rows plus the aggregate
itself as the subregion remainder. Each piece copies its aggregate's bus and fixed fields; a station
takes its catalogue name and IASR MW as static `capacity`/`pmax`, and REZ and remainder rows take
zero, so the static MW of each group equals its aggregate's."""
function _isp2026_rez_vre_generator_rows(
    aggregates::DataFrame,
    pieces::DataFrame,
    catalogue::DataFrame,
)::DataFrame
    unknown = setdiff(Set(pieces.aggregate), Set(String.(aggregates.asset_key)))
    isempty(unknown) || throw(
        ArgumentError("2026 utility-VRE pieces reference unknown aggregates $(unknown)."),
    )
    names = Dict(String(row.asset_key) => String(row.name) for row in eachrow(catalogue))
    rows = similar(aggregates, 0)
    for aggregate in eachrow(aggregates)
        key = String(aggregate.asset_key)
        members = pieces[pieces.aggregate .== key, :]
        station_mw = sum(members.capacity_mw; init = 0.0)
        abs(station_mw - Float64(aggregate.pmax)) <= _MW_MWH_TOLERANCE || throw(
            ArgumentError(
                "2026 utility-VRE stations of `$(key)` total $(station_mw) MW, but the " *
                "aggregate has $(aggregate.pmax) MW.",
            ),
        )
        values = NamedTuple(aggregate)
        for piece in eachrow(members)
            push!(
                rows,
                merge(
                    values,
                    (
                        asset_key = piece.asset_key,
                        name = piece.kind == :station ? names[piece.asset_key] :
                               piece.asset_key,
                        alias = piece.asset_key,
                        capacity = piece.capacity_mw,
                        pmax = piece.capacity_mw,
                    ),
                ),
            )
        end
        push!(rows, merge(values, (capacity = 0.0, pmax = 0.0)))
    end
    return rows
end

"""Build 2026 Generator rows from canonical identities plus retained ODP VRE aggregates."""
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

"""Core capacity outlook technology whose MW the 2026 ISP rooftop PV traces follow."""
const ISP26_ROOFTOP_PV_CORE_TECHNOLOGY = "Rooftop and other small-scale solar"

# Static RTPV capacity is scenario-independent, so it takes the first Core financial year
# of Accelerated Transition, the scenario with the most rooftop PV over the horizon.
const _ISP26_RTPV_STATIC_SCENARIO = 3
const _ISP26_RTPV_STATIC_FINANCIAL_YEAR = 2025

function _isp2026_static_rooftop_capacity(capacity)
    return rooftop_pv_static_capacity(
        rooftop_pv_capacity_targets(capacity, ISP26_ROOFTOP_PV_CORE_TECHNOLOGY),
        _ISP26_RTPV_STATIC_SCENARIO,
        _ISP26_RTPV_STATIC_FINANCIAL_YEAR,
    )
end

function _isp2026_static_rooftop_rows(bus_rows, bus_ids, capacity_mw)
    buses = [
        (
            name = String(bus.name),
            id_bus = _isp2026_static_bus_for_subregion(bus_ids, String(bus.name)),
            latitude = Float64(bus.latitude),
            longitude = Float64(bus.longitude),
        ) for bus in eachrow(sort(bus_rows, :output_order))
    ]
    return build_rooftop_generator_rows(buses, capacity_mw)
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

function _isp2026_core_scheme_energy_mwh(
    core_capacity,
    core_energy,
    subregion::AbstractString,
    duration_hours::Real,
    power_mw::Real,
)
    capacity = select_isp2026_odp(core_capacity)
    energy = select_isp2026_odp(core_energy)
    capacity_category = _isp_column(
        capacity,
        ("storage category",),
        :core_storage_capacity_outlook;
        required = true,
    )
    energy_category =
        _isp_column(energy, ("Technology",), :core_storage_energy_outlook; required = true)
    category = _ISP26_UTILITY_STORAGE_CATEGORIES[storage_depth(duration_hours)]
    capacity_rows = capacity[
        (String.(capacity.Subregion) .== String(subregion)) .& (String.(
            capacity[!, capacity_category],
        ) .== category),
        :,
    ]
    energy_rows = energy[
        (String.(energy.Subregion) .== String(subregion)) .& (String.(
            energy[!, energy_category],
        ) .== category),
        :,
    ]
    nrow(capacity_rows) == 1 && nrow(energy_rows) == 1 || return nothing
    financial_year = first(_ISP26_FY_2026_2050)
    power_value = capacity_rows[1, Symbol(financial_year)]
    energy_value = energy_rows[1, Symbol(financial_year)]
    power_value === missing && return nothing
    energy_value === missing && return nothing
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

"""Normalise named ESS from canonical identities and source-backed storage properties."""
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
        identity_row = identity_index[asset_key]
        technology = _isp2026_identity_text(
            identity_catalogue,
            identity_row,
            :technology,
            "2026 ISP ESS `$(asset_key)`",
        )
        is_battery = startswith(technology, "Battery storage")
        is_phes = occursin("Pumped Hydro", technology)
        (is_battery || is_phes) || continue

        station = _isp2026_identity_text(
            identity_catalogue,
            identity_row,
            :name,
            "2026 ISP ESS `$(asset_key)`",
        )
        subregion = _isp2026_identity_text(
            identity_catalogue,
            identity_row,
            :subregion,
            "2026 ISP ESS `$(asset_key)`",
        )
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

        power =
            identity_catalogue[identity_row, :installed_capacity_mw] !== missing ?
            _isp2026_identity_number(
                identity_catalogue,
                identity_row,
                :installed_capacity_mw,
                "2026 ISP ESS `$(asset_key)`",
            ) : missing
        energy =
            identity_catalogue[identity_row, :storage_capacity_mwh] !== missing ?
            _isp2026_identity_number(
                identity_catalogue,
                identity_row,
                :storage_capacity_mwh,
                "2026 ISP ESS `$(asset_key)`",
            ) : missing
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
        investment = identity_catalogue[identity_row, :investment]
        investment isa Bool || throw(
            ArgumentError(
                "2026 ISP ESS `$(asset_key)` has non-Boolean canonical " *
                "investment value $(repr(investment)).",
            ),
        )
        # NOTE: The IASR gives each scheme one installed capacity and no pump capacity
        # except Tumut 3, so each member unit in `_ISP_PHES_PLEXOS_PUMP_UNITS` pumps at its
        # PLEXOS `Pump Load`. The sources disagree for Kidston (IASR `Storage properties!C28`
        # 250 MW, PLEXOS 2 x 162.5 MW) and Snowy 2.0 (`Network capability!K16` allows up to
        # 2,200 MW pumping load after HumeLink, PLEXOS 6 x 333 MW). For Wivenhoe (PLEXOS
        # 480 MW against 570 MW generation) and Shoalhaven (240 MW against 247 MW) the IASR
        # is silent. PLEXOS models Borumba, Phoenix and new-entrant Cethana as `Battery`
        # objects whose one `Max Power` sets both charge and discharge, so they and every
        # other unlisted member pump at generation capacity.
        # Listed on the docs page `2026 ISP: Known issues in AEMO inputs`.
        load = is_phes ? get(pump_load_mw, asset_key, Float64(power)) : power
        fields = _storage_ess_row_fields(
            asset_key,
            properties,
            power,
            load,
            energy,
            bus,
            _isp2026_static_bus_for_subregion(bus_ids, subregion);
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

"""Read, reconcile, and validate 2026 ISP sources into the shared static-input bundles."""
function _isp2026_prepare_static_tables(
    root::AbstractString,
    static_sources;
    scenarios::AbstractVector{<:Integer},
    static_id_registry::StaticIDRegistry,
    cascade_hydro_inflow::Bool,
    spatial_resolution::Symbol = :subregion,
)
    inputs_workbook = static_sources.workbooks.inputs
    bus_rows = mark_reference_buses!(_isp2026_static_bus_rows(), inputs_workbook, 2026)
    bus_ids_preview = bus_output_ids(bus_rows, static_id_registry)
    demand_rows = _isp2026_demand_static_rows()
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
    core_capacity = _isp2026_static_core_capacity(static_sources.core_capacity)
    core_dispatchable_built = Dict(
        Int(scenario) => select_isp2026_odp(
            read_isp2026_core_dispatchable_built_outlook(
                static_sources.workbooks.core[scenario],
            ),
        ) for scenario in keys(core_capacity)
    )
    core_dispatchable_retired = Dict(
        Int(scenario) => select_isp2026_odp(
            read_isp2026_core_dispatchable_retired_outlook(
                static_sources.workbooks.core[scenario],
            ),
        ) for scenario in keys(core_capacity)
    )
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
    rooftop_rows = _isp2026_static_rooftop_rows(
        bus_rows,
        bus_ids_preview,
        _isp2026_static_rooftop_capacity(
            static_sources.core_capacity[_ISP26_RTPV_STATIC_SCENARIO],
        ),
    )
    _isp2026_hydro_storage_emax!(
        base_generators,
        _isp_model_path(root, 2026, ISP26_ESS_STATIC_BASELINE_SCENARIO);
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
        financial_year_start_year(first(_isp_schedule_bounds(Val(2026))));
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

    line_capability = read_isp2026_network_capability(inputs_workbook)
    line_inputs = normalize_isp2026_line_inputs(
        line_capability,
        read_isp2026_transmission_reliability(inputs_workbook),
    )
    line_counts =
        read_line_circuit_counts(inputs_workbook, 2026, _ISP26_LINE_KEYS_BY_FLOW_PATH)
    assign_line_circuit_counts!(line_inputs.rows, line_counts.counts)
    augmentation_options = normalize_isp2026_line_augmentation_options(
        read_isp2026_flow_path_augmentation_options(inputs_workbook),
    )
    line_investments = build_isp2026_line_augmentation_mapping(augmentation_options)
    # Dated committed/anticipated baseline revisions, committed builds, and ODP buildout
    # events for the augmentation Lines above feed the effective-capacity resolver.
    committed_projects = read_isp2026_network_capability_committed_projects(inputs_workbook)
    line_capacity_revisions = vcat(
        normalize_line_capacity_revisions(
            read_isp2026_network_capability_uplift(inputs_workbook),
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
        edition = 2026,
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
            _isp_model_path(root, 2026, ISP26_ESS_STATIC_BASELINE_SCENARIO),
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
    utility_storage_residuals = build_isp2026_utility_storage_residuals(
        Dict(s => static_sources.core_storage_capacity[s] for s in scenarios),
        Dict(s => static_sources.core_storage_energy[s] for s in scenarios),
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
                Dict(s => static_sources.core_storage_capacity[s] for s in scenarios),
                Dict(s => static_sources.core_storage_energy[s] for s in scenarios),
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
        financial_year_start_year(first(_isp_schedule_bounds(Val(2026)))),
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
            thermal_integerisation = static_tables.generator.integerisation,
            storage_reconstruction = static_tables.storage.new_entrant_storage_reconstruction,
        ),
        edition_inputs = (; root),
        context = (edition = 2026, static_id_registry = registry),
        supplemental = (
            gas = static_tables.gas,
            network = static_tables.network,
            generator = static_tables.generator,
            storage = static_tables.storage,
        ),
    )
end

_isp_scenario_labels(::Val{2026}) = Dict(s.id => s.label for s in ISP26_SCENARIOS)
_isp_build_assets(::Val{2026}) = (_ISP_BUILD_ASSETS..., :Gas, :Electrolyser)
_isp_static_fields(::Val{2026}) = fieldnames(ParseISPtimeStatic)
# NOTE: AEMO publishes the regional EVVPP and ICL traces for POE10 and POE50 only, so POE90
# has no Demand_load, Demand_icl, or EVVPP profile.
const _ISP26_POE10_POE50_TABLES =
    (:dem_load, :dem_icl, :evvpp_load, :evvpp_energy, :evvpp_lmax)
function _isp_request_tables(::Val{2026}, tables, poes)
    :dem_load_modelling in tables &&
        90 in poes &&
        @warn(
            "2026 ISP EVVPP is not supported for POE90: AEMO publishes no POE90 regional " *
            "EVVPP or ICL traces, so POE90 writes only Demand_load_modelling_poe90_sched."
        )
    return any(in((10, 50)), poes) ? collect(tables) :
           setdiff(tables, _ISP26_POE10_POE50_TABLES)
end
_isp_poe_tables(::Val{2026}, poe, tables) =
    poe in (10, 50) ? collect(tables) : setdiff(tables, (:dem_load, :dem_icl, :evvpp_load))
_isp_development_path(::Val{2026}) = _ISP26_ODP
# FY 2026-27 to 2049-50, after the base year and through the Core and PLEXOS horizon.
_isp_schedule_bounds(::Val{2026}) = (DateTime(2026, 7, 1), DateTime(2050, 7, 1))

"""Validate shared static contracts and the 2026 ESS alias identities."""
function validate_isp2026_static(ts::ParseISPtimeStatic)::Nothing
    validate_static_outputs(ts)
    allunique(ts.ess.alias) || throw(ArgumentError("2026 ISP ESS aliases are not unique."))
    return nothing
end
_validate_isp_static(::Val{2026}, ts::ParseISPtimeStatic) = validate_isp2026_static(ts)

function prepare_isp_build(::Val{2026}, request::NamedTuple, windows::AbstractVector)
    root = abspath(normpath(request.downloadpath))
    full = !isempty(windows)
    years = full ? sort!(unique(vcat([w.calendar_years for w in windows]...))) : Int[]
    financial_years =
        full ? sort!(unique(vcat([w.financial_year_starts for w in windows]...))) : Int[]
    if full
        mkpath(root)
        request.download_from_AEMO &&
            download_isp2026_assets(outdir = root, data_root = root, include_traces = false)
        prepare_isp2026_inputs(
            root;
            manifest = _isp_selected_source_manifest(ISP26_SOURCE_MANIFEST, request),
            add_trace_formats = request.add_trace_formats,
            remove_trace_formats = request.remove_trace_formats,
            download_from_AEMO = request.download_from_AEMO,
            reference_years = _isp_reftrace_extraction_years(2026, root, years, request),
            include_published_wind = _isp2026_published_wind_needed(root, years, request),
        )
    end
    _validate_isp2026_static_request(root, request.scenarios, request.development_path)
    ensure_core_outlook_auxiliary(root, 2026; save_csv = request.save_auxiliary_csv)
    core_outlooks = _read_core_outlooks(root, 2026)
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
        2026,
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
    seasonal = _prepare_isp_timeslice_schedules(
        root,
        2026,
        request,
        windows,
        static_tables.network,
        _ISP26_BUS_NEM_REGION,
    ) do calendar, schedule_start, schedule_end, boundaries
        generator_pmax_events = _empty_identity_events(Float64)
        if :gen_pmax in request.effective_tables
            named_events = build_isp2026_generator_seasonal_pmax_events(
                standard_generators,
                named_inventory,
                static_sources.named_seasonal_ratings,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
            )
            candidate_events = _thermal_candidate_seasonal_pmax_events(
                static_tables.generator.rows,
                candidates,
                technology_seasonal,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
                boundaries,
            )
            generator_pmax_events =
                _combine_identity_rows(named_events, candidate_events)
        end
        storage_pmax_events = _empty_identity_events(Float64)
        if :ess_pmax in request.effective_tables
            member_events = _member_seasonal_pmax_events(
                static_tables.storage.rows,
                static_tables.storage.seasonal_members,
                prepared.histories.generator_seasonal_ratings,
                ess_records,
                calendar,
                request.scenarios,
                schedule_start,
                schedule_end,
                boundaries,
            )
            stock_events = _storage_stock_seasonal_pmax_events(
                static_tables.storage.new_entrant_storage_trajectories,
                technology_seasonal,
                _ISP26_ESS_NEW_RELIABILITY_KEYS,
                _ISP26_BUS_NEM_REGION,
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
    dsp = nothing
    evvpp_selected = any(in(_ISP26_POE10_POE50_TABLES), request.effective_tables)
    ev_sources =
        :der_pred in request.effective_tables || evvpp_selected ?
        _isp2026_read_ev_inputs(root, inputs_workbook) : nothing
    ev = :der_pred in request.effective_tables ? ev_sources : nothing
    if :der_pred in request.effective_tables
        availability = normalize_isp2026_dsp_availability(read_isp2026_dsp(inputs_workbook))
        labels = getfield.(source_spec(:dsp_assumptions, 2026).columns, :name)[5:end]
        dsp = (
            availability = availability,
            dates = dsp_dates(
                sort(unique(availability.region)),
                labels,
                _isp2026_dsp_winter_labels(labels),
            ),
        )
    end
    hydro =
        any(f -> f in request.effective_tables, (:gen_inflow, :ess_inflow)) ?
        read_isp2026_hydro_inflow_sources(
            root,
            request.scenarios;
            tstep = request.tstep,
            net_negative_hydro_inflow = get(request, :net_negative_hydro_inflow, true),
            cascade_hydro_inflow = get(request, :cascade_hydro_inflow, true),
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
        utility = select(
            static_tables.storage.new_entrant_storage_trajectories,
            :output_order,
            :asset_key,
            :scenario,
            :date,
            :pmax,
            :lmax,
            :emax,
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
            core_outlooks,
            named_capacity,
            retirements,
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
            offshore_limits = _isp_offshore_build_limits(root, 2026, request.scenarios),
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

"""Return the REZ-resolution utility-VRE `pieces` with their `id_gen`, or `nothing` without them."""
_isp2026_bind_vre_pieces(::Nothing, generator_ids) = nothing
_isp2026_bind_vre_pieces(pieces::DataFrame, generator_ids) =
    transform(pieces, :asset_key => ByRow(key -> Int(generator_ids[key])) => :id_gen)

function bind_isp_projection_inputs(
    ::Val{2026},
    prepared::NamedTuple,
    ts::ParseISPtimeStatic,
    artifacts::NamedTuple,
)
    edition_inputs = prepared.edition_inputs
    _isp2026_hydro_require_complete_groups(ts)
    demand_ids, subregions = demand_schedule_ids(ts)
    dsp =
        edition_inputs.dsp === nothing ? nothing :
        merge(
            edition_inputs.dsp,
            (
                allocations = reference_bus_allocations(ts.bus),
                der_ids = dsp_der_ids(ts, prepared.static_tables.der.dsp_rows),
            ),
        )
    ev =
        edition_inputs.ev === nothing ? nothing :
        _isp2026_bind_ev_inputs(edition_inputs.ev, ts)
    evvpp =
        edition_inputs.ev_sources === nothing ? nothing :
        _isp2026_bind_evvpp_inputs(edition_inputs.ev_sources, ts)
    evvpp_ids = evvpp === nothing ? nothing : evvpp.evvpp_ids
    bound = merge(
        edition_inputs,
        (;
            schedule_static = ts,
            demand_ids,
            subregions,
            dsp,
            ev,
            evvpp,
            evvpp_ids,
            icl_ids = demand_ids[in(Set(ts.dem.id_dem[ts.dem.icl])).(demand_ids.id_dem), :],
            rooftop_ids = rooftop_schedule_ids(ts, subregions),
            vre_pieces = _isp2026_bind_vre_pieces(
                prepared.static_tables.generator.rez_pieces,
                artifacts.generator_ids,
            ),
            ess_capability_events = _isp2026_ess_capability_events(
                edition_inputs.ess_records,
                transform(ts.ess, :id_ess => :output_order),
                edition_inputs.named_capacity,
            ),
            hydro = edition_inputs.hydro === nothing ? nothing :
                    _isp2026_bind_hydro_inflow_inputs(edition_inputs.hydro, ts),
        ),
    )
    return merge(prepared, (; ts, artifacts, edition_inputs = bound))
end

function prepare_isp_window_inputs(
    ::Val{2026},
    prepared::NamedTuple,
    window::NamedTuple,
    request::NamedTuple,
    reference_year::Integer,
)
    edition_inputs = prepared.edition_inputs
    inputs = edition_inputs.seasonal[reference_year]
    pmax =
        :Generator in request.assets ?
        _window_generator_events(
            inputs.generator_pmax_events,
            edition_inputs.schedule_static.gen,
            prepared.artifacts.generator_ids,
            window.dstart,
            window.dend,
            :pmax,
        ) : _empty_identity_events(Float64)
    line =
        :Line in request.assets ?
        build_line_capacity_schedule_events(
            collect(keys(prepared.artifacts.line_ids)),
            request.scenarios,
            window.dstart,
            window.dend,
            inputs.line_resolver,
        ) : _empty_line_capacity_events()
    gen_events = prepared.histories.generator_events
    generator = (
        n_events = :Generator in request.assets ?
                   project_event_scope(
            gen_events,
            window,
            prepared.histories.generator_initial_n,
        ) : _empty_identity_events(),
        pmax_events = pmax,
        capacity_events = _empty_identity_events(Float64),
    )
    trajectories = _empty_ess_trajectory_rows()
    capacity_keys = Set{String}()
    seasonal = _empty_identity_events(Float64)
    if :ESS in request.assets
        ess_trajectories = edition_inputs.ess_trajectories
        capacity_keys = ess_trajectories.capacity_keys
        full_trajectories = ess_trajectories.trajectories
        trajectories = seed_ess_trajectory_window_starts(
            slice_ess_trajectories(full_trajectories, window.dstart, window.dend),
            full_trajectories,
            edition_inputs.schedule_static.ess,
            request.scenarios,
            window.dstart;
            asset_keys = capacity_keys,
        )
        seasonal = project_event_scope(inputs.storage_pmax_events, window, 0.0)
    end
    storage = (
        pmax_events = seasonal,
        capacity_events = _empty_identity_events(Float64),
        n_events = _empty_identity_events(),
        trajectories = trajectories,
        capacity_trajectories = filter(row -> row.asset_key in capacity_keys, trajectories),
        lifecycle = (
            events = prepared.histories.ess_events,
            capability_events = edition_inputs.ess_capability_events,
        ),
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
    # 2026 ISP inflow follows the reference year, so `prepare_isp_weather` builds it.
    hydro = (
        generator = schema_to_dataframe(MOD_GEN_INFLOW),
        storage = schema_to_dataframe(MOD_ESS_INFLOW),
    )
    return (; line, generator, storage, dsp, ev = edition_inputs.ev, hydro)
end

"""Build one window's Generator and ESS inflow for `reference_year`, or `nothing` when no
inflow table is selected."""
function _isp2026_weather_hydro(edition_inputs, request, reference_year, window)
    generator_selected = :gen_inflow in request.effective_tables
    storage_selected = :ess_inflow in request.effective_tables
    generator_selected || storage_selected || return nothing
    return (
        generator = generator_selected ?
                    build_isp2026_generator_hydro_inflow(
            window.problem,
            edition_inputs.schedule_static,
            edition_inputs.hydro;
            reference_year,
        ) : nothing,
        storage = storage_selected ?
                  build_isp2026_ess_hydro_inflow(
            window.problem,
            edition_inputs.schedule_static,
            edition_inputs.hydro;
            reference_year,
        ) : nothing,
    )
end

function prepare_isp_weather(
    ::Val{2026},
    prepared::NamedTuple,
    request::NamedTuple,
    reference_year::Integer,
    window::NamedTuple,
    poe::Integer,
)
    edition_inputs = prepared.edition_inputs
    demand = DataFrame()
    rooftop = DataFrame()
    generator_selected =
        poe == first(request.effective_poes) && :Generator in request.assets
    demand_selected = any(in((:dem_load, :dem_load_modelling)), request.effective_tables)
    rooftop_selected = generator_selected && :gen_pmax in request.effective_tables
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
    tables = _isp_poe_tables(Val(2026), poe, request.effective_tables)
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
            !(:gen_pmax in request.effective_tables) ? edition_inputs.static_sources :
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
        utility =
            :gen_pmax in request.effective_tables ?
            load_isp2026_utility_vre_schedule_inputs(
                edition_inputs.root,
                prepared.ts,
                request.scenarios;
                reference_year,
                target_years = window.calendar_years,
                vre_sources = vre_sources,
                financial_year_starts = window.financial_year_starts,
                offshore_limits = edition_inputs.offshore_limits,
            ) :
            _isp2026_capacity_only_vre_inputs(vre_sources, prepared.ts, request.scenarios)
    end
    return (
        enabled = request.write_traces,
        capacity_enabled = generator_selected,
        demand_profile = components.demand,
        demand_modelling_profile = demand,
        evvpp_profile = components.evvpp,
        icl_profile = components.icl,
        evvpp_lmax,
        rooftop_profiles = rooftop,
        rooftop_capacity = generator_selected ?
                           rooftop_pv_capacity_targets(
            edition_inputs.core_outlooks.capacity,
            ISP26_ROOFTOP_PV_CORE_TECHNOLOGY,
        ) : DataFrame(),
        utility_vre = utility,
        hydro = poe == first(request.effective_poes) ?
                _isp2026_weather_hydro(edition_inputs, request, reference_year, window) :
                nothing,
    )
end

function _isp2026_capacity_only_vre_inputs(vre_sources, ts, scenarios)
    aggregate_ids = _isp2026_utility_vre_aggregate_ids(ts)
    core_capacity = Dict(
        scenario =>
            _isp2026_select_utility_vre_odp(vre_sources.core_capacity[scenario]) for
        scenario in scenarios
    )
    _, subregion_targets, buckets = _utility_vre_subregion_targets(
        core_capacity,
        _utility_vre_aggregate_keys(aggregate_ids),
    )
    inventory = _isp2026_vre_inventory_context(
        _isp2026_static_canonical_inventory(vre_sources.inventory),
        _isp2026_vre_rez_identity(
            vre_sources.rez_identity;
            aliases = _ISP26_REZ_SPLIT_PARENTS,
            alias_subregions = _ISP26_REZ_SPLIT_SUBREGIONS,
        ),
        buckets,
    )
    existing_assets = _empty_utility_vre_existing_assets()
    for row in inventory.inventory_rows
        push!(
            existing_assets,
            (
                row.asset_key,
                row.subregion,
                row.rez,
                row.technology,
                coalesce(row.capacity_mw, 0.0),
                row.asset_key,
                row.source_row,
            ),
        )
    end
    return (; aggregate_ids, existing_assets, subregion_targets)
end
