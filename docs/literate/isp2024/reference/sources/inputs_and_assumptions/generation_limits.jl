#src # NOTE: Purpose: Identify the source selection and meaning of the Generation limits worksheet.
# # 2024 ISP: Generation limits
#
# ## What this is
#
# `Generation limits`. Generator operating limits — Coal minimum stable level (MW, existing generators).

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

# ### Generator operating limits
#
# Text source ranges: title `Generation limits!B2:B2`; notes none.

generation_limits_text_01_title = read_source_range("Generation limits", "B2:B2");

# ### Source notes 2
#
# Text source ranges: title `Generation limits!B4:B4`; notes `Generation limits!B5:I5`.

generation_limits_text_02_title = read_source_range("Generation limits", "B4:B4");
generation_limits_text_02_notes =
    [read_source_range("Generation limits", cell_range) for cell_range in ["B5:I5"]];

# ### Coal minimum stable level
#
# Table set ranges: title `Generation limits!B7:B7`; notes none; table `Generation limits!B8:D52`.

generation_limits_table_01 = parse_table_set(
    "Generation limits",
    "Coal minimum stable level";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:D52",
)
show_table(generation_limits_table_01)

# ## How ParseISP uses it
#
# `static`. Read by `coal_minimum_stable_generation`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
