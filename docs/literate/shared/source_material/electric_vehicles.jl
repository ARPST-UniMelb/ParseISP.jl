#src # NOTE: Purpose: Identify how the EV forecasts and charging profiles enter the electricity demand model.
# # Electric vehicles
#
# AEMO forecasts electric-vehicle (EV) uptake and charging for each scenario.
# The IASR EV workbook gives vehicle numbers by type, BEV and PHEV energy consumption, the share of each charging type, and weekday and weekend charging profiles in kW per vehicle.
# The [2025 IASR, p. 94](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=94) divides the charging types into static and dynamic types.
# Static types, such as Public, have a fixed daily charging profile.
# The dynamic types are TOU Dynamic, a time-of-use tariff with prices that follow the available solar energy, and V2G/V2H, where the battery also supplies the grid (V2G) or the home (V2H).
#
# ## Where it is published
#
# The [IASR EV workbook overview](../../isp2026/reference/sources/iasr_ev/overview.md) lists its worksheets, from [`BEV_Numbers`](../../isp2026/reference/sources/iasr_ev/bev-numbers.md) to [`BEV_PHEV_Profile_kW (Weekend)`](../../isp2026/reference/sources/iasr_ev/bev-phev-profile-weekend.md).
# The inputs and assumptions workbook gives subregional BEV and PHEV energy and uptake on [`Battery & Plug-in EVs`](../../isp2026/reference/sources/inputs_and_assumptions/battery-plug-in-evs.md), fuel-cell uptake on [`Fuel cell EVs`](../../isp2026/reference/sources/inputs_and_assumptions/fuel-cell-evs.md), and vehicle-to-grid capacity on [`EV V2G`](../../isp2026/reference/sources/inputs_and_assumptions/ev-v2g.md).
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP adds one row with technology `EV` to `DER` for each subregion, so that a model can reduce the EV charging on static profiles.
# `DER_pred_sched` gives the MW of this charging.
# In the 2026 ISP, the values are AEMO's half-hourly `EV` trace of each region, which ParseISP divides between the subregions ([EV charging by subregion](../../isp2026/reference/ev-charging-by-subregion.md)).
# The demand schedules already contain this charging, and [2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md#EV-charging-available-for-reduction) explains how a model uses the rows.
# ParseISP subtracts the coordinated EV charging (TOU Dynamic) of the 2026 ISP from `Demand_load`, but not from `Demand_load_modelling`, and writes it to its own `EVVPP` tables ([2026 ISP: ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md)).
