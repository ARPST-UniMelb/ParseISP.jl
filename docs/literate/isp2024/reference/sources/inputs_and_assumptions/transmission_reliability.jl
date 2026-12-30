#src # NOTE: Purpose: Identify the source selection and meaning of the Transmission Reliability worksheet.
# # 2024 ISP: Transmission Reliability
#
# ## What this is
#
# The `Transmission Reliability` worksheet gives how much of the time four interconnectors have unplanned outages, and how long a repair takes.
# The rates are fractions although the header says `%`, so 0.0539 is 5.39%, and the repair times are in hours ([2023 IASR, p. 153](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=153)).
# AEMO applies these rates only in its reliability forecasts (`Transmission Reliability!B4`).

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

# ### Transmission Reliability
#
# The table is in `Transmission Reliability!B6:G11`, its title is in `B2`, and its notes are in `B3:B4`.

transmission_reliability_table_01 = parse_table_set(
    "Transmission Reliability",
    "Transmission Reliability";
    title_range = "B2:B2",
    note_ranges = ["B3:B4"],
    table_range = "B6:G11",
    header_rows = 2,
)
show_table(transmission_reliability_table_01)

# ## How ParseISP uses it
#
# ParseISP writes the outage rate and the repair time of each single credible contingency to `Line.fullout` and `Line.mttrfull`, without the reclassification events.
# The QNI rate is on the `QNI North` line (`NNSW->SQ`) only, because AEMO models these outages for power transfer between regions, and `QNI South` (`CNSW->NNSW`) is within NSW ([2023 IASR, p. 153](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=153)).
# Every other line has an outage rate of 0 and a repair time of 1 hour.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
