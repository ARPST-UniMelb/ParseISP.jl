#src # NOTE: Purpose: Identify the source selection and meaning of the ICE_Numbers worksheet.
# # 2026 ISP: ICE_Numbers
#
# ## What this is
#
# The `ICE_Numbers` worksheet gives the number of internal combustion engine vehicles by vehicle type, scenario, region, and financial year.
# The five worksheets with vehicle numbers together give the whole vehicle fleet, so a study can calculate the share of electric vehicles from them.
# The `WEM` tables are for Western Australia, which is not in the NEM.
# [Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

nothing #hide

# ## How it is read

ParseISPDocUtils.sheet_spec_table(2026, "aemo-2025-iasr-ev-workbook.xlsx", "ICE_Numbers")
#-

# ## Where to go next
#
# - [2025 IASR EV workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
