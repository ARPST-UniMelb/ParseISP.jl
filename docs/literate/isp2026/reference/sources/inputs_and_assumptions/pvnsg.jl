#src # NOTE: Purpose: Identify the source selection and meaning of the PVNSG worksheet.
# # 2026 ISP: PVNSG
#
# ## What this is
#
# The `PVNSG` worksheet gives the capacity and annual generation of PV non-scheduled generation (PVNSG), the distributed PV systems between 100 kW and 30 MW.
# The [`Rooftop PV`](rooftop-pv.md) worksheet gives the smaller systems, and ParseISP's `RTPV_<subregion>` generators cover both ([Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md)).
# The capacity is at 30 June, the end of the financial year, and the energy is the generation of the whole year (`PVNSG!B5`).
# Using the capacity on 30 June to calculate the annual capacity factor therefore understates it when capacity grows during the year.
# The capacity is degraded (`PVNSG!B12`), so it already includes the loss of output as panels age, and reducing it again counts the ageing twice.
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

# ### Consultant forecast mapping
#
# The table is in `PVNSG!B9:E10`, its title is in `B8:E8`, and its notes are in `B3`.


pvnsg_consultant_forecast_mapping = parse_table_set(
    "PVNSG",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = ["B3:B3"],
    table_range = "B9:E10",
)
show_table(pvnsg_consultant_forecast_mapping)

# ### PVNSG capacity (MW degraded)
#
# The table is in `PVNSG!B15:AH63`, its title is in `B12:AH12`, and its notes are in `R2:S2`, `B3:B5`, and `B13:AH13`.


pvnsg_pvnsg_capacity = parse_table_set(
    "PVNSG",
    "PVNSG capacity (MW degraded)";
    title_range = "B12:AH12",
    note_ranges = ["R2:S2", "B3:B5", "B13:AH13"],
    table_range = "B15:AH63",
)
show_table(pvnsg_pvnsg_capacity)

# ### PVNSG energy (GWh)
#
# The table is in `PVNSG!B68:AH116`, its title is in `B65:AH65`, and its notes are in `R2:S2`, `B3:B5`, and `B66:AH66`.


pvnsg_pvnsg_energy = parse_table_set(
    "PVNSG",
    "PVNSG energy (GWh)";
    title_range = "B65:AH65",
    note_ranges = ["R2:S2", "B3:B5", "B66:AH66"],
    table_range = "B68:AH116",
)
show_table(pvnsg_pvnsg_energy)


# ## Where to go next
#
# - [Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md)
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
