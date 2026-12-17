#src # NOTE: Purpose: Explain how hydro inflows and energy constraints govern the model’s hydro schedules.
# # Hydro inflows and energy constraints
#
# A hydro generator's output is limited by the water that reaches its storage.
# AEMO publishes the natural inflows to each scheme and annual energy limits for some stations.
# The [2023 IASR, pp. 97–98](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=97) names the inputs workbook as the source of monthly, annual, and seasonal inflows.
#
# ## Where it is published
#
# The [`Hydro Scheme Inflows`](../../isp2026/reference/sources/inputs_and_assumptions/hydro-scheme-inflows.md) worksheet of the inputs and assumptions workbook gives the inflows of the major schemes for each historical reference year.
# The inflow traces and annual energy limits (`MaxEnergyYear`) are published inside each scenario's `Traces/hydro` folder in the 2024 ISP PLEXOS model archive, and in a separate `2026-isp-hydro-traces.zip` archive shared by all three scenarios in the 2026 ISP.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP sources.
#
# ## How ParseISP uses it
#
# ParseISP writes inflows and energy limits as MW rates in `Generator_inflow_sched` and `ESS_inflow_sched`.
# The [output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) gives the unit of each schedule and how each ISP input is converted, and each edition's overview lists its own conversions.
# Package mappings fill in values that no AEMO table gives in ready form, and [AEMO ISP source coverage and ownership](coverage-and-ownership.md) lists each one.
# Each edition's preprocessing workflow names the ones its build uses.
# [2026 ISP: Hydro storage, energy limits and cascades](../../isp2026/reference/hydro-storage-and-cascades.md) describes where each 2026 station's energy limit comes from, how the PLEXOS model connects stations through water, and how ParseISP represents those cascades.
