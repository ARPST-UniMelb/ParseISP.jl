#src # NOTE: Purpose: Explain the distinction between Core scenarios and sensitivities and how readers select them.
# # Scenarios and sensitivities
#
# AEMO plans each ISP across three scenarios, which are plausible futures for the energy transition that differ in assumptions such as economic and population growth, consumer energy resources, electrification, and emissions-reduction policy.
# A sensitivity changes one assumption of a scenario at a time to show how much that assumption drives the result ([2025 IASR, p. 23](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=23)).
# Every scenario-dependent input, from demand traces to the generation and storage outlook, is published once for each scenario.
#
# ## Where it is published
#
# The [`Scenarios`](../../isp2026/reference/sources/inputs_and_assumptions/scenarios.md) worksheet of the inputs and assumptions workbook summarises the settings of each scenario.
# [`Energy Policy Targets`](../../isp2026/reference/sources/inputs_and_assumptions/energy-policy-targets.md), [`Carbon Budgets`](../../isp2026/reference/sources/inputs_and_assumptions/carbon-budgets.md), and [`Economic Growth Forecasts`](../../isp2026/reference/sources/inputs_and_assumptions/economic-growth-forecasts.md) give the policy, emissions, and economic settings by scenario.
# The generation and storage outlook has one Core workbook for each scenario and one workbook for each sensitivity, described in [Generation and storage outlook](generation-and-storage-outlook.md).
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# The `scenario` field of every schedule holds a scenario ID from 1 to 3, and each edition's `Scenarios` worksheet page names the scenario behind each ID.
# ParseISP uses the scenario name to select the matching demand traces, Core outlook workbook, and scenario rows of the workbook tables it reads.
# The build does not read the `Scenarios` worksheet or the sensitivity workbooks.
