#src # NOTE: Purpose: Explain the 2024 hydro trace, annual limit, and Snowy inflow mappings.
# # 2024 ISP: Hydro parameters and constants
#
# These tables show which AEMO input gives the inflow of each hydro station in the 2024 ISP: a natural inflow trace, an annual energy limit, or a share of the Snowy scheme.
# `Generator_inflow_sched` and `ESS_inflow_sched` give the resulting inflow, and [Hydro inflow](../../../editions/isp2024.md#Hydro-inflow) explains how each input becomes MW.
#
# The [2023 Inputs, Assumptions and Scenarios Report, pp. 97–98](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=97) describes the hydro schemes and their annual and seasonal inflows.
# ParseISP chose the input of each station and the shares of the Snowy inflow.

using ParseISP
using DataFrames

# ## Hydro trace assignments
#
# `trace_family` gives the input of each station:
#
# - **`MonthlyNaturalInflow_*`:** a natural inflow trace.
# - **`MaxEnergyYear_LT_*`:** an annual energy limit.
# - **`SNOWY_SCHEME`:** a share of the monthly energy of the Snowy scheme ([Snowy scheme allocations](#Snowy-scheme-allocations)).
#
# `ParseISP.TRACE_FILE_BY_HYDRO_STATION` contains this table.

hydro_trace_assignments = DataFrame([
    (generator = name, trace_family = trace_family) for (name, trace_family) in
    sort(collect(ParseISP.TRACE_FILE_BY_HYDRO_STATION); by = first)
])
hydro_trace_assignments

# ## Annual energy limits
#
# Each station with an annual energy limit takes it from one column of AEMO's `MaxEnergyYear_LT` file.
# AEMO publishes one file for each scenario, such as `Traces/hydro/MaxEnergyYear_LT_RefYear4006_StepChange.csv` for Step Change.
# Stations with the same `limit_name` share one limit, and ParseISP divides its energy between their units by capacity.
# `ParseISP.CONSTRAINT_BY_HYDRO_STATION` contains this table.

annual_energy_limits = DataFrame([
    (generator = name, limit_name = limit_name) for (name, limit_name) in
    sort(collect(ParseISP.CONSTRAINT_BY_HYDRO_STATION); by = first)
])
annual_energy_limits

# ## Hydrological reference years
#
# Table 1 of the [2024 ISP PLEXOS Model Instructions, p. 6](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6) gives each financial year a Hydrological Reference Year, which is the historical year of its inflow.
# It equals the Reference Year except in FY2029–30 and FY2043–44, which have the inflow of the dry year FY2006–07.
# The Snowy inflow, the Tasmanian inflow traces, and the `MaxEnergyYear` limits all follow this sequence, which is the `hydro` field of `ParseISP.ISP24_REFTRACE4006_SEQUENCE`.
# Demand, solar, and wind follow the other two columns of Table 1 ([2024 ISP: Parameters and mappings](parameters-and-mappings.md)).
#
# AEMO's [Figure 41, “Hydro inflow variability across reference weather years – Snowy Hydro”](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=99) shows how much the Snowy inflow differs between historical years.
# The `Hydro Scheme Inflows` worksheet gives this inflow as energy for each month, with the dry year in the row `Dry`.
# ParseISP divides the energy of each month by the hours in the month, and each Snowy station and Tumut 3 receives a share of the resulting MW ([Snowy scheme allocations](#Snowy-scheme-allocations)).
# The worksheet has no Snowy row for FY2022–23, so for this hydrological year ParseISP uses the `Natural Inflow` of `Murray Pondage` and `Tumut Pondage` in AEMO's 2024 PLEXOS model of each scenario, multiplied by the `Efficiency Incr` of each storage (`ParseISP.HYDRO2024_SNOWY_EFFICIENCY_MW_PER_M3S`).
#
# The table gives the hydrological year of each financial year with `reftrace = 4006`, the default.
# Each `hydrological_year` label is the calendar year in which that hydrological year ends, so `2019` is FY2018–19.
#
# With a historical reference year, the inflow of one hydrological year repeats in every financial year, and ParseISP takes its first copy in the traces, starting from FY2024–25.
# The hydrological year is the same as the reference year, except that `reftrace = 2015` has the dry year FY2006–07, as in FY2029–30 of Table 1.

reftrace = ParseISP._isp_reftrace(ISP24())
hydrological_years = DataFrame([
    (
        financial_year = "$(y)-$(lpad(string((y + 1) % 100), 2, '0'))",
        hydrological_year = string(ParseISP._isp_hydro_clock_year(ISP24(), y)),
    ) for y = reftrace.first_financial_year:reftrace.last_financial_year
])
hydrological_years

# ## Climate factor in the published inflow
#
# AEMO's 2024 ISP hydro traces already contain the hydro climate factor.
# Each value is the historical inflow times one plus the [`Hydro Climate Factor`](sources/inputs_and_assumptions/hydro-climate-factor.md) of the area, scenario, and financial year.
# The Snowy energy in the `Hydro Scheme Inflows` worksheet is historical and has no factor, so ParseISP multiplies it by one plus the factor of each financial year.
#
# AEMO's inputs do not all contain the factor of the same financial year:
#
# | Input | Financial year of the factor |
# | --- | --- |
# | Tasmanian `MonthlyNaturalInflow` traces | The same financial year |
# | `MaxEnergyYear` limits | The next financial year: the limit of FY2030–31 contains the factor of FY2031–32 |
# | Snowy inflow of hydrological year 2022–23, from the PLEXOS model | The next financial year. PLEXOS dates this inflow one year later than Table 1, with the factor of that date, and ParseISP moves it to the year in Table 1 |
#
# `MaxEnergyYear` labels each limit with the year in which its financial year ends.
# The Blowering limits of Progressive Change and Green Energy Exports differ only by the factor, so their ratio shows which year's factor AEMO used.
# The table compares this ratio with the ratio from the worksheet for the same financial year and for the next one.
# The published ratio equals that of the next financial year:

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

climate_scalars = ParseISP.read_isp2024_hydro_climate_scalars(download_root)
blowering = ParseISP._isp2024_hydro_annual_limits(
    DataFrame(
        inflow_group = "MaxEnergyYear_LT_RefYear4006",
        constraint = "Blowering Constraint",
    ),
    joinpath(download_root, "2024 ISP Model");
    scenarios = [1, 3],
)
limit(scenario, y) = only(
    blowering.annual_energy_gwh[(blowering.scenario .== scenario) .& (blowering.financial_year_start .== y)],
)
worksheet_ratio(y) =
    climate_scalars[("South QLD, NSW, VIC", 1)][y] /
    climate_scalars[("South QLD, NSW, VIC", 3)][y]
factor_years = DataFrame([
    (
        financial_year = "$(y)–$(lpad(string((y + 1) % 100), 2, '0'))",
        published_limits = round(limit(1, y) / limit(3, y); digits = 5),
        factor_of_same_year = round(worksheet_ratio(y); digits = 5),
        factor_of_next_year = round(worksheet_ratio(y + 1); digits = 5),
    ) for y in (2024, 2030, 2036, 2042, 2048)
])

#-
@assert factor_years.published_limits == factor_years.factor_of_next_year #hide

# ParseISP removes the factor and applies it again from the worksheet column that AEMO used, so a build with `reftrace = 4006` has AEMO's published values.
# A build with one historical reference year uses the same columns: the inflow of FY2040–41 takes the factor of FY2040–41, and the annual limit of FY2040–41 takes the factor of FY2041–42.
# `climate_factor_hydro_inflow = false` leaves the factor out of the inflow and the limits ([Hydro climate factor](../../../api.md#Hydro-climate-factor)).

# ## Snowy scheme allocations
#
# ParseISP divides the Snowy inflow between the Murray and Tumut groups ([Hydro inflow](../../../editions/isp2024.md#Hydro-inflow) gives the calculation).
# `dam_share` is the storage of the station's dam divided by the storage of the Eucumbene (4,800 GL) and Blowering (1,628 GL) dams together: 4,800 ÷ 6,428 = 0.747 for Eucumbene.
# `ParseISP.HYDRO_DAMS_GENS` gives the dam of each station, and `ParseISP.DAM_SHARES` gives the shares.

snowy_generator_allocations = DataFrame([
    (
        group = group,
        generator = name,
        dam = ParseISP.HYDRO_DAMS_GENS[name],
        dam_share = ParseISP.DAM_SHARES[ParseISP.HYDRO_DAMS_GENS[name]],
    ) for (group, names) in sort(collect(ParseISP.SNOWY_HYDRO_GROUPS); by = first) for
    name in names
])
snowy_generator_allocations

# Tumut 3 is pumped hydro, so its inflow is in `ESS_inflow_sched`.
# ParseISP calculates it from the group share of Upper Tumut (`linked_generator`) and the shares of both dams.
# `ParseISP.HYDRO_DAMS_STORAGE` and `ParseISP.HYDRO_STORAGE_GEN` contain this table.

snowy_storage_allocations = DataFrame([
    (
        storage = storage,
        contributing_dams = join(dams, ", "),
        linked_generator = ParseISP.HYDRO_STORAGE_GEN[storage],
    ) for (storage, dams) in sort(collect(ParseISP.HYDRO_DAMS_STORAGE); by = first)
])
snowy_storage_allocations
