#src # NOTE: Purpose: Explain the 2024 hydro trace, annual limit, and Snowy inflow mappings.
# # 2024 ISP: Hydro parameters and constants
#
# ParseISP uses package constants to connect hydro generators with trace files, annual energy limits, historical hydrological years, and Snowy scheme allocations. These values directly affect the generated `gen_inflow` and `ess_inflow` schedules.
#
# The [2023 Inputs, Assumptions and Scenarios Report, pp. 97–98](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=97) describes the physical hydro schemes and their annual and seasonal inflows. The trace mappings and allocation shares are ParseISP conventions.

using ParseISP
using DataFrames

# ## Hydro trace assignments
#
# `ParseISP.TRACE_FILE_BY_HYDRO_STATION` assigns each ParseISP hydro generator, by name, to a trace family. `gen_inflow_sched` treats `MonthlyNaturalInflow` entries as inflow series, `MaxEnergyYear` entries as annual energy limits, and `SNOWY_SCHEME` entries as part of the Snowy allocation.

hydro_trace_assignments = DataFrame([
    (generator = name, trace_family = trace_family) for (name, trace_family) in
    sort(collect(ParseISP.TRACE_FILE_BY_HYDRO_STATION); by = first)
])
hydro_trace_assignments

# ## Annual energy limits
#
# Generators assigned to the `MaxEnergyYear` trace family use `ParseISP.CONSTRAINT_BY_HYDRO_STATION` to select an annual energy-limit series. Several generators can share one named limit; ParseISP distributes the available energy according to generated hydro capacity and unit count.
#
# The Step Change PLEXOS release provides these series in `Traces/hydro/MaxEnergyYear_LT_RefYear4006_StepChange.csv`.

annual_energy_limits = DataFrame([
    (generator = name, limit_name = limit_name) for (name, limit_name) in
    sort(collect(ParseISP.CONSTRAINT_BY_HYDRO_STATION); by = first)
])
annual_energy_limits

# ## Hydrological reference years
#
# Table 1 of the [2024 ISP PLEXOS Model Instructions, p. 6](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6) gives each financial year a Hydrological Reference Year. It equals the Reference Year except in FY2029-30 and FY2043-44, which use the 2006-07 dry year. `ParseISP.ISP24_REFTRACE4006_SEQUENCE` stores it as the `hydro` field, and the Snowy profile, the dated Tasmanian traces, and the `MaxEnergyYear` limits all follow it. This sequence differs from the Reference Year and VRE Reference Year sequence used by the solar, wind, and demand trace builder; see [2024 ISP: Parameters and mappings](parameters-and-mappings.md).
#
# AEMO's [Figure 41, “Hydro inflow variability across reference weather years – Snowy Hydro”](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=99) shows Snowy Hydro inflow variation across reference weather years.
# Each financial year takes one complete July–June monthly profile from the IASR `Hydro Scheme Inflows` Snowy block, whose dry-year row is labelled `Dry`. ParseISP divides each monthly value by that month's hours to give the month's average rate, one row per month, and uses that monthly series as the common starting point for Snowy generator and storage inflow schedules. The block has no 2022-23 row, so that year reads the `Natural Inflow` of `Murray Pondage` and `Tumut Pondage` in AEMO's 2024 PLEXOS model, at each storage's `Efficiency Incr` (`ParseISP.HYDRO2024_SNOWY_EFFICIENCY_MW_PER_M3S`), for each scenario.
#
# A build with `reftrace = 4006` reads each financial year's hydrological year below. A build with one historical reference year reads the hydrological year Table 1 pairs with it in every financial year: `reftrace = 2015` reads the 2006-07 dry year.
#
# A different hydrological year can change both the seasonal timing and magnitude of `gen_inflow` and `ess_inflow`.
# ParseISP divides the common profile among generators and Tumut 3. Use a dispatch model to determine storage levels and generation from those inflows.

reftrace = ParseISP._isp_reftrace(Val(2024))
hydrological_years = DataFrame([
    (
        financial_year = "$(y)-$(lpad(string((y + 1) % 100), 2, '0'))",
        hydrological_year = string(ParseISP._isp_hydro_clock_year(2024, y)),
    ) for y = reftrace.first_financial_year:reftrace.last_financial_year
])
hydrological_years

# ## Snowy scheme allocations
#
# ParseISP separates the Snowy values between the Murray and Tumut generator groups. `ParseISP.DAM_SHARES` supplies the Blowering and Eucumbene proportions, while `ParseISP.HYDRO_DAMS_GENS` associates Snowy generators with a dam.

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

# Tumut 3 uses the same Snowy inflow series through the storage mappings. `ParseISP.HYDRO_DAMS_STORAGE` identifies its contributing dams, and `ParseISP.HYDRO_STORAGE_GEN` links the storage unit to the Upper Tumut generator used in the allocation calculation.

snowy_storage_allocations = DataFrame([
    (
        storage = storage,
        contributing_dams = join(dams, ", "),
        linked_generator = ParseISP.HYDRO_STORAGE_GEN[storage],
    ) for (storage, dams) in sort(collect(ParseISP.HYDRO_DAMS_STORAGE); by = first)
])
snowy_storage_allocations

# ## Where the values are used
#
# `gen_inflow_sched` reads `TRACE_FILE_BY_HYDRO_STATION`, `CONSTRAINT_BY_HYDRO_STATION`, `SNOWY_HYDRO_GROUPS`, `HYDRO_DAMS_GENS`, and `DAM_SHARES` when constructing generator inflow schedules. `build_monthly_snowy` uses `ISP24_REFTRACE4006_SEQUENCE` to align monthly Snowy values with financial years, and `HYDRO2024_SNOWY_EFFICIENCY_MW_PER_M3S` for the 2022-23 year. `ess_inflow_sched` uses `HYDRO_DAMS_STORAGE`, `HYDRO_STORAGE_GEN`, and `DAM_SHARES` when constructing the Tumut 3 storage inflow schedule.
#
# These constants are active modelling inputs. Changing a trace assignment, limit name, hydrological year, dam share, or generator-storage link can change generated schedules even when the downloaded source data is unchanged.
