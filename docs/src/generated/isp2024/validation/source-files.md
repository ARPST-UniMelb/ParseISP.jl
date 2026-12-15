```@meta
EditURL = "../../../../literate/isp2024/validation/source_files.jl"
```

# 2024 ISP: Source files

This page checks that the downloaded 2024 ISP sources hold every worksheet and folder ParseISP reads, lists the reference years of each trace family, and gives the first date of each trace archive.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

SOURCE_ROWS = DataFrame(ParseISPDocUtils.source_spec_rows(2024))
````

```@raw html
</details>
```

## Worksheets and folders

Every worksheet that a 2024 ISP source spec selects is present in its workbook, and every scenario model and outlook folder is present.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
rename(workbook_checks, ["Workbook", "Selected worksheets", "All present"])
````

```@raw html
</details>
```

| Workbook | Selected worksheets | All present |
|:--|--:|:--|
| 2024-isp-inputs-and-assumptions-workbook.xlsx | 74 | true |
| 2023-iasr-ev-workbook.xlsx | 5 | true |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
folders = [
    "2024 ISP Model/2024 ISP Green Energy Exports",
    "2024 ISP Model/2024 ISP Progressive Change",
    "2024 ISP Model/2024 ISP Step Change",
    "Core",
    "Sensitivities",
]
(frame -> rename(frame, Pair.(names(frame), ["Folder"])))(DataFrame(folder = folders))
````

```@raw html
</details>
```

| Folder |
|:--|
| 2024 ISP Model/2024 ISP Green Energy Exports |
| 2024 ISP Model/2024 ISP Progressive Change |
| 2024 ISP Model/2024 ISP Step Change |
| Core |
| Sensitivities |


## Reference-year inventory

The 2024 ISP source manifest lists every file of each released trace archive, so the inventory needs no extracted archive.
Reference year `4006` is the rolling composite, and hydro and load-subtractor traces are published for it only.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inventory = ParseISPDocUtils.reference_year_inventory(ParseISP.ISP24_SOURCE_MANIFEST)
rename(inventory, ["Trace family", "Reference years", "Archives", "Files"])
````

```@raw html
</details>
```

| Trace family | Reference years | Archives | Files |
|:--|:--|--:|--:|
| Demand | 2011-2023, 4006 | 37 | 2844 |
| Hydro | 4006 | 1 | 21 |
| Load subtractor | 4006 | 1 | 27 |
| Solar availability | 2011-2023 | 13 | 2457 |
| Wind availability | 2011-2023 | 13 | 2366 |


## Trace start dates

Each trace file starts on its own date, given by its first `Year`, `Month`, and `Day` row.
The table reads that date from the CNSW Step Change POE10 demand file and the `Adelaide_Desal_FFP` solar file of each archive.
The wind file `ARWF1` starts on the same date as the solar file in every archive.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
(frame -> rename(frame, Pair.(names(frame), ["Family", "Archive", "First date"])))(
    DataFrame(
        family = [entry.family for entry in trace_starts],
        archive = [entry.archive for entry in trace_starts],
        first_date = [observed_trace_start(entry.path) for entry in trace_starts],
    ),
)
````

```@raw html
</details>
```

| Family | Archive | First date |
|:--|:--|:--|
| Operational demand | Historical weather (RefYear2017) | 2023-07-01 |
| Solar/wind availability | Historical weather (RefYear2017) | 2021-07-01 |


The token names the weather year, not the first date of the file.
ParseISP composes reference year `4006` from these files when a build needs it, starting on 1 July 2024.
