#src # NOTE: Purpose: Identify the source selection and meaning of the Summary Mapping worksheet.
# # 2024 ISP: Summary Mapping
#
# ## What this is
#
# `Summary Mapping`. Master look-up table for generator, storage, and electrolyser assets.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Summary Mapping
#
# Table set ranges: title `Summary Mapping!B2:B2`; notes none; table `Summary Mapping!B4:AG258`.

summary_mapping_table_01 = parse_table_set(
    "Summary Mapping",
    "Summary Mapping";
    title_range = "B2:B2",
    note_ranges = String[],
    table_range = "B4:AG258",
    header_rows = 3,
)
show_table(summary_mapping_table_01)

# ### Table 2
#
# Table set ranges: title none; notes none; table `Summary Mapping!B261:AG290`.

summary_mapping_table_02 = parse_table_set(
    "Summary Mapping",
    "table 2";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B261:AG290",
    header_rows = 3,
)
show_table(summary_mapping_table_02)

# ### Table 3
#
# Table set ranges: title none; notes none; table `Summary Mapping!B293:AG311`.

summary_mapping_table_03 = parse_table_set(
    "Summary Mapping",
    "table 3";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B293:AG311",
    header_rows = 3,
)
show_table(summary_mapping_table_03)

# ### Table 4
#
# Table set ranges: title none; notes none; table `Summary Mapping!B314:AG370`.

summary_mapping_table_04 = parse_table_set(
    "Summary Mapping",
    "table 4";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B314:AG370",
    header_rows = 3,
)
show_table(summary_mapping_table_04)

# ### Table 5
#
# Table set ranges: title none; notes none; table `Summary Mapping!B372:AG387`.

summary_mapping_table_05 = parse_table_set(
    "Summary Mapping",
    "table 5";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B372:AG387",
    header_rows = 3,
)
show_table(summary_mapping_table_05)

# ### Table 6
#
# Table set ranges: title none; notes none; table `Summary Mapping!B390:AG680`.

summary_mapping_table_06 = parse_table_set(
    "Summary Mapping",
    "table 6";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B390:AG680",
    header_rows = 3,
)
show_table(summary_mapping_table_06)

# ## How ParseISP uses it
#
# `static`. Read by `summary_mapping`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
