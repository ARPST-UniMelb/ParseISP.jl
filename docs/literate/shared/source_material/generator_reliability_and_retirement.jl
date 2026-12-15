#src # NOTE: Purpose: Explain the source assumptions for outages and lifecycle events.
# # Generator reliability and retirement
#
# Reliability assumptions give the frequency, duration, and size of unplanned outages for each technology ([2025 IASR, pp. 122–125](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=122)).
# Retirement data give the year each unit is expected to close.
#
# ## Where it is published
#
# The inputs and assumptions workbook gives outage rates and repair times on [`Generator Reliability Settings`](../../isp2026/reference/sources/inputs_and_assumptions/generator-reliability-settings.md) and expected closure years on [`Retirement`](../../isp2026/reference/sources/inputs_and_assumptions/retirement.md).
# The PLEXOS model and the generation and storage outlook give the retirement dates and retired capacity of each scenario.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP writes the full and partial outage rates, the repair times, and the partial derating to the `forate`, `fullout`, `partialout`, `derate`, `mttrfull`, and `mttrpart` fields of `Generator`, and the outage fields of `ESS`.
# A retirement is a step in `Generator_n_sched` or `ESS_n_sched` to fewer units, and `pmax` is 0 MW once `n` is 0.
# Each edition's preprocessing workflow, such as the [2026 ISP preprocessing workflow](../../../editions/isp2026-preprocessing.md#Retirements), gives the source of each retirement date.
# Package mappings fill in values that no AEMO table gives in ready form, and [AEMO ISP source coverage and ownership](coverage-and-ownership.md) lists each one.
# Each edition's preprocessing workflow names the ones its build uses.
