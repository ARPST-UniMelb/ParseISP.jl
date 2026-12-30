#src # NOTE: Purpose: Explain the source assumptions for outages and lifecycle events.
# # Generator reliability and retirement
#
# Reliability assumptions give the frequency, duration, and size of unplanned outages for each technology ([2025 IASR, pp. 122–125](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=122)).
# AEMO also gives the year in which each unit is expected to close.
# A unit can retire earlier in the ISP, because AEMO's model can bring a retirement forward "if it reduces overall system costs" ([2025 IASR, p. 126](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=126)).
# The workbook gives 2033 for Bayswater, for example, but its last unit retires on 1 July 2030 in Accelerated Transition.
#
# ## Where it is published
#
# The inputs and assumptions workbook gives outage rates and repair times on [`Generator Reliability Settings`](../../isp2026/reference/sources/inputs_and_assumptions/generator-reliability-settings.md) and expected closure years on [`Retirement`](../../isp2026/reference/sources/inputs_and_assumptions/retirement.md).
# The PLEXOS model and the generation and storage outlook give the retirement dates and retired capacity of each scenario.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP writes the full and partial outage rates, the repair times, and the partial derating to the `fullout`, `partialout`, `derate`, `mttrfull`, and `mttrpart` fields of `Generator`, and the outage fields of `ESS`.
# ParseISP calculates `Generator.forate` from these rates. For a generator without outages, `forate` is 1, so the column is not an outage rate.
# The tables give one set of these values for all years, although AEMO's rates for coal and gas change from year to year ([Outages](../../../assumptions.md#Outages)).
#
# When a unit retires, `Generator_n_sched` or `ESS_n_sched` gives a lower number of units.
# When no unit is left, `Generator_pmax_sched` or `ESS_pmax_sched` is 0 MW.
# The static tables do not change, so a model that reads only them keeps every retired unit.
# The [2026 ISP preprocessing workflow](../../../editions/isp2026-preprocessing.md#Retirements) gives the source of the retirement dates.
