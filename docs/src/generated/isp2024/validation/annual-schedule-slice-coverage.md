```@meta
EditURL = "../../../../literate/isp2024/validation/annual_schedule_slice_coverage.jl"
```

# 2024 ISP: Annual schedule slice, coverage across asset classes

[2024 ISP: Reading schedules](../tutorials/reading-schedules.md#One-schedule-year-on-its-own) explains why one schedule year stands on its own.
This page confirms the same holds for every asset class here, against a
real build, using one real identity per class. It is intentionally terse:
read the 2026 ISP tutorial for the explained version of the rule.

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
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")


reftrace_tag = "ref4006"
DEVELOPMENT_PATH = "ODP"
YEAR = 2040

isdir(dataset_root) || error(
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_ISP24_datasets.",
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
    "Generator",
    "Bayswater (BW01)",
    "Generator_n_sched",
    :id_gen,
    id_of("Generator", :alias, "BW01"),
)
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
    "Borumba",
    "ESS_n_sched",
    :id_ess,
    id_of("ESS", :name, "Borumba"),
)
check_step!(
    step_results,
    "ESS VPP/CER",
    "VPP_CER_NQ",
    "ESS_emax_sched",
    :id_ess,
    id_of("ESS", :name, "VPP_CER_NQ"),
)
check_step!(
    step_results,
    "Line",
    "QNI North",
    "Line_fwcap_sched",
    :id_lin,
    id_of("Line", :alias, "QNI North"),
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
    "Barron Gorge",
    "Generator_inflow_sched",
    :id_gen,
    id_of("Generator", :name, "Barron Gorge"),
)
check_step!(
    step_results,
    "Hydro ESS",
    "Tumut 3",
    "ESS_inflow_sched",
    :id_ess,
    id_of("ESS", :name, "Tumut 3"),
)

step_results
````

```@raw html
</details>
```

| class | identity | table | rows | values |
|:--|:--|:--|--:|:--|
| Generator | Bayswater (BW01) (id_gen=1) | Generator_n_sched | 1 | 0.0 |
| ESS battery | Liddell BESS (id_ess=16) | ESS_n_sched | 1 | 1.0 |
| ESS PHES | Borumba (id_ess=63) | ESS_n_sched | 1 | 1.0 |
| ESS VPP/CER | VPP_CER_NQ (id_ess=227) | ESS_emax_sched | 2 | 147.47, 175.65 |
| Line | QNI North (id_lin=4) | Line_fwcap_sched | 17 | 745.0, 745.0, 745.0, 685.0, 745.0, 745.0, 745.0, 685.0, 745.0, 745.0, 745.0, 745.0, 745.0, 745.0, 745.0, 685.0, 745.0 |
| DER | DEM_SQ_DSP_BAND1 (id_der=1) | DER_pred_sched | 3 | 26.51, 26.82, 26.43 |
| Hydro Generator | Barron Gorge (id_gen=201) | Generator_inflow_sched | 2 | 4.61, 5.34 |
| Hydro ESS | Tumut 3 (id_ess=66) | ESS_inflow_sched | 12 | 16.11, 17.1, 4.83, 16.4, 21.16, 37.8, 41.05, 24.61, 26.57, 28.33, 13.53, 19.93 |


`ESS VPP/CER` carries no `ESS_n_sched` row -- same aggregate-capability
shape as the 2026 ISP page's `ESS VPP/CER` class -- so it is checked
through `ESS_emax_sched` instead. That is a real property of this asset
class, not a gap.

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
    "RTPV_NQ rooftop solar",
    "Generator_pmax_sched",
    :id_gen,
    id_of("Generator", :name, "RTPV_NQ"),
)
check_dense!(
    dense_results,
    "Demand",
    "DEM_NQ",
    "Demand_load_poe10_sched",
    :id_dem,
    id_of("Demand", :name, "DEM_NQ"),
)
dense_results
````

```@raw html
</details>
```

| class | identity | table | step_minutes | rows |
|:--|:--|:--|--:|--:|
| VRE Generator | RTPV_NQ rooftop solar (id_gen=319) | Generator_pmax_sched | 30 | 17568 |
| Demand | DEM_NQ (id_dem=1) | Demand_load_poe10_sched | 30 | 17568 |


## Result

Every asset class above resolves correctly from `schedule-2040` alone,
using its own real shape -- step-state or dense -- with no reference to
any other requested year anywhere in this page.
