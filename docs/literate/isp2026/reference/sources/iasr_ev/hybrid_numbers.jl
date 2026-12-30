#src # NOTE: Purpose: Identify the source selection and meaning of the Hybrid_Numbers worksheet.
# # 2026 ISP: Hybrid_Numbers
#
# ## What this is
#
# The `Hybrid_Numbers` worksheet gives the number of hybrid vehicles by vehicle type, scenario, region, and financial year.
# These vehicles cannot charge from the grid, and [`PHEV_Numbers`](phev-numbers.md) gives the plug-in hybrids.
# The `WEM` tables are for Western Australia, which is not in the NEM.
# [Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

nothing #hide

# ## How it is read

ParseISPDocUtils.sheet_spec_table(2026, "aemo-2025-iasr-ev-workbook.xlsx", "Hybrid_Numbers")
#-

# ## Where to go next
#
# - [2025 IASR EV workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
