#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Efficiency worksheet.
# # 2024 ISP: Energy Efficiency
#
# ## What this is
#
# `Energy Efficiency`. Forecast of energy efficiency impact on annual consumption forecasts.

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

# ### Energy Efficiency (GWh)
#
# Text source ranges: title `Energy Efficiency!B2:L2`; notes `Energy Efficiency!B3:B4`.

energy_efficiency_text_01_title = read_source_range("Energy Efficiency", "B2:L2");
energy_efficiency_text_01_notes =
    [read_source_range("Energy Efficiency", cell_range) for cell_range in ["B3:B4"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Energy Efficiency!B6:B6`; notes `Energy Efficiency!B3:B3`; table `Energy Efficiency!B7:F8`.

energy_efficiency_consultant_forecast_mapping = parse_table_set(
    "Energy Efficiency",
    "Consultant forecast mapping";
    title_range = "B6:B6",
    note_ranges = ["B3:B3"],
    table_range = "B7:F8",
)
show_table(energy_efficiency_consultant_forecast_mapping)

# ### Residential Energy Efficiency (GWh)
#
# Text source ranges: title `Energy Efficiency!B10:B10`; notes none.

energy_efficiency_text_02_title = read_source_range("Energy Efficiency", "B10:B10");

# ### Residential Energy Efficiency (GWh) — Progressive Change
#
# Table set ranges: title `Energy Efficiency!B12:B12`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B10:B10`; table `Energy Efficiency!B13:AG18`.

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
# Table set ranges: title `Energy Efficiency!B20:B20`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B10:B10`; table `Energy Efficiency!B21:AG26`.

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
# Table set ranges: title `Energy Efficiency!B28:B28`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B10:B10`; table `Energy Efficiency!B29:AG34`.

energy_efficiency_residential_green_energy_exports = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Green Energy Exports";
    title_range = "B28:B28",
    note_ranges = ["K2:L2", "B3:B4", "B10:B10"],
    table_range = "B29:AG34",
)
show_table(energy_efficiency_residential_green_energy_exports)

# ### Green Energy Exports helper total
#
# Source block: role `calculation`; range `Energy Efficiency!H35:H35`.

energy_efficiency_green_energy_exports_helper =
    read_source_range("Energy Efficiency", "H35:H35");

# ### Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)
#
# Table set ranges: title `Energy Efficiency!B36:B36`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B10:B10`; table `Energy Efficiency!B37:AG42`.

energy_efficiency_residential_reduced_sensitivity = parse_table_set(
    "Energy Efficiency",
    "Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity)";
    title_range = "B36:B36",
    note_ranges = ["K2:L2", "B3:B4", "B10:B10"],
    table_range = "B37:AG42",
)
show_table(energy_efficiency_residential_reduced_sensitivity)

# ### Business Energy Efficiency (GWh)
#
# Text source ranges: title `Energy Efficiency!B44:B44`; notes none.

energy_efficiency_text_03_title = read_source_range("Energy Efficiency", "B44:B44");

# ### Business Energy Efficiency (GWh) — Progressive Change
#
# Table set ranges: title `Energy Efficiency!B46:B46`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B44:B44`; table `Energy Efficiency!B47:AG52`.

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
# Table set ranges: title `Energy Efficiency!B54:B54`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B44:B44`; table `Energy Efficiency!B55:AG60`.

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
# Table set ranges: title `Energy Efficiency!B62:B62`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B44:B44`; table `Energy Efficiency!B63:AG68`.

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
# Table set ranges: title `Energy Efficiency!B70:B70`; notes `Energy Efficiency!K2:L2`, `Energy Efficiency!B3:B4`, `Energy Efficiency!B44:B44`; table `Energy Efficiency!B71:AG76`.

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
