#src # NOTE: Purpose: Explain how hydro inflows and energy constraints govern the model’s hydro schedules.
# # Hydro inflows and energy constraints
#
# AEMO publishes the inflows, releases, or outflows of the major hydro schemes, and annual energy limits for some stations.
# The inputs and assumptions workbook "provides the annual and seasonal variation in hydro inflows for key hydro schemes" ([2025 IASR, p. 127](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=127)), and the PLEXOS models read the inflow from traces.
#
# ## Where it is published
#
# The [`Hydro Scheme Inflows`](../../isp2026/reference/sources/inputs_and_assumptions/hydro-scheme-inflows.md) worksheet of the inputs and assumptions workbook gives the monthly inflows or releases of the major schemes in historical reference years.
# The inflow traces and the annual energy limits (`MaxEnergyYear`) are in `2026-isp-hydro-traces.zip`, which the three scenarios share.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP sources.
#
# ## How ParseISP uses it
#
# `Generator_inflow_sched` and `ESS_inflow_sched` give the inflows and the energy limits in MW.
# In the 2026 ISP, the values come from the hydro traces, and not from `Hydro Scheme Inflows`.
# The [output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) explains what the MW mean for each kind of input, and the [2024 ISP overview](../../../editions/isp2024.md#Hydro-inflow) gives the conversions of the 2024 ISP.
# [2026 ISP: Hydro storage, energy limits, and cascades](../../isp2026/reference/hydro-storage-and-cascades.md) describes where each 2026 station's energy limit comes from, how the PLEXOS model connects stations through water, and how ParseISP represents those cascades.
