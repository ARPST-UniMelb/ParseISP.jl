#src # NOTE: Purpose: Identify the source selection and meaning of the Embedded energy storages worksheet.
# # 2024 ISP: Embedded energy storages
#
# ## What this is
#
# `Embedded energy storages`. Embedded consumer energy storage (battery) forecast.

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
# Text source ranges: title `Embedded energy storages!B2:T2`; notes `Embedded energy storages!B3:B3`.

embedded_energy_storages_text_01_title =
    read_source_range("Embedded energy storages", "B2:T2");
embedded_energy_storages_text_01_notes =
    [read_source_range("Embedded energy storages", cell_range) for cell_range in ["B3:B3"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Embedded energy storages!B5:B5`; notes `Embedded energy storages!B2:B3`; table `Embedded energy storages!B6:E7`.

embedded_energy_storages_consultant_forecast_mapping = parse_table_set(
    "Embedded energy storages",
    "Consultant forecast mapping";
    title_range = "B5:B5",
    note_ranges = ["B2:B3"],
    table_range = "B6:E7",
)
show_table(embedded_energy_storages_consultant_forecast_mapping)

# ### Embedded energy storages (small-scale batteries, MW)
#
# Text source ranges: title `Embedded energy storages!B9:B9`; notes `Embedded energy storages!B10:B10`.

embedded_energy_storages_text_02_title =
    read_source_range("Embedded energy storages", "B9:B9");
embedded_energy_storages_text_02_notes = [
    read_source_range("Embedded energy storages", cell_range) for cell_range in ["B10:B10"]
];

# ### Source notes 3
#
# Text source ranges: title `Embedded energy storages!B12:B12`; notes `Embedded energy storages!B13:B13`.

embedded_energy_storages_text_03_title =
    read_source_range("Embedded energy storages", "B12:B12");
embedded_energy_storages_text_03_notes = [
    read_source_range("Embedded energy storages", cell_range) for cell_range in ["B13:B13"]
];

# ### Battery power (MW) of Embedded battery installations by NEM region — Progressive Change
#
# Table set ranges: title `Embedded energy storages!B15:B15`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B9:B13`; table `Embedded energy storages!B16:AH21`.

embedded_energy_storages_battery_power_progressive_change = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Progressive Change";
    title_range = "B15:B15",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B16:AH21",
)
show_table(embedded_energy_storages_battery_power_progressive_change)

# ### Battery power (MW) of Embedded battery installations by NEM region — Step Change
#
# Table set ranges: title `Embedded energy storages!B23:B23`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B9:B13`; table `Embedded energy storages!B24:AH29`.

embedded_energy_storages_battery_power_step_change = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Step Change";
    title_range = "B23:B23",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B24:AH29",
)
show_table(embedded_energy_storages_battery_power_step_change)

# ### Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports
#
# Table set ranges: title `Embedded energy storages!B31:B31`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B9:B13`; table `Embedded energy storages!B32:AH37`.

embedded_energy_storages_battery_power_green_energy_exports = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports";
    title_range = "B31:B31",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B32:AH37",
)
show_table(embedded_energy_storages_battery_power_green_energy_exports)

# ### Embedded energy storages (small-scale batteries, degraded MWh)
#
# Text source ranges: title `Embedded energy storages!B39:B39`; notes none.

embedded_energy_storages_text_04_title =
    read_source_range("Embedded energy storages", "B39:B39");

# ### Source notes 5
#
# Text source ranges: title `Embedded energy storages!B41:B41`; notes `Embedded energy storages!B42:B42`.

embedded_energy_storages_text_05_title =
    read_source_range("Embedded energy storages", "B41:B41");
embedded_energy_storages_text_05_notes = [
    read_source_range("Embedded energy storages", cell_range) for cell_range in ["B42:B42"]
];

# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change
#
# Table set ranges: title `Embedded energy storages!B44:B44`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B39:B42`; table `Embedded energy storages!B45:AH50`.

embedded_energy_storages_storage_capacity_progressive_change = parse_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change";
    title_range = "B44:B44",
    note_ranges = ["B2:B3", "B39:B42"],
    table_range = "B45:AH50",
)
show_table(embedded_energy_storages_storage_capacity_progressive_change)

# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change
#
# Table set ranges: title `Embedded energy storages!B52:B52`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B39:B42`; table `Embedded energy storages!B53:AH58`.

embedded_energy_storages_storage_capacity_step_change = parse_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change";
    title_range = "B52:B52",
    note_ranges = ["B2:B3", "B39:B42"],
    table_range = "B53:AH58",
)
show_table(embedded_energy_storages_storage_capacity_step_change)

# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports
#
# Table set ranges: title `Embedded energy storages!B60:B60`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B39:B42`; table `Embedded energy storages!B61:AH66`.

embedded_energy_storages_storage_capacity_green_energy_exports = parse_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports";
    title_range = "B60:B60",
    note_ranges = ["B2:B3", "B39:B42"],
    table_range = "B61:AH66",
)
show_table(embedded_energy_storages_storage_capacity_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
