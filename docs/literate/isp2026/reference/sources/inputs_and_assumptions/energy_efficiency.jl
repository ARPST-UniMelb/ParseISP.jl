#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Efficiency worksheet.
# # 2026 ISP: Energy Efficiency
#
# ## What this is
#
# `Energy Efficiency`. Forecast of energy efficiency impact on annual consumption forecasts.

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
# Table set ranges: title `Energy Efficiency!B8:G8`; notes none; table `Energy Efficiency!B9:G10`.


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
# Table set ranges: title `Energy Efficiency!B14:AG14`; notes `Energy Efficiency!B2:B4`, `Energy Efficiency!B12:B12`; table `Energy Efficiency!B15:AG30`.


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
# Table set ranges: title `Energy Efficiency!B32:AG32`; notes `Energy Efficiency!B2:B4`, `Energy Efficiency!B12:B12`; table `Energy Efficiency!B33:AG48`.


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
# Table set ranges: title `Energy Efficiency!B50:AG50`; notes `Energy Efficiency!B2:B4`, `Energy Efficiency!B12:B12`; table `Energy Efficiency!B51:AG66`.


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
# Table set ranges: title `Energy Efficiency!B68:AG68`; notes `Energy Efficiency!B2:B4`, `Energy Efficiency!B12:B12`; table `Energy Efficiency!B69:AG84`.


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
# Table set ranges: title `Energy Efficiency!B86:AG86`; notes `Energy Efficiency!B2:B4`, `Energy Efficiency!B12:B12`; table `Energy Efficiency!B87:AG102`.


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
# Table set ranges: title `Energy Efficiency!B106:AG106`; notes `Energy Efficiency!B2:B6`, `Energy Efficiency!B104:B104`; table `Energy Efficiency!B107:AG122`.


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
# Table set ranges: title `Energy Efficiency!B124:AG124`; notes `Energy Efficiency!B2:B6`, `Energy Efficiency!B104:B104`; table `Energy Efficiency!B125:AG140`.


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
# Table set ranges: title `Energy Efficiency!B142:AG142`; notes `Energy Efficiency!B2:B6`, `Energy Efficiency!B104:B104`; table `Energy Efficiency!B143:AG158`.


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
# Table set ranges: title `Energy Efficiency!B160:AG160`; notes `Energy Efficiency!B2:B6`, `Energy Efficiency!B104:B104`; table `Energy Efficiency!B161:AG176`.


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
# Table set ranges: title `Energy Efficiency!B178:AG178`; notes `Energy Efficiency!B2:B6`, `Energy Efficiency!B104:B104`; table `Energy Efficiency!B179:AG194`.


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
