#src # NOTE: Purpose: Identify the source selection and meaning of the Power System Security worksheet.
# # 2026 ISP: Power System Security
#
# ## What this is
#
# `Power System Security`. Reflect power system constraints to reflect [secure operating limits](../../../analyses/low-demand-and-synchronous-units.md#Units-AEMO-keeps-online).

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

# ### Coal-retirement minimum-fault-level costs
#
# Table set ranges: title `Power System Security!B4:D4`; notes none; table `Power System Security!B5:D49`.


power_system_security_coal_retirement_minimum_fault_level_costs = parse_table_set(
    "Power System Security",
    "Coal-retirement minimum-fault-level costs";
    title_range = "B4:D4",
    note_ranges = String[],
    table_range = "B5:D49",
)
show_table(power_system_security_coal_retirement_minimum_fault_level_costs)

# ### Efficient system-strength costs
#
# Table set ranges: title `Power System Security!B52:AE52`; notes `Power System Security!B55:AE56`; table `Power System Security!B53:AE54`.


power_system_security_efficient_system_strength_costs = parse_table_set(
    "Power System Security",
    "Efficient system-strength costs";
    title_range = "B52:AE52",
    note_ranges = ["B55:AE56"],
    table_range = "B53:AE54",
)
show_table(power_system_security_efficient_system_strength_costs)

# ### Synchronous unit commitment — all scenarios except for the Accelerated Transition scenario; TAS2 (column F) has no constraints per note 2
#
# Table set ranges: title `Power System Security!B58:G58`; notes `Power System Security!B59:G59`, `Power System Security!F60:F60`, `Power System Security!B90:G94`; table `Power System Security!B60:G72`.


power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition =
    parse_table_set(
        "Power System Security",
        "Synchronous unit commitment — all scenarios except for the Accelerated Transition scenario; TAS2 (column F) has no constraints per note 2";
        title_range = "B58:G58",
        note_ranges = ["B59:G59", "F60:F60", "B90:G94"],
        table_range = "B60:G72",
    )
show_table(
    power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition,
)

# ### Synchronous unit commitment — Accelerated Transition; TAS2 (column F) has no constraints per note 2
#
# Table set ranges: title `Power System Security!B74:G74`; notes `Power System Security!B75:G75`, `Power System Security!F76:F76`, `Power System Security!B90:G94`; table `Power System Security!B76:G88`.


power_system_security_synchronous_unit_commitment_accelerated_transition = parse_table_set(
    "Power System Security",
    "Synchronous unit commitment — Accelerated Transition; TAS2 (column F) has no constraints per note 2";
    title_range = "B74:G74",
    note_ranges = ["B75:G75", "F76:F76", "B90:G94"],
    table_range = "B76:G88",
)
show_table(power_system_security_synchronous_unit_commitment_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
