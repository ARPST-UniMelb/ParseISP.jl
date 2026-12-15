#src # NOTE: Purpose: Identify the source selection and meaning of the Min Up&Down Times worksheet.
# # 2024 ISP: Min Up&Down Times
#
# ## What this is
#
# `Min Up&Down Times`. Minimum Up and Down Times (Time-Sequential Model) — Existing generators (minimum up/down times, hours).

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

# ### Overview
#
# Text source ranges: title `Min Up&Down Times!B2:B2`; notes `Min Up&Down Times!B3:B5`.

min_up_down_times_overview_title = read_source_range("Min Up&Down Times", "B2:B2");
min_up_down_times_overview_notes =
    [read_source_range("Min Up&Down Times", cell_range) for cell_range in ["B3:B5"]];

# ### Existing minimum up and down times
#
# Table set ranges: title `Min Up&Down Times!B7:E7`; notes none; table `Min Up&Down Times!B8:E25`.

min_up_down_times_existing_minimum_up_and_down_times = parse_table_set(
    "Min Up&Down Times",
    "existing minimum up and down times";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E25",
)
show_table(min_up_down_times_existing_minimum_up_and_down_times)

# ### New entrant minimum up and down times in hours
#
# Table set ranges: title `Min Up&Down Times!G7:H7`; notes `Min Up&Down Times!B2:B5`, `Min Up&Down Times!G13:H13`; table `Min Up&Down Times!G8:H12`.

min_up_down_times_new_entrant_minimum_up_and_down_times = parse_table_set(
    "Min Up&Down Times",
    "new entrant minimum up and down times in hours";
    title_range = "G7:H7",
    note_ranges = ["B2:B5", "G13:H13"],
    table_range = "G8:H12",
)
show_table(min_up_down_times_new_entrant_minimum_up_and_down_times)

# ## How ParseISP uses it
#
# `static`. Read by `generator_minimum_up_down_times`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
