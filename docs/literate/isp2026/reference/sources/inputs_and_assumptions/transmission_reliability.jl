#src # NOTE: Purpose: Identify the source selection and meaning of the Transmission Reliability worksheet.
# # 2026 ISP: Transmission Reliability
#
# ## What this is
#
# The `Transmission Reliability` worksheet gives how much of the time four interconnectors have unplanned outages, and how long a repair takes.
# The rates are fractions although the header says `%`, so 0.0453 is 4.53%, and the repair times are in hours ([2025 IASR, p. 196](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=196)).
# AEMO applies these rates only in its reliability forecasts (`Transmission Reliability!B4`).
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) gives an overview of flow paths, their limits, and upgrade options.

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

# ### Transmission unplanned outage rates
#
# The table is in `Transmission Reliability!B7:E13`, and its title is in `B6:E6`.


transmission_reliability_transmission_unplanned_outage_rates = parse_table_set(
    "Transmission Reliability",
    "Transmission unplanned outage rates";
    title_range = "B6:E6",
    note_ranges = String[],
    table_range = "B7:E13",
    expected_rows = 6,
    expected_cols = 4,
)
show_table(transmission_reliability_transmission_unplanned_outage_rates)

# ## How ParseISP uses it
#
# ParseISP writes the outage rate and the repair time of each credible contingency to `Line.fullout` and `Line.mttrfull`, without the reclassification events.
# The QNI rate is on the `NNSW-SQ` line only, because AEMO models these outages for power transfer between regions, and `CNSW-NNSW` is within NSW ([2025 IASR, p. 196](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=196)).
# Every other line has an outage rate of 0 and a repair time of 1 hour.
# `Line.fullout` has one rate for all years, and AEMO sets the rate of Mortlake – South East (`WNV-SESA`) to 0% after Project EnergyConnect Stage 2.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
