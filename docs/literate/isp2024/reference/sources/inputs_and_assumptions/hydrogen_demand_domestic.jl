#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen demand - Domestic worksheet.
# # 2024 ISP: Hydrogen demand - Domestic
#
# ## What this is
#
# The `Hydrogen demand - Domestic` worksheet gives the projected additional domestic hydrogen consumption.
# The values leave out existing consumption (`Hydrogen demand - Domestic!B4`) and the hydrogen for green steel.
# AEMO assumes that electrolysers make all of this hydrogen (`Hydrogen demand - Domestic!B5`), so its electricity in TWh is the consumption in Mt multiplied by the rate in kWh/kg of [Other hydrogen assumptions](other-hydrogen-assumptions.md).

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

# ### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping
#
# The table is in `Hydrogen demand - Domestic!B9:E10`, its title is in `B8`, and its notes are in `B2:B4`.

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
# The table is in `Hydrogen demand - Domestic!B13:AI22`, its title is in `B12`, and its notes are in `B2:B6`.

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
# The table is in `Hydrogen demand - Domestic!B26:AI35`, its title is in `B25`, and its notes are in `B2:B6`.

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
# The table is in `Hydrogen demand - Domestic!B39:AI48`, its title is in `B38`, and its notes are in `B2:B6`.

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
# The table is in `Hydrogen demand - Domestic!B52:AI61`, its title is in `B51`, and its notes are in `B2:B6`.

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
