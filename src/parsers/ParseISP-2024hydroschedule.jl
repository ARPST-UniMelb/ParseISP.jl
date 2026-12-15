"""2024 ISP hydro inflow adapters. Source reading, unit normalisation, and identity resolution
only; every schedule row is materialised by the shared hydro builders."""

"""Convert one 2024 ISP natural-inflow trace value into the equivalent power that the shared
hydro schedule builders consume."""
_isp2024_hydro_inflow_equivalent_mw(inflow) =
    Float64(inflow) *
    HYDRO2024_INFLOW_WATER_DENSITY_KG_PER_M3 *
    HYDRO2024_INFLOW_GRAVITY_M_PER_S2 *
    HYDRO2024_INFLOW_UNIFORM_HEAD_M *
    HYDRO2024_INFLOW_UNIFORM_EFFICIENCY / 1e6

"""Return a 2024 ISP hydro Generator row's unit count: its station's count in
`PROPERTIES_BY_STATION`, the count the parser gives static `n` before future rows start at zero."""
_isp2024_hydro_unit_count(row) = _generator_station_properties(row.name).n

function _isp2024_hydro_assets(ts::ParseISPtimeStatic)
    hydro = sort(filter(row -> _is_hydro_generator(row.fuel), ts.gen), :id_gen)
    assets = _empty_hydro_assets()
    snowy_groups = Dict(
        String(name) => String(group_name) for
        (group_name, names) in ParseISP.SNOWY_HYDRO_GROUPS for name in names
    )
    for (output_order, row) in enumerate(eachrow(hydro))
        id_gen = Int(row.id_gen)
        name = String(row.name)
        inflow_group = get(ParseISP.TRACE_FILE_BY_HYDRO_STATION, name, missing)
        constraint = get(ParseISP.CONSTRAINT_BY_HYDRO_STATION, name, missing)
        dam = get(ParseISP.HYDRO_DAMS_GENS, name, missing)
        dam_share = ismissing(dam) ? missing : get(ParseISP.DAM_SHARES, dam, 0.0)
        unit_count = _isp2024_hydro_unit_count(row)
        push!(
            assets,
            (
                output_order = output_order,
                asset_key = string(row.name),
                id_gen = id_gen,
                pmax = Float64(row.pmax),
                unit_count = unit_count,
                total_capacity_mw = Float64(row.capacity) * unit_count,
                inflow_group = inflow_group,
                constraint = constraint,
                snowy_group = get(snowy_groups, name, missing),
                dam = dam,
                dam_share = dam_share,
                source_row = missing,
            ),
        )
    end
    return assets
end

function _isp2024_ess_hydro_mapping(ts)
    tumut_ps = filter(row -> row.name == "Tumut 3", ts.ess)
    isempty(tumut_ps) &&
        throw(ArgumentError("Tumut 3 storage asset is required for hydro ESS inflows"))
    id_tumut = Int(tumut_ps.id_ess[1])
    mapping = DataFrame(
        id_ess = Int[],
        linked_id_gen = Int[],
        dam = String[],
        dam_share = Float64[],
        source_row = Int[],
    )
    dams = ParseISP.HYDRO_DAMS_STORAGE["Tumut 3"]
    linked_id_gen =
        only(ts.gen.id_gen[ts.gen.name .== ParseISP.HYDRO_STORAGE_GEN["Tumut 3"]])
    for (source_row, dam) in enumerate(dams)
        push!(
            mapping,
            (;
                id_ess = id_tumut,
                linked_id_gen = Int(linked_id_gen),
                dam = String(dam),
                dam_share = Float64(get(ParseISP.DAM_SHARES, dam, 0.0)),
                source_row,
            ),
        )
    end
    return mapping
end

"""List every inflow-file and annual-constraint descriptor from the 2024 hydro parameters, before static projection.
Binding rejects natural-inflow groups without static generators."""
function _isp2024_hydro_source_descriptors()
    names = sort!(collect(keys(ParseISP.TRACE_FILE_BY_HYDRO_STATION)))
    return DataFrame(
        inflow_group = [ParseISP.TRACE_FILE_BY_HYDRO_STATION[name] for name in names],
        constraint = [
            get(ParseISP.CONSTRAINT_BY_HYDRO_STATION, name, missing) for name in names
        ],
    )
end

"""Return the validated, de-duplicated 2024 ISP scenario IDs and their source names."""
function _isp2024_hydro_scenarios(scenarios)
    selected = unique(Int.(collect(scenarios)))
    for scenario_id in selected
        haskey(ParseISP.ISP24_SCENARIO_NAME_BY_ID, scenario_id) ||
            throw(ArgumentError("Unknown 2024 ISP hydro scenario $(scenario_id)."))
    end
    return [(id = id, name = ParseISP.ISP24_SCENARIO_NAME_BY_ID[id]) for id in selected]
end

function _isp2024_hydro_inflows(
    assets::DataFrame,
    model_dir::AbstractString;
    scenarios = collect(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)),
)
    inflows = _empty_hydro_inflows()
    for (scenario_id, scenario) in _isp2024_hydro_scenarios(scenarios)
        hydro_scenario = ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO[scenario]
        for file_name in unique(String.(skipmissing(assets.inflow_group)))
            startswith(file_name, "MonthlyNaturalInflow") || continue
            filepath = ParseISP.source_path(
                model_dir,
                ISP24_HYDRO_NATURAL_INFLOW_TRACE_SOURCE;
                scenario = scenario,
                file_name = file_name,
                hydro_scenario = hydro_scenario,
            )
            inflow_data =
                ParseISP.read_csv_source(filepath, ISP24_HYDRO_NATURAL_INFLOW_TRACE_SOURCE)
            _hydro_inflow_rows!(
                inflows,
                inflow_data,
                filepath,
                scenario_id,
                file_name,
                _isp2024_hydro_inflow_equivalent_mw;
                month_starts = true,
            )
        end
    end
    return inflows
end

function _isp2024_hydro_annual_limits(
    assets::DataFrame,
    model_dir::AbstractString;
    scenarios = collect(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)),
)
    annual = _empty_hydro_annual_limits()
    for (scenario_id, scenario) in _isp2024_hydro_scenarios(scenarios)
        hydro_scenario = ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO[scenario]
        for file_name in unique(String.(skipmissing(assets.inflow_group)))
            startswith(file_name, "MaxEnergyYear") || continue
            filepath = ParseISP.source_path(
                model_dir,
                ISP24_HYDRO_ANNUAL_ENERGY_TRACE_SOURCE;
                scenario = scenario,
                file_name = file_name,
                hydro_scenario = hydro_scenario,
            )
            inflow_data =
                ParseISP.read_csv_source(filepath, ISP24_HYDRO_ANNUAL_ENERGY_TRACE_SOURCE)
            file_assets = assets[
                [
                    !ismissing(value) && String(value) == file_name for
                    value in assets.inflow_group
                ],
                :,
            ]
            for constraint in unique(String.(skipmissing(file_assets.constraint)))
                column = Symbol(constraint)
                column in propertynames(inflow_data) || continue
                _hydro_annual_rows!(annual, inflow_data, filepath, scenario_id, column)
            end
        end
    end
    return annual
end

# NOTE: AEMO's 2024 ISP PLEXOS model places the Snowy hydrology one financial year after Table 1
# of the 2024 ISP PLEXOS Model Instructions (p. 6). Matched against the 2024 IASR `Hydro Scheme
# Inflows` Snowy block, the row dated 1 July Y holds Table 1's hydrological year for the
# financial year from 1 July Y-1: by monthly shape, 18 of the 29 years match that reading and 2
# the dated one (the rest tie), and the realigned annual energy is 0.79 times the block (0.61
# for the dry year) with correlation 1.000 over 25 years. The model therefore runs the 2006-07
# dry year in FY2030-31 rather than FY2029-30, and 2022-23 in FY2029-30. The same model's
# `MaxEnergyYear` `Guthega Constraint` and its dated Tasmanian traces follow Table 1 and are
# driest in FY2029-30. ParseISP reads Snowy by Table 1 from the IASR block, like the other 2024
# ISP hydro inputs, and takes from PLEXOS only the 2022-23 months the block lacks.
"""Return each scenario's PLEXOS Snowy months for the 2022-23 hydrological year, keyed by the
financial year of each copy, as average GW from July to June."""
function _isp2024_snowy_plexos_2023(root::AbstractString, scenarios)
    result = Dict{Int,Dict{Int,Vector{Float64}}}()
    for (scenario_id, _) in _isp2024_hydro_scenarios(scenarios)
        copies = Dict{Int,Vector{Float64}}()
        path = _isp_model_path(root, 2024, scenario_id)
        for row in eachrow(_isp2024_read_snowy_natural_inflow(path))
            start = financial_year_start_year(row.date)
            # PLEXOS dates each financial year's Snowy hydrology one year after Table 1.
            _isp_hydro_clock_year(2024, start - 1) == 2023 || continue
            months = get!(copies, start, zeros(12))
            efficiency = ParseISP.HYDRO2024_SNOWY_EFFICIENCY_MW_PER_M3S[row.storage]
            months[mod(month(row.date)-7, 12)+1] += row.inflow_m3s * efficiency / 1000
        end
        isempty(copies) && throw(
            ArgumentError("ISP PLEXOS model XML $(path) has no Snowy 2022-23 inflow."),
        )
        result[scenario_id] = copies
    end
    return result
end

"""Build the 2024 ISP Snowy scheme inflow as one row per scenario and month at the 1st, in the
month's average GW. Each financial year from 1 July `y` of the RefYear4006 sequence takes the
hydrological year `hydro_year(y)`, by default its Table 1 year: the `block` row for that year
(`Dry` for 2006-07), spread evenly over the month's hours, or for 2022-23 the `plexos_2023`
copy nearest the year PLEXOS places it."""
function build_monthly_snowy(
    block::AbstractDict,
    plexos_2023::AbstractDict;
    scenarios,
    hydro_year = financial_year_start -> _isp_hydro_clock_year(2024, financial_year_start),
)
    reftrace = _isp_reftrace(Val(2024))
    scenario = Int[]
    dates = DateTime[]
    values = Float64[]
    for scenario_id in scenarios,
        financial_year_start = reftrace.first_financial_year:reftrace.last_financial_year

        year = hydro_year(financial_year_start)
        month_starts = [Date(financial_year_start, 7, 1) + Month(offset) for offset = 0:11]
        months = if year == 2023
            copies = plexos_2023[Int(scenario_id)]
            # PLEXOS holds a financial year's Table 1 hydrology in the row dated a year later.
            copies[_nearest_hydro_copy(collect(keys(copies)), financial_year_start + 1)]
        else
            label = year == "2007 (Dry)" ? "Dry" : string(year)
            gwh = get(block, label, nothing)
            gwh === nothing && throw(
                ArgumentError(
                    "The 2024 ISP Snowy scheme inflow block has no $(label) row.",
                ),
            )
            gwh ./ (Dates.daysinmonth.(month_starts) .* 24)
        end
        append!(scenario, fill(Int(scenario_id), 12))
        append!(dates, DateTime.(month_starts))
        append!(values, months)
    end
    return DataFrame(scenario = scenario, date = dates, value = values)
end

function _isp2024_hydro_snowy_monthly(
    block::AbstractDict,
    plexos_2023::AbstractDict;
    scenarios,
    hydro_year,
)
    source = build_monthly_snowy(block, plexos_2023; scenarios, hydro_year)
    return DataFrame(
        source_row = collect(1:nrow(source)),
        scenario = source.scenario,
        date = source.date,
        value = source.value,
    )
end

"""Read the 2024 ISP hydro inflow sources for `scenarios` without any output identity.

`snowy` holds one Snowy monthly table per entry of `reference_years`: 4006 reads each financial
year's Table 1 hydrological year, and any other year the hydrological year Table 1 pairs with it
in every financial year. When `reference_years` holds any year other than 4006, `library` keeps
every trace row with its financial and hydrological year, which the per-reference-year builders
rearrange onto the target years."""
function read_isp2024_hydro_inflow_sources(
    paths,
    inputs_workbook::ISP2024InputsWorkbook;
    scenarios,
    reference_years = [4006],
)
    descriptors = _isp2024_hydro_source_descriptors()
    gen = _isp2024_hydro_inflows(descriptors, paths.model_dir; scenarios)
    annual = _isp2024_hydro_annual_limits(descriptors, paths.model_dir; scenarios)
    clock = (_, financial_year_start) -> _isp_hydro_clock_year(2024, financial_year_start)
    block = read_isp2024_snowy_block(inputs_workbook)
    plexos_2023 = _isp2024_snowy_plexos_2023(dirname(paths.model_dir), scenarios)
    snowy = Dict(
        Int(reference_year) => _isp2024_hydro_snowy_monthly(
            block,
            plexos_2023;
            scenarios = [scenario.id for scenario in _isp2024_hydro_scenarios(scenarios)],
            hydro_year = reference_year == 4006 ? (start -> clock(nothing, start)) :
                         (_ -> _isp_hydro_year_for_reference(2024, reference_year)),
        ) for reference_year in unique(reference_years)
    )
    library =
        any(!=(4006), reference_years) ?
        (
            gen = _hydro_year_library(gen, clock),
            annual = _hydro_year_library(annual, clock),
        ) : nothing
    return (
        gen = gen,
        annual = annual,
        snowy = snowy,
        library = library,
        source_paths = (
            model_dir = String(paths.model_dir),
            inputs_workbook = String(paths.inputs_workbook),
        ),
    )
end

"""Bind already-read 2024 ISP hydro sources to one static build's generator and ESS rows.

The ESS mapping is bound only when the static build carries Tumut 3; otherwise
`build_isp2024_ess_hydro_inflow` raises the missing-storage error if it is asked for."""
function _isp2024_bind_hydro_inflow_inputs(hydro_inputs::NamedTuple, ts::ParseISPtimeStatic)
    assets = _isp2024_hydro_assets(ts)
    _hydro_require_grouped_assets(assets, hydro_inputs.gen, "2024 ISP")
    ess_mapping = any(==("Tumut 3"), ts.ess.name) ? _isp2024_ess_hydro_mapping(ts) : nothing
    return merge(hydro_inputs, (; assets, ess_mapping))
end

"""Return the Snowy monthly table read for `reference_year`."""
function _isp2024_reference_snowy(hydro_inputs::NamedTuple, reference_year::Integer)
    snowy = get(hydro_inputs.snowy, Int(reference_year), nothing)
    snowy === nothing && throw(
        ArgumentError(
            "2024 ISP hydro inputs were loaded without reference year $(reference_year).",
        ),
    )
    return snowy
end

"""Return one window's trace inflows, annual limits, and Snowy monthly table for `reference_year`."""
function _isp2024_window_hydro(
    hydro_inputs::NamedTuple,
    problems::DataFrame,
    reference_year,
)
    snowy = _isp2024_reference_snowy(hydro_inputs, reference_year)
    reference_year == 4006 && return (
        inflows = scope_hydro_inflows(hydro_inputs.gen, problems),
        annual = scope_hydro_annual(hydro_inputs.annual, problems),
        snowy,
    )
    hydro_year = _reference_hydro_year(hydro_inputs, 2024, reference_year)
    return (
        inflows = _reference_hydro_inflows(
            hydro_inputs.library.gen,
            problems,
            hydro_year;
            net = false,
        ),
        annual = _reference_hydro_annual(hydro_inputs.library.annual, problems, hydro_year),
        snowy,
    )
end

"""Build the 2024 ISP Generator hydro inflow schedule from prepared inputs.

`hydro_inputs` holds `gen`, `annual`, and `snowy`, and the `assets` bound from the same static
build by `_isp2024_bind_hydro_inflow_inputs`. `reference_year=4006` reads the released
rolling sequence; any other reference year reads the hydrological year paired with it in
Table 1 of the 2024 ISP PLEXOS Model Instructions (for example, 2015 reads the 2006-07 dry
year) in every target year."""
function build_isp2024_generator_hydro_inflow(
    problems::DataFrame,
    ts::ParseISPtimeStatic,
    hydro_inputs::NamedTuple;
    reference_year::Integer = 4006,
)
    assets = hydro_inputs.assets
    window = _isp2024_window_hydro(hydro_inputs, problems, reference_year)
    return build_generator_hydro_inflow_schedule(
        problems,
        assets,
        window.inflows,
        window.annual,
        window.snowy,
    )
end

"""Build ESS inflow from prepared 2024 inputs using `build_ess_hydro_inflow_schedule`.
Tumut 3 receives Snowy inflow through dam shares and its linked generator. `reference_year` selects the Snowy table as in
`build_isp2024_generator_hydro_inflow`."""
function build_isp2024_ess_hydro_inflow(
    problems::DataFrame,
    ts::ParseISPtimeStatic,
    hydro_inputs::NamedTuple;
    reference_year::Integer = 4006,
)
    mapping = hydro_inputs.ess_mapping
    # Without Tumut 3 the bind leaves no mapping; rebuilding it raises the missing-storage error.
    mapping === nothing && (mapping = _isp2024_ess_hydro_mapping(ts))
    assets = hydro_inputs.assets
    snowy = _isp2024_reference_snowy(hydro_inputs, reference_year)
    return build_ess_hydro_inflow_schedule(problems, mapping, assets, snowy)
end
