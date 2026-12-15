#src # NOTE: Purpose: Identify the source selection and meaning of the Power System Constraints worksheet.
# # 2024 ISP: Power System Constraints
#
# ## What this is
#
# `Power System Constraints`.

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

# ### Power System Constraints - Synchronous Generating Units
#
# Text source ranges: title `Power System Constraints!B2:B2`; notes `Power System Constraints!B3:B3`.

power_system_constraints_text_01_title =
    read_source_range("Power System Constraints", "B2:B2");
power_system_constraints_text_01_notes =
    [read_source_range("Power System Constraints", cell_range) for cell_range in ["B3:B3"]];

# ### Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports
#
# Table set ranges: title `Power System Constraints!B6:B6`; notes `Power System Constraints!B2:B3`, `Power System Constraints!B38:B42`; table `Power System Constraints!B7:G20`.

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
# Table set ranges: title `Power System Constraints!B22:B22`; notes `Power System Constraints!B2:B3`, `Power System Constraints!B38:B42`; table `Power System Constraints!B23:G36`.

power_system_constraints_green_energy_exports = parse_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports";
    title_range = "B22:B22",
    note_ranges = ["B2:B3", "B38:B42"],
    table_range = "B23:G36",
    header_rows = 2,
)
show_table(power_system_constraints_green_energy_exports)

# ### Notes
#
# Text source ranges: title `Power System Constraints!B38:B38`; notes `Power System Constraints!B39:G43`.

power_system_constraints_notes_title =
    read_source_range("Power System Constraints", "B38:B38");
power_system_constraints_notes_notes = [
    read_source_range("Power System Constraints", cell_range) for cell_range in ["B39:G43"]
];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
