#src # NOTE: Purpose: Identify the source selection and meaning of the Rooftop PV worksheet.
# # 2024 ISP: Rooftop PV
#
# ## What this is
#
# `Rooftop PV`. Rooftop PV capacity and generation forecast.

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

# ### Overview
#
# Text source ranges: title `Rooftop PV!B2:B2`; notes `Rooftop PV!B3:B5`.

rooftop_pv_overview_title = read_source_range("Rooftop PV", "B2:B2");
rooftop_pv_overview_notes =
    [read_source_range("Rooftop PV", cell_range) for cell_range in ["B3:B5"]];

# ### Source note
#
# Text source ranges: title `Rooftop PV!K2:K2`; notes `Rooftop PV!L2:L2`.

rooftop_pv_source_note_title = read_source_range("Rooftop PV", "K2:K2");
rooftop_pv_source_note_notes =
    [read_source_range("Rooftop PV", cell_range) for cell_range in ["L2:L2"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Rooftop PV!B6:B6`; notes `Rooftop PV!B2:B4`, `Rooftop PV!K2:L2`; table `Rooftop PV!B7:E8`.

rooftop_pv_consultant_forecast_mapping = parse_table_set(
    "Rooftop PV",
    "consultant forecast mapping";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "K2:L2"],
    table_range = "B7:E8",
)
show_table(rooftop_pv_consultant_forecast_mapping)

# ### Capacity overview
#
# Text source ranges: title `Rooftop PV!B10:B10`; notes `Rooftop PV!B11:B11`.

rooftop_pv_capacity_overview_title = read_source_range("Rooftop PV", "B10:B10");
rooftop_pv_capacity_overview_notes =
    [read_source_range("Rooftop PV", cell_range) for cell_range in ["B11:B11"]];

# ### Rooftop PV (Capacity, MW) — Progressive Change
#
# Table set ranges: title `Rooftop PV!B13:B13`; notes `Rooftop PV!B2:B5`, `Rooftop PV!K2:L2`, `Rooftop PV!B10:B11`; table `Rooftop PV!B14:AG19`.

rooftop_pv_capacity_progressive_change = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Progressive Change";
    title_range = "B13:B13",
    note_ranges = ["B2:B5", "K2:L2", "B10:B11"],
    table_range = "B14:AG19",
)
show_table(rooftop_pv_capacity_progressive_change)

# ### Rooftop PV (Capacity, MW) — Step Change
#
# Table set ranges: title `Rooftop PV!B21:B21`; notes `Rooftop PV!B2:B5`, `Rooftop PV!K2:L2`, `Rooftop PV!B10:B11`; table `Rooftop PV!B22:AG27`.

rooftop_pv_capacity_step_change = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Step Change";
    title_range = "B21:B21",
    note_ranges = ["B2:B5", "K2:L2", "B10:B11"],
    table_range = "B22:AG27",
)
show_table(rooftop_pv_capacity_step_change)

# ### Rooftop PV (Capacity, MW) — Green Energy Exports
#
# Table set ranges: title `Rooftop PV!B29:B29`; notes `Rooftop PV!B2:B5`, `Rooftop PV!K2:L2`, `Rooftop PV!B10:B11`; table `Rooftop PV!B30:AG35`.

rooftop_pv_capacity_green_energy_exports = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Green Energy Exports";
    title_range = "B29:B29",
    note_ranges = ["B2:B5", "K2:L2", "B10:B11"],
    table_range = "B30:AG35",
)
show_table(rooftop_pv_capacity_green_energy_exports)

# ### Energy overview
#
# Text source ranges: title `Rooftop PV!B37:B37`; notes `Rooftop PV!B38:B38`.

rooftop_pv_energy_overview_title = read_source_range("Rooftop PV", "B37:B37");
rooftop_pv_energy_overview_notes =
    [read_source_range("Rooftop PV", cell_range) for cell_range in ["B38:B38"]];

# ### Rooftop PV (Energy, GWh) — Progressive Change
#
# Table set ranges: title `Rooftop PV!B40:B40`; notes `Rooftop PV!B2:B5`, `Rooftop PV!K2:L2`, `Rooftop PV!B37:B38`; table `Rooftop PV!B41:AG46`.

rooftop_pv_energy_progressive_change = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Energy, GWh) — Progressive Change";
    title_range = "B40:B40",
    note_ranges = ["B2:B5", "K2:L2", "B37:B38"],
    table_range = "B41:AG46",
)
show_table(rooftop_pv_energy_progressive_change)

# ### Rooftop PV (Energy, GWh) — Step Change
#
# Table set ranges: title `Rooftop PV!B48:B48`; notes `Rooftop PV!B2:B5`, `Rooftop PV!K2:L2`, `Rooftop PV!B37:B38`; table `Rooftop PV!B49:AG54`.

rooftop_pv_energy_step_change = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Energy, GWh) — Step Change";
    title_range = "B48:B48",
    note_ranges = ["B2:B5", "K2:L2", "B37:B38"],
    table_range = "B49:AG54",
)
show_table(rooftop_pv_energy_step_change)

# ### Rooftop PV (Energy, GWh) — Green Energy Exports
#
# Table set ranges: title `Rooftop PV!B56:B56`; notes `Rooftop PV!B2:B5`, `Rooftop PV!K2:L2`, `Rooftop PV!B37:B38`; table `Rooftop PV!B57:AG62`.

rooftop_pv_energy_green_energy_exports = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Energy, GWh) — Green Energy Exports";
    title_range = "B56:B56",
    note_ranges = ["B2:B5", "K2:L2", "B37:B38"],
    table_range = "B57:AG62",
)
show_table(rooftop_pv_energy_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
