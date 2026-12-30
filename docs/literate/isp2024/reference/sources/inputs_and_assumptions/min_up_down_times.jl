#src # NOTE: Purpose: Identify the source selection and meaning of the Min Up&Down Times worksheet.
# # 2024 ISP: Min Up&Down Times
#
# ## What this is
#
# The `Min Up&Down Times` worksheet gives the hours that a gas unit must stay online after it starts, and offline after it stops, in AEMO's unit commitment model (`Min Up&Down Times!B3`).
# Where the model has separate gas and steam turbines for a station, the minimum up time applies to the gas turbines only (`Min Up&Down Times!B4`).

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

# ### Existing minimum up and down times
#
# The table is in `Min Up&Down Times!B8:E25`, and its title is in `B7:E7`.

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
# The table is in `Min Up&Down Times!G8:H12`, its title is in `G7:H7`, and its notes are in `B2:B5` and `G13:H13`.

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
# ParseISP writes the time of each existing station to `Generator.up_time` and `Generator.down_time` of its units.
# [Existing and planned projects](../../../../../editions/isp2024-preprocessing.md#Existing-and-planned-projects) gives the source of these columns for all other generators.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
