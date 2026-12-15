#src # NOTE: Purpose: Identify the source selection and meaning of the PVNSG worksheet.
# # 2024 ISP: PVNSG
#
# ## What this is
#
# `PVNSG`. PV non-scheduled generation (PVNSG) capacity and generation forecast.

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
# Text source ranges: title `PVNSG!B2:B2`; notes `PVNSG!B3:B5`.

pvnsg_overview_title = read_source_range("PVNSG", "B2:B2");
pvnsg_overview_notes = [read_source_range("PVNSG", cell_range) for cell_range in ["B3:B5"]];

# ### Source note
#
# Text source ranges: title `PVNSG!P2:P2`; notes `PVNSG!Q2:Q2`.

pvnsg_source_note_title = read_source_range("PVNSG", "P2:P2");
pvnsg_source_note_notes =
    [read_source_range("PVNSG", cell_range) for cell_range in ["Q2:Q2"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `PVNSG!B6:B6`; notes `PVNSG!B2:B4`, `PVNSG!P2:Q2`; table `PVNSG!B7:E8`.

pvnsg_consultant_forecast_mapping = parse_table_set(
    "PVNSG",
    "consultant forecast mapping";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "P2:Q2"],
    table_range = "B7:E8",
)
show_table(pvnsg_consultant_forecast_mapping)

# ### Capacity overview
#
# Text source ranges: title `PVNSG!B10:B10`; notes `PVNSG!B11:B11`.

pvnsg_capacity_overview_title = read_source_range("PVNSG", "B10:B10");
pvnsg_capacity_overview_notes =
    [read_source_range("PVNSG", cell_range) for cell_range in ["B11:B11"]];

# ### Capacity (MW) — Progressive Change
#
# Table set ranges: title `PVNSG!B13:B13`; notes `PVNSG!B2:B5`, `PVNSG!P2:Q2`, `PVNSG!B10:B11`; table `PVNSG!B14:AG19`.

pvnsg_capacity_progressive_change = parse_table_set(
    "PVNSG",
    "Capacity (MW) — Progressive Change";
    title_range = "B13:B13",
    note_ranges = ["B2:B5", "P2:Q2", "B10:B11"],
    table_range = "B14:AG19",
)
show_table(pvnsg_capacity_progressive_change)

# ### Capacity (MW) — Step Change
#
# Table set ranges: title `PVNSG!B21:B21`; notes `PVNSG!B2:B5`, `PVNSG!P2:Q2`, `PVNSG!B10:B11`; table `PVNSG!B22:AG27`.

pvnsg_capacity_step_change = parse_table_set(
    "PVNSG",
    "Capacity (MW) — Step Change";
    title_range = "B21:B21",
    note_ranges = ["B2:B5", "P2:Q2", "B10:B11"],
    table_range = "B22:AG27",
)
show_table(pvnsg_capacity_step_change)

# ### Capacity (MW) — Green Energy Exports
#
# Table set ranges: title `PVNSG!B29:B29`; notes `PVNSG!B2:B5`, `PVNSG!P2:Q2`, `PVNSG!B10:B11`; table `PVNSG!B30:AG35`.

pvnsg_capacity_green_energy_exports = parse_table_set(
    "PVNSG",
    "Capacity (MW) — Green Energy Exports";
    title_range = "B29:B29",
    note_ranges = ["B2:B5", "P2:Q2", "B10:B11"],
    table_range = "B30:AG35",
)
show_table(pvnsg_capacity_green_energy_exports)

# ### Energy overview
#
# Text source ranges: title `PVNSG!B37:B37`; notes `PVNSG!B38:B38`.

pvnsg_energy_overview_title = read_source_range("PVNSG", "B37:B37");
pvnsg_energy_overview_notes =
    [read_source_range("PVNSG", cell_range) for cell_range in ["B38:B38"]];

# ### Energy (GWh) — Progressive Change
#
# Table set ranges: title `PVNSG!B40:B40`; notes `PVNSG!B2:B5`, `PVNSG!P2:Q2`, `PVNSG!B37:B38`; table `PVNSG!B41:AG46`.

pvnsg_energy_progressive_change = parse_table_set(
    "PVNSG",
    "Energy (GWh) — Progressive Change";
    title_range = "B40:B40",
    note_ranges = ["B2:B5", "P2:Q2", "B37:B38"],
    table_range = "B41:AG46",
)
show_table(pvnsg_energy_progressive_change)

# ### Energy (GWh) — Step Change
#
# Table set ranges: title `PVNSG!B48:B48`; notes `PVNSG!B2:B5`, `PVNSG!P2:Q2`, `PVNSG!B37:B38`; table `PVNSG!B49:AG54`.

pvnsg_energy_step_change = parse_table_set(
    "PVNSG",
    "Energy (GWh) — Step Change";
    title_range = "B48:B48",
    note_ranges = ["B2:B5", "P2:Q2", "B37:B38"],
    table_range = "B49:AG54",
)
show_table(pvnsg_energy_step_change)

# ### Energy (GWh) — Green Energy Exports
#
# Table set ranges: title `PVNSG!B56:B56`; notes `PVNSG!B2:B5`, `PVNSG!P2:Q2`, `PVNSG!B37:B38`; table `PVNSG!B57:AG62`.

pvnsg_energy_green_energy_exports = parse_table_set(
    "PVNSG",
    "Energy (GWh) — Green Energy Exports";
    title_range = "B56:B56",
    note_ranges = ["B2:B5", "P2:Q2", "B37:B38"],
    table_range = "B57:AG62",
)
show_table(pvnsg_energy_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
