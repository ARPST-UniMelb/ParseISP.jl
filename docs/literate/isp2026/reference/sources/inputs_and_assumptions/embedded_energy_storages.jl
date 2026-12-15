#src # NOTE: Purpose: Identify the source selection and meaning of the Embedded energy storages worksheet.
# # 2026 ISP: Embedded energy storages
#
# ## What this is
#
# `Embedded energy storages`. Embedded consumer energy storage (battery) forecast.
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
# Table set ranges: title `Embedded energy storages!B7:E7`; notes none; table `Embedded energy storages!B8:E9`.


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
# Table set ranges: title `Embedded energy storages!B11:AH11`; notes `Embedded energy storages!B2:B5`, `Embedded energy storages!T2:U2`, `Embedded energy storages!B12:AH12`; table `Embedded energy storages!B14:AH62`.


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
# Table set ranges: title `Embedded energy storages!B65:AH65`; notes `Embedded energy storages!B2:B5`, `Embedded energy storages!T2:U2`, `Embedded energy storages!B66:AH66`; table `Embedded energy storages!B68:AH116`.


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
