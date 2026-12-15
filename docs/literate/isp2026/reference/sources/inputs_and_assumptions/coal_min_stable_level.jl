#src # NOTE: Purpose: Identify the source selection and meaning of the Coal Min Stable Level worksheet.
# # 2026 ISP: Coal Min Stable Level
#
# ## What this is
#
# `Coal Min Stable Level`. Coal generator minimum stable levels.
# [Generator operating assumptions](../../../../shared/source-material/generator-operation.md) explains the subject and how ParseISP uses it.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Coal generator minimum stable levels
#
# Table set ranges: title `Coal Min Stable Level!B2:G2`; notes `Coal Min Stable Level!B3:G8`, `Coal Min Stable Level!B10:G10`, `Coal Min Stable Level!B58:G63`; table `Coal Min Stable Level!B12:G57`.


coal_min_stable_level_coal_generator_minimum_stable_levels = parse_table_set(
    "Coal Min Stable Level",
    "Coal generator minimum stable levels";
    title_range = "B2:G2",
    note_ranges = ["B3:G8", "B10:G10", "B58:G63"],
    table_range = "B12:G57",
    header_rows = 2,
)
show_table(coal_min_stable_level_coal_generator_minimum_stable_levels)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_coal_minimum_stable_level`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
