#src # NOTE: Purpose: Identify the source selection and meaning of the Embedded energy storages worksheet.
# # 2026 ISP: Embedded energy storages
#
# ## What this is
#
# The `Embedded energy storages` worksheet gives the power and energy of all customer batteries in homes and businesses, whether or not a retailer or aggregator operates them.
# AEMO's demand forecast already includes the effect of the batteries that no aggregator operates, and AEMO models the others like a virtual power plant (VPP) (`Embedded energy storages!B4`).
# The demand schedules and the `VPP_CER_<subregion>` rows of `ESS` therefore already contain these batteries, so adding the worksheet as storage counts them twice.
# The energy is degraded (`Embedded energy storages!B66`), so it already includes the loss of capacity as batteries age, and reducing it again counts the ageing twice.
# The `WEM` rows are for Western Australia, which is not in the NEM.
# [Demand and distributed resources](../../../../shared/source-material/demand-and-distributed-resources.md) explains the subject and how ParseISP uses it.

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

# ### Forecast mapping
#
# The table is in `Embedded energy storages!B8:E9`, and its title is in `B7:E7`.


embedded_energy_storages_forecast_mapping = parse_table_set(
    "Embedded energy storages",
    "Forecast mapping";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(embedded_energy_storages_forecast_mapping)

# ### Embedded energy storages (small-scale batteries, MW)
#
# The table is in `Embedded energy storages!B14:AH62`, its title is in `B11:AH11`, and its notes are in `B2:B5`, `T2:U2`, and `B12:AH12`.


embedded_energy_storages_embedded_energy_storage_capacity = parse_table_set(
    "Embedded energy storages",
    "Embedded energy storages (small-scale batteries, MW)";
    title_range = "B11:AH11",
    note_ranges = ["B2:B5", "T2:U2", "B12:AH12"],
    table_range = "B14:AH62",
)
show_table(embedded_energy_storages_embedded_energy_storage_capacity)

# ### Embedded energy storages (small-scale batteries, degraded MWh)
#
# The table is in `Embedded energy storages!B68:AH116`, its title is in `B65:AH65`, and its notes are in `B2:B5`, `T2:U2`, and `B66:AH66`.


embedded_energy_storages_embedded_energy_storage_degraded_energy = parse_table_set(
    "Embedded energy storages",
    "Embedded energy storages (small-scale batteries, degraded MWh)";
    title_range = "B65:AH65",
    note_ranges = ["B2:B5", "T2:U2", "B66:AH66"],
    table_range = "B68:AH116",
)
show_table(embedded_energy_storages_embedded_energy_storage_degraded_energy)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
