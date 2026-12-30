#src # NOTE: Purpose: Identify the source selection and meaning of the Scenarios worksheet.
# # 2024 ISP: Scenarios
#
# ## What this is
#
# The `Scenarios` worksheet summarises the settings of each 2024 ISP scenario.
# ParseISP's scenario IDs are 1 for Progressive Change, 2 for Step Change, and 3 for Green Energy Exports.
# [Scenarios and sensitivities](../../../../shared/source-material/scenarios-and-sensitivities.md) gives the climate pathway of each scenario, and matches the scenarios of the 2024 ISP and the 2026 ISP.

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

# ### Scenario definitions
#
# The table is in `Scenarios!B5:E29`, its title is in `B2`, and its notes are in `B3` and `B30:B31`.

scenarios_scenario_definitions = parse_table_set(
    "Scenarios",
    "scenario definitions";
    title_range = "B2:B2",
    note_ranges = ["B3:B3", "B30:B31"],
    table_range = "B5:E29",
)
show_table(scenarios_scenario_definitions)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
