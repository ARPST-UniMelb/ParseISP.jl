```@meta
EditURL = "../../../../literate/isp2026/validation/source_files.jl"
```

# 2026 ISP: Source files

The 2026 ISP sources include workbooks, scenario models, and trace archives that cover different reference years.
The tables give the number of selected worksheets in each workbook, list the model folders, and show which reference years each trace family covers.
They also give the start dates of selected traces and the date range of the historical demand traces.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using XLSX
import Parquet2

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

The worksheet check covers the inputs and assumptions workbook and the EV workbook. The folder check covers the three scenario models and the Core outlook.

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


## Reference-year inventory

The inventory comes from the 2026 ISP release manifest, so it can be read without extracting the trace archives.
Reference year `5000` is the rolling composite that [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) describes.
DNSP, gas, hydro, load-subtractor, and timeslice traces are published for it only.
The `Rooftop PV` row counts the files of the model archive, which are also for `5000` only. The demand trace archives contain the rooftop PV traces (`PV_TOT`) of reference years 2011 to 2025.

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
| Hydro | 5000 | 1 | 14 |
| Load subtractor | 5000 | 1 | 27 |
| Regional demand components | 2003-2025 | 30 | 8970 |
| Rooftop PV | 5000 | 1 | 57 |
| Solar availability | 2011-2025, 5000 | 16 | 3968 |
| Timeslice | 5000 | 1 | 1 |
| Wind availability | 2011-2025, 5000 | 16 | 3296 |


## Trace start dates

The table gives the earliest date in the `Year`, `Month`, and `Day` columns of selected demand and solar files.
The CNSW demand examples use POE10 in Step Change for `RefYear2017` and in Accelerated Transition for `RefYear5000`.
For each of those reference years, the sampled `ARWF1` wind file starts on the same date as the `Adelaide_Desal_FFP` solar file.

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


The sample `RefYear2017` demand file starts in 2025, and the solar and wind files start in 2022.
A historical reference year identifies the weather used in the trace. The dates in the file give the period it covers.
The `RefYear5000` files in the table start in the first schedule year.

## Demand trace coverage

AEMO's regional demand archives contain 13 traces for each NEM region.
The subregional archives contain `OPSO_MODELLING`, `OPSO_MODELLING_PVLITE`, and `PV_TOT` for each subregion, and `PV_TOT` for each PV area within a subregion.
ParseISP's Parquet conversion stores each regional CSV as one Parquet file.
ParseISP stores each subregional archive as one Parquet file and records the first and last date of each CSV after checking that the dates run without gaps.
The table counts the historical reference-year demand CSVs in the release manifest, excluding the model archive's `RefYear_5000` files.
It uses the dates in the regional Parquet files and the recorded dates of the subregional CSVs to give the span of each trace family.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
traces_root = joinpath(download_root, "Traces")
REGIONAL_TRACE =
    r"^(NSW|QLD|VIC|SA|TAS)_RefYear_(\d{4})_([A-Z_]+?)_POE(\d+)_([A-Z_]+)\.csv$"
SUBREGIONAL_TRACE =
    r"^demand_([A-Z]+)_[^/]+/[A-Z]+_[A-Z]+_(?:(Area\d)_)?RefYear_(\d{4})_([A-Z_]+?)_POE(\d+)_([A-Z_]+)\.csv$"
manifest_files = [
    file for entry in ParseISP.ISP26_SOURCE_MANIFEST if
    entry isa ParseISP.ArchiveSourceManifestEntry for file in entry.files
]

function regional_trace(file, matched)
    region, reference_year, scenario, poe, component = matched.captures
    trace = Parquet2.Dataset(joinpath(traces_root, replace(file, ".csv" => ".parquet")))
    dates = Date.(
        Parquet2.load(trace, "Year"),
        Parquet2.load(trace, "Month"),
        Parquet2.load(trace, "Day"),
    )
    close(trace)
    return (
        traces = "Regional",
        component,
        area = region,
        scenario,
        poe = parse(Int, poe),
        reference_year = parse(Int, reference_year),
        first_date = minimum(dates),
        last_date = maximum(dates),
        days = length(unique(dates)),
    )
end

subregional_metadata = Dict{String,Dict{String,Any}}()
function recorded_dates(archive)
    get!(subregional_metadata, archive) do
        trace = Parquet2.Dataset(
            joinpath(traces_root, archive * ".parquet");
            load_initial = false,
        )
        metadata = Parquet2.metadata(trace)
        close(trace)
        return metadata
    end
end

function subregional_trace(file, matched)
    subregion, pv_area, reference_year, scenario, poe, component = matched.captures
    metadata = recorded_dates(dirname(file))
    first_date = Date(metadata["file:"*basename(file)])
    last_date = Date(metadata["file_end:"*basename(file)])
    return (
        traces = pv_area === nothing ? "Subregional" : "Subregional PV area",
        component,
        area = pv_area === nothing ? subregion : "$(subregion) $(pv_area)",
        scenario,
        poe = parse(Int, poe),
        reference_year = parse(Int, reference_year),
        first_date,
        last_date,
        days = Dates.value(last_date - first_date) + 1,
    )
end

demand_traces = DataFrame(
    vcat(
        [
            regional_trace(file, match(REGIONAL_TRACE, file)) for
            file in manifest_files if occursin(REGIONAL_TRACE, file)
        ],
        [
            subregional_trace(file, match(SUBREGIONAL_TRACE, file)) for
            file in manifest_files if occursin(SUBREGIONAL_TRACE, file)
        ],
    ),
)
coverage = combine(
    groupby(demand_traces, :traces; sort = true),
    :component => length ∘ unique => :components,
    :area => length ∘ unique => :areas,
    :scenario => length ∘ unique => :scenarios,
    :poe => (poes -> [sort(unique(poes))]) => :poes,
    :reference_year =>
        (years -> "$(minimum(years))–$(maximum(years))") => :reference_years,
    :reference_year => length ∘ unique => :reference_year_count,
    nrow => :files,
    :first_date => only ∘ unique => :first_date,
    :last_date => only ∘ unique => :last_date,
    :days => only ∘ unique => :days,
)
coverage.combinations =
    coverage.components .* coverage.areas .* coverage.scenarios .* length.(coverage.poes) .*
    coverage.reference_year_count
coverage.financial_years = year.(coverage.last_date) .- year.(coverage.first_date)
permutedims(coverage, :traces, "")
````

```@raw html
</details>
```

|  | Regional | Subregional | Subregional PV area |
|:--|:--|:--|:--|
| components | 13 | 3 | 1 |
| areas | 5 | 15 | 19 |
| scenarios | 3 | 3 | 3 |
| poes | [10, 50] | [10, 50, 90] | [10, 50, 90] |
| reference_years | 2003–2025 | 2011–2025 | 2011–2025 |
| reference_year_count | 23 | 15 | 15 |
| files | 8970 | 6075 | 2565 |
| first_date | 2025-07-01 | 2025-07-01 | 2025-07-01 |
| last_date | 2056-06-30 | 2056-06-30 | 2055-06-30 |
| days | 11323 | 11323 | 10957 |
| combinations | 8970 | 6075 | 2565 |
| financial_years | 31 | 31 | 30 |



Every combination of component, area, scenario, POE, and reference year has one file.
The regional and subregional traces run from 1 July 2025 to 30 June 2056, and the PV area traces end a year earlier.
AEMO publishes no regional POE90 trace, and the subregional reference years start in 2011 rather than 2003.
