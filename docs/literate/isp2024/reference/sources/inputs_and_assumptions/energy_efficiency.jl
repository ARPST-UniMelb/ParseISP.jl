#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Efficiency worksheet.
# # 2024 ISP: Energy Efficiency
#
# ## What this is
#
# The `Energy Efficiency` worksheet gives the electricity that homes and businesses save each year through energy efficiency, compared with FY2022–23 (`Energy Efficiency!B4`).
# All business savings are 0 in FY2023–24, the first year of the tables.
# AEMO applies the savings to its forecast of electricity consumption ([2023 IASR, p. 81](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=81)), so the demand schedule already includes their effect.
# The `Reduced Energy Efficiency` sensitivity is Step Change with existing efficiency policies only ([2023 IASR, p. 80](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=80)).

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

# ### Consultant forecast mapping
#
# The table is in `Energy Efficiency!B7:F8`, its title is in `B6`, and its notes are in `B3`.

energy_efficiency_consultant_forecast_mapping = parse_table_set(
    "Energy Efficiency",
    "Consultant forecast mapping";
    title_range = "B6:B6",
    note_ranges = ["B3:B3"],
    table_range = "B7:F8",
)
show_table(energy_efficiency_consultant_forecast_mapping)

# ### Residential Energy Efficiency (GWh) — Progressive Change
#
# The table is in `Energy Efficiency!B13:AG18`, its title is in `B12`, and its notes are in `K2:L2`, `B3:B4`, and `B10`.

energy_efficiency_residential_progressive_change = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Progressive Change";
    title_range = "B12:B12",
    note_ranges = ["K2:L2", "B3:B4", "B10:B10"],
    table_range = "B13:AG18",
)
show_table(energy_efficiency_residential_progressive_change)

# ### Residential Energy Efficiency (GWh) — Step Change
#
# The table is in `Energy Efficiency!B21:AG26`, its title is in `B20`, and its notes are in `K2:L2`, `B3:B4`, and `B10`.

energy_efficiency_residential_step_change = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Step Change";
    title_range = "B20:B20",
    note_ranges = ["K2:L2", "B3:B4", "B10:B10"],
    table_range = "B21:AG26",
)
show_table(energy_efficiency_residential_step_change)

# ### Residential Energy Efficiency (GWh) — Green Energy Exports
#
# The table is in `Energy Efficiency!B29:AG34`, its title is in `B28`, and its notes are in `K2:L2`, `B3:B4`, and `B10`.

energy_efficiency_residential_green_energy_exports = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Green Energy Exports";
    title_range = "B28:B28",
    note_ranges = ["K2:L2", "B3:B4", "B10:B10"],
    table_range = "B29:AG34",
)
show_table(energy_efficiency_residential_green_energy_exports)

# ### Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)
#
# The table is in `Energy Efficiency!B37:AG42`, its title is in `B36`, and its notes are in `K2:L2`, `B3:B4`, and `B10`.

energy_efficiency_residential_reduced_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)";
    title_range = "B36:B36",
    note_ranges = ["K2:L2", "B3:B4", "B10:B10"],
    table_range = "B37:AG42",
)
show_table(energy_efficiency_residential_reduced_sensitivity)

# ### Business Energy Efficiency (GWh) — Progressive Change
#
# The table is in `Energy Efficiency!B47:AG52`, its title is in `B46`, and its notes are in `K2:L2`, `B3:B4`, and `B44`.

energy_efficiency_business_progressive_change = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Progressive Change";
    title_range = "B46:B46",
    note_ranges = ["K2:L2", "B3:B4", "B44:B44"],
    table_range = "B47:AG52",
)
show_table(energy_efficiency_business_progressive_change)

# ### Business Energy Efficiency (GWh) — Step Change
#
# The table is in `Energy Efficiency!B55:AG60`, its title is in `B54`, and its notes are in `K2:L2`, `B3:B4`, and `B44`.

energy_efficiency_business_step_change = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Step Change";
    title_range = "B54:B54",
    note_ranges = ["K2:L2", "B3:B4", "B44:B44"],
    table_range = "B55:AG60",
)
show_table(energy_efficiency_business_step_change)

# ### Business Energy Efficiency (GWh) — Green Energy Exports
#
# The table is in `Energy Efficiency!B63:AG68`, its title is in `B62`, and its notes are in `K2:L2`, `B3:B4`, and `B44`.

energy_efficiency_business_green_energy_exports = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Green Energy Exports";
    title_range = "B62:B62",
    note_ranges = ["K2:L2", "B3:B4", "B44:B44"],
    table_range = "B63:AG68",
)
show_table(energy_efficiency_business_green_energy_exports)

# ### Business Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)
#
# The table is in `Energy Efficiency!B71:AG76`, its title is in `B70`, and its notes are in `K2:L2`, `B3:B4`, and `B44`.

energy_efficiency_business_reduced_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Business Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)";
    title_range = "B70:B70",
    note_ranges = ["K2:L2", "B3:B4", "B44:B44"],
    table_range = "B71:AG76",
)
show_table(energy_efficiency_business_reduced_sensitivity)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
