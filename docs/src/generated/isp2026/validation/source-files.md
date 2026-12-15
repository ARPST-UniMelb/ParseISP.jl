```@meta
EditURL = "../../../../literate/isp2026/validation/source_files.jl"
```

# 2026 ISP: Source files

This page checks that the downloaded 2026 ISP sources hold every worksheet and folder ParseISP reads, lists the reference years of each trace family, and gives the first date of each trace archive.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

SOURCE_ROWS = DataFrame(ParseISPDocUtils.source_spec_rows(2026))
````

```@raw html
</details>
```

## Worksheets and folders

Every worksheet that a 2026 ISP source spec selects is present in its workbook, and every scenario model and outlook folder is present.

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
    ["2026-isp-inputs-and-assumptions-workbook.xlsm", "aemo-2025-iasr-ev-workbook.xlsx"]
])
rename(workbook_checks, ["Workbook", "Selected worksheets", "All present"])
````

```@raw html
</details>
```

| Workbook | Selected worksheets | All present |
|:--|--:|:--|
| 2026-isp-inputs-and-assumptions-workbook.xlsm | 82 | true |
| aemo-2025-iasr-ev-workbook.xlsx | 9 | true |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
folders = [
    "2026 ISP Model/2026 ISP Accelerated Transition",
    "2026 ISP Model/2026 ISP Slower Growth",
    "2026 ISP Model/2026 ISP Step Change",
    "Core scenarios",
    "Sensitivities",
]
(frame -> rename(frame, Pair.(names(frame), ["Folder"])))(DataFrame(folder = folders))
````

```@raw html
</details>
```

| Folder |
|:--|
| 2026 ISP Model/2026 ISP Accelerated Transition |
| 2026 ISP Model/2026 ISP Slower Growth |
| 2026 ISP Model/2026 ISP Step Change |
| Core scenarios |
| Sensitivities |


## Reference-year inventory

The 2026 ISP source manifest lists every file of each released trace archive, so the inventory needs no extracted archive.
Reference year `5000` is the rolling composite that [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) describes.
DNSP, gas, hydro, load-subtractor, rooftop PV, and timeslice traces are published for it only.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inventory = ParseISPDocUtils.reference_year_inventory(ParseISP.ISP26_SOURCE_MANIFEST)
rename(inventory, ["Trace family", "Reference years", "Archives", "Files"])
````

```@raw html
</details>
```

| Trace family | Reference years | Archives | Files |
|:--|:--|--:|--:|
| DNSP | 5000 | 1 | 114 |
| Demand | 2011-2025, 5000 | 46 | 8685 |
| Gas | 5000 | 1 | 33 |
| Hydro | 5000 | 1 | 69 |
| Load subtractor | 5000 | 1 | 27 |
| Rooftop PV | 5000 | 1 | 57 |
| Solar availability | 2011-2025, 5000 | 16 | 3968 |
| Timeslice | 5000 | 1 | 1 |
| Wind availability | 2011-2025, 5000 | 16 | 3296 |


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
            "NSW_CNSW_RefYear_2017_STEP_CHANGE_POE10_OPSO_MODELLING_PVLITE.csv",
        ),
        wind_path = nothing,
    ),
    (
        family = "Operational demand",
        archive = "Synthetic (RefYear5000)",
        path = joinpath(
            download_root,
            "2026 ISP Model",
            "2026 ISP Accelerated Transition",
            "Traces",
            "demand",
            "CNSW_RefYear_5000_ACCELERATED_TRANSITION_POE10_OPSO_MODELLING_PVLITE.csv",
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
    (
        family = "Solar/wind availability",
        archive = "Synthetic (RefYear5000)",
        path = joinpath(
            download_root,
            "Traces",
            "2026 ISP Solar traces",
            "solar",
            "Adelaide_Desal_FFP_RefYear5000.csv",
        ),
        wind_path = joinpath(
            download_root,
            "Traces",
            "2026 ISP Wind traces",
            "wind",
            "ARWF1_RefYear5000.csv",
        ),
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
| Operational demand | Historical weather (RefYear2017) | 2025-07-01 |
| Operational demand | Synthetic (RefYear5000) | 2026-07-01 |
| Solar/wind availability | Historical weather (RefYear2017) | 2022-07-01 |
| Solar/wind availability | Synthetic (RefYear5000) | 2026-07-01 |


The `RefYear2017` demand archive starts in 2025 and the `RefYear2017` solar and wind archive starts in 2022.
The token names the weather year, not the first date of the file, and the synthetic archive starts in the first year of the schedule.
