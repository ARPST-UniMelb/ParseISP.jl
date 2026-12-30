using CSV
using DataFrames
using Dates
using ParseISP

const REZ_INVESTIGATION_ROOT = normpath(joinpath(@__DIR__, "..", "..", ".."))

function write_rez_evidence(name, rows, output)
    frame = DataFrame(rows)
    if :source_file in propertynames(frame)
        frame.source_file = relpath.(String.(frame.source_file), REZ_INVESTIGATION_ROOT)
    end
    CSV.write(joinpath(output, name * ".csv"), frame)
    println(name, ": ", nrow(frame), " rows")
    return frame
end

function investigation_aggregates(subregions)
    names = [
        prefix * "_" * subregion for prefix in ("LSPV", "WIND") for
        subregion in sort!(unique(String.(subregions)))
    ]
    return ParseISP._utility_vre_aggregate_ids(Pair.(names, eachindex(names)))
end

function export_rez2026(sources, root, output)
    println("2026: normalising source identities and dated model stock")
    scenarios = sort!(collect(keys(sources.core_capacity)))
    capacity = Dict(
        s => ParseISP._isp2026_select_utility_vre_odp(sources.core_capacity[s]) for
        s in scenarios
    )
    rez_capacity = Dict(
        s => ParseISP._isp2026_select_utility_vre_odp(sources.core_rez_capacity[s]) for
        s in scenarios
    )
    aggregates =
        investigation_aggregates(vcat([table.Subregion for table in values(capacity)]...))
    core = ParseISP._isp2026_vre_core_inputs(
        capacity,
        rez_capacity,
        aggregates,
        sources.core_model_capacity,
    )
    solar = ParseISP._isp2026_availability_manifest(
        root,
        :solar_availability_traces,
        ParseISP._isp2026_solar_trace_filename_metadata;
        reference_year = 2017,
    )
    wind = ParseISP._isp2026_availability_manifest(
        root,
        :wind_availability_traces,
        ParseISP._isp2026_wind_trace_filename_metadata;
        reference_year = 2017,
    )
    splits = ParseISP._isp2026_vre_rez_split_aliases(rez_capacity, solar, wind)
    identity = ParseISP._isp2026_vre_rez_identity(
        sources.rez_identity;
        aliases = splits.ids,
        alias_names = splits.names,
        alias_subregions = splits.subregions,
        replace_parents = splits.replace_parents,
    )
    inventory = ParseISP._isp2026_static_canonical_inventory(sources.inventory)
    context =
        ParseISP._isp2026_vre_inventory_context(inventory, identity, core.target_buckets)
    targets = ParseISP._utility_vre_rez_targets(
        rez_capacity,
        identity,
        splits,
        core.subregion_values;
        distributed_profiles = ParseISP._ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS,
    )
    targets = ParseISP._split_offshore_rez_targets(
        targets,
        ParseISP._isp_offshore_build_limits(root, ISP26(), scenarios),
    )
    subregions = copy(core.subregion_targets)
    census = ParseISP._isp2026_apply_distributed_solar_targets!(
        subregions,
        targets,
        core.subregion_values,
        rez_capacity,
        context.inventory_rows,
        core.model_capacity_index,
    )

    profile_assets, profile_rez = Set{Tuple{String,Symbol}}(), Set{Tuple{String,Symbol}}()
    for (manifest, technology) in ((solar, :solar), (wind, :wind)), row in eachrow(manifest)
        kind = technology == :solar ? String(row.technology) : nothing
        resolved = ParseISP._isp2026_vre_resolve_trace_group(
            ParseISP._isp2026_vre_trace_asset_alias(String(row.asset)),
            technology,
            kind,
            "investigation trace manifest",
            context.aliases,
            context.inventory_rows,
            identity,
            splits.trace_ids,
        )
        resolved === nothing && continue
        for key in resolved.trace_keys
            push!(profile_assets, (key, technology))
            resolved.rez_backed && push!(profile_rez, (key, technology))
        end
    end
    existing = ParseISP._isp2026_vre_finalize_profiles!(
        ParseISP._empty_utility_vre_profiles(),
        profile_rez,
        nothing,
        targets,
        identity,
        core.subregion_values,
        context.inventory_rows,
        2017,
    )
    stock = ParseISP._isp_existing_vre_model_capacity(
        sources.core_model_capacity,
        Dict(key => key for key in String.(existing.asset_key)),
    )
    write_rez_evidence("canonical_inventory_2026", context.inventory_rows, output)
    write_rez_evidence(
        "geography_corrections_2026",
        context.rez_subregion_mismatches,
        output,
    )
    write_rez_evidence("label_mismatches_2026", context.rez_location_mismatches, output)
    write_rez_evidence("distributed_solar_census_2026", census, output)
    write_rez_evidence(
        "model_capacity_2026",
        vcat(values(sources.core_model_capacity)...),
        output,
    )
    write_rez_evidence("raw_bus_targets_2026", core.subregion_targets, output)
    return (;
        aggregates,
        existing,
        stock,
        targets,
        subregions,
        profile_assets,
        retirements = Dict{Tuple{Int,String},DateTime}(),
    )
end

function read_rez2024_sources(root)
    println("2024: reading source workbooks")
    inputs = ParseISP.read_isp2024_inputs_workbook(
        joinpath(root, "2024-isp-inputs-and-assumptions-workbook.xlsx"),
    )
    outlooks = (
        capacity = vcat(
            [
                ParseISP._read_isp_core_outlook(ISP24(), root, :capacity, scenario) for
                scenario = 1:3
            ]...,
        ),
        rez_capacity = vcat(
            [
                ParseISP._read_isp_core_outlook(ISP24(), root, :rez_capacity, scenario)
                for scenario = 1:3
            ]...,
        ),
    )
    return (; inputs, outlooks)
end

function export_rez2024(sources, root, output)
    println("2024: normalising source identities and dated model stock")
    inputs, outlooks = sources.inputs, sources.outlooks
    scenarios = sort!(unique(Int.(outlooks.capacity.scenario_id)))
    years = sort!(
        parse.(
            Int,
            first.(
                split.(
                    String.(
                        ParseISP._core_outlook_fy_columns(
                            outlooks.capacity,
                            "2024 capacity",
                        ),
                    ),
                    '-',
                ),
            ),
        ),
    )
    aggregates = investigation_aggregates(outlooks.capacity.Subregion)
    targets = ParseISP._isp2024_vre_targets(
        outlooks,
        ParseISP.read_xlsx_with_header(
            inputs,
            ParseISP.ISP24_RENEWABLE_ENERGY_ZONES_SOURCE,
        ),
        aggregates,
        scenarios,
    )
    problems = DataFrame(
        scenario = scenarios,
        dstart = fill(DateTime(first(years), 7, 1), length(scenarios)),
        dend = fill(DateTime(first(years), 7, 1), length(scenarios)),
    )
    existing = vcat(
        [
            ParseISP._isp2024_normalize_utility_vre(
                problems,
                inputs,
                joinpath(root, "Traces");
                config...,
                refyear = 2017,
                read_profiles = false,
            ).existing_assets for config in (
                ParseISP._ISP24_UTILITY_VRE_CONFIG.solar,
                ParseISP._ISP24_UTILITY_VRE_CONFIG.wind,
            )
        ]...,
    )
    model = ParseISP._isp2024_vre_model_inputs(root, inputs, scenarios, years)
    profiles =
        Set((String(row.trace_key), Symbol(row.technology)) for row in eachrow(existing))
    zones =
        ParseISP.read_xlsx_with_header(inputs, ParseISP.ISP24_RENEWABLE_ENERGY_ZONES_SOURCE)
    for technology in (:solar, :wind)
        folder = joinpath(root, "Traces", "$(technology)_2017")
        for file in ParseISP._trace_source_files(folder)
            key = ParseISP._isp2024_vre_rez_trace_key(file, technology, String.(zones.ID))
            key === nothing || push!(profiles, (key, technology))
        end
    end
    write_rez_evidence("retirements_2024", model.retirements, output)
    return (;
        aggregates,
        existing,
        stock = model.capacity_by_fy,
        targets = targets.rez_targets,
        subregions = targets.subregion_targets,
        profile_assets = profiles,
        retirements = ParseISP._isp_retirement_lookup(model.retirements),
    )
end

function export_rez_ledger(edition, inputs, output)
    known_rez = Set(String.(inputs.targets.rez))
    assets, targets, buckets, stock_rows =
        NamedTuple[], NamedTuple[], NamedTuple[], NamedTuple[]
    for row in eachrow(inputs.existing)
        push!(
            assets,
            (;
                edition,
                asset = row.asset_key,
                subregion = row.subregion,
                technology = row.technology,
                rez = row.rez,
                trace_key = row.trace_key,
                nameplate_mw = row.capacity_mw,
            ),
        )
    end
    for ((scenario, asset, fy), mw) in sort!(collect(inputs.stock); by = first)
        push!(
            stock_rows,
            (; edition, scenario, asset, financial_year_start = fy, installed_mw = mw),
        )
    end
    for target in eachrow(inputs.subregions)
        scenario, fy, subregion, technology = Int(target.scenario),
        Int(target.financial_year_start),
        String(target.subregion),
        Symbol(target.technology)
        rows = inputs.existing[
            (inputs.existing.subregion .== subregion) .& (inputs.existing.technology .== technology),
            :,
        ]
        active =
            ParseISP._utility_vre_active_existing(rows, scenario, fy, inputs.retirements)
        total = sum(
            (inputs.stock[(scenario, String(row.asset_key), fy)] for row in active);
            init = 0.0,
        )
        assigned = Dict{String,Float64}()
        for row in active
            (ismissing(row.rez) || !(String(row.rez) in known_rez)) && continue
            key = String(row.rez)
            assigned[key] =
                get(assigned, key, 0.0) +
                inputs.stock[(scenario, String(row.asset_key), fy)]
        end
        eligible, explicit = 0.0, 0.0
        fallback_count = 0
        rez_rows = inputs.targets[
            (inputs.targets.scenario .== scenario) .& (inputs.targets.financial_year_start .== fy) .& (inputs.targets.subregion .== subregion) .& (inputs.targets.technology .== technology),
            :,
        ]
        for row in eachrow(rez_rows)
            available = (String(row.rez), technology) in inputs.profile_assets
            signed = Float64(row.capacity_mw) - get(assigned, String(row.rez), 0.0)
            residual = max(signed, 0.0)
            available && row.fallback_average && (fallback_count += 1)
            if available
                eligible += residual
                !row.fallback_average && (explicit += residual)
            end
            push!(
                targets,
                (;
                    edition,
                    scenario,
                    financial_year_start = fy,
                    subregion,
                    technology,
                    rez = row.rez,
                    source_target_mw = row.capacity_mw,
                    assigned_existing_mw = get(assigned, String(row.rez), 0.0),
                    signed_residual_mw = signed,
                    profile_available = available,
                    fallback_average = row.fallback_average,
                    used_residual_mw = available ? residual : 0.0,
                ),
            )
        end
        delta = Float64(target.capacity_mw) - total
        excess = delta - eligible
        branch =
            excess >= 0 ? "average remainder" :
            delta < 0 ? "scale existing" : "clip REZ residuals"
        push!(
            buckets,
            (;
                edition,
                scenario,
                financial_year_start = fy,
                subregion,
                technology,
                target_mw = target.capacity_mw,
                existing_mw = total,
                existing_non_rez_mw = total - sum(values(assigned); init = 0.0),
                positive_rez_residual_mw = eligible,
                explicit_residual_mw = explicit,
                remaining_mw = excess,
                fallback_profiles = fallback_count,
                branch,
            ),
        )
    end
    write_rez_evidence("existing_assets_$(edition)", assets, output)
    write_rez_evidence("existing_stock_$(edition)", stock_rows, output)
    write_rez_evidence("normalised_rez_targets_$(edition)", targets, output)
    write_rez_evidence("normalised_bus_ledger_$(edition)", buckets, output)
    write_rez_evidence("normalised_bus_targets_$(edition)", inputs.subregions, output)
    return nothing
end

function export_rez_model_links(root, edition, output)
    rows = NamedTuple[]
    for scenario = 1:3
        objects = Dict{String,Tuple{String,String}}()
        classes = Dict{String,String}()
        memberships = Tuple{String,String}[]
        path = ParseISP._isp_model_path(root, edition, scenario)
        ParseISP._isp_each_plexos_record(
            path,
            Set(["t_class", "t_object", "t_membership"]),
        ) do table, fields
            if table == "t_class"
                classes[fields["class_id"]] = fields["name"]
            elseif table == "t_object"
                objects[fields["object_id"]] = (fields["name"], fields["class_id"])
            else
                push!(memberships, (fields["parent_object_id"], fields["child_object_id"]))
            end
        end
        for (parent, child) in memberships
            p, c = objects[parent], objects[child]
            generator, counterpart = classes[p[2]] == "Generator" ? (p, c) : (c, p)
            classes[generator[2]] == "Generator" &&
            classes[counterpart[2]] in ("Power Station", "Node", "Constraint") || continue
            push!(
                rows,
                (;
                    scenario,
                    generator = generator[1],
                    counterpart = counterpart[1],
                    counterpart_class = classes[counterpart[2]],
                    source_file = path,
                ),
            )
        end
    end
    return write_rez_evidence(
        "model_memberships_$(ParseISP._isp_year(edition))",
        rows,
        output,
    )
end

function export_rez2024_boundaries(sources, root, output)
    summary = ParseISP._build_isp2024_existing_and_committed_generators(sources.inputs)
    vre = filter(row -> occursin(r"olar|ind", coalesce(row[2], "")), summary)
    units = ParseISP._isp2024_vre_plexos_units(
        vre[!, 1],
        ParseISP.read_xlsx_with_header(
            sources.inputs,
            ParseISP.ISP24_GENERATOR_RETIREMENTS_SOURCE,
        ),
    )
    rows = NamedTuple[]
    for scenario = 1:3
        path = ParseISP._isp_model_path(root, ISP24(), scenario)
        objects, records =
            ParseISP._isp_read_model_properties(path, ("Units", "Max Capacity")) do fields
                name = get(fields, "name", "")
                haskey(units, name) ? parse(Int, fields["object_id"]) => name : nothing
            end
        for (object_id, name) in sort!(collect(objects); by = last)
            opening = Date(2024, 7, 1)
            closing = Date(2025, 6, 30)
            capacity = get(records, (object_id, "Max Capacity"), NamedTuple[])
            count = get(records, (object_id, "Units"), NamedTuple[])
            mw(date) =
                ParseISP._isp_plexos_property_value_at(count, date) *
                ParseISP._isp_plexos_property_value_at(capacity, date)
            push!(
                rows,
                (;
                    scenario,
                    asset = units[name],
                    unit = name,
                    opening_mw = mw(opening),
                    closing_mw = mw(closing),
                    source_file = path,
                ),
            )
        end
    end
    return write_rez_evidence("model_stock_boundaries_2024", rows, output)
end

function rez_schedule_values(inputs, profiles, problems)
    result = DataFrame(
        id = Int[],
        id_gen = Int[],
        scenario = Int[],
        date = DateTime[],
        value = Float64[],
    )
    ParseISP.populate_utility_vre_pmax_schedule!(
        result,
        problems,
        inputs.aggregates,
        inputs.existing,
        inputs.subregions,
        inputs.targets,
        profiles;
        existing_retirements = inputs.retirements,
        existing_capacity_by_fy = inputs.stock,
    )
    return leftjoin(
        result,
        select(inputs.aggregates, :id_gen, :subregion, :technology);
        on = :id_gen,
        validate = (false, true),
    )
end

function export_rez_profile_probe(
    edition,
    inputs,
    output;
    name = "profile_probe_$(edition)",
)
    println(edition, ": testing the scheduler with independent unit profiles")
    keys = sort!(collect(inputs.profile_assets); by = x -> (String(x[2]), x[1]))
    days = cld(length(keys), 48)
    years = sort!(unique(Int.(inputs.subregions.financial_year_start)))
    filter!(>=(edition), years)
    profiles = ParseISP._empty_utility_vre_profiles()
    problems = NamedTuple[]
    for fy in years
        for (index, (key, technology)) in enumerate(keys), day = 1:days
            values = zeros(48)
            cld(index, 48) == day && (values[mod1(index, 48)] = 1.0)
            push!(
                profiles,
                [
                    key,
                    technology,
                    Date(fy, 7, day),
                    values...,
                    "analytical unit profiles",
                    index,
                ],
            )
        end
        for scenario in sort!(unique(Int.(inputs.subregions.scenario)))
            push!(
                problems,
                (;
                    scenario,
                    dstart = DateTime(fy, 7, 1),
                    dend = DateTime(fy, 7, days, 23, 30),
                ),
            )
        end
    end
    result = rez_schedule_values(inputs, profiles, DataFrame(problems))
    rows = NamedTuple[]
    for row in eachrow(result)
        row.value == 0.0 && continue
        fy = year(row.date)
        index =
            Dates.value(Date(row.date) - Date(fy, 7, 1)) * 48 +
            hour(row.date) * 2 +
            div(minute(row.date), 30) +
            1
        key, technology = keys[index]
        technology == row.technology || error("Unit profile crosses technology families")
        push!(
            rows,
            (;
                edition,
                scenario = row.scenario,
                financial_year_start = fy,
                subregion = row.subregion,
                technology,
                trace_key = key,
                production_coefficient_mw = row.value,
            ),
        )
    end
    write_rez_evidence(name, rows, output)
    return nothing
end

function export_rez_weather_sample(
    edition,
    inputs,
    profiles,
    output;
    financial_year_start = edition,
)
    day = Date(financial_year_start, 7, 1)
    label =
        financial_year_start == edition ? string(edition) :
        "$(edition)_fy$(financial_year_start)"
    selected = filter(:date => ==(day), profiles)
    isempty(selected) && error("No weather profiles for $(day)")
    problems = DataFrame(scenario = sort!(unique(Int.(inputs.subregions.scenario))))
    problems.dstart = fill(DateTime(day), nrow(problems))
    problems.dend = fill(DateTime(day) + Hour(23) + Minute(30), nrow(problems))
    baseline = rez_schedule_values(inputs, selected, problems)
    insertcols!(baseline, 1, :edition => fill(edition, nrow(baseline)))
    write_rez_evidence(
        "weather_baseline_$(label)",
        select(baseline, :edition, :scenario, :subregion, :technology, :date, :value),
        output,
    )
    values = select(selected, :trace_key, :technology, :date)
    for (index, column) in enumerate(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS)
        values[!, "interval_$(index)"] = selected[!, column]
    end
    write_rez_evidence("weather_profiles_$(label)", values, output)
    return nothing
end

function export_rez_membership_trial(inputs, profiles, output; financial_year_start = 2024)
    label = financial_year_start == 2024 ? "2024" : "2024_fy$(financial_year_start)"
    links = CSV.read(joinpath(output, "model_memberships_2024.csv"), DataFrame)
    units = unique(
        select(
            CSV.read(joinpath(output, "model_stock_boundaries_2024.csv"), DataFrame),
            :scenario,
            :unit,
            :asset,
        ),
    )
    filter!(row -> startswith(row.counterpart, "REZLimit_"), links)
    links = innerjoin(links, units; on = [:scenario, :generator => :unit])
    existing = copy(inputs.existing)
    known_rez = Set(String.(inputs.targets.rez))
    proposals = NamedTuple[]
    for row in eachrow(existing)
        (ismissing(row.rez) || !(String(row.rez) in known_rez)) || continue
        matches = filter(:asset => ==(row.asset_key), links)
        nrow(matches) > 0 && Set(matches.scenario) == Set([1, 2, 3]) || continue
        zones = unique([
            String(match(r"^REZLimit_([^_]+)_", name).captures[1]) for
            name in matches.counterpart
        ])
        length(zones) == 1 || continue
        zone = only(zones)
        buses = unique(inputs.targets.subregion[inputs.targets.rez .== zone])
        length(buses) == 1 && only(buses) == row.subregion || continue
        row.rez = zone
        push!(
            proposals,
            (; asset = row.asset_key, candidate_rez = zone, subregion = row.subregion),
        )
    end
    write_rez_evidence("membership_trial_proposals_2024", proposals, output)
    trial = merge(inputs, (; existing))
    problems = DataFrame(
        scenario = [1, 2, 3],
        dstart = fill(DateTime(financial_year_start, 7, 1), 3),
        dend = fill(DateTime(financial_year_start, 7, 1, 23, 30), 3),
    )
    result = rez_schedule_values(
        trial,
        filter(:date => ==(Date(financial_year_start, 7, 1)), profiles),
        problems,
    )
    write_rez_evidence(
        "membership_trial_weather_$(label)",
        select(result, :scenario, :subregion, :technology, :date, :value),
        output,
    )
    return nothing
end

function export_rez_all_year_memberships(inputs, output)
    proposals = CSV.read(joinpath(output, "membership_trial_proposals_2024.csv"), DataFrame)
    existing = copy(inputs.existing)
    for proposal in eachrow(proposals)
        rows = findall(==(proposal.asset), existing.asset_key)
        length(rows) == 1 || error("Membership proposal has no unique existing identity")
        existing[only(rows), :rez] = proposal.candidate_rez
    end
    export_rez_profile_probe(
        2024,
        merge(inputs, (; existing)),
        output;
        name = "membership_profile_probe_2024",
    )
    return nothing
end

function export_rez_reconciliation()
    output = joinpath(@__DIR__, "outputs")
    mkpath(output)
    root = joinpath(REZ_INVESTIGATION_ROOT, "data")
    root26 = joinpath(root, "ISP26", "pisp-downloads")
    outlooks = ParseISP._read_core_outlooks(root26, ISP26())
    sources = ParseISP._prepare_isp2026_utility_vre_static_sources(
        root26,
        [1, 2, 3],
        nothing;
        core_outlooks = outlooks,
    )
    root24 = joinpath(root, "ISP24", "pisp-downloads")
    sources24 = read_rez2024_sources(root24)
    normalised26 = export_rez2026(sources, root26, output)
    normalised24 = export_rez2024(sources24, root24, output)
    for (edition, inputs) in ((2026, normalised26), (2024, normalised24))
        export_rez_ledger(edition, inputs, output)
        export_rez_profile_probe(edition, inputs, output)
    end
    export_rez_model_links(root26, ISP26(), output)
    export_rez_model_links(root24, ISP24(), output)
    export_rez2024_boundaries(sources24, root24, output)
    candidate_limits = vcat(
        [
            ParseISP._isp_read_model_vre_capacity(
                ParseISP._isp_model_path(root26, ISP26(), scenario),
                scenario,
                collect(2026:2049),
                Set{String}();
                name_pattern = r"^(N0|V0)_",
            ) for scenario = 1:3
        ]...,
    )
    write_rez_evidence("non_rez_candidate_limits_2026", candidate_limits, output)

    println("2026: reading reference-2017 profiles for the first-FY weather sample")
    vre_sources = ParseISP._prepare_isp2026_utility_vre_source_inputs(
        root26,
        [1, 2, 3],
        2017,
        [2026];
        static_sources = sources,
        financial_year_starts = [2026],
    )
    ts = ParseISP.ParseISPtimeStatic()
    ts.bus = DataFrame(name = unique(normalised26.aggregates.subregion))
    ts.gen = DataFrame(
        name = normalised26.aggregates.asset_key,
        id_gen = normalised26.aggregates.id_gen,
        active = fill(true, nrow(normalised26.aggregates)),
    )
    weather26 = ParseISP.load_isp2026_utility_vre_schedule_inputs(
        root26,
        ts,
        [1, 2, 3];
        reference_year = 2017,
        target_years = [2026],
        financial_year_starts = [2026],
        vre_sources,
        offshore_limits = ParseISP._isp_offshore_build_limits(root26, ISP26(), [1, 2, 3]),
    )
    export_rez_weather_sample(2026, normalised26, weather26.profiles, output)

    println("2024: reading reference-2017 profiles for the first-FY weather sample")
    problems = DataFrame(
        scenario = [1, 2, 3],
        dstart = fill(DateTime(2024, 7, 1), 3),
        dend = fill(DateTime(2024, 7, 1, 23, 30), 3),
    )
    profiles24 = vcat(
        [
            ParseISP._isp2024_normalize_utility_vre(
                problems,
                sources24.inputs,
                joinpath(root24, "Traces");
                config...,
                refyear = 2017,
                read_profiles = true,
            ).profiles for config in (
                ParseISP._ISP24_UTILITY_VRE_CONFIG.solar,
                ParseISP._ISP24_UTILITY_VRE_CONFIG.wind,
            )
        ]...,
    )
    export_rez_weather_sample(2024, normalised24, profiles24, output)
    export_rez_membership_trial(normalised24, profiles24, output)
    println("2024: reading reference-2017 profiles for the FY2035-36 growth sample")
    problems.dstart .= DateTime(2035, 7, 1)
    problems.dend .= DateTime(2035, 7, 1, 23, 30)
    profiles35 = vcat(
        [
            ParseISP._isp2024_normalize_utility_vre(
                problems,
                sources24.inputs,
                joinpath(root24, "Traces");
                config...,
                refyear = 2017,
                read_profiles = true,
            ).profiles for config in (
                ParseISP._ISP24_UTILITY_VRE_CONFIG.solar,
                ParseISP._ISP24_UTILITY_VRE_CONFIG.wind,
            )
        ]...,
    )
    export_rez_weather_sample(
        2024,
        normalised24,
        profiles35,
        output;
        financial_year_start = 2035,
    )
    export_rez_membership_trial(
        normalised24,
        profiles35,
        output;
        financial_year_start = 2035,
    )
    export_rez_all_year_memberships(normalised24, output)
    return nothing
end

abspath(PROGRAM_FILE) == (@__FILE__) && export_rez_reconciliation()
