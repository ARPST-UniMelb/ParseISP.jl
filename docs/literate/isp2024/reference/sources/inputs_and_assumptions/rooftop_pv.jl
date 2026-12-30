#src # NOTE: Purpose: Identify the source selection and meaning of the Rooftop PV worksheet.
# # 2024 ISP: Rooftop PV
#
# ## What this is
#
# The `Rooftop PV` worksheet gives the capacity and annual generation of rooftop PV, the systems below 100 kW.
# It excludes PV non-scheduled generation (PVNSG), which the [`PVNSG`](pvnsg.md) worksheet gives.
# ParseISP's `RTPV_<subregion>` generators cover both ([Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md)).
# The capacity is at 30 June, the end of the financial year, and the energy is the generation of the whole year (`Rooftop PV!B5`).
# Using the capacity on 30 June to calculate the annual capacity factor therefore understates it when capacity grows during the year.
# The capacity already includes the loss of output as panels age ([2023 IASR, p. 69](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=69)), so reducing it again counts the ageing twice.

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
# The table is in `Rooftop PV!B7:E8`, its title is in `B6`, and its notes are in `B2:B4` and `K2:L2`.

rooftop_pv_consultant_forecast_mapping = parse_table_set(
    "Rooftop PV",
    "consultant forecast mapping";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "K2:L2"],
    table_range = "B7:E8",
)
show_table(rooftop_pv_consultant_forecast_mapping)

# ### Rooftop PV (Capacity, MW) — Progressive Change
#
# The table is in `Rooftop PV!B14:AG19`, its title is in `B13`, and its notes are in `B2:B5`, `K2:L2`, and `B10:B11`.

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
# The table is in `Rooftop PV!B22:AG27`, its title is in `B21`, and its notes are in `B2:B5`, `K2:L2`, and `B10:B11`.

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
# The table is in `Rooftop PV!B30:AG35`, its title is in `B29`, and its notes are in `B2:B5`, `K2:L2`, and `B10:B11`.

rooftop_pv_capacity_green_energy_exports = parse_table_set(
    "Rooftop PV",
    "Rooftop PV (Capacity, MW) — Green Energy Exports";
    title_range = "B29:B29",
    note_ranges = ["B2:B5", "K2:L2", "B10:B11"],
    table_range = "B30:AG35",
)
show_table(rooftop_pv_capacity_green_energy_exports)

# ### Rooftop PV (Energy, GWh) — Progressive Change
#
# The table is in `Rooftop PV!B41:AG46`, its title is in `B40`, and its notes are in `B2:B5`, `K2:L2`, and `B37:B38`.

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
# The table is in `Rooftop PV!B49:AG54`, its title is in `B48`, and its notes are in `B2:B5`, `K2:L2`, and `B37:B38`.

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
# The table is in `Rooftop PV!B57:AG62`, its title is in `B56`, and its notes are in `B2:B5`, `K2:L2`, and `B37:B38`.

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
