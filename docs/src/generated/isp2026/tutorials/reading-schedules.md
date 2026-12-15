```@meta
EditURL = "../../../../literate/isp2026/tutorials/reading_schedules.jl"
```

# 2026 ISP: Reading schedules

Most ParseISP schedules are step schedules.
Each row gives a value and the date it takes effect, and that value holds until the next row for the same asset and scenario.
Nothing is interpolated between rows.

## What this needs

| File | Role |
|---|---|
| `Line.csv` | Static line identity and default limits `fwcap` and `rvcap` (MW) |
| `Line_fwcap_sched.csv` | Forward transfer limit from each date (MW) |
| `Line_rvcap_sched.csv` | Reverse transfer limit from each date (MW) |
| `Line_n_tl_sched.csv` | Parallel lines crossing the flow-path boundary from each date |
| `Line_n_cir_sched.csv` | Parallel circuits on those lines from each date |
| `Generator.csv` | Static generator identity, shared by every schedule year |
| `Generator_n_sched.csv` | Installed unit count from each date |

A build writes one schedule folder per requested year, such as `schedule-2035`, under the development path and reference trace, for example `ODP/ref2017/`.
The static tables sit at the dataset root. `ParseISP.read_table(dir, name)` reads either CSV or Arrow outputs into a `DataFrame` from the table stem.

````julia
using DataFrames
using Dates
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
reftrace_tag = "ref2017"
development_path = "ODP"

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with build_ISP26_datasets.",
)

schedule_table(year, table) = ParseISP.read_table(
    joinpath(dataset_root, development_path, reftrace_tag, "schedule-$(year)"),
    table,
)

line_static = ParseISP.read_table(dataset_root, "Line")
generator_static = ParseISP.read_table(dataset_root, "Generator")
````

## Filling a step schedule onto a time grid

A step schedule stores only the dates on which a value changes, and a model often needs one value for every time step.
`ParseISP.filterSortTimeseriesData` builds that series by holding each value until the next row for the same asset.

Every step schedule, such as `Generator_pmax_sched.csv`, `Line_fwcap_sched.csv`, or `ESS_emax_sched.csv`, has the columns `id`, an asset identifier, `scenario`, `date`, and `value`.
The identifier column is named for the asset type, for example `id_gen`, `id_lin`, or `id_ess`.
The small schedule below uses `id_asset` for two assets in scenario 2, and its last row belongs to scenario 1.

````julia
toy_schedule = DataFrame(
    id = [1, 2, 3, 4, 5, 6, 7],
    id_asset = [1, 1, 1, 2, 2, 1, 1],
    scenario = [2, 2, 2, 2, 2, 2, 1],
    date = DateTime.([
        "2029-07-01T00:00",
        "2030-01-01T00:00",
        "2030-01-01T03:00",
        "2029-10-01T00:00",
        "2030-01-01T02:00",
        "2030-01-01T05:00",
        "2030-01-01T01:00",
    ]),
    value = [999.0, 100.0, 80.0, 60.0, 40.0, 90.0, 0.0],
)
toy_schedule
````

| id | id_asset | scenario | date | value |
|--:|--:|--:|:--|--:|
| 1 | 1 | 2 | 2029-07-01T00:00:00 | 999.0 |
| 2 | 1 | 2 | 2030-01-01T00:00:00 | 100.0 |
| 3 | 1 | 2 | 2030-01-01T03:00:00 | 80.0 |
| 4 | 2 | 2 | 2029-10-01T00:00:00 | 60.0 |
| 5 | 2 | 2 | 2030-01-01T02:00:00 | 40.0 |
| 6 | 1 | 2 | 2030-01-01T05:00:00 | 90.0 |
| 7 | 1 | 1 | 2030-01-01T01:00:00 | 0.0 |


The static table gives each asset a default value, like the `pmax` column of `Generator.csv` or the `fwcap` column of `Line.csv`.

````julia
toy_static = DataFrame(id_asset = [1, 2], default = [120.0, 70.0])
toy_static
````

| id_asset | default |
|--:|--:|
| 1 | 120.0 |
| 2 | 70.0 |


The call takes the schedule, the step, the first and last time on the grid, the static table and its column, the scenario, the identifier column, and the identifiers to keep.
The step is a named tuple of a `Dates` period type `T` and a length `L`, so `(T = Minute, L = 30)` gives a 30-minute grid.

````julia
start_dt = DateTime(2030, 1, 1, 0, 0)
end_dt = DateTime(2030, 1, 1, 6, 0)

filled = ParseISP.filterSortTimeseriesData(
    toy_schedule,
    (T = Minute, L = 30),
    start_dt,
    end_dt,
    toy_static,
    "default",
    2,
    "id_asset",
    [1, 2],
)
filled
````

| date | 1 | 2 |
|:--|--:|--:|
| 2030-01-01T00:00:00 | 100.0 | 60.0 |
| 2030-01-01T00:30:00 | 100.0 | 60.0 |
| 2030-01-01T01:00:00 | 100.0 | 60.0 |
| 2030-01-01T01:30:00 | 100.0 | 60.0 |
| 2030-01-01T02:00:00 | 100.0 | 40.0 |
| 2030-01-01T02:30:00 | 100.0 | 40.0 |
| 2030-01-01T03:00:00 | 80.0 | 40.0 |
| 2030-01-01T03:30:00 | 80.0 | 40.0 |
| 2030-01-01T04:00:00 | 80.0 | 40.0 |
| 2030-01-01T04:30:00 | 80.0 | 40.0 |
| 2030-01-01T05:00:00 | 90.0 | 40.0 |
| 2030-01-01T05:30:00 | 90.0 | 40.0 |
| 2030-01-01T06:00:00 | 90.0 | 40.0 |


The result has a `date` column and one column per asset, named by its identifier.
The value changes at the row's own time, with no ramp.
Asset 1 reads 100 until 03:00, 80 until 05:00, and 90 after that.
The scenario 1 row at 01:00 does not appear.


### The value at the first time step

The value at `start_dt` comes from the latest row at or before `start_dt` for each asset.
Asset 1 has a row at exactly 00:00 on 1 January 2030, so its first value is 100, and the older 999 row is never used.
Asset 2 has no row at 00:00, so its first value is 60 from its October 2029 row, held until the 02:00 row.


When an asset has no row at or before `start_dt`, the first value comes from the static table.
A grid that starts in May 2029 has no earlier row for either asset, so both start at their static values.

````julia
early = ParseISP.filterSortTimeseriesData(
    toy_schedule,
    (T = Month, L = 1),
    DateTime(2029, 5, 1),
    DateTime(2029, 12, 1),
    toy_static,
    "default",
    2,
    "id_asset",
    [1, 2],
)
early
````

| date | 1 | 2 |
|:--|--:|--:|
| 2029-05-01T00:00:00 | 120.0 | 70.0 |
| 2029-06-01T00:00:00 | 120.0 | 70.0 |
| 2029-07-01T00:00:00 | 999.0 | 70.0 |
| 2029-08-01T00:00:00 | 999.0 | 70.0 |
| 2029-09-01T00:00:00 | 999.0 | 70.0 |
| 2029-10-01T00:00:00 | 999.0 | 60.0 |
| 2029-11-01T00:00:00 | 999.0 | 60.0 |
| 2029-12-01T00:00:00 | 999.0 | 60.0 |


Without a static table, the same call fails because asset 1 has no first value.

````julia
no_static_error = try
    ParseISP.filterSortTimeseriesData(
        toy_schedule,
        (T = Month, L = 1),
        DateTime(2029, 5, 1),
        DateTime(2029, 12, 1),
        DataFrame(),
        "",
        2,
        "id_asset",
        [1],
    )
    nothing
catch err
    sprint(showerror, err)
end
println(no_static_error)
````

````
No static/initial value found for id_asset 1. The required start date might be before the first available time-series data point.

````

### Rows must fall on the grid

Every row between `start_dt` and `end_dt` must fall on a grid time.
A row at 02:15 does not fit a 30-minute grid, and the call fails.

````julia
offgrid = vcat(
    toy_schedule,
    DataFrame(
        id = 8,
        id_asset = 1,
        scenario = 2,
        date = DateTime(2030, 1, 1, 2, 15),
        value = 70.0,
    ),
)
offgrid_error = try
    ParseISP.filterSortTimeseriesData(
        offgrid,
        (T = Minute, L = 30),
        start_dt,
        end_dt,
        toy_static,
        "default",
        2,
        "id_asset",
        [1],
    )
    nothing
catch err
    sprint(showerror, err)
end
println(offgrid_error)
````

````
Could not find date 2030-01-01T02:15:00 within the selected range of Dates.DateTime("2030-01-01T00:00:00"):Dates.Minute(30):Dates.DateTime("2030-01-01T06:00:00"). Check the schedule timestamps against the requested grid.

````

### Assets with no schedule rows

An asset with no schedule row at or before `end_dt` has nothing scheduled in the window, so the result has no column for it, even when the static table has a row.
Read a missing column as 0.

````julia
toy_static_3 = vcat(toy_static, DataFrame(id_asset = 3, default = 50.0))
three = ParseISP.filterSortTimeseriesData(
    toy_schedule,
    (T = Minute, L = 30),
    start_dt,
    end_dt,
    toy_static_3,
    "default",
    2,
    "id_asset",
    [1, 2, 3],
)
names(three)
````

````
3-element Vector{String}:
 "date"
 "1"
 "2"
````

## Line transfer limits

Line transfer limits change often within a year, so they show step schedules clearly.
The forward direction of a line runs from its `id_bus_from` to its `id_bus_to`, and the reverse direction runs the other way.
Terranora links northern New South Wales (NNSW) with southern Queensland (SQ), so its forward direction carries power into Queensland.
This section reads the 2035 schedule in Step Change.

````julia
STEP_CHANGE = 2
LINE_YEAR = 2035

terranora = only(filter(:name => ==("NNSW-SQ (Terranora)"), line_static))
select(DataFrame(terranora), [:id_lin, :name, :id_bus_from, :id_bus_to, :fwcap, :rvcap])
````

| id_lin | name | id_bus_from | id_bus_to | fwcap | rvcap |
|--:|:--|--:|--:|--:|--:|
| 5 | NNSW-SQ (Terranora) | 5 | 4 | 50.0 | 200.0 |


The static `fwcap` and `rvcap` are the winter limits, and the schedules give the limit that applies on each date.

````julia
function line_steps(year, id)
    fw = filter(
        r -> r.id_lin == id && r.scenario == STEP_CHANGE,
        schedule_table(year, "Line_fwcap_sched"),
    )
    rv = filter(
        r -> r.id_lin == id && r.scenario == STEP_CHANGE,
        schedule_table(year, "Line_rvcap_sched"),
    )
    steps = outerjoin(
        select(fw, :date, :value => :fwcap),
        select(rv, :date, :value => :rvcap);
        on = :date,
    )
    return sort!(steps, :date)
end

terranora_steps = line_steps(LINE_YEAR, terranora.id_lin)
terranora_steps
````

| date | fwcap | rvcap |
|:--|--:|--:|
| 2035-01-01T00:00:00 | 0.0 | 150.0 |
| 2035-01-02T00:00:00 | 50.0 | 150.0 |
| 2035-01-11T00:00:00 | 50.0 | 130.0 |
| 2035-01-12T00:00:00 | 0.0 | 150.0 |
| 2035-01-13T00:00:00 | 50.0 | 150.0 |
| 2035-01-14T00:00:00 | 0.0 | 150.0 |
| 2035-01-15T00:00:00 | 50.0 | 150.0 |
| 2035-01-18T00:00:00 | 0.0 | 150.0 |
| 2035-01-19T00:00:00 | 50.0 | 150.0 |
| 2035-01-30T00:00:00 | 50.0 | 130.0 |
| 2035-02-01T00:00:00 | 50.0 | 150.0 |
| 2035-02-05T00:00:00 | 50.0 | 130.0 |
| 2035-02-06T00:00:00 | 50.0 | 150.0 |
| 2035-02-10T00:00:00 | 50.0 | 130.0 |
| 2035-02-11T00:00:00 | 0.0 | 130.0 |
| 2035-02-12T00:00:00 | 0.0 | 150.0 |
| 2035-02-13T00:00:00 | 50.0 | 150.0 |
| 2035-04-01T00:00:00 | 50.0 | 200.0 |
| 2035-11-01T00:00:00 | 50.0 | 150.0 |
| 2035-11-05T00:00:00 | 0.0 | 150.0 |
| 2035-11-06T00:00:00 | 50.0 | 150.0 |
| 2035-11-13T00:00:00 | 0.0 | 150.0 |
| 2035-11-14T00:00:00 | 50.0 | 150.0 |
| 2035-12-21T00:00:00 | 0.0 | 150.0 |
| 2035-12-22T00:00:00 | 50.0 | 150.0 |


Read each row as "from this date on".
The first row, dated 1 January, is the state at the start of the file's window, not an event on that day.

- From 1 April to 31 October both limits sit at their winter values.
- In summer the reverse limit drops to 150 MW, and to 130 MW on a few single days.
- On a few other days the forward limit drops to 0 MW.

These changes follow the ISP timeslice trace, which marks each region as winter, typical summer, or hot day on each date.
Each direction follows the state of the region it flows into.
The forward limit follows Queensland, and IASR gives Terranora no forward capability on a Queensland hot day.
The reverse limit follows New South Wales and drops to its hot-day value on NSW hot days.
The [Network section of the preprocessing workflow](../../../editions/isp2026-preprocessing.md#Network) gives the source of these limits.

Some rows repeat the previous value for one direction, because both schedules share the same dates and a change in either direction adds a row to both files.

### Hourly values

A model that needs a limit for every hour expands both schedules onto an hourly grid.

````julia
year_start = DateTime(LINE_YEAR, 1, 1)
year_end = DateTime(LINE_YEAR, 12, 31, 23)

function hourly_limit(table, column, id)
    hourly = ParseISP.filterSortTimeseriesData(
        schedule_table(LINE_YEAR, table),
        (T = Hour, L = 1),
        year_start,
        year_end,
        line_static,
        column,
        STEP_CHANGE,
        "id_lin",
        [id],
    )
    return hourly[!, string(id)]
end

hours = collect(year_start:Hour(1):year_end)
fw_hourly = hourly_limit("Line_fwcap_sched", "fwcap", terranora.id_lin)
rv_hourly = hourly_limit("Line_rvcap_sched", "rvcap", terranora.id_lin)
````

The hours on either side of one step show the value switching at midnight.

````julia
step_date = DateTime(LINE_YEAR, 3, 11)
at = findfirst(==(step_date), hours)
DataFrame(
    date = hours[(at-2):(at+1)],
    fwcap = fw_hourly[(at-2):(at+1)],
    rvcap = rv_hourly[(at-2):(at+1)],
)
````

| date | fwcap | rvcap |
|:--|--:|--:|
| 2035-03-10T22:00:00 | 50.0 | 150.0 |
| 2035-03-10T23:00:00 | 50.0 | 150.0 |
| 2035-03-11T00:00:00 | 50.0 | 150.0 |
| 2035-03-11T01:00:00 | 50.0 | 150.0 |


````julia
fig = plot(
    hours,
    [fw_hourly rv_hourly];
    label = ["fwcap (into SQ)" "rvcap (into NNSW)"],
    linetype = :steppost,
    linewidth = 1.2,
    color = [:steelblue :darkorange],
    legend = :outerright,
    size = (900, 320),
    margin = 5Plots.mm,
)
xlabel!(fig, "Date")
ylabel!(fig, "MW")
title!(fig, "Terranora hourly transfer limits, $(LINE_YEAR), Step Change")
fig
````

![](reading-schedules-fig-1.png)

### A step from a network upgrade

Each upgrade option is its own `Line` row with a limit of 0 MW until the Core outlook builds it.
SNSW-CNSW Option 5 is built in Step Change during 2030.

````julia
option = only(filter(:name => ==("SNSW-CNSW Option 5"), line_static))
select(DataFrame(option), [:id_lin, :name, :fwcap, :rvcap])
````

| id_lin | name | fwcap | rvcap |
|--:|:--|--:|--:|
| 52 | SNSW-CNSW Option 5 | 450.0 | 450.0 |


````julia
line_steps(2030, option.id_lin)
````

| date | fwcap | rvcap |
|:--|--:|--:|
| 2030-01-01T00:00:00 | 0.0 | 0.0 |
| 2030-12-01T00:00:00 | 450.0 | 450.0 |


Both limits are 0 MW at the start of 2030 and step up on 1 December 2030. The Core outlook commissions the option in the 2030–31 financial year, and the PLEXOS model gives the day within that year.
The static `fwcap` and `rvcap` of the option row are its full ratings, and the schedule sets when those ratings apply.

### Corridor totals

A flow path is carried by every `Line` row between its two buses, which is its flow-path row and one row for each upgrade option.
Two bus pairs carry two flow-path rows each, NNSW-SQ with NNSW-SQ (Terranora) and CNSW-SNW-NTH with CNSW-SNW-STH.
The transfer limit of a flow path on a date is the sum of the limits of its rows.
`n_tl` and `n_cir` count the parallel lines and circuits that cross the flow-path boundary, and they add up the same way.
NNSW-SQ (Terranora) is a separate line, so its counts add to those of NNSW-SQ.
CNSW-SNW-NTH and CNSW-SNW-STH are two limits on the same lines, so each carries the full counts and those lines are counted once.
`Line_n_tl_sched.csv` and `Line_n_cir_sched.csv` give each row's counts from each date, and an option counts no lines until it is built.

The function below fills the four schedules of every row on a corridor onto a daily grid, sums them, and keeps the days on which a total changes.

````julia
function corridor_rows(flow_path)
    base = only(filter(:name => ==(flow_path), line_static))
    return filter(
        row -> (row.id_bus_from, row.id_bus_to) == (base.id_bus_from, base.id_bus_to),
        line_static,
    )
end

function corridor_totals(year, rows)
    grid_start = DateTime(year, 1, 1)
    grid_end = DateTime(year, 12, 31)
    totals = DataFrame(date = collect(grid_start:Day(1):grid_end))
    for field in ("fwcap", "rvcap", "n_tl", "n_cir")
        daily = ParseISP.filterSortTimeseriesData(
            schedule_table(year, "Line_$(field)_sched"),
            (T = Day, L = 1),
            grid_start,
            grid_end,
            line_static,
            field,
            STEP_CHANGE,
            "id_lin",
            rows.id_lin,
        )
        totals[!, field] =
            sum(eachcol(daily[!, intersect(string.(rows.id_lin), names(daily))]))
    end
    changed = [
        true;
        [Tuple(totals[i, 2:end]) != Tuple(totals[i-1, 2:end]) for i = 2:nrow(totals)]
    ]
    return totals[changed, :]
end

corridor_columns = [:id_lin, :name, :fwcap, :rvcap, :n_tl, :n_cir]
````

#### An upgrade that adds no line

SNSW-CNSW Option 5 builds a switching station where the three HumeLink lines meet.
It raises both limits by 450 MW and adds no line across the boundary, so its `n_tl` and `n_cir` are 0.

````julia
snsw_cnsw = corridor_rows("SNSW-CNSW")
select(snsw_cnsw, corridor_columns)
````

| id_lin | name | fwcap | rvcap | n_tl | n_cir |
|--:|:--|--:|--:|--:|--:|
| 9 | SNSW-CNSW | 2950.0 | 2590.0 | 5 | 6 |
| 49 | SNSW-CNSW Option 2 | 2000.0 | 2000.0 | 1 | 1 |
| 50 | SNSW-CNSW Option 3 | 6000.0 | 6000.0 | 1 | 2 |
| 51 | SNSW-CNSW Option 4 | 3000.0 | 3000.0 | 1 | 1 |
| 52 | SNSW-CNSW Option 5 | 450.0 | 450.0 | 0 | 0 |


````julia
snsw_cnsw_totals = corridor_totals(2030, snsw_cnsw)
snsw_cnsw_totals
````

| date | fwcap | rvcap | n_tl | n_cir |
|:--|--:|--:|--:|--:|
| 2030-01-01T00:00:00 | 5150.0 | 4520.0 | 7 | 8 |
| 2030-04-01T00:00:00 | 5400.0 | 4790.0 | 7 | 8 |
| 2030-07-01T00:00:00 | 5150.0 | 4790.0 | 7 | 8 |
| 2030-11-01T00:00:00 | 4900.0 | 4520.0 | 7 | 8 |
| 2030-12-01T00:00:00 | 5350.0 | 4970.0 | 7 | 8 |


The flow-path row counts the lines the IASR network table lists, without the committed HumeLink project.
Its schedules add HumeLink's two crossing 500 kV circuits, Maragle-Bannaby and Gugaa-Bannaby, so the corridor holds 7 lines and 8 circuits through 2030.
On 1 December 2030 both corridor limits rise by 450 MW, while the corridor keeps its lines and circuits.


#### An option that adds a line

Project Marinus Stage 1 is a committed HVDC link between Tasmania and Victoria, scheduled for 1 December 2030.
It runs beside Basslink, and an HVDC link counts as one line with one circuit.

````julia
tas_sev = corridor_rows("TAS-SEV")
marinus = only(filter(:name => startswith("TAS-SEV Option 1"), tas_sev))
select(tas_sev, corridor_columns)
````

| id_lin | name | fwcap | rvcap | n_tl | n_cir |
|--:|:--|--:|--:|--:|--:|
| 14 | TAS-SEV | 594.0 | 478.0 | 1 | 1 |
| 54 | TAS-SEV Option 1 (Project Marinus Stage 1) | 750.0 | 750.0 | 1 | 1 |
| 55 | TAS-SEV Option 2 (Project Marinus Stage 2) | 750.0 | 750.0 | 1 | 1 |
| 56 | TAS-SEV Option 2A (Project Marinus Stage 2A) | 750.0 | 750.0 | 1 | 1 |


````julia
tas_sev_totals = corridor_totals(2030, tas_sev)
tas_sev_totals
````

| date | fwcap | rvcap | n_tl | n_cir |
|:--|--:|--:|--:|--:|
| 2030-01-01T00:00:00 | 594.0 | 478.0 | 1 | 1 |
| 2030-12-01T00:00:00 | 1344.0 | 1228.0 | 2 | 2 |


On 1 December 2030 both limits rise by 750 MW, and the corridor goes from one line with one circuit to two lines with two circuits.


#### An option that replaces lines

CQ-NQ Option 4 builds a double-circuit Broadsound-Nebo line and removes the single-circuit Bouldercombe-Nebo and Broadsound-Nebo lines.
It replaces two crossing lines with one, so its `n_tl` is -1 and its `n_cir` is 0.

````julia
cq_nq = corridor_rows("CQ-NQ")
cq_nq_option_4 = only(filter(:name => ==("CQ-NQ Option 4"), cq_nq))
select(cq_nq, corridor_columns)
````

| id_lin | name | fwcap | rvcap | n_tl | n_cir |
|--:|:--|--:|--:|--:|--:|
| 1 | CQ-NQ | 1400.0 | 800.0 | 4 | 6 |
| 19 | CQ-NQ Option 3 | 350.0 | 500.0 | 0 | 0 |
| 20 | CQ-NQ Option 4 | 500.0 | 1000.0 | -1 | 0 |


````julia
cq_nq_totals = corridor_totals(2042, cq_nq)
cq_nq_totals
````

| date | fwcap | rvcap | n_tl | n_cir |
|:--|--:|--:|--:|--:|
| 2042-01-01T00:00:00 | 1550.0 | 1300.0 | 4 | 6 |
| 2042-04-01T00:00:00 | 1750.0 | 1300.0 | 4 | 6 |
| 2042-07-01T00:00:00 | 2250.0 | 2300.0 | 3 | 6 |
| 2042-11-01T00:00:00 | 2050.0 | 2300.0 | 3 | 6 |


On 1 July 2042 the forward limit rises by 500 MW and the reverse limit by 1000 MW, and the corridor goes from four lines to three while keeping six circuits.


## One schedule year on its own

Each schedule folder, together with the static tables, holds the full state of every asset in its year.
No earlier folder is needed, because the first row of each asset carries the value in force at the start of the window.
This section reads `Generator_n_sched` in Slower Growth.

````julia
SLOWER_GROWTH = 1

featured_names = ("Mt Piper", "Loy Yang A Power Station", "Eraring")
featured = filter(:name => in(featured_names), generator_static)
select(featured, [:id_gen, :name, :alias, :capacity])
````

| id_gen | name | alias | capacity |
|--:|:--|:--|--:|
| 415 | Mt Piper | MP1 | 730.0 |
| 416 | Mt Piper | MP2 | 700.0 |
| 1083 | Eraring | ER01;ER02;ER03;ER04 | 720.0 |
| 423 | Loy Yang A Power Station | LYA1 | 560.0 |
| 424 | Loy Yang A Power Station | LYA2 | 530.0 |
| 425 | Loy Yang A Power Station | LYA3 | 560.0 |
| 426 | Loy Yang A Power Station | LYA4 | 560.0 |


````julia
mt_piper_ids = filter(:name => ==("Mt Piper"), generator_static).id_gen
loy_yang_a4_id = only(filter(:alias => ==("LYA4"), generator_static).id_gen)
loy_yang_a123_ids = filter(
    row -> row.name == "Loy Yang A Power Station" && row.alias != "LYA4",
    generator_static,
).id_gen
eraring_ids = filter(:name => ==("Eraring"), generator_static).id_gen

unit_counts(year, ids) = filter(
    row -> row.id_gen in ids && row.scenario == SLOWER_GROWTH,
    schedule_table(year, "Generator_n_sched"),
)
````

Only `schedule-2040` is opened for the next four tables.

````julia
unit_counts(2040, mt_piper_ids)
````

| id | id_gen | scenario | date | value |
|--:|--:|--:|:--|--:|
| 76 | 415 | 1 | 2040-01-01T00:00:00 | 1 |
| 77 | 415 | 1 | 2040-07-01T00:00:00 | 0 |
| 78 | 416 | 1 | 2040-01-01T00:00:00 | 1 |
| 79 | 416 | 1 | 2040-07-01T00:00:00 | 0 |


Both Mt Piper units are online at the start of 2040 and drop to zero on 1 July 2040, so the mid-year retirement is inside this one file.

````julia
unit_counts(2040, [loy_yang_a4_id])
````

| id | id_gen | scenario | date | value |
|--:|--:|--:|:--|--:|
| 39 | 426 | 1 | 2040-01-01T00:00:00 | 0 |


````julia
unit_counts(2040, loy_yang_a123_ids)
````

| id | id_gen | scenario | date | value |
|--:|--:|--:|:--|--:|
| 36 | 423 | 1 | 2040-01-01T00:00:00 | 0 |
| 37 | 424 | 1 | 2040-01-01T00:00:00 | 0 |
| 38 | 425 | 1 | 2040-01-01T00:00:00 | 0 |


````julia
unit_counts(2040, eraring_ids)
````

| id | id_gen | scenario | date | value |
|--:|--:|--:|:--|--:|
| 543 | 1083 | 1 | 2040-01-01T00:00:00 | 0 |


Loy Yang A units 1 to 4 and Eraring each have one row with zero units, because they retired before 2040.
The 2040 file needs no retirement event to show this.
`schedule-2035`, read on its own, shows Loy Yang A unit 4 retiring within that year.

````julia
unit_counts(2035, [loy_yang_a4_id])
````

| id | id_gen | scenario | date | value |
|--:|--:|--:|:--|--:|
| 39 | 426 | 1 | 2035-01-01T00:00:00 | 1 |
| 40 | 426 | 1 | 2035-07-01T00:00:00 | 0 |


## What to remember

- A schedule row is a value from a date, held until the next row for the same asset and scenario.
- The first row of each schedule file is the state at the start of that file's window, so one schedule year can be read without the others.
- `ParseISP.filterSortTimeseriesData` expands a step schedule onto a time grid, takes the first value from the static table when no earlier row exists, and leaves out assets with no rows.
- Line limits change with the timeslice state of the receiving region and with network upgrades.
- A flow path's limit, lines, and circuits on a date are the sums over its `Line` rows, the flow-path row plus each option built, except that CNSW-SNW-NTH and CNSW-SNW-STH share one set of lines.
- [Capacity, unit count, and seasonal pmax](capacity-unit-count-and-seasonal-pmax.md) combines two step schedules into one generator limit.
