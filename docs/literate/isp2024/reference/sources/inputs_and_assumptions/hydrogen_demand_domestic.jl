#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen demand - Domestic worksheet.
# # 2024 ISP: Hydrogen demand - Domestic
#
# ## What this is
#
# `Hydrogen demand - Domestic`. Projections of domestic hydrogen demand.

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

# ### Source notes 1
#
# Text source ranges: title `Hydrogen demand - Domestic!B2:B2`; notes `Hydrogen demand - Domestic!B3:B6`.

hydrogen_demand_domestic_text_01_title =
    read_source_range("Hydrogen demand - Domestic", "B2:B2");
hydrogen_demand_domestic_text_01_notes = [
    read_source_range("Hydrogen demand - Domestic", cell_range) for cell_range in ["B3:B6"]
];

# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping
#
# Table set ranges: title `Hydrogen demand - Domestic!B8:B8`; notes `Hydrogen demand - Domestic!B2:B4`; table `Hydrogen demand - Domestic!B9:E10`.

hydrogen_demand_domestic_consultant_forecast_mapping = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping";
    title_range = "B8:B8",
    note_ranges = ["B2:B4"],
    table_range = "B9:E10",
)
show_table(hydrogen_demand_domestic_consultant_forecast_mapping)

# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change
#
# Table set ranges: title `Hydrogen demand - Domestic!B12:B12`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B13:AI22`.

hydrogen_demand_domestic_progressive_change = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change";
    title_range = "B12:B12",
    note_ranges = ["B2:B6"],
    table_range = "B13:AI22",
)
show_table(hydrogen_demand_domestic_progressive_change)

# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change
#
# Table set ranges: title `Hydrogen demand - Domestic!B25:B25`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B26:AI35`.

hydrogen_demand_domestic_step_change = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change";
    title_range = "B25:B25",
    note_ranges = ["B2:B6"],
    table_range = "B26:AI35",
)
show_table(hydrogen_demand_domestic_step_change)

# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports
#
# Table set ranges: title `Hydrogen demand - Domestic!B38:B38`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B39:AI48`.

hydrogen_demand_domestic_green_energy_exports = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports";
    title_range = "B38:B38",
    note_ranges = ["B2:B6"],
    table_range = "B39:AI48",
)
show_table(hydrogen_demand_domestic_green_energy_exports)

# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity
#
# Table set ranges: title `Hydrogen demand - Domestic!B51:B51`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B52:AI61`.

hydrogen_demand_domestic_electrification_alternatives_sensitivity = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity";
    title_range = "B51:B51",
    note_ranges = ["B2:B6"],
    table_range = "B52:AI61",
)
show_table(hydrogen_demand_domestic_electrification_alternatives_sensitivity)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
