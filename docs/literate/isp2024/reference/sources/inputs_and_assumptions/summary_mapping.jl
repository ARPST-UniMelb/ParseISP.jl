#src # NOTE: Purpose: Identify the source selection and meaning of the Summary Mapping worksheet.
# # 2024 ISP: Summary Mapping
#
# ## What this is
#
# The `Summary Mapping` worksheet lists the technology, location, status, and worksheet lookup keys of generators, storage, and new entrants.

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

# ### Existing generators
#
# The table is in `Summary Mapping!B4:AG258`, and its title is in `B2`.

summary_mapping_table_01 = parse_table_set(
    "Summary Mapping",
    "Existing generators";
    title_range = "B2:B2",
    note_ranges = String[],
    table_range = "B4:AG258",
    header_rows = 3,
)
show_table(summary_mapping_table_01)

# ### Committed generators
#
# The table is in `Summary Mapping!B261:AG290`.

summary_mapping_table_02 = parse_table_set(
    "Summary Mapping",
    "Committed generators";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B261:AG290",
    header_rows = 3,
)
show_table(summary_mapping_table_02)

# ### Anticipated projects
#
# The table is in `Summary Mapping!B293:AG311`.

summary_mapping_table_03 = parse_table_set(
    "Summary Mapping",
    "Anticipated projects";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B293:AG311",
    header_rows = 3,
)
show_table(summary_mapping_table_03)

# ### Batteries
#
# The table is in `Summary Mapping!B314:AG370`.

summary_mapping_table_04 = parse_table_set(
    "Summary Mapping",
    "Batteries";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B314:AG370",
    header_rows = 3,
)
show_table(summary_mapping_table_04)

# ### Additional projects
#
# The table is in `Summary Mapping!B372:AG387`.

summary_mapping_table_05 = parse_table_set(
    "Summary Mapping",
    "Additional projects";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B372:AG387",
    header_rows = 3,
)
show_table(summary_mapping_table_05)

# ### New entrants
#
# The table is in `Summary Mapping!B390:AG680`.

summary_mapping_table_06 = parse_table_set(
    "Summary Mapping",
    "New entrants";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B390:AG680",
    header_rows = 3,
)
show_table(summary_mapping_table_06)

# ## How ParseISP uses it
#
# ParseISP uses the worksheet for the fuel of each thermal station, the outage category of each station, and the subregion and storage duration of each named battery.
# It also uses the worksheet to match station names between the other worksheets ([Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md)).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
