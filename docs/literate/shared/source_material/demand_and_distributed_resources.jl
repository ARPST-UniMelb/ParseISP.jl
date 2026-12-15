#src # NOTE: Purpose: Explain the relationships among AEMO demand components, distributed resources, and output schedules.
# # Demand and distributed resources
#
# AEMO publishes half-hourly demand traces for each scenario, reference year, and probability of exceedance (POE).
# Distributed resources sit behind the meter or in the distribution network, such as rooftop PV, PV non-scheduled generation (PVNSG), and customer batteries, and AEMO forecasts each as a separate component of demand.
#
# ## Where it is published
#
# The [`Demand and Energy Forecasts`](../../isp2026/reference/sources/inputs_and_assumptions/demand-and-energy-forecasts.md) worksheet of the inputs and assumptions workbook points to AEMO's separate demand forecast publications.
# The workbook gives the distributed-resource forecasts on [`Rooftop PV`](../../isp2026/reference/sources/inputs_and_assumptions/rooftop-pv.md), [`PVNSG`](../../isp2026/reference/sources/inputs_and_assumptions/pvnsg.md), [`Embedded energy storages`](../../isp2026/reference/sources/inputs_and_assumptions/embedded-energy-storages.md), and [`Aggregated energy storages`](../../isp2026/reference/sources/inputs_and_assumptions/aggregated-energy-storages.md).
# Related worksheets cover data-centre demand on [`Data Centre Forecasts`](../../isp2026/reference/sources/inputs_and_assumptions/data-centre-forecasts.md) and distribution networks on [`Distribution network`](../../isp2026/reference/sources/inputs_and_assumptions/distribution-network.md).
# The half-hourly traces are in the demand trace archives, which [Trace coverage](../../../editions/trace-coverage.md) describes.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP builds the demand schedules from the half-hourly traces, not from the annual forecasts.
# [2026 ISP: Demand schedules](../../../editions/isp2026-demand-schedules.md#Demand-components) gives each trace component and the schedule built from it.
# Rooftop PV and PVNSG become one `RTPV_<subregion>` generator in each subregion, which [Rooftop PV in the Generator tables](../../isp2026/tutorials/rooftop-pv-generators.md) traces to its sources.
