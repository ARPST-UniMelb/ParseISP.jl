#src # NOTE: Purpose: Identify the source selection and meaning of the Existing Gen Data Summary worksheet.
# # 2026 ISP: Existing Gen Data Summary
#
# ## What this is
#
# The `Existing Gen Data Summary` worksheet summarises the location, technical data, and operating costs of each existing and planned generation and storage unit, calculated from other worksheets.
# The fuel price and the short-run marginal cost (`SRMC`) are for Step Change in FY2025–26, but the emissions are for Accelerated Transition in FY2025–26.
# The summer peak rating is for FY2025–26, the summer typical rating for FY2032–33, and the winter rating for 2033.
# The units of Eraring, for example, have 660 MW in the first and 0 MW in the other two, because they close in 2029.
# The outage rates and the derating factor are fractions although the headers say `%`.
# For `Dubbo GT` and 58 batteries, `not found` in the repair times and the derating factor is an error of the worksheet.
# [`Generator Reliability Settings`](generator-reliability-settings.md) gives these values for `Dubbo GT` in its rows for gas and liquid fuel, and the full-outage repair time for the batteries.
# The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).
# [Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md) explains the subject and how ParseISP uses it.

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

# ### Existing generation data summary
#
# The table is in `Existing Gen Data Summary!B10:AT738`, its title is in `B3:AT3`, and its notes are in `B4:AT7`.


existing_gen_data_summary_existing_generation_data_summary = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generation data summary";
    title_range = "B3:AT3",
    note_ranges = ["B4:AT7"],
    table_range = "B10:AT738",
    header_rows = 3,
)
show_table(existing_gen_data_summary_existing_generation_data_summary)

# ## How ParseISP uses it
#
# ParseISP takes the values of existing and planned units from the original worksheets, such as `Generator.hrate` from [`Heat rates`](heat-rates.md), `Generator.cfuel` from [`Fuel Price Summary`](fuel-price-summary.md), and `Generator.fullout` from [`Generator Reliability Settings`](generator-reliability-settings.md).

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
