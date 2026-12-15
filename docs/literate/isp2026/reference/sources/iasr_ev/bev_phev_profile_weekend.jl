#src # NOTE: Purpose: Identify the source selection and meaning of the BEV_PHEV_Profile_kW (Weekend) worksheet.
# # 2026 ISP: BEV_PHEV_Profile_kW (Weekend)
#
# ## What this is
#
# `BEV_PHEV_Profile_kW (Weekend)`. The weekend charging profile for battery and plug-in hybrid electric vehicles, in kW, by scenario, region, vehicle type, charge type, and interval.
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
    "BEV_PHEV_Profile_kW (Weekend)",
)
#-

# ## How ParseISP uses it
#
# `schedule`. Read by `_isp2026_ev_profiles` when `build_ISP26_datasets` builds EV schedules.

# ## Where to go next
#
# - [2025 IASR EV workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
