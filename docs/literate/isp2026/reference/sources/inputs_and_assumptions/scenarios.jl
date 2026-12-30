#src # NOTE: Purpose: Identify the source selection and meaning of the Scenarios worksheet.
# # 2026 ISP: Scenarios
#
# ## What this is
#
# The `Scenarios` worksheet summarises the settings of each 2026 ISP scenario.
# ParseISP's scenario IDs are 1 for Slower Growth, 2 for Step Change, and 3 for Accelerated Transition.
# [Scenarios and sensitivities](../../../../shared/source-material/scenarios-and-sensitivities.md) gives the climate pathway of each scenario, and matches the scenarios of the 2024 ISP and the 2026 ISP.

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

# ### Scenario parameters
#
# The table is in `Scenarios!B5:E28`, its title is in `B2:E2`, and its notes are in `B3:E3` and `B29:E29`.


scenarios_scenario_parameters = parse_table_set(
    "Scenarios",
    "Scenario parameters";
    title_range = "B2:E2",
    note_ranges = ["B3:E3", "B29:E29"],
    table_range = "B5:E28",
)
show_table(scenarios_scenario_parameters)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
