#src # NOTE: Purpose: Identify the source selection and meaning of the ONSG worksheet.
# # 2026 ISP: ONSG
#
# ## What this is
#
# The `ONSG` worksheet gives the installed capacity of other non-scheduled generation (ONSG), the generation under 30 MW that is not PV, at the end of each financial year (`ONSG!B4`).
# AEMO has already subtracted the output of ONSG from the demand traces, so a model that adds ONSG as generators counts this output twice ([Rooftop PV in the Generator tables](../../../tutorials/rooftop-pv-generators.md#Other-non-scheduled-generation-(ONSG))).
# The worksheet leaves out ONSG that runs only at peak times, because AEMO counts it in the [DSP forecast](dsp.md) ([2025 IASR, p. 57](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)).
# In Accelerated Transition, the regional table gives more capacity for NSW, SA, and VIC than the sum of their subregions.
# In FY2054–55, the difference is 105 MW in NSW and 90 MW in SA and in VIC.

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
# The table is in `ONSG!B10:AH55`, its title is in `B8:AH8`, and its notes are in `B2:B4` and `Q2:R2`.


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
# The table is in `ONSG!B59:AG74`, its title is in `B57:AG57`, and its notes are in `B2:B4` and `Q2:R2`.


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
