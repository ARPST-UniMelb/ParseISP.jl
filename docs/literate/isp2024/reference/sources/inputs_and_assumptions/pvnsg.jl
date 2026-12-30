#src # NOTE: Purpose: Identify the source selection and meaning of the PVNSG worksheet.
# # 2024 ISP: PVNSG
#
# ## What this is
#
# The `PVNSG` worksheet gives the capacity and annual generation of PV non-scheduled generation (PVNSG), the distributed PV systems between 100 kW and 30 MW.
# The [`Rooftop PV`](rooftop-pv.md) worksheet gives the smaller systems, and ParseISP's `RTPV_<subregion>` generators cover both ([Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md)).
# The capacity is at 30 June, the end of the financial year, and the energy is the generation of the whole year (`PVNSG!B5`).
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
# The table is in `PVNSG!B7:E8`, its title is in `B6`, and its notes are in `B2:B4` and `P2:Q2`.

pvnsg_consultant_forecast_mapping = parse_table_set(
    "PVNSG",
    "consultant forecast mapping";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "P2:Q2"],
    table_range = "B7:E8",
)
show_table(pvnsg_consultant_forecast_mapping)

# ### Capacity (MW) — Progressive Change
#
# The table is in `PVNSG!B14:AG19`, its title is in `B13`, and its notes are in `B2:B5`, `P2:Q2`, and `B10:B11`.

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
# The table is in `PVNSG!B22:AG27`, its title is in `B21`, and its notes are in `B2:B5`, `P2:Q2`, and `B10:B11`.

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
# The table is in `PVNSG!B30:AG35`, its title is in `B29`, and its notes are in `B2:B5`, `P2:Q2`, and `B10:B11`.

pvnsg_capacity_green_energy_exports = parse_table_set(
    "PVNSG",
    "Capacity (MW) — Green Energy Exports";
    title_range = "B29:B29",
    note_ranges = ["B2:B5", "P2:Q2", "B10:B11"],
    table_range = "B30:AG35",
)
show_table(pvnsg_capacity_green_energy_exports)

# ### Energy (GWh) — Progressive Change
#
# The table is in `PVNSG!B41:AG46`, its title is in `B40`, and its notes are in `B2:B5`, `P2:Q2`, and `B37:B38`.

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
# The table is in `PVNSG!B49:AG54`, its title is in `B48`, and its notes are in `B2:B5`, `P2:Q2`, and `B37:B38`.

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
# The table is in `PVNSG!B57:AG62`, its title is in `B56`, and its notes are in `B2:B5`, `P2:Q2`, and `B37:B38`.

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
