#src # NOTE: Purpose: Identify the source selection and meaning of the Scenarios worksheet.
# # 2026 ISP: Scenarios
#
# ## What this is
#
# The `Scenarios` sheet summarises the settings of each 2026 ISP scenario.
# ParseISP's scenario IDs are 1 for Slower Growth, 2 for Step Change, and 3 for Accelerated Transition.
# AEMO describes Step Change as a refinement of the 2023 IASR scenario of the same name ([2025 IASR, p. 18](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=18)), Slower Growth as the successor to Progressive Change ([p. 19](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=19)), and Accelerated Transition as a refinement of Green Energy Exports ([p. 20](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=20)).
# [Scenarios and sensitivities](../../../../shared/source-material/scenarios-and-sensitivities.md) explains the subject and how ParseISP uses it.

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
# Compares the main parameter settings across the three ISP scenarios.
#
# Table set ranges: title `Scenarios!B2:E2`; notes `Scenarios!B3:E3`, `Scenarios!B29:E29`; table `Scenarios!B5:E28`.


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
