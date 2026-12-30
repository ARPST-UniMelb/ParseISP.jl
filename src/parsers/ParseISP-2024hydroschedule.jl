# Converts m³/s to MW.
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

function _isp2024_hydro_scenarios(scenarios)
    selected = unique(Int.(collect(scenarios)))
    for scenario_id in selected
        haskey(ParseISP.ISP24_SCENARIO_NAME_BY_ID, scenario_id) ||
            throw(ArgumentError("Unknown 2024 ISP hydro scenario $(scenario_id)."))
    end
    return [(id = id, name = ParseISP.ISP24_SCENARIO_NAME_BY_ID[id]) for id in selected]
end

"""Call `f(table, filepath, scenario_id, file_name)` for each 2024 ISP hydro trace of `source`
whose file name starts with `prefix`, for every asset inflow group and scenario."""
function _isp2024_each_hydro_trace(f, assets, model_dir, scenarios, prefix, source)
    for (scenario_id, scenario) in _isp2024_hydro_scenarios(scenarios)
        hydro_scenario = ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO[scenario]
        for file_name in unique(String.(skipmissing(assets.inflow_group)))
            startswith(file_name, prefix) || continue
            filepath = ParseISP.source_path(
                model_dir,
                source;
                scenario = scenario,
                file_name = file_name,
                hydro_scenario = hydro_scenario,
            )
            f(ParseISP.read_csv_source(filepath, source), filepath, scenario_id, file_name)
        end
    end
    return nothing
end

function _isp2024_hydro_inflows(
    assets::DataFrame,
    model_dir::AbstractString;
    scenarios = collect(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)),
)
    inflows = _empty_hydro_inflows()
    _isp2024_each_hydro_trace(
        assets,
        model_dir,
        scenarios,
        "MonthlyNaturalInflow",
        ISP24_HYDRO_NATURAL_INFLOW_TRACE_SOURCE,
    ) do inflow_data, filepath, scenario_id, file_name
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
    return inflows
end

function _isp2024_hydro_annual_limits(
    assets::DataFrame,
    model_dir::AbstractString;
    scenarios = collect(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)),
)
    annual = _empty_hydro_annual_limits()
    _isp2024_each_hydro_trace(
        assets,
        model_dir,
        scenarios,
        "MaxEnergyYear",
        ISP24_HYDRO_ANNUAL_ENERGY_TRACE_SOURCE,
    ) do inflow_data, filepath, scenario_id, file_name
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
Table 1 financial year of each copy, as average GW from July to June."""
function _isp2024_snowy_plexos_2023(root::AbstractString, scenarios)
    result = Dict{Int,Dict{Int,Vector{Float64}}}()
    for (scenario_id, _) in _isp2024_hydro_scenarios(scenarios)
        copies = Dict{Int,Vector{Float64}}()
        path = _isp_model_path(root, ISP24(), scenario_id)
        for row in eachrow(_isp2024_read_snowy_natural_inflow(path))
            # PLEXOS dates each financial year's Snowy hydrology one year after Table 1.
            start = financial_year_start_year(row.date) - 1
            _isp_hydro_clock_year(ISP24(), start) == 2023 || continue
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

"""Build the 2024 ISP Snowy scheme inflow, one row per scenario and month dated the 1st, in the
month's average GW. With `reference_year = 4006`, each financial year uses its Table 1
hydrological year. Any other reference year repeats its own hydrological year. That year's
monthly `block` GWh (`Dry` for 2006-07) is spread evenly over each month's hours. 2022-23 takes
a `plexos_2023` copy instead: the financial year's own with 4006, otherwise the first. With
`climate_factor_hydro_inflow`, the block takes the climate scalar of each financial year and a
PLEXOS copy that of the next one, as published; without it, no month holds one."""
function build_monthly_snowy(
    block::AbstractDict,
    plexos_2023::AbstractDict;
    scenarios,
    reference_year::Integer,
    climate_scalars,
    climate_factor_hydro_inflow::Bool,
)
    reftrace = _isp_reftrace(ISP24())
    rolling = reference_year == reftrace.reference_year
    scenario = Int[]
    dates = DateTime[]
    values = Float64[]
    for scenario_id in scenarios,
        financial_year_start = reftrace.first_financial_year:reftrace.last_financial_year

        year =
            rolling ? _isp_hydro_clock_year(ISP24(), financial_year_start) :
            _isp_hydro_year_for_reference(ISP24(), reference_year)
        # `climate_scalars` is still required when `climate_factor_hydro_inflow = false`.
        # AEMO's 2024 PLEXOS `2022-23` Snowy inflows already include the climate factor and must be unscaled before optionally reapplying it.
        by_year = climate_scalars[(
            _hydro_climate_area(ISP24(), "SNOWY_SCHEME"),
            Int(scenario_id),
        )]
        month_starts = [Date(financial_year_start, 7, 1) + Month(offset) for offset = 0:11]
        months, factor_year = if year == 2023
            copies = plexos_2023[Int(scenario_id)]
            source_year = rolling ? financial_year_start : minimum(keys(copies))
            copies[source_year] ./ by_year[source_year+1], financial_year_start + 1
        else
            label = year == "2007 (Dry)" ? "Dry" : string(year)
            gwh = get(block, label, nothing)
            gwh === nothing && throw(
                ArgumentError(
                    "The 2024 ISP Snowy scheme inflow block has no $(label) row.",
                ),
            )
            gwh ./ (Dates.daysinmonth.(month_starts) .* 24), financial_year_start
        end
        climate_factor_hydro_inflow && (months = months .* by_year[factor_year])
        append!(scenario, fill(Int(scenario_id), 12))
        append!(dates, DateTime.(month_starts))
        append!(values, months)
    end
    return DataFrame(scenario = scenario, date = dates, value = values)
end

"""Return the `Hydro Climate Factor` area of a 2024 ISP trace file, `MaxEnergyYear`
constraint, or the Snowy scheme."""
function _hydro_climate_area(::ISP24, name::AbstractString)
    name in ("Barron Gorge Constraint", "Kareeya Constraint") && return "North Queensland"
    name == "HT Annual Storage Constraint" && return "Tasmania"
    startswith(name, "MonthlyNaturalInflow_") && return "Tasmania"
    return "South QLD, NSW, VIC"
end

# NOTE: AEMO's released 2024 ISP hydro inputs already hold the workbook `Hydro Climate Factor`:
# each value is the historical one times `1 + factor`. The scenario ratios of each source match
# one column of the sheet and no other:
# - Tasmanian `MonthlyNaturalInflow`: the financial year that dates the row.
# - `MaxEnergyYear`: the financial year after the limit's own.
# - PLEXOS Snowy `Natural Inflow`: the financial year that dates the row, which is the one after
#   the Table 1 year that ParseISP gives its hydrology.
# ParseISP removes the factor and adds it back with the same column, so that a rolling build
# keeps AEMO's values and a single reference year follows the same rule.
# NOTE: the IASR Snowy block is historical and holds no factor, so ParseISP applies it. The
# sheet says that the factor "is applied as a scalar to the historical inflow reference years",
# and AEMO's PLEXOS Snowy inflow for the same hydrological years holds it.
"""
Read the 2024 ISP hydro inflow sources for `scenarios` without any output identity. `snowy` holds one Snowy monthly table per entry of `reference_years`. When `reference_years` holds any year other than 4006, `library` keeps every trace row without its climate factor, with its financial and hydrological year, and the per-reference-year builders apply the `climate_scalars` of each target year. `climate_factor_hydro_inflow=false` leaves the climate factor out of every table and returns `climate_scalars=nothing`.
"""
function read_isp2024_hydro_inflow_sources(
    paths,
    inputs_workbook::ISP2024InputsWorkbook;
    scenarios,
    reference_years = [4006],
    climate_factor_hydro_inflow::Bool,
)
    descriptors = _isp2024_hydro_source_descriptors()
    gen = _isp2024_hydro_inflows(descriptors, paths.model_dir; scenarios)
    annual = _isp2024_hydro_annual_limits(descriptors, paths.model_dir; scenarios)
    block = read_isp2024_snowy_block(inputs_workbook)
    plexos_2023 = _isp2024_snowy_plexos_2023(dirname(paths.model_dir), scenarios)
    climate_scalars = read_isp2024_hydro_climate_scalars(inputs_workbook)
    snowy = Dict(
        Int(reference_year) => build_monthly_snowy(
            block,
            plexos_2023;
            scenarios = [scenario.id for scenario in _isp2024_hydro_scenarios(scenarios)],
            reference_year,
            climate_scalars,
            climate_factor_hydro_inflow,
        ) for reference_year in unique(reference_years)
    )
    unscaled = map(
        rows -> _scale_hydro_climate(/, ISP24(), rows, climate_scalars),
        (; gen, annual),
    )
    library =
        any(!=(4006), reference_years) ?
        map(rows -> _hydro_year_library(rows, ISP24()), unscaled) : nothing
    applied_scalars = climate_factor_hydro_inflow ? climate_scalars : nothing
    return (;
        map(rows -> _scale_hydro_climate(*, ISP24(), rows, applied_scalars), unscaled)...,
        snowy = snowy,
        library = library,
        climate_scalars = applied_scalars,
        source_paths = (
            model_dir = String(paths.model_dir),
            inputs_workbook = String(paths.inputs_workbook),
        ),
    )
end

"""Bind already-read 2024 ISP hydro sources to one static build's generator and ESS rows.

The ESS mapping is bound only when the static build carries Tumut 3; otherwise
`_isp_ess_hydro_inflow` raises the missing-storage error if it is asked for."""
function _isp_bind_hydro_inflow_inputs(
    ::ISP24,
    hydro_inputs::NamedTuple,
    ts::ParseISPtimeStatic,
)
    assets = _isp2024_hydro_assets(ts)
    _hydro_require_grouped_assets(assets, hydro_inputs.gen, "2024 ISP")
    ess_mapping = any(==("Tumut 3"), ts.ess.name) ? _isp2024_ess_hydro_mapping(ts) : nothing
    return merge(hydro_inputs, (; assets, ess_mapping))
end

function _isp2024_reference_snowy(hydro_inputs::NamedTuple, reference_year::Integer)
    snowy = get(hydro_inputs.snowy, Int(reference_year), nothing)
    snowy === nothing && throw(
        ArgumentError(
            "2024 ISP hydro inputs were loaded without reference year $(reference_year).",
        ),
    )
    return snowy
end

"""
Build the 2024 ISP Generator hydro inflow schedule. `reference_year=4006` reads the released rolling sequence. Any other reference year repeats the hydrological year that Table 1 of the 2024 ISP PLEXOS Model Instructions pairs with it in every target year.
"""
function _isp_generator_hydro_inflow(
    ::ISP24,
    problems::DataFrame,
    ts::ParseISPtimeStatic,
    hydro_inputs::NamedTuple;
    reference_year::Integer,
)
    snowy = _isp2024_reference_snowy(hydro_inputs, reference_year)
    return _generator_hydro_window(ISP24(), problems, hydro_inputs, reference_year, snowy)
end

"""Build ESS inflow from prepared 2024 inputs using `build_ess_hydro_inflow_schedule`.
Tumut 3 receives Snowy inflow through dam shares and its linked generator. `reference_year` selects the Snowy table as in
`_isp_generator_hydro_inflow`."""
function _isp_ess_hydro_inflow(
    ::ISP24,
    problems::DataFrame,
    ts::ParseISPtimeStatic,
    hydro_inputs::NamedTuple;
    reference_year::Integer,
)
    mapping = hydro_inputs.ess_mapping
    # Without Tumut 3 the bind leaves no mapping; rebuilding it raises the missing-storage error.
    mapping === nothing && (mapping = _isp2024_ess_hydro_mapping(ts))
    assets = hydro_inputs.assets
    snowy = _isp2024_reference_snowy(hydro_inputs, reference_year)
    return build_ess_hydro_inflow_schedule(problems, mapping, assets, snowy)
end
