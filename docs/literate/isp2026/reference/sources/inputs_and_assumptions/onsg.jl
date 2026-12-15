#src # NOTE: Purpose: Identify the source selection and meaning of the ONSG worksheet.
# # 2026 ISP: ONSG
#
# ## What this is
#
# The `ONSG` sheet gives the installed capacity forecast for other non-scheduled generation (ONSG), the generation under 30 MW that is not PV, by subregion and by region.
# [Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md#Other-non-scheduled-generation-(ONSG)) explains how AEMO nets ONSG output out of the demand traces and counts peaking-only ONSG in the DSP forecast, so no ParseISP output reads this sheet.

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

# ### Sub-regional installed capacity (MW)
#
# Table set ranges: title `ONSG!B8:AH8`; notes `ONSG!B2:B4`, `ONSG!Q2:R2`; table `ONSG!B10:AH55`.


onsg_sub_regional_onsg_capacity = parse_table_set(
    "ONSG",
    "Sub-regional installed capacity (MW)";
    title_range = "B8:AH8",
    note_ranges = ["B2:B4", "Q2:R2"],
    table_range = "B10:AH55",
)
show_table(onsg_sub_regional_onsg_capacity)

# ### Regional installed capacity (MW)
#
# Table set ranges: title `ONSG!B57:AG57`; notes `ONSG!B2:B4`, `ONSG!Q2:R2`; table `ONSG!B59:AG74`.


onsg_regional_onsg_capacity = parse_table_set(
    "ONSG",
    "Regional installed capacity (MW)";
    title_range = "B57:AG57",
    note_ranges = ["B2:B4", "Q2:R2"],
    table_range = "B59:AG74",
)
show_table(onsg_regional_onsg_capacity)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
