#src # NOTE: Purpose: Identify the source selection and meaning of the DSP worksheet.
# # 2026 ISP: DSP
#
# ## What this is
#
# The `DSP` sheet is the demand-side participation forecast in the inputs and assumptions workbook.
# Each row names its region, price band, scenario, and season, followed by cumulative MW for each year.
# The summer section labels its columns by financial year and the winter section by calendar year.
# ParseISP reads the `$300-$500`, `$500-$7500`, `$7500+`, and `Reliability Response` MW rows as the `DSP_BAND1`, `DSP_BAND2`, `DSP_BAND3`, and `DSP_BANDRR` bands, and does not read the reliability-response rows given as a percentage of peak demand.
# [Demand-side participation](../../../../shared/source-material/demand-side-participation.md) explains the subject and how ParseISP uses it.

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

# ### Summer demand-side participation
#
# Table set ranges: title `DSP!B7:AI7`; notes none; table `DSP!B9:AI84`.


dsp_summer_demand_side_participation = parse_table_set(
    "DSP",
    "Summer demand-side participation";
    title_range = "B7:AI7",
    note_ranges = String[],
    table_range = "B9:AI84",
)
show_table(dsp_summer_demand_side_participation)

# ### Winter demand-side participation
#
# Table set ranges: title `DSP!B87:AI87`; notes none; table `DSP!B89:AI164`.


dsp_winter_demand_side_participation = parse_table_set(
    "DSP",
    "Winter demand-side participation";
    title_range = "B87:AI87",
    note_ranges = String[],
    table_range = "B89:AI164",
)
show_table(dsp_winter_demand_side_participation)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
