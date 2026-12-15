#src # NOTE: Purpose: Identify the source selection and meaning of the Existing Gen Data Summary worksheet.
# # 2024 ISP: Existing Gen Data Summary
#
# ## What this is
#
# `Existing Gen Data Summary`. Summary (calculated) of the generator technical data.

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

# ### Generator Summary - Existing, Committed and Anticipated generators
#
# Text source ranges: title `Existing Gen Data Summary!B2:B2`; notes `Existing Gen Data Summary!B3:B7`.

existing_gen_data_summary_text_01_title =
    read_source_range("Existing Gen Data Summary", "B2:B2");
existing_gen_data_summary_text_01_notes =
    [read_source_range("Existing Gen Data Summary", cell_range) for cell_range in ["B3:B7"]];

# ### Existing generators
#
# Table set ranges: title `Existing Gen Data Summary!B9:B9`; notes none; table `Existing Gen Data Summary!B10:U264`.

existing_gen_data_summary_table_01 = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generators";
    title_range = "B9:B9",
    note_ranges = String[],
    table_range = "B10:U264",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_01)

# ### Committed generators
#
# Table set ranges: title `Existing Gen Data Summary!B267:B267`; notes none; table `Existing Gen Data Summary!B268:U297`.

existing_gen_data_summary_table_02 = parse_table_set(
    "Existing Gen Data Summary",
    "Committed generators";
    title_range = "B267:B267",
    note_ranges = String[],
    table_range = "B268:U297",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_02)

# ### Anticipated projects
#
# Table set ranges: title `Existing Gen Data Summary!B300:B300`; notes none; table `Existing Gen Data Summary!A301:U319`.

existing_gen_data_summary_table_03 = parse_table_set(
    "Existing Gen Data Summary",
    "Anticipated projects";
    title_range = "B300:B300",
    note_ranges = String[],
    table_range = "A301:U319",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_03)

# ### Existing, Committed and Anticipated batteries
#
# Table set ranges: title `Existing Gen Data Summary!B321:B321`; notes `Existing Gen Data Summary!B2:B7`; table `Existing Gen Data Summary!B322:U378`.

existing_gen_data_summary_existing_committed_and_anticipated_batteries = parse_table_set(
    "Existing Gen Data Summary",
    "Existing, Committed and Anticipated batteries";
    title_range = "B321:B321",
    note_ranges = ["B2:B7"],
    table_range = "B322:U378",
    header_rows = 3,
)
show_table(existing_gen_data_summary_existing_committed_and_anticipated_batteries)

# ### Additional projects
#
# Table set ranges: title `Existing Gen Data Summary!B381:B381`; notes none; table `Existing Gen Data Summary!A382:U397`.

existing_gen_data_summary_table_05 = parse_table_set(
    "Existing Gen Data Summary",
    "Additional projects";
    title_range = "B381:B381",
    note_ranges = String[],
    table_range = "A382:U397",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_05)

# ## How ParseISP uses it
#
# `static+schedule`. Read by `additional_generator_summary`, `anticipated_generator_summary`, `committed_generator_summary`, `committed_generators`, `existing_generator_summary`, `existing_generators`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
