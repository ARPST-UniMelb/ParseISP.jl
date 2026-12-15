#src # NOTE: Purpose: Identify the source selection and meaning of the Rooftop PV worksheet.
# # 2026 ISP: Rooftop PV
#
# ## What this is
#
# The `Rooftop PV` sheet gives the rooftop PV capacity and generation forecast, by scenario
# and region.
# It excludes PV non-scheduled generation (PVNSG), which the `PVNSG` sheet gives.
# [Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md) shows that ParseISP's `RTPV_<subregion>` generators cover both parts.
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
# Table set ranges: title `Rooftop PV!B8:E8`; notes `Rooftop PV!B2:B4`, `Rooftop PV!M2:N2`; table `Rooftop PV!B9:E10`.


rooftop_pv_consultant_forecast_mapping = parse_table_set(
    "Rooftop PV",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = ["B2:B4", "M2:N2"],
    table_range = "B9:E10",
)
show_table(rooftop_pv_consultant_forecast_mapping)

# ### Rooftop PV capacity
#
# Table set ranges: title `Rooftop PV!B12:AH12`; notes `Rooftop PV!B13:AH13`; table `Rooftop PV!B15:AH63`.


rooftop_pv_rooftop_pv_capacity = parse_table_set(
    "Rooftop PV",
    "Rooftop PV capacity";
    title_range = "B12:AH12",
    note_ranges = ["B13:AH13"],
    table_range = "B15:AH63",
)
show_table(rooftop_pv_rooftop_pv_capacity)

# ### Rooftop PV energy
#
# Table set ranges: title `Rooftop PV!B65:AH65`; notes `Rooftop PV!B66:AH66`; table `Rooftop PV!B68:AH116`.


rooftop_pv_rooftop_pv_energy = parse_table_set(
    "Rooftop PV",
    "Rooftop PV energy";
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
