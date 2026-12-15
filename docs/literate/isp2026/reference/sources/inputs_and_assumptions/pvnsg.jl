#src # NOTE: Purpose: Identify the source selection and meaning of the PVNSG worksheet.
# # 2026 ISP: PVNSG
#
# ## What this is
#
# The `PVNSG` sheet gives the capacity and generation forecast for PV non-scheduled generation (PVNSG), the distributed PV systems larger than rooftop PV.
# [Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md) shows that ParseISP's `RTPV_<subregion>` generators cover rooftop PV and PVNSG together.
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
# Table set ranges: title `PVNSG!B8:E8`; notes `PVNSG!B3:B3`; table `PVNSG!B9:E10`.


pvnsg_consultant_forecast_mapping = parse_table_set(
    "PVNSG",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = ["B3:B3"],
    table_range = "B9:E10",
)
show_table(pvnsg_consultant_forecast_mapping)

# ### capacity (MW degraded)
#
# Table set ranges: title `PVNSG!B12:AH12`; notes `PVNSG!R2:S2`, `PVNSG!B3:B5`, `PVNSG!B13:AH13`; table `PVNSG!B15:AH63`.


pvnsg_pvnsg_capacity = parse_table_set(
    "PVNSG",
    "capacity (MW degraded)";
    title_range = "B12:AH12",
    note_ranges = ["R2:S2", "B3:B5", "B13:AH13"],
    table_range = "B15:AH63",
)
show_table(pvnsg_pvnsg_capacity)

# ### energy (GWh)
#
# Table set ranges: title `PVNSG!B65:AH65`; notes `PVNSG!R2:S2`, `PVNSG!B3:B5`, `PVNSG!B66:AH66`; table `PVNSG!B68:AH116`.


pvnsg_pvnsg_energy = parse_table_set(
    "PVNSG",
    "energy (GWh)";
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
