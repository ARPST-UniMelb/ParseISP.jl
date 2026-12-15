const _ISP24_UTILITY_STORAGE_CATEGORIES =
    (shallow = "Shallow storage", medium = "Medium storage", deep = "Deep storage")

"""Reconstruct 2024 duration stocks with the explicit BESS4/BESS8 convention in the ambiguous Progressive Change pools."""
function build_isp2024_new_entrant_storage_reconstruction(residuals, candidates; options)
    ambiguous =
        row ->
            row.scenario == 1 &&
            row.subregion in ("NNSW", "CQ") &&
            row.depth == :medium &&
            row.family == "PHES" &&
            row.duration_hours == 8.0
    restricted = filter(row -> !ambiguous(row), options)
    approximated_pools = Set(
        (
            Int(row.scenario),
            String(row.financial_year),
            String(row.subregion),
            Symbol(row.depth),
        ) for row in eachrow(options) if ambiguous(row) && row.cap_mw > 0
    )
    result = build_new_entrant_storage_reconstruction(
        residuals,
        candidates;
        options = restricted,
    )
    for row in eachrow(result)
        key = (
            Int(row.scenario),
            String(row.financial_year),
            String(row.subregion),
            Symbol(row.depth),
        )
        key in approximated_pools &&
            row.allocation_status in
            (:identified_candidate, :identified_duration_aggregate) &&
            (row.allocation_status = :identified_approximation)
    end
    return result
end

function build_isp2024_utility_storage_ess_rows(trajectories, source, bus_rows, bus_ids)
    return build_new_entrant_storage_ess_rows(
        trajectories,
        source.properties,
        bus_rows,
        bus_ids;
        energy_contracts = source.energy_contracts,
    )
end

function _isp2024_storage_candidate_label(name::AbstractString)
    name == "BOTN - Cethana - 20h" && return (family = "PHES", duration_hours = 20.0)
    matched = match(r"^.+ (Battery|Pumped Hydro) - (\d+)h$", name)
    matched === nothing && return nothing
    return (
        family = matched[1] == "Battery" ? "BESS" : "PHES",
        duration_hours = parse(Float64, matched[2]),
    )
end

_isp2024_storage_model_nodes(path::AbstractString, selected) =
    _isp_read_model_metadata(path, selected).nodes

function _isp2024_storage_static_property(records, object_id, property, name)
    values = get(records, (object_id, property), NamedTuple[])
    all(row -> row.date_from === nothing && row.date_to === nothing, values) ||
        throw(ArgumentError("2024 storage candidate $(name) has dated $(property)."))
    return only(unique(row.value for row in values))
end

"""Read 2024 PLEXOS candidate identities, nominal/effective energy coefficients and dated MW caps.
`Max Units Built` is an option limit, never realised stock. Financial-year options use the
opening 1 July boundary, matching the 2024 two-duration source reconstruction."""
function read_isp2024_new_entrant_storage_options(
    root::AbstractString,
    financial_years;
    scenarios = sort!(collect(keys(ISP24_SCENARIO_NAME_BY_ID))),
)
    candidates = Dict{String,NamedTuple}()
    options = NamedTuple[]
    boundaries = [
        (String(fy), Date(financial_year_bounds(String(fy)).start)) for
        fy in financial_years
    ]
    for scenario in scenarios
        path = _isp_model_path(root, 2024, scenario)
        objects, records = _isp_read_model_properties(
            path,
            ("Max Power", "Capacity", "Max Units Built");
            class_ids = ("7",),
            object_label = "New Entrant storage candidates",
        ) do fields
            name = fields["name"]
            _isp2024_storage_candidate_label(name) === nothing && return nothing
            return parse(Int, fields["object_id"]) => name
        end
        nodes = _isp2024_storage_model_nodes(path, objects)
        for (object_id, name) in sort!(collect(objects); by = last)
            label = _isp2024_storage_candidate_label(name)
            power = _isp2024_storage_static_property(records, object_id, "Max Power", name)
            energy = _isp2024_storage_static_property(records, object_id, "Capacity", name)
            power > 0 ||
                throw(ArgumentError("2024 storage candidate $(name) has no power."))
            effective_fraction = energy / (power * label.duration_hours)
            expected_fraction = label.family == "BESS" ? 0.84 : 1.0
            isapprox(effective_fraction, expected_fraction; atol = _RATIO_TOLERANCE) ||
                throw(
                    ArgumentError(
                        "2024 storage candidate $(name) violates its source energy contract.",
                    ),
                )
            candidate = (
                candidate_asset_key = name,
                candidate_name = name,
                family = label.family,
                subregion = nodes[object_id],
                depth = storage_depth(label.duration_hours),
                duration_hours = label.duration_hours,
                pmax_per_mw = 1.0,
                lmax_per_mw = 1.0,
                nominal_emax_per_mw = label.duration_hours,
                operational_emax_per_mw = energy / power,
                degradation_factor = effective_fraction,
            )
            previous = get!(candidates, name, candidate)
            previous == candidate || throw(
                ArgumentError(
                    "2024 storage candidate $(name) differs between scenario sources.",
                ),
            )
            limits = get(records, (object_id, "Max Units Built"), NamedTuple[])
            isempty(limits) &&
                throw(ArgumentError("2024 storage candidate $(name) has no build limits."))
            positive_dates = [row.date_from for row in limits if row.value > 0]
            available_from =
                isempty(positive_dates) || any(isnothing, positive_dates) ? missing :
                minimum(positive_dates)
            for (financial_year, boundary) in boundaries
                cap = _isp_plexos_property_value_at(limits, boundary) * power
                cap >= 0 || throw(
                    ArgumentError("2024 storage candidate $(name) has negative MW cap."),
                )
                push!(
                    options,
                    (
                        scenario = Int(scenario),
                        financial_year = String(financial_year),
                        candidate_asset_key = name,
                        subregion = candidate.subregion,
                        depth = candidate.depth,
                        family = candidate.family,
                        duration_hours = candidate.duration_hours,
                        available_from = available_from,
                        cap_mw = cap,
                    ),
                )
            end
        end
    end
    return (
        candidates = DataFrame([
            candidates[key] for key in sort!(collect(keys(candidates)))
        ]),
        options = DataFrame(options),
    )
end

"""Read edition-specific efficiency, reliability and generic-BESS energy contracts for storage output."""
function read_isp2024_new_entrant_storage_properties(inputs_workbook::ISP2024InputsWorkbook)
    sources = read_isp2024_storage_sources(inputs_workbook)
    battery = sources.bess_properties
    pumped = sources.pumped_storage_properties
    reliability = sources.new_reliability
    properties = Dict{Tuple{String,Float64},NamedTuple}()
    energy_contracts = Dict{Float64,NamedTuple}()
    battery_value(label, column) =
        Float64(only(battery[battery.Property .== label, column]))
    for column in propertynames(battery)
        matched = match(r"^Battery storage \((\d+)hrs? storage\)$"i, String(column))
        matched === nothing && continue
        duration = parse(Float64, matched[1])
        maximum_power = battery_value("Maximum power1", column)
        nominal_energy = battery_value("Energy capacity2", column)
        nominal_energy / maximum_power == duration || throw(
            ArgumentError("2024 IASR battery duration and energy disagree for $(column)."),
        )
        rows = findall(
            value ->
                !ismissing(value) && lowercase(String(value)) == lowercase(String(column)),
            reliability[!, 1],
        )
        row = only(rows)
        annual_degradation = battery_value("Annual degradation (utility)", column) / 100
        properties[("BESS", duration)] = (
            charge_efficiency = battery_value("Charge efficiency (utility)", column) / 100,
            discharge_efficiency = battery_value("Discharge efficiency (utility)", column) / 100,
            minimum_state_of_charge = battery_value(
                "Allowable min state of charge",
                column,
            ) / 100,
            fullout = Float64(reliability[row, 2]) / 100,
            mttrfull_hours = Float64(reliability[row, 4]),
            annual_degradation = annual_degradation,
        )
        # Released 2024 Battery.Capacity is the fixed lifetime-average 84% of nominal MWh.
        energy_contracts[duration] =
            (annual_degradation = annual_degradation, effective_fraction = 0.84)
    end
    labels = String.(coalesce.(collect(pumped[1, :]), ""))
    column = only(findall(label -> startswith(label, "New Entrant PHES"), labels))
    row = only(
        findall(
            value ->
                !ismissing(value) && startswith(String(value), "Pumping efficiency"),
            pumped.Property,
        ),
    )
    efficiency = _storage_symmetric_leg_efficiency(Float64(pumped[row, column]) / 100)
    for duration in (8.0, 20.0, 24.0, 48.0)
        label =
            duration == 20 ? "BOTN - Cethana" : "Pumped Hydro ($(Int(duration))hrs storage)"
        row = only(
            findall(
                value -> !ismissing(value) && String(value) == label,
                reliability[!, 1],
            ),
        )
        properties[("PHES", duration)] = (
            charge_efficiency = efficiency,
            discharge_efficiency = efficiency,
            minimum_state_of_charge = missing,
            fullout = Float64(reliability[row, 2]) / 100,
            mttrfull_hours = Float64(reliability[row, 4]),
            annual_degradation = missing,
        )
    end
    return (properties = properties, energy_contracts = energy_contracts)
end

function _isp2024_core_storage_index(core_capacity::DataFrame, core_energy::DataFrame)
    categories =
        Dict(value => key for (key, value) in pairs(_ISP24_UTILITY_STORAGE_CATEGORIES))
    values = Dict{Tuple{Int,String,String,Symbol},NamedTuple}()
    for (source, category_column, value_field, scale) in (
        (core_capacity, Symbol("storage category"), :source_power, 1.0),
        (core_energy, :Technology, :source_energy, 1000.0),
    )
        seen = Set{Tuple{Int,String,String,Symbol}}()
        financial_years = _core_outlook_fy_columns(source, "2024 Core storage")
        for row in eachrow(source)
            row.CDP == "CDP14" && haskey(categories, row[category_column]) || continue
            for financial_year in financial_years
                key = (
                    Int(row.scenario_id),
                    String(financial_year),
                    String(row.Subregion),
                    categories[row[category_column]],
                )
                key in seen &&
                    throw(ArgumentError("Duplicate 2024 Core storage key $(key)."))
                push!(seen, key)
                value = row[financial_year]
                ismissing(value) &&
                    throw(ArgumentError("Missing 2024 Core storage value $(key)."))
                previous = get(values, key, NamedTuple())
                values[key] =
                    merge(previous, NamedTuple{(value_field,)}((Float64(value) * scale,)))
            end
        end
    end
    for (key, value) in values
        haskey(value, :source_power) && haskey(value, :source_energy) || throw(
            ArgumentError("2024 Core storage capacity/energy keys disagree at $(key)."),
        )
    end
    return values
end

"""Subtract explicitly dated, Core-compatible named MW/MWh from the 2024 CDP14 depth totals.
`named_stock` has one row per Core pool, scenario and financial year; its `depth` and
MW/MWh describe Core accounting rather than the physical ESS output. Separate Snowy 2.0
and Borumba categories do not enter these depth totals. No named stock is inferred from `n`."""
function build_isp2024_utility_storage_residuals(
    core_capacity::DataFrame,
    core_energy::DataFrame,
    named_stock::DataFrame,
)
    core = DataFrame([
        merge(
            (
                scenario = key[1],
                financial_year = key[2],
                subregion = key[3],
                depth = key[4],
            ),
            value,
        ) for (key, value) in sort!(
            collect(_isp2024_core_storage_index(core_capacity, core_energy));
            by = first,
        )
    ])
    named = rename(named_stock, :power_mw => :named_power, :energy_mwh => :named_energy)
    return build_new_entrant_storage_residuals(core, named)
end

# NOTE: `QEJP - Borumba` is IASR pumped hydro (`PARAMETERS_BY_PUMPED_STORAGE`) that the 2024 PLEXOS models hold
# as a fixed `Battery` object. It is the only such object, so it is not a named battery.
function _isp2024_named_battery(name)
    _isp2024_storage_candidate_label(name) === nothing &&
        !occursin("Distributed Storage", name) &&
        !endswith(name, " V2G") &&
        name != "QEJP - Borumba"
end

# NOTE: Core named storage stock comes from the PLEXOS fixed `Battery` objects. The IASR
# Additional projects tables give Limondale, Goulburn River and Silver City their MW, MWh,
# commissioning dates and seasonal ratings, but not exact retirement dates. The fixed model
# schedules and Core controls retain the accounting timing independently of physical ESS rows.
# Orana, Wooreen, Liddell and Richmond Valley agree across IASR and PLEXOS on MW, MWh and
# commissioning dates.
function _isp2024_named_storage_model(path)
    properties = ("Units", "Max Power", "Capacity", "Max Units Built")
    objects, records = _isp_read_model_properties(
        path,
        properties;
        class_ids = ("7",),
        include_data_id = true,
        object_label = "fixed utility batteries",
    ) do fields
        name = fields["name"]
        _isp2024_named_battery(name) ? parse(Int, fields["object_id"]) => name : nothing
    end
    metadata = _isp_read_model_metadata(path, objects)
    sources = Dict{String,NamedTuple}()
    for (id, name) in objects
        by_property = Dict(
            property => [
                (
                    date_from = row.date_from,
                    date_to = row.date_to,
                    value = row.value,
                    tags = sort!(
                        unique(
                            metadata.tag_names[tag] for
                            tag in get(metadata.tags, row.data_id, Int[])
                        ),
                    ),
                ) for row in get(records, (id, property), NamedTuple[])
            ] for property in properties
        )
        isempty(by_property["Units"]) &&
            throw(ArgumentError("2024 named battery $(name) has no fixed Units schedule."))
        any(row -> row.value > 0, by_property["Max Units Built"]) && throw(
            ArgumentError("2024 named battery $(name) has an optimiser build option."),
        )
        for rows in values(by_property)
            unique!(rows)
            sort!(
                rows;
                by = row -> (
                    string(row.date_from),
                    string(row.date_to),
                    row.value,
                    join(row.tags, ","),
                ),
            )
        end
        sources[name] = (subregion = metadata.nodes[id], properties = by_property)
    end
    return sources
end

function _isp2024_named_storage_models(root)
    models = [
        _isp2024_named_storage_model(_isp_model_path(root, 2024, scenario)) for
        scenario = 1:3
    ]
    models[1] == models[2] == models[3] || throw(
        ArgumentError(
            "2024 fixed battery identities, nodes or dated/tagged stock properties differ between scenarios.",
        ),
    )
    return models[3]
end

# Fixed batteries of at least 4 hours, which Core books as medium storage.
# `read_isp2024_named_utility_storage` checks this list against the model durations.
const _ISP24_CORE_MEDIUM_BATTERIES = (
    "Limondale BESS",
    "Orana BESS",
    "Wooreen Battery",
    "Liddell BESS",
    "Richmond Valley BESS",
    "Goulburn River BESS",
    "Silver City Energy Storage",
)

function _isp2024_named_battery_stock(source, first_core_year, financial_year)
    year = Dates.year(financial_year_bounds(financial_year).start)
    year < first_core_year && return (0.0, 0.0)
    units = source.properties["Units"]
    # A Core first-FY observation fixes entry; future 1 July Units fixes retirement.
    boundary = year == first_core_year ? Date(year, 12, 31) : Date(year, 7, 1)
    n = _isp_plexos_property_value_at(units, boundary)
    power = maximum(row.value for row in source.properties["Max Power"])
    energy = maximum(row.value for row in source.properties["Capacity"])
    return (power * n, energy * n)
end

function _isp2024_named_profile_delta(models, subregion, financial_year, durations)
    boundary = Date(financial_year_bounds(financial_year).start)
    power = 0.0
    energy = 0.0
    for (name, source) in models
        source.subregion == subregion && name ∉ _ISP24_CORE_MEDIUM_BATTERIES || continue
        n = _isp_plexos_property_value_at(source.properties["Units"], boundary)
        winter = filter(
            row -> any(tag -> endswith(tag, " Winter"), row.tags),
            source.properties["Max Power"],
        )
        summer = filter(
            row -> any(tag -> endswith(tag, " Hot Day"), row.tags),
            source.properties["Max Power"],
        )
        delta =
            n * (
                _isp_plexos_property_value_at(winter, boundary) -
                _isp_plexos_property_value_at(summer, boundary)
            )
        delta == 0 && continue
        haskey(durations, name) || throw(
            ArgumentError(
                "2024 Core profile change for $(name) has no IASR nominal duration.",
            ),
        )
        power += delta
        energy += delta * durations[name]
    end
    return (power, energy)
end

function _isp2024_core_named_durations(inputs_workbook)
    mapping = read_isp2024_storage_sources(inputs_workbook).bess_mapping
    result = Dict{String,Float64}()
    for row in eachrow(mapping)
        name = row.Batteries
        name isa AbstractString && haskey(databess, name) || continue
        value = row[Symbol("VOM (\$/MWh sent-out)")]
        value isa AbstractString || continue
        matched = match(r"Battery storage \((\d+)hrs? storage\)"i, value)
        matched === nothing && continue
        result[String(databess[name][2])] = parse(Float64, matched[1])
    end
    return result
end

function _isp2024_core_phes_factors(root, financial_years)
    stations = Dict("NQ" => "Kidston ", "SQ" => "Wivenhoe")
    factors = Dict{Tuple{Int,String,String},Float64}()
    first_fy = first(financial_years)
    for scenario = 1:3
        names = Set(
            vcat([_ISP_PHES_PLEXOS_PUMP_UNITS[station] for station in values(stations)]...),
        )
        objects, records = _isp_read_model_properties(
            _isp_model_path(root, 2024, scenario),
            ("Units", "Max Units Built"),
        ) do fields
            name = fields["name"]
            name in names ? parse(Int, fields["object_id"]) => name : nothing
        end
        by_name = Dict(name => id for (id, name) in objects)
        Set(keys(by_name)) == names ||
            throw(ArgumentError("2024 named PHES units are missing."))
        for (subregion, station) in stations
            members = _ISP_PHES_PLEXOS_PUMP_UNITS[station]
            series = [records[(by_name[name], "Units")] for name in members]
            any(
                row.value > 0 for name in members for
                row in get(records, (by_name[name], "Max Units Built"), NamedTuple[])
            ) && throw(
                ArgumentError("2024 named PHES $(station) has optimiser build options."),
            )
            baseline_date = Date(financial_year_bounds(first_fy).end_exclusive) - Day(1)
            baseline =
                sum(_isp_plexos_property_value_at(rows, baseline_date) for rows in series)
            baseline > 0 ||
                throw(ArgumentError("2024 named PHES $(station) has no baseline units."))
            for fy in financial_years
                date =
                    fy == first_fy ? baseline_date : Date(financial_year_bounds(fy).start)
                factors[(scenario, fy, subregion)] =
                    sum(_isp_plexos_property_value_at(rows, date) for rows in series) /
                    baseline
            end
        end
    end
    return factors
end

"""Read source-native named Core accounting stock independently of physical ESS rows.
Green Energy Exports has no shallow build option; its named-only Core series and exact
fixed-battery model equality provide the shallow control. Candidate-free SNSW identifies
scenario-specific NSW Winter/Hot Day accounting changes. In CNSW, an 8-hour-only control
separates the named 4-hour aggregate, while dated Goulburn Units fixes named 8-hour stock.
Named physical capacities, commissioning dates and energy are unchanged."""
function read_isp2024_named_utility_storage(
    root,
    inputs_workbook::ISP2024InputsWorkbook,
    core_capacity::DataFrame,
    core_energy::DataFrame,
    options::DataFrame;
    scenarios = sort!(unique(core_capacity.scenario_id)),
)
    tolerance = _MW_MWH_TOLERANCE
    core = _isp2024_core_storage_index(core_capacity, core_energy)
    models = _isp2024_named_storage_models(root)
    durations = _isp2024_core_named_durations(inputs_workbook)
    medium = Set(
        name for (name, source) in models if
        maximum(row.value for row in source.properties["Capacity"]) /
        maximum(row.value for row in source.properties["Max Power"]) >= 4
    )
    medium == Set(_ISP24_CORE_MEDIUM_BATTERIES) || throw(
        ArgumentError(
            "2024 fixed medium-battery source inventory differs from its Core accounting map.",
        ),
    )
    enabled = filter(row -> row.cap_mw > 0, options)
    enabled_rows = eachrow(enabled)
    enabled_pools = Set(
        (Int(row.scenario), String(row.subregion), Symbol(row.depth)) for
        row in enabled_rows
    )
    any(row -> row.scenario == 3 && row.depth == :shallow, enabled_rows) && throw(
        ArgumentError(
            "2024 Green Energy Exports shallow Core is not a named-only control.",
        ),
    )
    any(row -> row.subregion == "SNSW" && row.depth == :shallow, enabled_rows) && throw(
        ArgumentError(
            "2024 SNSW shallow Core is not an independent named profile control.",
        ),
    )
    for scenario in (1, 2)
        values = unique(
            filter(
                row ->
                    row.scenario == scenario &&
                    row.subregion == "CNSW" &&
                    row.depth == :medium,
                enabled,
            ).duration_hours,
        )
        values == [8.0] || throw(
            ArgumentError(
                "2024 scenario $(scenario) CNSW medium is not an 8-hour-only control.",
            ),
        )
    end
    years = sort!(unique(String(key[2]) for key in keys(core)))
    first_year = first(years)
    phes_factors = _isp2024_core_phes_factors(root, years)
    core_value(scenario, financial_year, subregion, depth) =
        core[(Int(scenario), String(financial_year), subregion, depth)]
    first_stock_year(subregion) = minimum(
        Dates.year(financial_year_bounds(fy).start) for
        fy in years if core_value(3, fy, subregion, :medium).source_power > tolerance
    )
    firsts = Dict(
        "Richmond Valley BESS" => first_stock_year("NNSW"),
        "Limondale BESS" => first_stock_year("SNSW"),
        "Wooreen Battery" => first_stock_year("VIC"),
        "Goulburn River BESS" => minimum(
            Dates.year(row.date_from) for
            row in models["Goulburn River BESS"].properties["Units"] if row.value > 0
        ),
        "Silver City Energy Storage" => minimum(
            Dates.year(row.date_from) for
            row in models["Silver City Energy Storage"].properties["Max Power"] if
            row.value > 0 && any(tag -> endswith(tag, " Winter"), row.tags)
        ),
    )
    stocks = Dict{Tuple{String,String},Tuple{Float64,Float64}}()
    stock(name, fy) = get!(stocks, (name, fy)) do
        _isp2024_named_battery_stock(models[name], firsts[name], fy)
    end
    for (name, subregion) in (
        ("Richmond Valley BESS", "NNSW"),
        ("Limondale BESS", "SNSW"),
        ("Wooreen Battery", "VIC"),
    )
        fy = only(
            filter(
                fy -> Dates.year(financial_year_bounds(fy).start) == firsts[name],
                years,
            ),
        )
        any(
            row ->
                row.scenario == 3 &&
                row.financial_year == fy &&
                row.subregion == subregion &&
                row.depth == :medium,
            enabled_rows,
        ) &&
            throw(ArgumentError("2024 first Core stock for $(name) is not candidate-free."))
        observed = core_value(3, fy, subregion, :medium)
        power, energy = stock(name, fy)
        isapprox(power, observed.source_power; atol = tolerance) &&
        isapprox(energy, observed.source_energy; atol = tolerance) || throw(
            ArgumentError("2024 candidate-free Core stock does not identify $(name)."),
        )
    end
    rows = NamedTuple[]
    for (key, source) in sort!(collect(core); by = first)
        scenario, fy, subregion, depth = key
        scenario in scenarios || continue
        control = core_value(3, fy, "SNSW", :shallow)
        own_control = core_value(scenario, fy, "SNSW", :shallow)
        control_power_delta = own_control.source_power - control.source_power
        control_energy_delta = own_control.source_energy - control.source_energy
        profile_shift = 0.0
        if abs(control_power_delta) > tolerance || abs(control_energy_delta) > tolerance
            dp, de = _isp2024_named_profile_delta(models, "SNSW", fy, durations)
            abs(dp) > tolerance || throw(
                ArgumentError(
                    "2024 named profile control differs without a model profile change in $(fy).",
                ),
            )
            profile_shift = control_power_delta / dp
            (
                isapprox(abs(profile_shift), 1; atol = _RATIO_TOLERANCE) &&
                isapprox(control_energy_delta, profile_shift * de; atol = tolerance)
            ) || throw(
                ArgumentError(
                    "2024 named NSW profile control does not reconcile in $(fy).",
                ),
            )
        end
        has_candidates = (scenario, subregion, depth) in enabled_pools
        if depth == :shallow
            reference = has_candidates ? core_value(3, fy, subregion, depth) : source
            dp, de =
                profile_shift != 0 && has_candidates && subregion in ("CNSW", "SNW") ?
                _isp2024_named_profile_delta(models, subregion, fy, durations) : (0.0, 0.0)
            power = reference.source_power + profile_shift * dp
            energy = reference.source_energy + profile_shift * de
        elseif depth == :deep
            opening = core_value(scenario, first_year, subregion, depth)
            has_candidates &&
                (opening.source_power > tolerance || opening.source_energy > tolerance) &&
                throw(
                    ArgumentError(
                        "2024 deep pool $(subregion) needs named-source subtraction.",
                    ),
                )
            power, energy =
                has_candidates ? (0.0, 0.0) : (source.source_power, source.source_energy)
        elseif subregion == "CNSW"
            # Both 1/2 have only 8 h candidates. Their own Core equations retain seasonal 4 h named changes.
            control_scenario = scenario == 1 ? 1 : 2
            if scenario == 3
                other_control = core_value(2, fy, "SNSW", :shallow)
                isapprox(
                    other_control.source_power,
                    control.source_power;
                    atol = tolerance,
                ) && isapprox(
                    other_control.source_energy,
                    control.source_energy;
                    atol = tolerance,
                ) || throw(
                    ArgumentError(
                        "2024 Step Change/GEE named accounting profiles differ in $(fy).",
                    ),
                )
            end
            reference = core_value(control_scenario, fy, subregion, depth)
            named4 = (8 * reference.source_power - reference.source_energy) / 4
            named8, energy8 = stock("Goulburn River BESS", fy)
            power, energy = named4 + named8, 4 * named4 + energy8
        elseif subregion == "NNSW"
            power, energy = stock("Richmond Valley BESS", fy)
        elseif subregion == "SNSW"
            limondale = stock("Limondale BESS", fy)
            silver = stock("Silver City Energy Storage", fy)
            power, energy = limondale[1] + silver[1], limondale[2] + silver[2]
        elseif subregion == "VIC"
            power, energy = stock("Wooreen Battery", fy)
        elseif subregion in ("NQ", "SQ")
            opening = core_value(scenario, first_year, subregion, depth)
            factor = phes_factors[(scenario, fy, subregion)]
            power, energy = opening.source_power * factor, opening.source_energy * factor
        else
            opening = core_value(scenario, first_year, subregion, depth)
            opening.source_power == 0 && opening.source_energy == 0 || throw(
                ArgumentError(
                    "2024 medium pool $(subregion) has unmapped named opening stock.",
                ),
            )
            power, energy = 0.0, 0.0
        end
        power >= -tolerance && energy >= -tolerance ||
            throw(ArgumentError("2024 named accounting is negative for $(key)."))
        push!(
            rows,
            (
                scenario,
                financial_year = fy,
                asset_key = "core_named:$(subregion):$(depth)",
                subregion,
                depth,
                power_mw = power,
                energy_mwh = energy,
            ),
        )
    end
    return DataFrame(rows)
end

"""Prepare all 2024 utility-storage sources and named-subtracted nominal Core residuals.
The same-edition Progressive/Step Change and Green Energy Exports controls are read when
absent from the supplied tables. Family allocation remains the reconstruction caller's policy."""
function build_isp2024_utility_storage_sources(
    root,
    inputs_workbook::ISP2024InputsWorkbook,
    core_capacity::DataFrame,
    core_energy::DataFrame;
    scenarios = sort!(unique(core_capacity.scenario_id)),
)
    capacity, energy = copy(core_capacity), copy(core_energy)
    for scenario = 1:3
        if scenario ∉ capacity.scenario_id
            append!(
                capacity,
                _read_isp_core_outlook(Val(2024), root, :storage_capacity, scenario),
            )
        end
        if scenario ∉ energy.scenario_id
            append!(
                energy,
                _read_isp_core_outlook(Val(2024), root, :storage_energy, scenario),
            )
        end
    end
    financial_years = String.(_core_outlook_fy_columns(capacity, "2024 Core storage"))
    new_entrant_options =
        read_isp2024_new_entrant_storage_options(root, financial_years; scenarios = 1:3)
    new_entrant_properties = read_isp2024_new_entrant_storage_properties(inputs_workbook)
    named_stock = read_isp2024_named_utility_storage(
        root,
        inputs_workbook,
        capacity,
        energy,
        new_entrant_options.options;
        scenarios,
    )
    filter!(row -> row.scenario_id in scenarios, capacity)
    filter!(row -> row.scenario_id in scenarios, energy)
    residuals = build_isp2024_utility_storage_residuals(capacity, energy, named_stock)
    return (
        residuals = residuals,
        candidates = new_entrant_options.candidates,
        options = filter(row -> row.scenario in scenarios, new_entrant_options.options),
        properties = new_entrant_properties.properties,
        energy_contracts = new_entrant_properties.energy_contracts,
        named_stock = named_stock,
    )
end
