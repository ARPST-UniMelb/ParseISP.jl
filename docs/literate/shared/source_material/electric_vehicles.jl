#src # NOTE: Purpose: Identify how the EV forecasts and charging profiles enter the electricity demand model.
# # Electric vehicles
#
# AEMO forecasts electric-vehicle (EV) uptake and charging for each scenario.
# The IASR EV workbook gives vehicle numbers by type, BEV and PHEV energy consumption, the share of each charging type, and weekday and weekend charging profiles in kW per vehicle.
# The [2025 IASR, p. 94](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=94) defines the static and dynamic charging types.
#
# ## Where it is published
#
# The [IASR EV workbook overview](../../isp2026/reference/sources/iasr_ev/overview.md) lists its worksheets, from [`BEV_Numbers`](../../isp2026/reference/sources/iasr_ev/bev-numbers.md) to [`BEV_PHEV_Profile_kW (Weekend)`](../../isp2026/reference/sources/iasr_ev/bev-phev-profile-weekend.md).
# The inputs and assumptions workbook gives subregional BEV and PHEV energy and uptake on [`Battery & Plug-in EVs`](../../isp2026/reference/sources/inputs_and_assumptions/battery-plug-in-evs.md), fuel-cell uptake on [`Fuel cell EVs`](../../isp2026/reference/sources/inputs_and_assumptions/fuel-cell-evs.md), and vehicle-to-grid capacity on [`EV V2G`](../../isp2026/reference/sources/inputs_and_assumptions/ev-v2g.md).
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP writes one `DER` row with technology `EV` for each subregion's demand.
# Its `DER_pred_sched` is the EV charging a model may reduce, built from the charging profiles, the vehicle numbers, and the charging-type shares, and allocated from states to subregions.
# [2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md#EV-charging-available-for-reduction) shows which of that charging is inside the demand schedules.
# The coordinated (TOU Dynamic) EV charging that the 2026 ISP takes out of its demand traces is written to its own tables, which [2026 ISP: Demand schedules](../../../editions/isp2026-demand-schedules.md) describes.
# Package mappings fill in values that no AEMO table gives in ready form, and [AEMO ISP source coverage and ownership](coverage-and-ownership.md) lists each one.
# Each edition's preprocessing workflow names the ones its build uses.
