```@meta
EditURL = "../../../../literate/isp2024/validation/source_files.jl"
```

# 2024 ISP: Source files

The 2024 ISP sources include workbooks, scenario models, and trace archives that cover different reference years.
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
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

SOURCE_ROWS = DataFrame(ParseISPDocUtils.source_spec_rows(2024))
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


## Reference-year inventory

The inventory comes from the 2024 ISP release manifest, so it can be read without extracting the trace archives.
AEMO publishes hydro and load-subtractor traces for the rolling reference trace `4006` only.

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

The table gives the earliest date in the `Year`, `Month`, and `Day` columns of two reference-year 2017 files, CNSW Step Change POE10 demand and `Adelaide_Desal_FFP` solar.
The sampled wind file, `ARWF1`, starts on the same date as the sampled solar file.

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


A historical reference year identifies the weather used in the trace. The dates in the file give the period it covers.
For `4006`, ParseISP combines historical traces of demand, rooftop PV, utility-scale solar, and wind in a rolling sequence that starts on 1 July 2024.

## Demand trace coverage

AEMO's demand trace archives contain `OPSO_MODELLING`, `OPSO_MODELLING_PVLITE`, and `PV_TOT` for each subregion.
ParseISP stores each archive as one Parquet file and records the first and last date of each CSV after checking that the dates run without gaps.
The table counts the historical reference-year demand CSVs in the release manifest, excluding the model archive's `RefYear_4006` files, and uses the recorded dates to give the span of the traces.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
traces_root = joinpath(download_root, "Traces")
DEMAND_TRACE =
    r"^demand_([A-Z]+)_[^/]+/[A-Z]+_RefYear_(\d{4})_([A-Z_]+?)_POE(\d+)_([A-Z_]+)\.csv$"
manifest_files = [
    file for entry in ParseISP.ISP24_SOURCE_MANIFEST if
    entry isa ParseISP.ArchiveSourceManifestEntry for file in entry.files
]

archive_metadata = Dict{String,Dict{String,Any}}()
function recorded_dates(archive)
    get!(archive_metadata, archive) do
        trace = Parquet2.Dataset(
            joinpath(traces_root, archive * ".parquet");
            load_initial = false,
        )
        metadata = Parquet2.metadata(trace)
        close(trace)
        return metadata
    end
end

function demand_trace(file)
    subregion, reference_year, scenario, poe, component = match(DEMAND_TRACE, file).captures
    metadata = recorded_dates(dirname(file))
    return (
        traces = "Subregional",
        component,
        area = subregion,
        scenario,
        poe = parse(Int, poe),
        reference_year = parse(Int, reference_year),
        first_date = Date(metadata["file:"*basename(file)]),
        last_date = Date(metadata["file_end:"*basename(file)]),
    )
end

demand_traces = DataFrame([
    demand_trace(file) for file in manifest_files if occursin(DEMAND_TRACE, file)
])
coverage = combine(
    groupby(demand_traces, :traces),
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
)
coverage.days = Dates.value.(coverage.last_date .- coverage.first_date) .+ 1
coverage.combinations =
    coverage.components .* coverage.areas .* coverage.scenarios .* length.(coverage.poes) .*
    coverage.reference_year_count
coverage.financial_years = year.(coverage.last_date) .- year.(coverage.first_date)
permutedims(coverage, :traces, "")
````

```@raw html
</details>
```

|  | Subregional |
|:--|:--|
| components | 3 |
| areas | 12 |
| scenarios | 3 |
| poes | [10, 50] |
| reference_years | 2011–2023 |
| reference_year_count | 13 |
| files | 2808 |
| first_date | 2023-07-01 |
| last_date | 2054-06-30 |
| days | 11323 |
| combinations | 2808 |
| financial_years | 31 |



Every combination of component, subregion, scenario, POE, and reference year has one file.
The traces run from 1 July 2023 to 30 June 2054, so they cover the schedule period of the 2024 ISP, 1 July 2024 to 30 June 2052.
AEMO publishes no regional demand traces in the 2024 ISP, and no POE90 traces.
