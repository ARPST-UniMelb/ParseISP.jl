#src # NOTE: Purpose: Identify the source selection and meaning of the Transmission Reliability worksheet.
# # 2026 ISP: Transmission Reliability
#
# ## What this is
#
# `Transmission Reliability`. Defines the outage rates modelled to key flowpaths in the ESOO.
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.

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
# Contains the verified header row 7 and data rows 8–13.
#
# Table set ranges: title `Transmission Reliability!B6:E6`; notes none; table `Transmission Reliability!B7:E13`.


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
# `static`. Read by `read_isp2026_transmission_reliability`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
