```@meta
EditURL = "../../../../literate/isp2026/tutorials/capacity_unit_count_and_seasonal_pmax.jl"
```

# 2026 ISP: Capacity, unit count, and seasonal pmax

A `Generator` row has two per-unit MW ratings and a unit count.
`capacity` is the installed rating of one unit, independent of weather or season.
`pmax` is the most one unit can produce at a given time, and it changes with the season for a thermal generator and every schedule interval for wind and solar.
For each interval, read `n`, `capacity`, and `pmax` from the scenario's [step schedules](reading-schedules.md). Use the static value for any field with no applicable entry.
With `n` units installed, the row represents `n × capacity` MW of installed power and `n × pmax` MW of available power. Its minimum stable output with all units running is `n × pmin`.
An `ESS` storage row has the same ratings, and its `pmax` also follows seasonal ratings.

## What this needs

| File | Role |
|---|---|
| `Generator.csv` | Static identity, per-unit `capacity`, `pmin`, and `pmax` (MW), and static unit count `n` |
| `Generator_n_sched.csv` | Installed unit count from each date |
| `Generator_capacity_sched.csv` | Per-unit installed rating from each date (MW) |
| `Generator_pmax_sched.csv` | Per-unit maximum output from each date or interval (MW) |
| `ESS.csv` | Static storage `capacity`, `pmax`, and `n` |
| `ESS_pmax_sched.csv` | Maximum discharging output from each date (MW) |

The examples read the 2035, 2041, and 2042 schedules in Step Change unless a table names another scenario.

````julia
using DataFrames
using Dates
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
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

SCENARIO = 2 # Step Change
SCENARIO_NAMES =
    Dict(1 => "Slower Growth", 2 => "Step Change", 3 => "Accelerated Transition")
YEAR = 2035

generator_static = ParseISP.read_table(dataset_root, "Generator")
n_sched = schedule_table(YEAR, "Generator_n_sched")
capacity_sched = schedule_table(YEAR, "Generator_capacity_sched")
pmax_sched = schedule_table(YEAR, "Generator_pmax_sched")

function steps_for(sched, id)
    rows = filter(row -> row.id_gen == id && row.scenario == SCENARIO, sched)
    return sort!(select(rows, :date, :value), :date)
end

function scenario_steps(sched, id)
    rows = filter(:id_gen => ==(id), sched)
    rows.scenario_name = [SCENARIO_NAMES[s] for s in rows.scenario]
    return sort!(select(rows, :scenario, :scenario_name, :date, :value), [:scenario, :date])
end
````

The schedule interval is read from the dense wind and solar rows: 30 minutes in a default (`tstep = 30`) build, or 60 minutes in an hourly one.

````julia
STEP = Minute(minimum(diff(sort!(unique(DateTime.(pmax_sched.date))))))
year_start = DateTime(YEAR, 1, 1)
year_end = DateTime(YEAR + 1, 1, 1) - STEP
intervals = collect(year_start:STEP:year_end)
INTERVALS_IN_YEAR = Dates.daysinyear(YEAR) * 24 * 60 ÷ Dates.value(STEP)

function on_grid(table, column, id)
    expanded = ParseISP.filterSortTimeseriesData(
        table,
        (T = Minute, L = Dates.value(STEP)),
        year_start,
        year_end,
        generator_static,
        column,
        SCENARIO,
        "id_gen",
        [id],
    )
    return expanded[!, string(id)]
end
````

## Unit counts

### What does `n` count?

In ISP 2026, `investment` identifies New Entrants. For named generators, static `n` counts the units the IASR lists as existing, regardless of the simulation year.

````julia
sort!(combine(groupby(generator_static, [:n, :investment]), nrow => :rows), :n)
````

| n | investment | rows |
|--:|:--|--:|
| 0 | false | 6 |
| 0 | true | 79 |
| 1 | false | 220 |
| 2 | false | 12 |
| 3 | false | 8 |
| 4 | false | 6 |
| 5 | false | 1 |
| 6 | false | 1 |
| 12 | false | 1 |


- By default (`generator_grouping = :identical`), identical thermal units at one station share a row. Eraring has `n = 4` and alias `ER01;ER02;ER03;ER04`. Mt Piper has separate rows with `n = 1` and distinct aliases.
- Committed, anticipated, and additional units such as those at `Hunter Power Station` have static `n = 0`. `Generator_n_sched` adds the units at commissioning.
- Each utility-scale solar (`LSPV_*`), wind (`WIND_*`), or rooftop PV (`RTPV_*`) row represents a subregional aggregate with `n = 1`. The solar example below uses `LSPV_NQ`.
- A thermal New Entrant row (`investment = true`) represents identical units in one subregion. Its static `n` is 0 and its static `pmax` is the nameplate power of one unit.

`Generator_n_sched` gives the number of thermal units built under the Core outlook. Until the first unit enters service, `n × pmax = 0` MW.
[Existing, committed, anticipated, and New Entrant assets](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets) lists `n` and `investment` for each type of row.

````julia
select(
    filter(:name => in(("Mt Piper", "MEL OCGT Small")), generator_static),
    [:id_gen, :name, :alias, :tech, :investment, :pmin, :pmax, :n],
)
````

| id_gen | name | alias | tech | investment | pmin | pmax | n |
|--:|:--|:--|:--|:--|--:|--:|--:|
| 415 | Mt Piper | MP1 | Steam Sub Critical | false | 150.0 | 730.0 | 1 |
| 416 | Mt Piper | MP2 | Steam Sub Critical | false | 150.0 | 710.0 | 1 |
| 891 | MEL OCGT Small | MEL OCGT Small | OCGT | true | 16.85 | 33.7 | 0 |


### A block of new units

ParseISP turns the Core outlook's added flexible-gas MW in each sub-region into whole units.
It fills large OCGT units of 265 MW first, then covers the remainder with small OCGT units of 33.7 MW, rounding half a unit or more up.
The unit counts of the small OCGT block in the Melbourne (MEL) sub-region in 2035 read as follows.

````julia
mel_small = only(filter(:name => ==("MEL OCGT Small"), generator_static))

mel_n = scenario_steps(n_sched, mel_small.id_gen)
rename(mel_n, :value => :n)
````

| scenario | scenario_name | date | n |
|--:|:--|:--|--:|
| 1 | Slower Growth | 2035-01-01T00:00:00 | 0 |
| 2 | Step Change | 2035-01-01T00:00:00 | 6 |
| 2 | Step Change | 2035-07-01T00:00:00 | 12 |
| 3 | Accelerated Transition | 2035-01-01T00:00:00 | 11 |


Each row holds from its date until the next row for the same scenario.
The 1 January rows are the count carried into 2035, not units built on that day.
In Step Change the block already has 6 units at the start of 2035.
The 1 July row is a real change, with 6 more units commissioned at the start of the 2035–36 financial year.

The unit count is a whole number of units.
An increase means units are built, and a decrease means units retire.

````julia
function step_series(steps)
    x = vcat(DateTime.(steps.date), year_end)
    y = vcat(steps.value, last(steps.value))
    return x, y
end

fig_n = plot(;
    legend = :outerright,
    size = (900, 320),
    margin = 5Plots.mm,
    xlabel = "Date",
    ylabel = "Installed units (n)",
    title = "MEL OCGT Small unit count, $(YEAR)",
)
for group in groupby(mel_n, :scenario)
    x, y = step_series(group)
    plot!(
        fig_n,
        x,
        y;
        linetype = :steppost,
        linewidth = 2,
        label = first(group.scenario_name),
    )
end
fig_n
````

![](capacity-unit-count-and-seasonal-pmax-fig-1.png)

### From unit count to MW

The block's limits come from multiplying the scheduled count by the per-unit values.

````julia
mel_pmax = scenario_steps(pmax_sched, mel_small.id_gen)
rename(mel_pmax, :value => :pmax)
````

| scenario | scenario_name | date | pmax |
|--:|:--|:--|--:|
| 1 | Slower Growth | 2035-01-01T00:00:00 | 0.0 |
| 2 | Step Change | 2035-01-01T00:00:00 | 32.7564 |
| 2 | Step Change | 2035-01-17T00:00:00 | 31.8263 |
| 2 | Step Change | 2035-01-18T00:00:00 | 32.7564 |
| 2 | Step Change | 2035-01-23T00:00:00 | 31.8263 |
| 2 | Step Change | 2035-01-24T00:00:00 | 32.7564 |
| 2 | Step Change | 2035-04-01T00:00:00 | 33.673 |
| 2 | Step Change | 2035-11-01T00:00:00 | 32.7564 |
| 2 | Step Change | 2035-12-13T00:00:00 | 31.8263 |
| 2 | Step Change | 2035-12-14T00:00:00 | 32.7564 |
| 2 | Step Change | 2035-12-25T00:00:00 | 31.8263 |
| 2 | Step Change | 2035-12-26T00:00:00 | 32.7564 |
| 2 | Step Change | 2035-12-28T00:00:00 | 31.8263 |
| 2 | Step Change | 2035-12-29T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-01-01T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-01-17T00:00:00 | 31.8263 |
| 3 | Accelerated Transition | 2035-01-18T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-01-23T00:00:00 | 31.8263 |
| 3 | Accelerated Transition | 2035-01-24T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-04-01T00:00:00 | 33.673 |
| 3 | Accelerated Transition | 2035-11-01T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-12-13T00:00:00 | 31.8263 |
| 3 | Accelerated Transition | 2035-12-14T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-12-25T00:00:00 | 31.8263 |
| 3 | Accelerated Transition | 2035-12-26T00:00:00 | 32.7564 |
| 3 | Accelerated Transition | 2035-12-28T00:00:00 | 31.8263 |
| 3 | Accelerated Transition | 2035-12-29T00:00:00 | 32.7564 |


Whenever at least one unit is built, the per-unit `pmax` follows the IASR seasonal ratings for a small OCGT: 31.83 MW on hot days, 32.76 MW on typical summer days, and 33.67 MW in winter, against the 33.7 MW nameplate.
In Slower Growth no unit is built in 2035, and the per-unit `pmax` is 0 MW.

````julia
mel_limits = transform(
    rename(mel_n, :value => :n),
    :n => (n -> n .* mel_small.pmin) => :total_pmin_MW,
    :n => (n -> n .* mel_small.pmax) => :total_pmax_MW,
)
mel_limits
````

| scenario | scenario_name | date | n | total_pmin_MW | total_pmax_MW |
|--:|:--|:--|--:|--:|--:|
| 1 | Slower Growth | 2035-01-01T00:00:00 | 0 | 0.0 | 0.0 |
| 2 | Step Change | 2035-01-01T00:00:00 | 6 | 101.1 | 202.2 |
| 2 | Step Change | 2035-07-01T00:00:00 | 12 | 202.2 | 404.4 |
| 3 | Accelerated Transition | 2035-01-01T00:00:00 | 11 | 185.35 | 370.7 |


In Step Change the block can produce up to 202.2 MW from 1 January and up to 404.4 MW from 1 July 2035.

### When n and pmax both change

Mt Piper's two units have different nameplate capacities, so each has its own row with static `n = 1`.
The schedule below follows unit 1 (`MP1`).
Its `pmax` also changes during the year, because the 2026 ISP rates it lower in summer than in winter.

````julia
mp1 = only(filter(:alias => ==("MP1"), generator_static))
mp1_n = steps_for(n_sched, mp1.id_gen)
rename(mp1_n, :value => :n)
````

| date | n |
|:--|--:|
| 2035-01-01T00:00:00 | 1 |
| 2035-07-01T00:00:00 | 0 |


````julia
mp1_pmax = steps_for(pmax_sched, mp1.id_gen)
rename(mp1_pmax, :value => :pmax)
````

| date | pmax |
|:--|--:|
| 2035-01-01T00:00:00 | 710.0 |
| 2035-01-11T00:00:00 | 705.0 |
| 2035-01-12T00:00:00 | 710.0 |
| 2035-01-30T00:00:00 | 705.0 |
| 2035-02-01T00:00:00 | 710.0 |
| 2035-02-05T00:00:00 | 705.0 |
| 2035-02-06T00:00:00 | 710.0 |
| 2035-02-10T00:00:00 | 705.0 |
| 2035-02-12T00:00:00 | 710.0 |
| 2035-04-01T00:00:00 | 730.0 |
| 2035-07-01T00:00:00 | 0.0 |


The unit retires on 1 July 2035 in Step Change.
From that date, `Generator_n_sched` gives 0 units and `Generator_pmax_sched` gives 0 MW. The static row still has `n = 1`.
Before that date the limit follows the seasonal `pmax`.
To get the limit for each schedule interval, expand both schedules onto the same grid and multiply them.

````julia
mp1_limit = on_grid(n_sched, "n", mp1.id_gen) .* on_grid(pmax_sched, "pmax", mp1.id_gen)

fig_mp1 = plot(
    intervals,
    mp1_limit;
    linetype = :steppost,
    linewidth = 1.5,
    color = :steelblue,
    label = "n × pmax",
    legend = :outerright,
    size = (900, 320),
    margin = 5Plots.mm,
    ylims = (0, 1.1 * mp1.pmax),
    xlabel = "Date",
    ylabel = "MW",
    title = "Mt Piper unit 1 limit, $(YEAR), Step Change",
)
fig_mp1
````

![](capacity-unit-count-and-seasonal-pmax-fig-2.png)

## Capacity and seasonal pmax

### A thermal generator

Tallawarra is a combined-cycle gas generator in New South Wales with an IASR nameplate `capacity` of 420 MW.
Its static `pmax` is 456 MW, the highest rating for FY2026-27 (Winter 2026).
`Generator_pmax_sched` carries its other seasonal ratings.

````julia
tallawarra = only(filter(:alias => ==("TALWA1"), generator_static))
select(DataFrame(tallawarra), [:id_gen, :name, :alias, :tech, :capacity, :pmax, :n])
````

| id_gen | name | alias | tech | capacity | pmax | n |
|--:|:--|:--|:--|--:|--:|--:|
| 5 | Tallawarra | TALWA1 | CCGT | 420.0 | 456.0 | 1 |


````julia
rename(steps_for(capacity_sched, tallawarra.id_gen), :value => :capacity)
````

| date | capacity |
|:--|--:|
| 2035-01-01T00:00:00 | 420.0 |


`capacity` holds at 420 MW for the whole year.

````julia
rename(steps_for(pmax_sched, tallawarra.id_gen), :value => :pmax)
````

| date | pmax |
|:--|--:|
| 2035-01-01T00:00:00 | 440.0 |
| 2035-01-11T00:00:00 | 435.0 |
| 2035-01-12T00:00:00 | 440.0 |
| 2035-01-30T00:00:00 | 435.0 |
| 2035-02-01T00:00:00 | 440.0 |
| 2035-02-05T00:00:00 | 435.0 |
| 2035-02-06T00:00:00 | 440.0 |
| 2035-02-10T00:00:00 | 435.0 |
| 2035-02-12T00:00:00 | 440.0 |
| 2035-04-01T00:00:00 | 456.0 |
| 2035-11-01T00:00:00 | 440.0 |


`pmax` follows the IASR seasonal ratings.
On each date it takes the rating for the timeslice state of the generator's region: winter from 1 April to 31 October, typical summer outside it, and a lower hot-day rating on single hot days.
All three ratings exceed Tallawarra's 420 MW nameplate.
The [2026 ISP seasonal ratings](../reference/sources/inputs_and_assumptions/seasonal-ratings.md) page reads these ratings from the IASR workbook.

Scheduled `pmax` gives the available power per unit for resource adequacy studies and the output limit for dispatch.
Use `capacity` to count installed MW.

````julia
tallawarra_capacity = on_grid(capacity_sched, "capacity", tallawarra.id_gen)
tallawarra_pmax = on_grid(pmax_sched, "pmax", tallawarra.id_gen)

fig_thermal = plot(
    intervals,
    [tallawarra_capacity tallawarra_pmax];
    label = ["capacity" "pmax"],
    linetype = :steppost,
    linewidth = 1.5,
    color = [:gray40 :steelblue],
    legend = :outerright,
    size = (900, 320),
    margin = 5Plots.mm,
    ylims = (400, 500),
    xlabel = "Date",
    ylabel = "MW",
    title = "Tallawarra capacity and pmax, $(YEAR), Step Change",
)
fig_thermal
````

![](capacity-unit-count-and-seasonal-pmax-fig-3.png)

### After the last published rating year

The IASR table rates each named generator for ten years.
Summer Peak and Summer Typical cover the financial years 2025-26 to 2034-35, and Winter covers the calendar years 2025 to 2034.
ParseISP holds the last published rating of each season until the generator retires, so `pmax` keeps changing with the season in later years.

Kogan Creek is a 760 MW coal generator in Queensland that retires on 1 July 2042.
The 2042 schedule shows its last year.

````julia
LATE_YEAR = 2042
late_pmax_sched = schedule_table(LATE_YEAR, "Generator_pmax_sched")
late_n_sched = schedule_table(LATE_YEAR, "Generator_n_sched")
kogan = only(filter(:alias => ==("KPP_1"), generator_static))
kogan_pmax = rename(steps_for(late_pmax_sched, kogan.id_gen), :value => :pmax)
kogan_n = rename(steps_for(late_n_sched, kogan.id_gen), :value => :n)
retirement = DateTime(LATE_YEAR, 7, 1)
kogan_pmax
````

| date | pmax |
|:--|--:|
| 2042-01-01T00:00:00 | 715.0 |
| 2042-01-02T00:00:00 | 730.0 |
| 2042-01-12T00:00:00 | 715.0 |
| 2042-01-13T00:00:00 | 730.0 |
| 2042-01-14T00:00:00 | 715.0 |
| 2042-01-15T00:00:00 | 730.0 |
| 2042-01-18T00:00:00 | 715.0 |
| 2042-01-19T00:00:00 | 730.0 |
| 2042-02-11T00:00:00 | 715.0 |
| 2042-02-13T00:00:00 | 730.0 |
| 2042-04-01T00:00:00 | 760.0 |
| 2042-07-01T00:00:00 | 0.0 |


````julia
kogan_n
````

| date | n |
|:--|--:|
| 2042-01-01T00:00:00 | 1 |
| 2042-07-01T00:00:00 | 0 |


Until 1 July 2042, Kogan Creek's `pmax` is 715 MW on hot days, 730 MW on typical summer days, and 760 MW in winter.
These are its 2034-35 Summer and 2034 Winter ratings from the IASR table.
On 1 July 2042 `n` steps to 0, and `pmax` steps to 0 MW with it.

### New-entrant thermal generators

The IASR table also rates each new-entrant technology as a percentage of nameplate for Summer Peak, Summer Typical, and Winter, with no year columns.
ParseISP multiplies a candidate's unit size by these percentages.
The result follows the same regional Timeslice dates as the named generators.

`CQ OCGT Large` is a 265 MW large open-cycle gas turbine candidate in central Queensland.
The IASR rates a large OCGT at 86.38% of nameplate in Summer Peak, 92.22% in Summer Typical, and 98.52% in Winter.

````julia
ocgt = only(filter(:name => ==("CQ OCGT Large"), generator_static))
ocgt_pmax = rename(steps_for(pmax_sched, ocgt.id_gen), :value => :pmax)
ocgt_ratings = sort!(combine(groupby(ocgt_pmax, :pmax), nrow => :steps), :pmax)
ocgt_ratings.share_of_capacity = round.(ocgt_ratings.pmax ./ ocgt.capacity; digits = 4)
ocgt_ratings
````

| pmax | steps | share_of_capacity |
|--:|--:|--:|
| 228.907 | 8 | 0.8638 |
| 244.383 | 9 | 0.9222 |
| 261.078 | 1 | 0.9852 |


Each unit of `CQ OCGT Large` can produce about 228.9 MW on hot days, 244.4 MW on typical summer days, and 261.1 MW in winter, while `capacity` stays at the 265 MW nameplate.
The IASR rates wind, solar, and electrolyser technologies at 100% in every season.
Wind and solar take their seasonal changes from their weather traces instead.

## Utility-scale solar

`LSPV_NQ` is the row for all utility-scale solar in the northern Queensland (NQ) sub-region.
It has `n = 1`, so its `capacity` and `pmax` are totals for the sub-region.

````julia
lspv = only(filter(:name => ==("LSPV_NQ"), generator_static))
select(DataFrame(lspv), [:id_gen, :name, :tech, :capacity, :pmax, :n])
````

| id_gen | name | tech | capacity | pmax | n |
|--:|:--|:--|--:|--:|--:|
| 1087 | LSPV_NQ | Utility-scale solar | 1048.4 | 1048.4 | 1 |


The [Step Change Core outlook](../reference/source-data.md#Generation-and-storage-outlook) gives NQ's installed solar MW in `Capacity!A3:AC7737` under `CDP4 (ODP)`.
January starts partway through the financial year, so its schedule row takes the capacity from the previous July. The July row takes the new financial year's capacity.

````julia
steps = rename(steps_for(capacity_sched, lspv.id_gen), :value => :capacity)
spec = ParseISP.source_spec(:core_capacity_outlook, 2026)
book = ParseISP.source_path(
    download_root,
    spec;
    scenario = ParseISP.isp2026_scenario_label(SCENARIO),
)
outlook = ParseISP.select_isp2026_odp(
    dropmissing(ParseISP.read_xlsx_with_header(book, spec), :CDP),
)
solar = only(
    eachrow(
        filter(
            row ->
                isequal(row.Subregion, "NQ") &&
                isequal(row.Technology, "Utility-scale solar"),
            outlook,
        ),
    ),
)
function financial_year_label(date)
    start = ParseISP.financial_year_start_year(date)
    return "$(start)-$(lpad(string((start + 1) % 100), 2, '0'))"
end
financial_years = financial_year_label.(DateTime.(steps.date))
installed_mw = [solar[label] for label in financial_years]
DataFrame(
    "Schedule date" => steps.date,
    "Core financial year" => financial_years,
    "Installed capacity (MW)" => installed_mw,
)
````

| Schedule date | Core financial year | Installed capacity (MW) |
|:--|:--|--:|
| 2035-01-01T00:00:00 | 2034-35 | 2665.58 |
| 2035-07-01T00:00:00 | 2035-36 | 2671.9 |


The static `capacity` covers the existing solar farms.

`Generator_pmax_sched` has one row per schedule interval.
ParseISP scales the solar weather traces to the installed MW of that financial year, so the value follows the sun.

````julia
lspv_capacity = on_grid(capacity_sched, "capacity", lspv.id_gen)
lspv_pmax = on_grid(pmax_sched, "pmax", lspv.id_gen)

DataFrame(
    quantity = ["capacity", "pmax"],
    min_MW = [minimum(lspv_capacity), minimum(lspv_pmax)],
    max_MW = [maximum(lspv_capacity), maximum(lspv_pmax)],
)
````

| quantity | min_MW | max_MW |
|:--|--:|--:|
| capacity | 2665.58 | 2671.9 |
| pmax | 0.0 | 2668.36 |


`pmax` follows the solar resource and falls to 0 MW at night.

````julia
week = findall(t -> DateTime(YEAR, 1, 8) <= t < DateTime(YEAR, 1, 15), intervals)
fig_vre = plot(
    intervals[week],
    [lspv_capacity[week] lspv_pmax[week]];
    label = ["capacity" "pmax"],
    linetype = :steppost,
    linewidth = 1.5,
    color = [:gray40 :darkorange],
    legend = :outerright,
    size = (900, 320),
    margin = 5Plots.mm,
    xlabel = "Date",
    ylabel = "MW",
    title = "LSPV_NQ capacity and pmax, one week of $(YEAR), Step Change",
)
fig_vre
````

![](capacity-unit-count-and-seasonal-pmax-fig-4.png)

## Storage

Named storage follows the IASR seasonal ratings in the same way as a named thermal generator.
West Mokoan Solar Farm BESS is a battery in Victoria.
In its last rating year, the IASR rates it at 282.2 MW in Summer Peak, 295.7 MW in Summer Typical, and 298.7 MW in Winter.

````julia
ess_static = ParseISP.read_table(dataset_root, "ESS")

function ess_steps_for_year(year, id)
    sched = schedule_table(year, "ESS_pmax_sched")
    rows = filter(row -> row.id_ess == id && row.scenario == SCENARIO, sched)
    return rename(sort!(select(rows, :date, :value), :date), :value => :pmax)
end

ess_steps_for(id) = ess_steps_for_year(YEAR, id)

mokoan = only(filter(:name => ==("West Mokoan Solar Farm BESS"), ess_static))
select(DataFrame(mokoan), [:id_ess, :name, :tech, :capacity, :pmax, :n])
````

| id_ess | name | tech | capacity | pmax | n |
|--:|:--|:--|--:|--:|--:|
| 32 | West Mokoan Solar Farm BESS | BESS | 299.0 | 299.0 | 0 |


````julia
mokoan_pmax = ess_steps_for(mokoan.id_ess)
mokoan_pmax
````

| date | pmax |
|:--|--:|
| 2035-01-01T00:00:00 | 295.7 |
| 2035-01-17T00:00:00 | 282.2 |
| 2035-01-18T00:00:00 | 295.7 |
| 2035-01-23T00:00:00 | 282.2 |
| 2035-01-24T00:00:00 | 295.7 |
| 2035-04-01T00:00:00 | 298.7 |
| 2035-11-01T00:00:00 | 295.7 |
| 2035-12-13T00:00:00 | 282.2 |
| 2035-12-14T00:00:00 | 295.7 |
| 2035-12-25T00:00:00 | 282.2 |
| 2035-12-26T00:00:00 | 295.7 |
| 2035-12-28T00:00:00 | 282.2 |
| 2035-12-29T00:00:00 | 295.7 |


The battery's `pmax` is 298.7 MW from 1 April to 31 October, 295.7 MW on typical summer days, and 282.2 MW on hot days.
These are the last published ratings, 2034-35 for summer and 2034 for winter.
ParseISP keeps them for the winter of 2035 and for the summer that starts on 1 November 2035.

A seasonal rating can be well below the installed capacity.
The Victorian Big Battery has 300 MW installed, and the IASR rates it at 50 MW in both summer states and at 240 MW in winter.

````julia
vbb = only(filter(:name => ==("Victorian Big Battery"), ess_static))
vbb_pmax = ess_steps_for(vbb.id_ess)
vbb_pmax
````

| date | pmax |
|:--|--:|
| 2035-01-01T00:00:00 | 50.0 |
| 2035-04-01T00:00:00 | 240.0 |
| 2035-11-01T00:00:00 | 50.0 |


The 2024 ISP lists this battery among the batteries contracted for the System Integrity Protection Scheme (SIPS), which hold part of their capacity in reserve ([2024 ISP, p. 72](../../../../../data/ISP24/pisp-reports/2024-integrated-system-plan.pdf#page=72)).
The 2024 inputs workbook gives the Victorian SIPS as 250 MW of battery storage (note 8 in `Network Capability!B30`), which is the gap between the 300 MW installed capacity and the 50 MW summer rating.

The same note gives 31 March 2032 as the end of the Victorian SIPS agreement.
The 2026 IASR still rates the battery at 50 MW in every summer column up to 2034-35.
ParseISP holds that rating until the battery retires on 1 July 2041.

````julia
vbb_retirement = DateTime(2041, 7, 1)
vbb_late = ess_steps_for_year(2041, vbb.id_ess)
vbb_late
````

| date | pmax |
|:--|--:|
| 2041-01-01T00:00:00 | 50.0 |
| 2041-04-01T00:00:00 | 240.0 |
| 2041-07-01T00:00:00 | 0.0 |


New-entrant batteries use the technology percentages instead.
The IASR rates batteries at 100% of nameplate in both summer states and at 99.84% to 99.95% in winter, depending on the storage duration.
`CSA Battery - 4h` is the new four-hour battery stock in central South Australia.
Its winter `pmax` is 99.90% of its summer `pmax`.

````julia
csa_battery = only(filter(:name => ==("CSA Battery - 4h"), ess_static))
csa_pmax = ess_steps_for(csa_battery.id_ess)
csa_levels = sort(unique(csa_pmax.pmax))
csa_pmax
````

| date | pmax |
|:--|--:|
| 2035-01-01T00:00:00 | 506.385 |
| 2035-04-01T00:00:00 | 505.867 |
| 2035-11-01T00:00:00 | 506.385 |


The IASR rates pumped hydro at 100% in every season, so a new-entrant pumped hydro row has no seasonal steps.

## What to remember

- `capacity`, `pmin`, and `pmax` are per unit, and `n` counts whole units.
- The limit on a date is `n × pmax`, using the schedule value of each on that date.
- Thermal New Entrants have static `n = 0`. `Generator_n_sched` gives the number of installed units.
- New Entrant storage keeps `n = 1`, even before any capacity is built. Its power and energy schedules give the total MW and MWh.
- A thermal `pmax` changes with the season, and a wind or solar `pmax` changes every schedule interval.
- Seasonal ratings apply to new-entrant thermal candidates too, and they continue after the last IASR rating year until the generator retires.
- Storage `pmax` in `ESS_pmax_sched` follows the same seasonal states, from the named ratings or the technology percentages.
- [Rooftop PV in the Generator tables](rooftop-pv-generators.md) traces both rooftop PV schedules to their AEMO sources.
