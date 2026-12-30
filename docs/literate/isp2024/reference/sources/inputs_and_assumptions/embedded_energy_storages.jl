#src # NOTE: Purpose: Identify the source selection and meaning of the Embedded energy storages worksheet.
# # 2024 ISP: Embedded energy storages
#
# ## What this is
#
# The `Embedded energy storages` worksheet gives the power and energy of all customer batteries in homes and businesses, whether or not a retailer or aggregator operates them.
# AEMO's demand forecast already includes the effect of the batteries that no aggregator operates, and AEMO models the others like a virtual power plant (VPP) (`Embedded energy storages!B10`).
# The demand schedules and the `VPP_CER_<subregion>` rows of `ESS` therefore already contain these batteries, so adding the worksheet as storage counts them twice.
# The energy is degraded (`Embedded energy storages!B41`), so it already includes the loss of capacity as batteries age, and reducing it again counts the ageing twice.
# [`Sub-regional demand allocation`](sub-regional-demand-allocation.md) gives each subregion's share of these batteries.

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
# The table is in `Embedded energy storages!B6:E7`, its title is in `B5`, and its notes are in `B2:B3`.

embedded_energy_storages_consultant_forecast_mapping = parse_table_set(
    "Embedded energy storages",
    "Consultant forecast mapping";
    title_range = "B5:B5",
    note_ranges = ["B2:B3"],
    table_range = "B6:E7",
)
show_table(embedded_energy_storages_consultant_forecast_mapping)

# ### Battery power (MW) of Embedded battery installations by NEM region — Progressive Change
#
# The table is in `Embedded energy storages!B16:AH21`, its title is in `B15`, and its notes are in `B2:B3` and `B9:B13`.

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
# The table is in `Embedded energy storages!B24:AH29`, its title is in `B23`, and its notes are in `B2:B3` and `B9:B13`.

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
# The table is in `Embedded energy storages!B32:AH37`, its title is in `B31`, and its notes are in `B2:B3` and `B9:B13`.

embedded_energy_storages_battery_power_green_energy_exports = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports";
    title_range = "B31:B31",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B32:AH37",
)
show_table(embedded_energy_storages_battery_power_green_energy_exports)

# ### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change
#
# The table is in `Embedded energy storages!B45:AH50`, its title is in `B44`, and its notes are in `B2:B3` and `B39:B42`.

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
# The table is in `Embedded energy storages!B53:AH58`, its title is in `B52`, and its notes are in `B2:B3` and `B39:B42`.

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
# The table is in `Embedded energy storages!B61:AH66`, its title is in `B60`, and its notes are in `B2:B3` and `B39:B42`.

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
