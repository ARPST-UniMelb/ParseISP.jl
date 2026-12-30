```@meta
EditURL = "../../../../literate/isp2026/tutorials/capacity_unit_count_and_seasonal_pmax.jl"
```

# 2026 ISP: Capacity, unit count, and seasonal pmax

Three columns of a `Generator` row describe its size:

- `capacity` is the installed (nameplate) power of one unit, in MW. It does not depend on the weather or the season.
- `pmax` is the power that one unit can produce on a given date, in MW. It follows AEMO's seasonal ratings for thermal and hydro generators, and the weather traces for solar and wind.
- `n` is the number of installed units.

AEMO uses the nameplate for operating costs, and the ratings for dispatch:

> "The operation/dispatch generation limits for each power station are provided by the seasonal ratings, not the below nameplate capacities." (2026 inputs workbook, [`Maximum capacity!B4`](../reference/sources/inputs_and_assumptions/maximum-capacity.md))

The whole row therefore has `n × capacity` MW installed, and can produce up to `n × pmax` MW. With all its units running, it produces at least `n × pmin` MW.
The three values can change during a study, so take them from the scenario's [step schedules](reading-schedules.md), and use the static value only when a schedule has no row for the generator.

An `ESS` row has the same three columns, and the `pmax` of named and New Entrant storage also follows AEMO's seasonal ratings.
Coordinated customer storage (`VPP_CER_<subregion>`) has no seasonal ratings, so its `pmax` changes only with the financial year.
[Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md) gives the dates of each season, and the workbook column that ParseISP reads on each date.

## What this needs

| File | Role |
|---|---|
| `Generator.csv` | Static identity, per-unit `capacity`, `pmin`, and `pmax` (MW), and static unit count `n` |
| `Generator_n_sched.csv` | Installed unit count from each date |
| `Generator_capacity_sched.csv` | Per-unit installed rating from each date (MW) |
| `Generator_pmax_sched.csv` | Per-unit maximum output from each date or interval (MW) |
| `ESS.csv` | Static storage `capacity`, `pmax`, and `n` |
| `ESS_pmax_sched.csv` | Maximum discharging output from each date (MW) |
| `ESS_n_sched.csv` | Number of installed storage units from each date |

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
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP26()).",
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

The schedule interval is 30 minutes by default (`tstep = 30`), and 60 minutes in an hourly build.
The code reads it from the solar and wind generators, which have one row for each interval.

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

The static `n` of a named generator counts the units that AEMO lists as existing, and it is the same whichever years you build.
For the number of units on each date, use `Generator_n_sched`. Some generators, such as hydro, solar, and wind, have no rows in that schedule, so their static `n` applies on every date.
The table counts the rows of `Generator` by static `n`, and `investment` is `true` for New Entrants:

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


- **Several units at one station:** by default (`generator_grouping = :identical`), identical thermal units share one row. Eraring has `n = 4` and the alias `ER01;ER02;ER03;ER04`. The two units of Mt Piper have different capacities, so each has its own row with `n = 1` and its own alias.
- **Units that are not in service yet:** committed, anticipated, and additional units, such as those at `Hunter Power Station`, have a static `n` of 0. `Generator_n_sched` adds them on their commissioning dates.
- **Solar and wind:** each row of utility-scale solar (`LSPV_*`), wind (`WIND_*`), or rooftop PV (`RTPV_*`) is the total of one subregion, so its `n` is 1.
- **New Entrant thermal units:** each row contains the identical units of one technology in one subregion. Its static `n` is 0 and its static `pmax` is the nameplate power of one unit, so `n × pmax` is 0 MW until `Generator_n_sched` adds the first unit of the Core outlook.

[Existing, committed, anticipated, and New Entrant assets](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets) gives `n` and `investment` for each type of row.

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

AEMO's capacity outlook models can build a fraction of a gas turbine. AEMO then rounds the result to whole units for its later models, and counts a unit when at least half of it is built:

> "These continuous MW builds are then converted into discrete builds of standard turbine size for use in subsequent models through a simple rounding process." ([2025 ISP Methodology, p. 51](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=51))

The Core outlook gives the new capacity of each subregion in MW, so ParseISP also turns it into whole units.
Flexible gas has two unit sizes: large open-cycle gas turbines (OCGTs) of 265 MW, and small OCGTs of 33.7 MW.
Each year, ParseISP takes the MW that the units of earlier years do not cover. It first fills large units, and then covers the remainder with small units, rounding half a unit or more up.

In Step Change, the outlook builds 1,000.1 MW of new flexible gas in Melbourne (MEL) by FY2034–35.
ParseISP makes this 3 large units and 6 small units, or 997.2 MW.
The table gives the number of small units in 2035:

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


The rows on 1 January give the number of units at the start of 2035, and not units that are built on that day.
In Step Change, the block has 6 units at the start of 2035, and 6 more enter service on 1 July, at the start of FY2035–36.
The figure shows the number of units in each scenario:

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

The limits of the block are the scheduled number of units, multiplied by the MW of one unit.
The table gives the scheduled `pmax` of one small unit:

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


One small unit can produce 31.83 MW on hot days, 32.76 MW on typical summer days, and 33.67 MW in winter.
These are AEMO's seasonal ratings for a small OCGT, and all three are below its nameplate of 33.7 MW.
In Slower Growth, no unit is built in 2035, so the scheduled `pmax` is 0 MW.

The next table multiplies the number of units by the static `pmin` and `pmax` of one unit:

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


In Step Change the block can produce up to 202.2 MW from 1 January and up to 404.4 MW from 1 July 2035, before the seasonal ratings above reduce the per-unit `pmax`.
With the scheduled `pmax`, the limit is 196.5 MW on 1 January, a typical summer day, and 404.1 MW on 1 July, in winter.

### When n and pmax both change

Unit 1 of Mt Piper (`MP1`) retires on 1 July 2035 in Step Change, and AEMO rates it lower in summer than in winter.
Both its `n` and its `pmax` therefore change during 2035:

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


From 1 July 2035, both schedules give 0, but the static row keeps `n = 1` and a `pmax` of 730 MW.
A study that reads only the static table therefore counts 730 MW that has retired.
To get the limit in each interval, put both schedules on the same time grid and multiply them:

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

Tallawarra is a combined-cycle gas generator in New South Wales with a nameplate `capacity` of 420 MW.
AEMO rates it above this nameplate in every season, so a model that uses `capacity` as the limit gives it too little power.
Its static `pmax` is 456 MW, the highest of its ratings for FY2026–27 (winter 2026), and `Generator_pmax_sched` gives the rating on each date.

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


Tallawarra's capacity does not change in 2035, so `Generator_capacity_sched` has one row. `Generator_pmax_sched` has a row on each date when the rating changes:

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


AEMO gives three ratings for each named generator: Summer Peak, Summer Typical, and Winter.
The Summer Peak rating applies only on hot days:

> "Summer peak ratings are applied to 'hot days', which are defined as any day which exceeds the POE10 reference temperature in each region (varies by region but usually ~35-40 degrees), or one of the top five hottest days for that year if there aren't five days exceeding the reference temperature." (2026 inputs workbook, [`Seasonal ratings!B7`](../reference/sources/inputs_and_assumptions/seasonal-ratings.md))

`Generator_pmax_sched` follows the three ratings.
On each date it takes the rating for the timeslice state of the generator's region.
In New South Wales, the winter rating applies from 1 April to 31 October, the hot-day rating on hot days, and the typical summer rating on all other days.
The [2026 ISP seasonal ratings](../reference/sources/inputs_and_assumptions/seasonal-ratings.md) page shows the ratings in the workbook.

A resource adequacy study needs the scheduled `pmax` for the available power, and a dispatch model needs it for the output limit. `capacity` gives the installed MW.
The figure compares the two for Tallawarra in 2035:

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

AEMO's table gives ratings for ten years: the summers of FY2025–26 to FY2034–35, and the winters of 2025 to 2034.
For later years, AEMO gives a rule:

> "Seasonal ratings are continued beyond this point until retirement." (2026 inputs workbook, [`Seasonal ratings!B6`](../reference/sources/inputs_and_assumptions/seasonal-ratings.md))

ParseISP therefore repeats the last rating of each season until the generator retires.

Kogan Creek is a coal generator in Queensland with an installed capacity of 744 MW, and it retires on 1 July 2042.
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


Until it retires, Kogan Creek has a `pmax` of 715 MW on hot days, 730 MW on typical summer days, and 760 MW in winter, which are its last ratings in the table.
From 1 July 2042, `n` and `pmax` are both 0.

### New-entrant thermal generators

AEMO rates new units by technology, as a percentage of nameplate for each season, with the same percentages in every year.
ParseISP multiplies the unit size by the percentage of the season, on the same dates as for the named generators.

`CQ OCGT Large` is a New Entrant row for large open-cycle gas turbines (OCGTs) of 265 MW in central Queensland.
AEMO rates a large OCGT at 86.38% of nameplate in Summer Peak, 92.22% in Summer Typical, and 98.52% in Winter:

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


From top to bottom, the rows are hot days, typical summer days, and winter, and `steps` is the number of rows with that `pmax` in the schedule of 2035.
On a hot day, one unit of `CQ OCGT Large` can produce 228.9 MW, about 36 MW less than its nameplate of 265 MW.
AEMO rates new solar and wind farms at 100% of nameplate in every season, so their output changes with the season only through the weather traces.

## Utility-scale solar

`LSPV_NQ` is the row for all utility-scale solar in the northern Queensland (NQ) subregion.
It has `n = 1`, so its `capacity` and `pmax` are totals for the subregion.

````julia
lspv = only(filter(:name => ==("LSPV_NQ"), generator_static))
select(DataFrame(lspv), [:id_gen, :name, :tech, :capacity, :pmax, :n])
````

| id_gen | name | tech | capacity | pmax | n |
|--:|:--|:--|--:|--:|--:|
| 1087 | LSPV_NQ | Utility-scale solar | 1048.4 | 1048.4 | 1 |


The [Step Change Core outlook](../reference/source-data.md#Generation-and-storage-outlook) gives NQ's installed solar MW in `Capacity!A3:AC7737` under `CDP4 (ODP)`.
The outlook gives one value for each financial year, so the capacity can change on 1 July. The row on 1 January has the value of the financial year that started in the previous July:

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


The static `capacity` contains only the existing solar farms. A capacity factor therefore needs the scheduled `capacity` ([Capacity factors of solar and wind](../../../assumptions.md#Capacity-factors-of-solar-and-wind)).

For solar, `Generator_pmax_sched` has one row for each schedule interval.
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


The figure shows one week of January 2035:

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

Named storage follows AEMO's seasonal ratings, as named thermal generators do.
West Mokoan Solar Farm BESS is a battery in Victoria with an installed capacity of 299 MW.
AEMO lists it as anticipated, so its static `n` is 0, and `ESS_n_sched` gives 1 in 2035:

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


The battery can produce 282.2 MW on hot days, 295.7 MW on typical summer days, and 298.7 MW from 1 April to 31 October.
These are AEMO's last ratings, for the summer of FY2034–35 and the winter of 2034, and ParseISP repeats them from the winter of 2035.

A seasonal rating can be well below the installed capacity.
The Victorian Big Battery has 300 MW installed, and AEMO rates it at 50 MW in summer, on hot days and on typical days, and at 240 MW in winter:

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


In a system integrity protection scheme (SIPS), batteries hold some of their capacity in reserve "to inject power on short notice to help stabilise the lines" ([2024 ISP, p. 72](../../../../../data/ISP24/pisp-reports/2024-integrated-system-plan.pdf#page=72)).
This battery "is contracted to provide a SIPS service for the Vic-NSW interconnector" ([Aurecon 2024, p. 154](../../../../../data/ISP26/pisp-reports/aurecon-2024-energy-technology-cost-technical-parameter-review-report.pdf#page=154)).
AEMO gives the Victorian scheme "250 MW battery storage" and says that it raises the peak demand limit of the interconnector towards Victoria ([`Network capability!K18`](../reference/sources/inputs_and_assumptions/network-capability.md)).
The 300 MW installed less these 250 MW equals the summer rating of 50 MW.

The workbook gives 31 March 2032 as the end of the agreement, but the ratings do not change after that date.
AEMO's table gives 50 MW for every summer up to FY2034–35, and ParseISP repeats the last rating until the battery retires on 1 July 2041.
In summer, the schedules therefore give the battery 250 MW less than its installed capacity even after the agreement ends, as the 2041 schedule shows:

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


For New Entrant batteries, ParseISP uses AEMO's percentages by technology instead.
They are 100% of the installed MW in summer and 99.84% to 99.95% in winter, depending on the storage duration.
New Entrant batteries have no rows in `ESS_n_sched`, so their `n` is always the static value of 1.
`CSA Battery - 4h` contains all new four-hour batteries in central South Australia, and its `pmax` in winter is 99.90% of its `pmax` in summer:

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


AEMO rates pumped hydro at 100% in every season, so a new-entrant pumped hydro row has no seasonal steps.

## What to remember

- `capacity`, `pmin`, and `pmax` are per unit, and `n` counts whole units.
- The limit on a date is `n × pmax`, with the scheduled values of that date. A generator with no rows in `Generator_n_sched` uses its static `n`.
- Thermal New Entrants have static `n = 0`. `Generator_n_sched` gives the number of installed units.
- New Entrant storage keeps `n = 1`, even before any capacity is built. Its power and energy schedules give the total MW and MWh.
- A thermal `pmax` follows AEMO's seasonal ratings, which are the same in every season for some units, such as `Yarwun Cogen`.
- A wind or solar `pmax` follows the weather traces, with one value for each schedule interval.
- Seasonal ratings apply to new-entrant thermal candidates too, and they continue after the last year of AEMO's table until the generator retires.
- The `pmax` of storage in `ESS_pmax_sched` follows AEMO's seasonal ratings on the same dates as thermal generators. Named storage has its own ratings, New Entrant storage uses the percentages of its technology, and coordinated customer storage has no seasonal ratings.
- [Rooftop PV in the Generator tables](rooftop-pv-generators.md) traces both rooftop PV schedules to their AEMO sources.
