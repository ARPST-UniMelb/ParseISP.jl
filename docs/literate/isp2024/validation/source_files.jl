#src # NOTE: Purpose: Compare the edition’s published source inventory with the workbook sheets and trace archives ParseISP reads.
# # 2024 ISP: Source files
#
# This page checks that the downloaded 2024 ISP sources hold every worksheet and folder ParseISP reads, lists the reference years of each trace family, and gives the first date of each trace archive.

using DataFrames
using Dates
using ParseISP
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

SOURCE_ROWS = DataFrame(ParseISPDocUtils.source_spec_rows(2024))
nothing #hide

# ## Worksheets and folders
#
# Every worksheet that a 2024 ISP source spec selects is present in its workbook, and every scenario model and outlook folder is present.

worksheets(path) = XLSX.openxlsx(workbook -> Set(XLSX.sheetnames(workbook)), path)
function selected_worksheets(workbook)
    return Set(
        row.worksheet for row in eachrow(SOURCE_ROWS) if
        row.source_format == "xlsx" && basename(row.workbook_or_pattern) == workbook
    )
end
workbook_checks = DataFrame([
    (
        workbook = workbook,
        selected_worksheets = length(selected_worksheets(workbook)),
        present = selected_worksheets(workbook) ⊆
                  worksheets(joinpath(download_root, workbook)),
    ) for workbook in
    ["2024-isp-inputs-and-assumptions-workbook.xlsx", "2023-iasr-ev-workbook.xlsx"]
])
all(workbook_checks.present) || error("a 2024 ISP workbook is missing a selected worksheet") #hide
rename(workbook_checks, ["Workbook", "Selected worksheets", "All present"])
#-

folders = [
    "2024 ISP Model/2024 ISP Green Energy Exports",
    "2024 ISP Model/2024 ISP Progressive Change",
    "2024 ISP Model/2024 ISP Step Change",
    "Core",
    "Sensitivities",
]
all(isdir, joinpath.(download_root, folders)) || #hide
    error("a 2024 ISP model or outlook folder is missing") #hide
(frame -> rename(frame, Pair.(names(frame), ["Folder"])))(DataFrame(folder = folders))
#-

# ## Reference-year inventory
#
# The 2024 ISP source manifest lists every file of each released trace archive, so the inventory needs no extracted archive.
# Reference year `4006` is the rolling composite, and hydro and load-subtractor traces are published for it only.

inventory = ParseISPDocUtils.reference_year_inventory(ParseISP.ISP24_SOURCE_MANIFEST)
rename(inventory, ["Trace family", "Reference years", "Archives", "Files"])

# ## Trace start dates
#
# Each trace file starts on its own date, given by its first `Year`, `Month`, and `Day` row.
# The table reads that date from the CNSW Step Change POE10 demand file and the `Adelaide_Desal_FFP` solar file of each archive.
# The wind file `ARWF1` starts on the same date as the solar file in every archive.

function observed_trace_start(path::AbstractString)
    ParseISP._source_trace_present(path) || error("Trace file not found: $(path).")
    table = sort(ParseISP._read_source_trace(path), [:Year, :Month, :Day])
    return Date(Int(table.Year[1]), Int(table.Month[1]), Int(table.Day[1]))
end

trace_starts = [
    (
        family = "Operational demand",
        archive = "Historical weather (RefYear2017)",
        path = joinpath(
            download_root,
            "Traces",
            "demand_CNSW_Step Change",
            "CNSW_RefYear_2017_STEP_CHANGE_POE10_OPSO_MODELLING_PVLITE.csv",
        ),
        wind_path = nothing,
    ),
    (
        family = "Solar/wind availability",
        archive = "Historical weather (RefYear2017)",
        path = joinpath(
            download_root,
            "Traces",
            "solar_2017",
            "Adelaide_Desal_FFP_RefYear2017.csv",
        ),
        wind_path = joinpath(download_root, "Traces", "wind_2017", "ARWF1_RefYear2017.csv"),
    ),
]
for entry in trace_starts #hide
    entry.wind_path === nothing || #hide
        @assert observed_trace_start(entry.wind_path) == observed_trace_start(entry.path) #hide
end #hide
(frame -> rename(frame, Pair.(names(frame), ["Family", "Archive", "First date"])))(
    DataFrame(
        family = [entry.family for entry in trace_starts],
        archive = [entry.archive for entry in trace_starts],
        first_date = [observed_trace_start(entry.path) for entry in trace_starts],
    ),
)
#-

# The token names the weather year, not the first date of the file.
# ParseISP composes reference year `4006` from these files when a build needs it, starting on 1 July 2024.
