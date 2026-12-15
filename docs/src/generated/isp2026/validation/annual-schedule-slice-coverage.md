```@meta
EditURL = "../../../../literate/isp2026/validation/annual_schedule_slice_coverage.jl"
```

# 2026 ISP: Annual schedule slice, coverage across asset classes

[2026 ISP: Reading schedules](../tutorials/reading-schedules.md#One-schedule-year-on-its-own) explains why one schedule year stands on its own.
This page confirms the same holds for every other asset class, against a
real build, using one real identity per class. It is intentionally terse:
read the Generator tutorial for the explained version of the rule.

Two different table shapes carry it. A step-state table (installed count,
a capability trajectory, hydro inflow) is seeded at the window start and
then carries the source rows inside the window: a change for event tables,
every native source interval for hydro inflow. A dense table
(demand, weather-driven availability) is a full time series
covering every hour of the requested year on its own, with no seeding
concept at all. Each class below is checked against the shape it actually
has, not assumed from its name.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")


reftrace_tag = "ref2017"
DEVELOPMENT_PATH = "ODP"
YEAR = 2040

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_ISP26_datasets.",
)

schedule_table(year, table) = ParseISP.read_table(
    joinpath(dataset_root, DEVELOPMENT_PATH, reftrace_tag, "schedule-$(year)"),
    table,
)

static_tables = Dict(
    table => ParseISP.read_table(dataset_root, table) for
    table in ("Generator", "ESS", "Line", "DER", "Demand")
)

# Resolve each identity's id from the static tables, so the checks follow the dataset.
function id_of(table, column, value)
    static = static_tables[table]
    return only(static[static[!, column] .== value, 1])
end

````

```@raw html
</details>
```

## Step-state classes

Each identity below is checked against `schedule-2040` alone: it must
carry at least one row (the window-start state), and every row it does
carry must fall inside the requested year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
step_results = DataFrame(
    class = String[],
    identity = String[],
    table = String[],
    rows = Int[],
    values = String[],
)

function check_step!(results, class, label, table_name, id_col, id_value, scenario = 1)
    identity = "$(label) ($(id_col)=$(id_value))"
    table = schedule_table(YEAR, table_name)
    rows = filter(row -> row[id_col] == id_value && row.scenario == scenario, table)
    nrow(rows) >= 1 || error(
        "$class ($identity): expected at least one row in $table_name for $(YEAR), found none.",
    )
    all(row -> year(DateTime(row.date)) in (YEAR, YEAR + 1), eachrow(rows)) || error(
        "$class ($identity): a row in $table_name fell outside the $(YEAR) schedule window.",
    )
    push!(
        results,
        (
            class,
            identity,
            table_name,
            nrow(rows),
            join(round.(Float64.(rows.value); digits = 2), ", "),
        ),
    )
    return rows
end

check_step!(
    step_results,
    "ESS battery",
    "Liddell BESS",
    "ESS_n_sched",
    :id_ess,
    id_of("ESS", :name, "Liddell BESS"),
)
check_step!(
    step_results,
    "ESS PHES",
    "Shoalhaven",
    "ESS_n_sched",
    :id_ess,
    id_of("ESS", :name, "Shoalhaven"),
)
check_step!(
    step_results,
    "ESS VPP/CER",
    "VPP_CER_CNSW",
    "ESS_emax_sched",
    :id_ess,
    id_of("ESS", :name, "VPP_CER_CNSW"),
)
check_step!(
    step_results,
    "Line",
    "CQ-NQ",
    "Line_fwcap_sched",
    :id_lin,
    id_of("Line", :name, "CQ-NQ"),
)
check_step!(
    step_results,
    "DER",
    "DEM_SQ_DSP_BAND1",
    "DER_pred_sched",
    :id_der,
    id_of("DER", :name, "DEM_SQ_DSP_BAND1"),
)

check_step!(
    step_results,
    "Hydro Generator",
    "Guthega unit 1",
    "Generator_inflow_sched",
    :id_gen,
    id_of("Generator", :alias, "GUTHEGA1"),
)
check_step!(
    step_results,
    "Hydro ESS",
    "Snowy 2.0 unit 1",
    "ESS_inflow_sched",
    :id_ess,
    id_of("ESS", :alias, "SNO2PH01"),
)

step_results
````

```@raw html
</details>
```

| class | identity | table | rows | values |
|:--|:--|:--|--:|:--|
| ESS battery | Liddell BESS (id_ess=74) | ESS_n_sched | 1 | 1.0 |
| ESS PHES | Shoalhaven (id_ess=155) | ESS_n_sched | 1 | 1.0 |
| ESS VPP/CER | VPP_CER_CNSW (id_ess=289) | ESS_emax_sched | 2 | 217.72, 255.46 |
| Line | CQ-NQ (id_lin=1) | Line_fwcap_sched | 3 | 1200.0, 1400.0, 1200.0 |
| DER | DEM_SQ_DSP_BAND1 (id_der=1) | DER_pred_sched | 3 | 33.0, 33.37, 32.38 |
| Hydro Generator | Guthega unit 1 (id_gen=292) | Generator_inflow_sched | 12 | 5.9, 1.76, 2.11, 7.28, 4.01, 2.71, 29.16, 9.25, 24.29, 32.4, 17.99, 8.45 |
| Hydro ESS | Snowy 2.0 unit 1 (id_ess=156) | ESS_inflow_sched | 12 | 9.7, 0.7, 0.54, 0.6, 0.62, 0.88, 14.43, 7.59, 8.38, 10.97, 8.32, 13.14 |


`ESS VPP/CER` carries no `ESS_n_sched` row at all -- it is an aggregate
capability trajectory, not a discrete unit count, so its step-state
contract runs through `ESS_emax_sched` instead. That is a real property of
this asset class, not a gap: checked here rather than assumed.

## Dense time-series classes

Each identity below must cover the requested year as a full time series on
its own. The step is read from the series itself, since a build writes
either 30-minute (the default) or hourly rows: 2040 is a leap year, so a
30-minute series has 17568 rows and an hourly series has 8784.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
dense_results = DataFrame(
    class = String[],
    identity = String[],
    table = String[],
    step_minutes = Int[],
    rows = Int[],
)

function check_dense!(results, class, label, table_name, id_col, id_value, scenario = 1)
    identity = "$(label) ($(id_col)=$(id_value))"
    table = schedule_table(YEAR, table_name)
    rows = filter(row -> row[id_col] == id_value && row.scenario == scenario, table)
    step = Dates.value(Minute(DateTime(rows.date[2]) - DateTime(rows.date[1])))
    step in (30, 60) || error(
        "$class ($identity): expected a 30- or 60-minute step in $table_name, found $step.",
    )
    expected_rows = Dates.daysinyear(YEAR) * 24 * 60 ÷ step
    nrow(rows) == expected_rows || error(
        "$class ($identity): expected $expected_rows $step-minute rows in $table_name " *
        "for $(YEAR), found $(nrow(rows)).",
    )
    push!(results, (class, identity, table_name, step, nrow(rows)))
    return rows
end

check_dense!(
    dense_results,
    "VRE Generator",
    "LSPV_CNSW utility solar",
    "Generator_pmax_sched",
    :id_gen,
    id_of("Generator", :name, "LSPV_CNSW"),
)
check_dense!(
    dense_results,
    "Demand",
    "DEM_CNSW",
    "Demand_load_poe10_sched",
    :id_dem,
    id_of("Demand", :name, "DEM_CNSW"),
)
dense_results
````

```@raw html
</details>
```

| class | identity | table | step_minutes | rows |
|:--|:--|:--|--:|--:|
| VRE Generator | LSPV_CNSW utility solar (id_gen=1110) | Generator_pmax_sched | 30 | 17568 |
| Demand | DEM_CNSW (id_dem=6) | Demand_load_poe10_sched | 30 | 17568 |


## Result

Every asset class above resolves correctly from `schedule-2040` alone,
using its own real shape -- step-state or dense -- with no reference to
any other requested year anywhere in this page.
