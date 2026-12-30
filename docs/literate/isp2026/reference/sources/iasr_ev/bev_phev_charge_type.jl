#src # NOTE: Purpose: Identify the source selection and meaning of the BEV_PHEV_Charge_Type (%) worksheet.
# # 2026 ISP: BEV_PHEV_Charge_Type (%)
#
# ## What this is
#
# The `BEV_PHEV_Charge_Type (%)` worksheet divides the charging of battery and plug-in hybrid electric vehicles between charging types, such as Public and TOU Dynamic, by vehicle group, scenario, region, and financial year.
# The shares are fractions although the name of the worksheet says `%`, so 0.16 is 16%.
# The vehicle groups are residential vehicles, commercial vehicles, and buses and trucks.
# Motorcycles are in the residential group (`BEV_PHEV_Charge_Type (%)!B4`), and only this group has shares for Vehicle to Grid and Vehicle to Home.
# [Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

nothing #hide

# ## How it is read

ParseISPDocUtils.sheet_spec_table(
    2026,
    "aemo-2025-iasr-ev-workbook.xlsx",
    "BEV_PHEV_Charge_Type (%)",
)
#-

# ## How ParseISP uses it
#
# ParseISP multiplies the shares of TOU Dynamic charging by the electricity in [`BEV_PHEV_Consumption (GWh)`](bev-phev-consumption.md) to calculate `EVVPP_energy_sched`, the energy that coordinated EV charging needs in each financial year ([Coordinated EV charging (`EVVPP`) outputs](../../../../../editions/isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs)).

# ## Where to go next
#
# - [2025 IASR EV workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
