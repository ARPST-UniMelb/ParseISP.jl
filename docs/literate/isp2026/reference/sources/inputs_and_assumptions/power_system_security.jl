#src # NOTE: Purpose: Identify the source selection and meaning of the Power System Security worksheet.
# # 2026 ISP: Power System Security
#
# ## What this is
#
# The `Power System Security` worksheet gives the minimum number of synchronous units that [AEMO's market modelling keeps online](../../../analyses/low-demand-and-synchronous-units.md#Units-AEMO-keeps-online) in each region, and two costs of system strength.
# In the tables of units, the QLD, NSW, and VIC columns count coal units, and the SA column counts gas units.
# The 2 in `TAS2` is a note number, and AEMO applies no minimum in Tasmania (`Power System Security!B92`).
# The numbers are planning assumptions and not operational advice (`Power System Security!B91`).
# A lower number does not close units, and only allows AEMO's model to retire them ([2025 IASR, p. 200](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=200)).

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
# The table is in `Power System Security!B5:D49`, and its title is in `B4:D4`.
#
# AEMO adds this cost to the [retirement cost](retirement.md) of the coal unit, to replace the fault current that the unit provides ([2025 IASR, p. 199](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=199)).
# AEMO uses the cost of synchronous condensers as an upper bound, because it expects a mixture of technologies to replace the fault current.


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
# The table is in `Power System Security!B53:AE54`, its title is in `B52:AE52`, and its notes are in `B55:AE56`.
#
# AEMO adds this cost to the [connection cost](connection-cost.md) of new inverter-based resources (IBR), such as wind and solar farms, in a REZ ([2025 IASR, p. 199](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=199)).


power_system_security_efficient_system_strength_costs = parse_table_set(
    "Power System Security",
    "Efficient system-strength costs";
    title_range = "B52:AE52",
    note_ranges = ["B55:AE56"],
    table_range = "B53:AE54",
)
show_table(power_system_security_efficient_system_strength_costs)

# ### Synchronous unit commitment — all scenarios except Accelerated Transition
#
# The table is in `Power System Security!B60:G72`, its title is in `B58:G58`, and its notes are in `B59:G59`, `F60`, and `B90:G94`.


power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition =
    parse_table_set(
        "Power System Security",
        "Synchronous unit commitment — all scenarios except Accelerated Transition";
        title_range = "B58:G58",
        note_ranges = ["B59:G59", "F60:F60", "B90:G94"],
        table_range = "B60:G72",
    )
show_table(
    power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition,
)

# ### Synchronous unit commitment — Accelerated Transition
#
# The table is in `Power System Security!B76:G88`, its title is in `B74:G74`, and its notes are in `B75:G75`, `F76`, and `B90:G94`.


power_system_security_synchronous_unit_commitment_accelerated_transition = parse_table_set(
    "Power System Security",
    "Synchronous unit commitment — Accelerated Transition";
    title_range = "B74:G74",
    note_ranges = ["B75:G75", "F76:F76", "B90:G94"],
    table_range = "B76:G88",
)
show_table(power_system_security_synchronous_unit_commitment_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
