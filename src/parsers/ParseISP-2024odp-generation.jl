const _ISP24_THERMAL_CORE_TECHNOLOGIES = Set([
    "Flexible gas",
    "Mid-merit gas",
    "Flexible gas with CCS",
    "Black coal",
    "Brown coal",
    "Other renewable fuels",
])
const _ISP24_THERMAL_CANDIDATES = Dict(
    "OCGT Large" => ("OCGT (large GT)", "Flexible gas"),
    "OCGT Small" => ("OCGT (small GT)", "Flexible gas"),
    "Biomass" => ("Biomass", "Other renewable fuels"),
    "CCGT" => ("CCGT", "Mid-merit gas"),
    "CCGT with CCS" => ("CCGT with CCS", "Flexible gas with CCS"),
)
const _ISP24_THERMAL_NAMED_BUILDS =
    Dict("SA Hydrogen Turbine" => "CSA", "Kogan Gas" => "SQ")

"""Read cumulative 2024 Core thermal Built and Retired controls without generating auxiliaries."""
function read_isp2024_thermal_core_controls(root::AbstractString, scenarios)
    tables = map((:built, :retired)) do kind
        spec =
            kind == :built ? ISP24_THERMAL_CORE_BUILT_SOURCE :
            ISP24_THERMAL_CORE_RETIRED_SOURCE
        parts = map(collect(scenarios)) do scenario_id
            scenario = _isp_scenario_labels(Val(2024))[Int(scenario_id)]
            path = source_path(
                root,
                spec;
                core_workbook = "2024 ISP - $(scenario) - Core.xlsx",
            )
            table = read_xlsx_with_header(path, spec)
            rename!(table, (kind == :built ? :subregions : :Subregions) => :Subregion)
            insertcols!(
                table,
                1,
                :scenario_id => Int(scenario_id),
                :scenario => scenario,
                :source_row => collect(4:(nrow(table)+3)),
            )
            filter!(
                row ->
                    isequal(row.CDP, "CDP14") &&
                    row.Technology in _ISP24_THERMAL_CORE_TECHNOLOGIES,
                table,
            )
            table
        end
        vcat(parts...; cols = :setequal)
    end
    return (built = tables[1], retired = tables[2])
end

_isp2024_thermal_value(table, row, year) =
    ismissing(table[row, year]) ? 0.0 : Float64(table[row, year])

function _isp2024_thermal_core_index(table::DataFrame)
    _require_columns(
        table,
        (:scenario_id, :CDP, :Region, :Subregion, :Technology),
        "2024 Core thermal outlook",
    )
    result = Dict{Tuple{Int,String,String,String},Int}()
    for (index, row) in enumerate(eachrow(table))
        isequal(row.CDP, "CDP14") && row.Technology in _ISP24_THERMAL_CORE_TECHNOLOGIES ||
            continue
        key = (
            Int(row.scenario_id),
            String(row.Region),
            String(row.Subregion),
            String(row.Technology),
        )
        haskey(result, key) &&
            throw(ArgumentError("Duplicate 2024 Core thermal bucket $(key)."))
        result[key] = index
    end
    isempty(result) && throw(ArgumentError("2024 Core thermal outlook has no CDP14 rows."))
    return result
end

"""Read 2024 thermal candidate sizes, dated option bounds and named post-baseline capacity."""
function read_isp2024_thermal_model_sources(
    inputs_workbook::ISP2024InputsWorkbook,
    root,
    scenarios,
)
    maximum = read_xlsx_with_header(
        inputs_workbook,
        source_spec(:maximum_capacity_new_technologies, 2024),
    )
    summary = _build_isp2024_generator_summary(inputs_workbook)
    append!(
        summary,
        read_xlsx_with_header(inputs_workbook, ISP24_ADDITIONAL_GENERATOR_SUMMARY_SOURCE),
    )
    sizes = Dict(
        String(row[1]) => Float64(row[2]) for
        row in eachrow(maximum) if row[1] isa AbstractString && row[2] isa Real
    )
    named = Dict{String,NamedTuple}()
    for (name, subregion) in _ISP24_THERMAL_NAMED_BUILDS
        matches = findall(value -> isequal(value, name), summary[!, 1])
        length(matches) == 1 ||
            throw(ArgumentError("2024 IASR must contain one $(name) row."))
        row = summary[only(matches), :]
        row[4] == subregion ||
            throw(ArgumentError("2024 IASR named thermal subregion differs for $(name)."))
        named[name] = (subregion = subregion, capacity_mw = Float64(row[7]))
    end
    models = Dict{Int,NamedTuple}()
    for scenario in scenarios
        objects, records = _isp_read_model_properties(
            _isp_model_path(root, 2024, scenario),
            ("Units", "Max Capacity", "Max Units Built");
            object_label = "thermal generators",
        ) do fields
            name = get(fields, "name", "")
            selected =
                haskey(named, name) || any(
                    endswith(name, " " * suffix) for
                    suffix in keys(_ISP24_THERMAL_CANDIDATES)
                )
            selected ? parse(Int, fields["object_id"]) => name : nothing
        end
        models[Int(scenario)] = (objects = objects, records = records)
    end
    return (sizes = sizes, named = named, models = models)
end

_isp2024_thermal_property(model, id, property, date) =
    _isp_plexos_property_value_at(get(model.records, (id, property), NamedTuple[]), date)

"""Reconcile 2024 cumulative Core Built minus FY-end named builds.
Check the movement identity for buckets with a Built control; retain Capacity movements
without Built controls as diagnostics rather than New Entrant stock."""
function build_isp2024_thermal_odp_residual_table(
    capacity::DataFrame,
    controls,
    sources;
    scenarios = sort!(unique(capacity.scenario_id)),
)
    tolerance_mw = _MW_MWH_TOLERANCE
    capacity_index = _isp2024_thermal_core_index(capacity)
    built_index = _isp2024_thermal_core_index(controls.built)
    retired_index = _isp2024_thermal_core_index(controls.retired)
    years = sort!([name for name in names(capacity) if occursin(r"^\d{4}-\d{2}$", name)])
    isempty(years) &&
        throw(ArgumentError("2024 Core capacity has no financial-year columns."))
    rows = NamedTuple[]
    for key in sort!(collect(keys(capacity_index)))
        scenario, region, subregion, technology = key
        scenario in scenarios || continue
        ci, bi, ri = capacity_index[key],
        get(built_index, key, nothing),
        get(retired_index, key, nothing)
        # Coal Capacity can change without a Built control; these buckets are outside
        # New Entrant build accounting. Missing Built for a buildable technology is not zero.
        bi === nothing &&
            !(technology in ("Black coal", "Brown coal")) &&
            throw(
                ArgumentError(
                    "2024 Core Built control missing for buildable thermal bucket $(key).",
                ),
            )
        opening = _isp2024_thermal_value(capacity, ci, first(years))
        model = sources.models[scenario]
        opening_date = Date(parse(Int, first(years)[1:4]) + 1, 6, 30)
        for year in years[2:end]
            date = Date(parse(Int, year[1:4]) + 1, 6, 30)
            built = bi === nothing ? 0.0 : _isp2024_thermal_value(controls.built, bi, year)
            retired =
                ri === nothing ? 0.0 : _isp2024_thermal_value(controls.retired, ri, year)
            current = _isp2024_thermal_value(capacity, ci, year)
            discrepancy = current - opening - built - retired
            bi === nothing ||
                abs(discrepancy) <= tolerance_mw ||
                throw(
                    ArgumentError(
                        "2024 Core thermal Capacity/Built/Retired disagree for $(key), FY $(year): $(discrepancy) MW.",
                    ),
                )
            named_mw = 0.0
            if technology == "Flexible gas"
                for (name, project) in sources.named
                    project.subregion == subregion || continue
                    ids = [id for (id, label) in model.objects if label == name]
                    length(ids) == 1 ||
                        throw(ArgumentError("2024 PLEXOS must contain one $(name) object."))
                    id = only(ids)
                    units = _isp2024_thermal_property(model, id, "Units", date)
                    units >= 0 || throw(ArgumentError("Negative PLEXOS Units for $(name)."))
                    maximum = _isp2024_thermal_property(model, id, "Max Capacity", date)
                    units == 0 ||
                        isapprox(maximum, project.capacity_mw; atol = _MW_MWH_TOLERANCE) ||
                        throw(
                            ArgumentError("2024 IASR/PLEXOS capacity differs for $(name)."),
                        )
                    opening_units =
                        _isp2024_thermal_property(model, id, "Units", opening_date)
                    opening_maximum =
                        _isp2024_thermal_property(model, id, "Max Capacity", opening_date)
                    addition = units * maximum - opening_units * opening_maximum
                    addition >= 0 || throw(
                        ArgumentError(
                            "2024 named post-baseline thermal capacity decreases for $(name).",
                        ),
                    )
                    named_mw += addition
                end
            end
            residual = built - named_mw
            residual >= -tolerance_mw || throw(
                ArgumentError(
                    "2024 named thermal additions exceed Core Built for $(key), FY $(year).",
                ),
            )
            push!(
                rows,
                (
                    scenario_id = scenario,
                    scenario = String(capacity[ci, :scenario]),
                    CDP = "CDP14",
                    region = region,
                    subregion = subregion,
                    core_technology = technology,
                    financial_year = year,
                    accounting_date = date,
                    availability_date = DateTime(parse(Int, year[1:4]), 7, 1),
                    core_capacity_mw = current,
                    core_opening_capacity_mw = opening,
                    dispatchable_built_mw = bi === nothing ? missing : built,
                    dispatchable_retired_mw = ri === nothing ? missing : retired,
                    named_future_build_cumulative_mw = named_mw,
                    core_identity_discrepancy_mw = discrepancy,
                    core_identity_control_status = bi === nothing ? :no_build_control :
                                                   :validated,
                    dispatchable_built_source_row = bi !== nothing && hasproperty(
                        controls.built,
                        :source_row,
                    ) ? controls.built[bi, :source_row] : missing,
                    dispatchable_retired_source_row = ri !== nothing && hasproperty(
                        controls.retired,
                        :source_row,
                    ) ? controls.retired[ri, :source_row] : missing,
                    residual_mw = abs(residual) <= tolerance_mw ? 0.0 : residual,
                    core_source_row = hasproperty(capacity, :source_row) ?
                                      capacity[ci, :source_row] : missing,
                ),
            )
        end
    end
    return DataFrame(rows)
end

function _isp2024_thermal_options(sources, scenario, subregion, date)
    model = sources.models[scenario]
    options = Dict{String,NamedTuple}()
    for (suffix, (technology, core_technology)) in _ISP24_THERMAL_CANDIDATES
        name = "$(subregion) $(suffix)"
        ids = [id for (id, label) in model.objects if label == name]
        length(ids) == 1 ||
            throw(ArgumentError("2024 PLEXOS must contain one candidate $(name)."))
        id = only(ids)
        unit = _isp2024_thermal_property(model, id, "Max Capacity", Date(2052, 6, 30))
        unit == sources.sizes[technology] ||
            throw(ArgumentError("2024 IASR/PLEXOS unit size differs for $(name)."))
        limit = _isp2024_thermal_property(model, id, "Max Units Built", date)
        isfinite(limit) && limit >= 0 ||
            throw(ArgumentError("Invalid 2024 build limit for $(name)."))
        options[technology] = (
            asset_keys = name,
            source_rows = "PLEXOS:$(name)",
            unit_size_mw = unit,
            max_units_built = limit,
            core_technology = core_technology,
        )
    end
    return options
end

# Candidates of one residual row's Core technology, with `Max Units Built` at its 30 June
# accounting date.
_isp2024_thermal_pool(sources, source) = filter(
    ((_, option),) -> option.core_technology == source.core_technology,
    _isp2024_thermal_options(
        sources,
        source.scenario_id,
        source.subregion,
        source.accounting_date,
    ),
)

"""Unitise 2024 thermal residuals into PLEXOS candidates under their dated build limits."""
build_isp2024_thermal_odp_integerisation_table(residual::DataFrame, sources) =
    _thermal_odp_integerisation_table(
        residual,
        source -> _isp2024_thermal_pool(sources, source),
    )

"""Build Core-FY unit-count events for canonical thermal Generator rows."""
function build_isp2024_thermal_odp_generator_n_events(
    integerisation::DataFrame;
    precommission_date::DateTime = DateTime(2020, 1, 1),
    kwargs...,
)
    return _thermal_generator_n_events(integerisation; precommission_date, kwargs...)
end

function _isp2024_thermal_candidate_properties(inputs_workbook, buses, candidate_keys)
    summary = read_xlsx_cells(
        inputs_workbook,
        source_spec(:new_entrant_data_summary_generators, 2024),
    )
    reliability = read_xlsx_cells(inputs_workbook, ISP24_NEW_GENERATOR_RELIABILITY_SOURCE)
    ramps = read_xlsx_cells(
        inputs_workbook,
        source_spec(:max_ramp_rates_new_entrant_maximum_ramp_rates, 2024),
    )
    minimum = read_xlsx_cells(
        inputs_workbook,
        source_spec(:gpg_min_stable_level_new_entrant_minimum_stable_levels, 2024),
    )
    sizes = read_xlsx_with_header(
        inputs_workbook,
        source_spec(:maximum_capacity_new_technologies, 2024),
    )
    result = NamedTuple[]
    property_rows = Dict{String,Tuple{Int,Int,Int,Vector{Int}}}()
    for key in sort!(collect(candidate_keys))
        suffixes = [
            suffix for
            suffix in keys(_ISP24_THERMAL_CANDIDATES) if endswith(key, " " * suffix)
        ]
        suffix = only(suffixes)
        technology = _ISP24_THERMAL_CANDIDATES[suffix][1]
        subregion = key[1:(end-length(suffix)-1)]
        matches = [
            i for i in axes(summary, 1) if
            isequal(summary[i, 1], technology) && isequal(summary[i, 4], subregion)
        ]
        length(matches) == 1 ||
            throw(ArgumentError("2024 New Entrant summary must contain one $(key) row."))
        i = only(matches)
        r, ramp, size, stable = get!(property_rows, technology) do
            (
                only(findall(value -> isequal(value, technology), reliability[:, 1])),
                only(findall(value -> isequal(value, technology), ramps[:, 1])),
                only(findall(value -> isequal(value, technology), sizes[!, 1])),
                findall(value -> isequal(value, technology), minimum[:, 1]),
            )
        end
        unit = Float64(sizes[size, 2])
        pmin =
            isempty(stable) && startswith(technology, "OCGT") ? 0.0 :
            Float64(minimum[only(stable), 2]) * unit
        bus = buses[only(findall(value -> isequal(value, subregion), buses.name)), :]
        number(column) = Float64(summary[i, column])
        push!(
            result,
            (
                asset_key = key,
                name = key,
                technology = technology,
                fuel = technology == "Biomass" ? "Biomass" : "Natural Gas",
                subregion = subregion,
                region = String(summary[i, 3]),
                id_bus = Int(bus.id_bus),
                unit_size_mw = unit,
                latitude = Float64(bus.latitude),
                longitude = Float64(bus.longitude),
                fullout = Float64(reliability[r, 2]) / 100,
                partialout = reliability[r, 3] / 100,
                mttrfull = Float64(reliability[r, 4]),
                mttrpart = reliability[r, 5],
                derate = reliability[r, 6] / 100,
                new_entrant_pmin = pmin,
                new_entrant_rup = ramps[ramp, 2],
                new_entrant_rdw = ramps[ramp, 3],
                new_entrant_srmc = number(23),
                new_entrant_fuel_cost = number(20),
                new_entrant_vom = number(18),
                new_entrant_fom = number(17),
                new_entrant_heat_rate = number(19),
                new_entrant_auxiliary_load = number(22),
                new_entrant_emissions_kg_per_mwh = number(21),
                source_row = i + 8,
            ),
        )
    end
    return DataFrame(result)
end

function _isp2024_thermal_generator_row(asset, order; unknown = Symbol[])
    row = _thermal_new_entrant_generator_row(asset, order; unknown)
    # Bus coordinates are a subregional reference proxy; the physical plant site remains unknown.
    return merge(
        row,
        (id_bus = asset.id_bus, latitude = asset.latitude, longitude = asset.longitude),
    )
end

"""Prepare 2024 ODP thermal candidate rows, unit evidence and complete-horizon count events.
Evaluate named stock and option bounds at 30 June FY end; publish each Core FY count on
1 July FY start. Candidate economics retain the 2024 workbook summary snapshot.
GG's large/small counts are an explicit deterministic reconstruction, not solved builds."""
function build_isp2024_thermal_odp_inputs(
    inputs_workbook::ISP2024InputsWorkbook,
    core_capacity::DataFrame,
    root::AbstractString,
    scenarios;
    buses::DataFrame,
    controls = read_isp2024_thermal_core_controls(root, scenarios),
)
    sources = read_isp2024_thermal_model_sources(inputs_workbook, root, scenarios)
    residual = build_isp2024_thermal_odp_residual_table(
        core_capacity,
        controls,
        sources;
        scenarios,
    )
    integerisation = build_isp2024_thermal_odp_integerisation_table(residual, sources)
    # Every candidate PLEXOS lets build gets a Generator row, including one Core never builds.
    enabled = unique(
        option.asset_keys for source in eachrow(residual) for
        option in values(_isp2024_thermal_pool(sources, source)) if
        option.max_units_built > 0
    )
    # Static IDs cover every IASR candidate, every subregion with every technology, so a
    # build of other scenarios gives each candidate the same ID.
    identity_properties = _isp2024_thermal_candidate_properties(
        inputs_workbook,
        buses,
        [
            "$(bus) $(suffix)" for bus in buses.name for
            suffix in keys(_ISP24_THERMAL_CANDIDATES)
        ],
    )
    identity_rows = DataFrame([
        _isp2024_thermal_generator_row(asset, order) for
        (order, asset) in enumerate(eachrow(identity_properties))
    ])
    properties = filter(:asset_key => in(Set(enabled)), identity_properties)
    unknown = [Symbol[] for _ = 1:nrow(properties)]
    rows =
        isempty(properties) ? _empty_thermal_generator_rows() :
        DataFrame([
            _isp2024_thermal_generator_row(asset, order; unknown = unknown[order]) for
            (order, asset) in enumerate(eachrow(properties))
        ])
    candidate_identities = Dict(
        (Int(scenario), String(asset.subregion), String(asset.technology)) =>
            String(asset.asset_key) for scenario in scenarios for
        asset in eachrow(properties)
    )
    events = build_isp2024_thermal_odp_generator_n_events(
        integerisation;
        scenarios = collect(Int, scenarios),
        candidate_identities,
        canonical_asset_keys = enabled,
    )
    records = NamedTuple[]
    details = Dict{String,NamedTuple}()
    for (i, row) in enumerate(eachrow(rows))
        _push_generator_unit_evidence!(
            records,
            details,
            row;
            site = _generator_site_evidence(missing, missing),
            investment = true,
            partition = :unit_partition_unverified,
            unit_count = row.n,
            source_ref = "isp2024:new_entrant_data_summary:$(properties[i, :source_row])|PLEXOS:$(row.asset_key)",
            unknown_parameters = unknown[i],
        )
    end
    return (
        rows = rows,
        identity_rows = identity_rows,
        unit_evidence = _generator_unit_evidence_frame(records),
        details = details,
        n_events = events,
        residual = residual,
        integerisation = integerisation,
        properties = properties,
        economics_basis = (
            source = :new_entrant_data_summary,
            scenario = "Green Energy Exports",
            fuel_cost_financial_year = "2047-48",
            emissions_financial_year = "2051-52",
        ),
    )
end
