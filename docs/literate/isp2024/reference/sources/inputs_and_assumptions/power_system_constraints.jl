#src # NOTE: Purpose: Identify the source selection and meaning of the Power System Constraints worksheet.
# # 2024 ISP: Power System Constraints
#
# ## What this is
#
# The `Power System Constraints` worksheet gives the minimum number of large synchronous units that AEMO's market modelling keeps online in each region for power system security.
# The 1 and 2 at the end of the headers, as in `TAS2`, are note numbers, and AEMO applies no minimum in Tasmania (`Power System Constraints!B40`).
# The numbers are planning assumptions and not operational advice (`Power System Constraints!B39`).
# The numbers fall because AEMO expects other sources, such as synchronous condensers, to provide the security services ([2023 IASR, p. 154](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=154)).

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

# ### Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports
#
# The table is in `Power System Constraints!B7:G20`, its title is in `B6`, and its notes are in `B2:B3` and `B38:B42`.

power_system_constraints_all_scenarios_except_green_energy_exports = parse_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports";
    title_range = "B6:B6",
    note_ranges = ["B2:B3", "B38:B42"],
    table_range = "B7:G20",
    header_rows = 2,
)
show_table(power_system_constraints_all_scenarios_except_green_energy_exports)

# ### Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports
#
# The table is in `Power System Constraints!B23:G36`, its title is in `B22`, and its notes are in `B2:B3` and `B38:B42`.

power_system_constraints_green_energy_exports = parse_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports";
    title_range = "B22:B22",
    note_ranges = ["B2:B3", "B38:B42"],
    table_range = "B23:G36",
    header_rows = 2,
)
show_table(power_system_constraints_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
