#src # NOTE: Purpose: Identify the source selection and meaning of the Transmission Reliability worksheet.
# # 2024 ISP: Transmission Reliability
#
# ## What this is
#
# `Transmission Reliability`. Transmission outage rates (outage-rate and repair-time assumptions for four inter-regional lines in Reliability Forecast modelling).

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
# Table set ranges: title `Transmission Reliability!B2:B2`; notes `Transmission Reliability!B3:B4`; table `Transmission Reliability!B6:G11`.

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
# `static`. Read by `transmission_reliability`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
