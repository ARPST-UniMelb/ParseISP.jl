#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Efficiency worksheet.
# # 2026 ISP: Energy Efficiency
#
# ## What this is
#
# The `Energy Efficiency` worksheet gives the electricity that homes and businesses save each year through energy efficiency, compared with FY2024–25 (`Energy Efficiency!B4`).
# The business savings leave out large industrial loads, because AEMO forecasts these loads from surveys (`Energy Efficiency!B5`).
# All business savings are 0 in FY2025–26, because AEMO's forecast for that year has no separate energy efficiency component (`Energy Efficiency!B6`).
# AEMO uses the savings to forecast the growth of demand, so the demand schedules already include their effect ([Growth, heating, and cooling](../../demand-components.md#Growth,-heating,-and-cooling)).
# The `Lower Energy Efficiency` sensitivity is Step Change without new or extended efficiency policies ([2026 ISP Appendix A9, p. 23](../../../../../../../data/ISP26/pisp-reports/a9-demand-side-factors-statement.pdf#page=23)).
# In the `Higher Energy Efficiency` sensitivity, the savings in FY2049–50 are about 27% larger than in Step Change ([p. 14](../../../../../../../data/ISP26/pisp-reports/a9-demand-side-factors-statement.pdf#page=14)).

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

# ### Consultant forecast mapping
#
# The table is in `Energy Efficiency!B9:G10`, and its title is in `B8:G8`.


energy_efficiency_consultant_forecast_mapping = parse_table_set(
    "Energy Efficiency",
    "Consultant forecast mapping";
    title_range = "B8:G8",
    note_ranges = String[],
    table_range = "B9:G10",
)
show_table(energy_efficiency_consultant_forecast_mapping)

# ### Residential Energy Efficiency (GWh) — Slower Growth
#
# The table is in `Energy Efficiency!B15:AG30`, its title is in `B14:AG14`, and its notes are in `B2:B4` and `B12`.


energy_efficiency_residential_energy_efficiency_slower_growth = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Slower Growth";
    title_range = "B14:AG14",
    note_ranges = ["B2:B4", "B12:B12"],
    table_range = "B15:AG30",
)
show_table(energy_efficiency_residential_energy_efficiency_slower_growth)

# ### Residential Energy Efficiency (GWh) — Step Change
#
# The table is in `Energy Efficiency!B33:AG48`, its title is in `B32:AG32`, and its notes are in `B2:B4` and `B12`.


energy_efficiency_residential_energy_efficiency_step_change = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Step Change";
    title_range = "B32:AG32",
    note_ranges = ["B2:B4", "B12:B12"],
    table_range = "B33:AG48",
)
show_table(energy_efficiency_residential_energy_efficiency_step_change)

# ### Residential Energy Efficiency (GWh) — Accelerated Transition
#
# The table is in `Energy Efficiency!B51:AG66`, its title is in `B50:AG50`, and its notes are in `B2:B4` and `B12`.


energy_efficiency_residential_energy_efficiency_accelerated_transition = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Accelerated Transition";
    title_range = "B50:AG50",
    note_ranges = ["B2:B4", "B12:B12"],
    table_range = "B51:AG66",
)
show_table(energy_efficiency_residential_energy_efficiency_accelerated_transition)

# ### Residential Energy Efficiency (GWh) — Lower Energy Efficiency (Sensitivity)
#
# The table is in `Energy Efficiency!B69:AG84`, its title is in `B68:AG68`, and its notes are in `B2:B4` and `B12`.


energy_efficiency_residential_energy_efficiency_lower_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Lower Energy Efficiency (Sensitivity)";
    title_range = "B68:AG68",
    note_ranges = ["B2:B4", "B12:B12"],
    table_range = "B69:AG84",
)
show_table(energy_efficiency_residential_energy_efficiency_lower_sensitivity)

# ### Residential Energy Efficiency (GWh) — Higher Energy Efficiency (Sensitivity)
#
# The table is in `Energy Efficiency!B87:AG102`, its title is in `B86:AG86`, and its notes are in `B2:B4` and `B12`.


energy_efficiency_residential_energy_efficiency_higher_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Higher Energy Efficiency (Sensitivity)";
    title_range = "B86:AG86",
    note_ranges = ["B2:B4", "B12:B12"],
    table_range = "B87:AG102",
)
show_table(energy_efficiency_residential_energy_efficiency_higher_sensitivity)

# ### Business Energy Efficiency (GWh) — Slower Growth
#
# The table is in `Energy Efficiency!B107:AG122`, its title is in `B106:AG106`, and its notes are in `B2:B6` and `B104`.


energy_efficiency_business_energy_efficiency_slower_growth = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Slower Growth";
    title_range = "B106:AG106",
    note_ranges = ["B2:B6", "B104:B104"],
    table_range = "B107:AG122",
)
show_table(energy_efficiency_business_energy_efficiency_slower_growth)

# ### Business Energy Efficiency (GWh) — Step Change
#
# The table is in `Energy Efficiency!B125:AG140`, its title is in `B124:AG124`, and its notes are in `B2:B6` and `B104`.


energy_efficiency_business_energy_efficiency_step_change = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Step Change";
    title_range = "B124:AG124",
    note_ranges = ["B2:B6", "B104:B104"],
    table_range = "B125:AG140",
)
show_table(energy_efficiency_business_energy_efficiency_step_change)

# ### Business Energy Efficiency (GWh) — Accelerated Transition
#
# The table is in `Energy Efficiency!B143:AG158`, its title is in `B142:AG142`, and its notes are in `B2:B6` and `B104`.


energy_efficiency_business_energy_efficiency_accelerated_transition = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Accelerated Transition";
    title_range = "B142:AG142",
    note_ranges = ["B2:B6", "B104:B104"],
    table_range = "B143:AG158",
)
show_table(energy_efficiency_business_energy_efficiency_accelerated_transition)

# ### Business Energy Efficiency (GWh) — Lower Energy Efficiency (Sensitivity)
#
# The table is in `Energy Efficiency!B161:AG176`, its title is in `B160:AG160`, and its notes are in `B2:B6` and `B104`.


energy_efficiency_business_energy_efficiency_lower_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Lower Energy Efficiency (Sensitivity)";
    title_range = "B160:AG160",
    note_ranges = ["B2:B6", "B104:B104"],
    table_range = "B161:AG176",
)
show_table(energy_efficiency_business_energy_efficiency_lower_sensitivity)

# ### Business Energy Efficiency (GWh) — Higher Energy Efficiency (Sensitivity)
#
# The table is in `Energy Efficiency!B179:AG194`, its title is in `B178:AG178`, and its notes are in `B2:B6` and `B104`.


energy_efficiency_business_energy_efficiency_higher_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Higher Energy Efficiency (Sensitivity)";
    title_range = "B178:AG178",
    note_ranges = ["B2:B6", "B104:B104"],
    table_range = "B179:AG194",
)
show_table(energy_efficiency_business_energy_efficiency_higher_sensitivity)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
