#src # NOTE: Purpose: Identify the source selection and meaning of the Rooftop PV worksheet.
# # 2026 ISP: Rooftop PV
#
# ## What this is
#
# The `Rooftop PV` worksheet gives the capacity and annual generation of rooftop PV, the systems below 100 kW.
# It excludes PV non-scheduled generation (PVNSG), which the [`PVNSG`](pvnsg.md) worksheet gives.
# ParseISP's `RTPV_<subregion>` generators cover both ([Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md)).
# The capacity is at 30 June, the end of the financial year, and the energy is the generation of the whole year (`Rooftop PV!B5`).
# Using the capacity on 30 June to calculate the annual capacity factor therefore understates it when capacity grows during the year.
# The capacity is degraded (`Rooftop PV!B12`), so it already includes the loss of output as panels age, and reducing it again counts the ageing twice.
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
# The table is in `Rooftop PV!B9:E10`, its title is in `B8:E8`, and its notes are in `B2:B4` and `M2:N2`.


rooftop_pv_consultant_forecast_mapping = parse_table_set(
    "Rooftop PV",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = ["B2:B4", "M2:N2"],
    table_range = "B9:E10",
)
show_table(rooftop_pv_consultant_forecast_mapping)

# ### Rooftop PV capacity (MW degraded)
#
# The table is in `Rooftop PV!B15:AH63`, its title is in `B12:AH12`, and its notes are in `B13:AH13`.


rooftop_pv_rooftop_pv_capacity = parse_table_set(
    "Rooftop PV",
    "Rooftop PV capacity (MW degraded)";
    title_range = "B12:AH12",
    note_ranges = ["B13:AH13"],
    table_range = "B15:AH63",
)
show_table(rooftop_pv_rooftop_pv_capacity)

# ### Rooftop PV energy (GWh)
#
# The table is in `Rooftop PV!B68:AH116`, its title is in `B65:AH65`, and its notes are in `B66:AH66`.


rooftop_pv_rooftop_pv_energy = parse_table_set(
    "Rooftop PV",
    "Rooftop PV energy (GWh)";
    title_range = "B65:AH65",
    note_ranges = ["B66:AH66"],
    table_range = "B68:AH116",
)
show_table(rooftop_pv_rooftop_pv_energy)

# ## Where to go next
#
# - [Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md)
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
