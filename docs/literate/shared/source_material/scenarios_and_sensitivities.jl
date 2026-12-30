#src # NOTE: Purpose: Explain the distinction between Core scenarios and sensitivities, match the scenario names and climate pathways of both editions, and explain how readers select them.
# # Scenarios and sensitivities
#
# AEMO plans each ISP across three scenarios, which are plausible futures for the energy transition that differ in assumptions such as economic and population growth, consumer energy resources, electrification, and emissions-reduction policy.
# A sensitivity usually changes one assumption of a scenario, to show how much the result depends on that assumption ([2025 IASR, p. 23](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=23)).
#
# ## Scenario names and climate pathways
#
# Each 2026 ISP scenario succeeds the 2024 ISP scenario in the same row, and two of the three names differ.
# AEMO aligns each scenario with a Representative Concentration Pathway (RCP) ([2023 IASR, p. 41](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=41) and [2025 IASR, p. 49](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=49)).
# The number in an RCP is the approximate radiative forcing in 2100, which is the extra heat that the atmosphere traps, in W/m².
#
# | `scenario` ID | 2024 ISP | 2026 ISP | RCP | Closest SSP scenario |
# | --- | --- | --- | --- | --- |
# | 1 | Progressive Change | Slower Growth | RCP4.5 | SSP2-4.5 |
# | 2 | Step Change | Step Change | RCP2.6 | SSP1-2.6 |
# | 3 | Green Energy Exports | Accelerated Transition | RCP1.9 | SSP1-1.9 |
#
# Both AEMO reports use RCPs only.
# The last column helps to compare a scenario with newer climate projections, which use the Shared Socio-economic Pathways (SSPs).
# An SSP scenario name gives the socio-economic pathway and then the radiative forcing, so SSP2-4.5 is pathway 2 with 4.5 W/m² in 2100.
#
# The Intergovernmental Panel on Climate Change (IPCC) pairs RCP4.5 with SSP2-4.5 and RCP2.6 with SSP1-2.6 ([AR6 Synthesis Report, p. 65](https://www.ipcc.ch/report/ar6/syr/downloads/report/IPCC_AR6_SYR_LongerReport.pdf#page=31)).
# It lists no RCP beside SSP1-1.9, so the third row matches on the 1.9 W/m² alone.
# The paired scenarios are similar but not identical, and radiative forcing tends to be higher in the SSP scenario than in the RCP with the same number.
#
# The 2024 ISP [`Hydro Climate Factor`](../../isp2024/reference/sources/inputs_and_assumptions/hydro-climate-factor.md) worksheet gives separate inflow factors for each scenario and labels them by RCP.
# The 2026 ISP uses the same inflow in all three scenarios, as [Climate change in hydro inflow](../../isp2026/reference/known-issues-in-aemo-inputs.md#Climate-change-in-hydro-inflow) shows.
#
# ## Where it is published
#
# The [`Scenarios`](../../isp2026/reference/sources/inputs_and_assumptions/scenarios.md) worksheet of the inputs and assumptions workbook summarises the settings of each scenario.
# AEMO describes how each 2026 ISP scenario follows from a 2024 ISP scenario in the [2025 IASR, pp. 18–20](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=18).
# [`Energy Policy Targets`](../../isp2026/reference/sources/inputs_and_assumptions/energy-policy-targets.md), [`Carbon Budgets`](../../isp2026/reference/sources/inputs_and_assumptions/carbon-budgets.md), and [`Economic Growth Forecasts`](../../isp2026/reference/sources/inputs_and_assumptions/economic-growth-forecasts.md) give the policy, emissions, and economic settings by scenario.
# The generation and storage outlook has one Core workbook for each scenario and one workbook for each sensitivity, described in [Generation and storage outlook](generation-and-storage-outlook.md).
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# The `scenario` column of every schedule contains the ID from the table above.
# The schedules cover the three scenarios and none of the sensitivities, because a build does not read the sensitivity workbooks.
