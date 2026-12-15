#src # NOTE: Purpose: Identify the source selection and meaning of the FCEV_Numbers worksheet.
# # 2026 ISP: FCEV_Numbers
#
# ## What this is
#
# `FCEV_Numbers`. Vehicle counts for fuel cell electric vehicles, by scenario, region, and financial year.
# [Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

nothing #hide

# ## How it is read

ParseISPDocUtils.sheet_spec_table(2026, "aemo-2025-iasr-ev-workbook.xlsx", "FCEV_Numbers")
#-

# ## Where to go next
#
# - [2025 IASR EV workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
