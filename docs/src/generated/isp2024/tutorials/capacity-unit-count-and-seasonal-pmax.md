```@meta
EditURL = "../../../../literate/isp2024/tutorials/capacity_unit_count_and_seasonal_pmax.jl"
```

# 2024 ISP: Capacity, unit count, and seasonal pmax

Three columns of a `Generator` row describe its size:

- `capacity` is the installed (nameplate) power of one unit, in MW. It does not depend on the weather or the season.
- `pmax` is the power that one unit can produce on a given date, in MW. It follows AEMO's seasonal ratings for thermal and hydro generators, and the weather traces for solar and wind.
- `n` is the number of installed units.

AEMO uses the nameplate for operating costs, and the ratings for dispatch:

> "The operation/dispatch generation limits for each power station are provided by the seasonal ratings, not the below nameplate capacities." (2024 inputs workbook, [`Maximum capacity!B3`](../reference/sources/inputs_and_assumptions/maximum-capacity.md))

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

The examples read the 2035, 2042, and 2045 schedules in Step Change unless a table names another scenario.

````julia
using DataFrames
using Dates
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")
reftrace_tag = "ref4006"
development_path = "ODP"

isdir(dataset_root) || error(
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP24()).",
)

schedule_table(year, table) = ParseISP.read_table(
    joinpath(dataset_root, development_path, reftrace_tag, "schedule-$(year)"),
    table,
)

SCENARIO = 2 # Step Change
SCENARIO_NAMES =
    Dict(1 => "Progressive Change", 2 => "Step Change", 3 => "Green Energy Exports")
YEAR = 2035

generator_static = ParseISP.read_table(dataset_root, "Generator")
ess_static = ParseISP.read_table(dataset_root, "ESS")

function steps_for(year, table, id_column, id, value_name)
    sched = schedule_table(year, table)
    rows = filter(row -> row[id_column] == id && row.scenario == SCENARIO, sched)
    return rename(sort!(select(rows, :date, :value), :date), :value => value_name)
end

function scenario_steps(sched, id)
    rows = filter(:id_gen => ==(id), sched)
    rows.scenario_name = [SCENARIO_NAMES[s] for s in rows.scenario]
    return sort!(select(rows, :scenario, :scenario_name, :date, :value), [:scenario, :date])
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
| 0 | false | 4 |
| 0 | true | 14 |
| 1 | false | 110 |
| 2 | false | 24 |
| 3 | false | 8 |
| 4 | false | 10 |
| 5 | false | 2 |
| 6 | false | 4 |
| 8 | false | 3 |
| 10 | false | 1 |
| 12 | false | 2 |


- **Several units at one station:** identical existing units share one row. `n` counts them, and `pmax` is the available power of one unit.
- **Units that are not in service yet:** committed, anticipated, and additional stations, such as `Kurri Kurri OCGT`, have a static `n` of 0. `Generator_n_sched` adds the units on their commissioning dates.
- **Solar and wind:** each row of utility-scale solar (`LSPV_*`), wind (`WIND_*`), or rooftop PV (`RTPV_*`) is the total of one subregion, so its `n` is 1.
- **New Entrant thermal units:** each row contains the identical units of one technology in one subregion. Its static `n` is 0 and its static `pmax` is the nameplate power of one unit, so `n × pmax` is 0 MW until `Generator_n_sched` adds the first unit of the Core outlook.

[Existing, committed, anticipated, and New Entrant assets](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets) gives `n` and `investment` for each type of row.

### A block of new units

AEMO's capacity outlook models can build a fraction of a gas turbine. AEMO then rounds the result to whole units for its later models, and counts a unit when at least half of it is built:

> "These continuous MW builds are then converted into discrete builds of standard turbine size for use in subsequent models through a simple rounding process." ([2023 ISP Methodology, p. 50](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=50))

The Core outlook gives the new capacity of each subregion in MW, so ParseISP also turns it into whole units.
Each year, ParseISP takes the MW that the units of earlier years do not cover, and rounds half a unit or more up.

In Step Change, the outlook builds 306.5 MW of flexible gas in southern Queensland (SQ) by FY2034–35, and 1,060 MW by FY2035–36.
Both values exclude the 200 MW of the named generator `Kogan Gas`.
ParseISP turns the first value into 1 large open-cycle gas turbine (OCGT) of 265 MW, and the second into 4, in the row `SQ OCGT Large`:

````julia
ocgt = only(filter(:name => ==("SQ OCGT Large"), generator_static))
ocgt_n = scenario_steps(schedule_table(YEAR, "Generator_n_sched"), ocgt.id_gen)
rename(ocgt_n, :value => :n)
````

| scenario | scenario_name | date | n |
|--:|:--|:--|--:|
| 1 | Progressive Change | 2035-01-01T00:00:00 | 1 |
| 2 | Step Change | 2035-01-01T00:00:00 | 1 |
| 2 | Step Change | 2035-07-01T00:00:00 | 4 |
| 3 | Green Energy Exports | 2035-01-01T00:00:00 | 0 |


The rows on 1 January give the number of units at the start of 2035, and not units that are built on that day.
In Step Change, the block has 1 unit at the start of 2035, and 3 more enter service on 1 July, at the start of FY2035–36.


### From unit count to MW

The limits of the block are the scheduled number of units, multiplied by the MW of one unit:

````julia
ocgt_limits = transform(
    rename(filter(:scenario => ==(SCENARIO), ocgt_n), :value => :n),
    :n => (n -> n .* ocgt.pmin) => :total_pmin_MW,
    :n => (n -> n .* ocgt.pmax) => :total_pmax_MW,
)
ocgt_limits
````

| scenario | scenario_name | date | n | total_pmin_MW | total_pmax_MW |
|--:|:--|:--|--:|--:|--:|
| 2 | Step Change | 2035-01-01T00:00:00 | 1 | 0.0 | 265.0 |
| 2 | Step Change | 2035-07-01T00:00:00 | 4 | 0.0 | 1060.0 |


In Step Change the block can produce up to 265 MW from 1 January and up to 1,060 MW from 1 July 2035, before the seasonal ratings below reduce the per-unit `pmax`.


## Capacity and seasonal pmax

### A named generator with several units

Mt Piper is a coal station in New South Wales with two units of different size, `MP1` and `MP2`, so each has its own row with `n = 1`.
Identical units share one row, as Bayswater's `BW02`, `BW03`, and `BW04` do with `n = 3`.
The nameplate of `MP2` rises to 690 MW on 1 July 2027, in `Generator_capacity_sched`.

````julia
mt_piper = filter(:name => ==("Mt Piper"), generator_static)
select(mt_piper, [:id_gen, :name, :alias, :tech, :capacity, :pmax, :n])
````

| id_gen | name | alias | tech | capacity | pmax | n |
|--:|:--|:--|:--|--:|--:|--:|
| 5 | Mt Piper | MP1 | Black Coal NSW | 730.0 | 730.0 | 1 |
| 6 | Mt Piper | MP2 | Black Coal NSW | 660.0 | 700.0 | 1 |


````julia
mt_piper_pmax = DataFrame(
    alias = mt_piper.alias,
    pmax_2035 = [
        join(
            sort(unique(steps_for(2035, "Generator_pmax_sched", :id_gen, id, :pmax).pmax)),
            ", ",
        ) for id in mt_piper.id_gen
    ],
)
mt_piper_pmax
````

| alias | pmax_2035 |
|:--|:--|
| MP1 | 705.0, 710.0, 730.0 |
| MP2 | 675.0, 680.0, 700.0 |


AEMO's table of seasonal ratings ends with the summer of FY2032–33 and the winter of 2032.
Its last ratings are 705, 710, and 730 MW for `MP1`, and 675, 680, and 700 MW for `MP2`.
In 2035, each row therefore has the last ratings of its own unit: the lowest on hot days, the middle one on typical summer days, and the highest from 1 April to 31 October.

### After the last published rating year

For the years after its table of seasonal ratings ends, AEMO gives a rule:

> "Seasonal ratings are continued beyond this point until retirement." (2024 inputs workbook, [`Seasonal ratings!B7`](../reference/sources/inputs_and_assumptions/seasonal-ratings.md))

ParseISP therefore repeats the last rating of each season until the generator retires.

Bairnsdale is an open-cycle gas station in Victoria with two units, and both retire on 1 July 2042.
The units have different ratings, so each has its own row.
The tables show the `pmax` and `n` of the first unit, `BDL01`, in 2042:

````julia
bairnsdale = only(filter(:alias => ==("BDL01"), generator_static))
bairnsdale_pmax = steps_for(2042, "Generator_pmax_sched", :id_gen, bairnsdale.id_gen, :pmax)
bairnsdale_n = steps_for(2042, "Generator_n_sched", :id_gen, bairnsdale.id_gen, :n)
retirement = DateTime(2042, 7, 1)
bairnsdale_pmax
````

| date | pmax |
|:--|--:|
| 2042-01-01T00:00:00 | 36.0 |
| 2042-01-04T00:00:00 | 27.0 |
| 2042-01-05T00:00:00 | 36.0 |
| 2042-01-16T00:00:00 | 27.0 |
| 2042-01-17T00:00:00 | 36.0 |
| 2042-01-27T00:00:00 | 27.0 |
| 2042-01-28T00:00:00 | 36.0 |
| 2042-02-03T00:00:00 | 27.0 |
| 2042-02-04T00:00:00 | 36.0 |
| 2042-04-01T00:00:00 | 44.0 |
| 2042-07-01T00:00:00 | 0.0 |


````julia
bairnsdale_n
````

| date | n |
|:--|--:|
| 2042-01-01T00:00:00 | 1 |
| 2042-07-01T00:00:00 | 0 |


Until it retires, `BDL01` has a `pmax` of 27 MW on hot days, 36 MW on typical summer days, and 44 MW in winter, which are its last ratings in the table.
From 1 July 2042, `n` and `pmax` are both 0.

### New-entrant thermal generators

AEMO rates new units by technology, as a percentage of nameplate for each season, with the same percentages in every year.
ParseISP multiplies the unit size by the percentage of the season, on the same dates as for the named generators.

`SQ OCGT Large` is a New Entrant row for large open-cycle gas turbines (OCGTs) of 265 MW in southern Queensland.
AEMO rates a large OCGT at 86.38% of nameplate in Summer Peak, 92.19% in Summer Typical, and 98.52% in Winter:

````julia
ocgt_pmax = steps_for(2035, "Generator_pmax_sched", :id_gen, ocgt.id_gen, :pmax)
ocgt_ratings = sort!(combine(groupby(ocgt_pmax, :pmax), nrow => :steps), :pmax)
ocgt_ratings.share_of_capacity = round.(ocgt_ratings.pmax ./ ocgt.capacity; digits = 4)
ocgt_ratings
````

| pmax | steps | share_of_capacity |
|--:|--:|--:|
| 228.918 | 6 | 0.8638 |
| 244.3 | 8 | 0.9219 |
| 261.072 | 1 | 0.9852 |


From top to bottom, the rows are hot days, typical summer days, and winter, and `steps` is the number of rows with that `pmax` in the schedule of 2035.
On a hot day, one unit of `SQ OCGT Large` can produce 228.9 MW, about 36 MW less than its nameplate of 265 MW.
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
| 287 | LSPV_NQ | LargePV | 599.97 | 599.97 | 1 |


The [Step Change Core outlook](../reference/source-data.md#Generation-and-storage-outlook) gives NQ's installed solar MW in `Capacity!A3:AG5000` under `CDP14`.
The outlook gives one value for each financial year, so the capacity can change on 1 July. The row on 1 January has the value of the financial year that started in the previous July:

````julia
capacity_sched = schedule_table(YEAR, "Generator_capacity_sched")
pmax_sched = schedule_table(YEAR, "Generator_pmax_sched")
steps = steps_for(YEAR, "Generator_capacity_sched", :id_gen, lspv.id_gen, :capacity)
spec = ParseISP.source_spec(:core_capacity_outlook, 2024)
book = ParseISP.source_path(
    download_root,
    spec;
    core_workbook = "2024 ISP - Step Change - Core.xlsx",
)
outlook = ParseISP.read_xlsx_with_header(book, spec)
solar = only(
    eachrow(
        filter(
            row ->
                isequal(row.CDP, "CDP14") &&
                isequal(row.Subregion, "NQ") &&
                isequal(row.Technology, "Utility solar"),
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
| 2035-01-01T00:00:00 | 2034-35 | 1008.84 |
| 2035-07-01T00:00:00 | 2035-36 | 1008.84 |


The static `capacity` contains only the existing solar farms. A capacity factor therefore needs the scheduled `capacity`.

For solar, `Generator_pmax_sched` has one row for each schedule interval, and its value follows the sun.

````julia
STEP = Minute(minimum(diff(sort!(unique(DateTime.(pmax_sched.date))))))
year_start = DateTime(YEAR, 1, 1)
year_end = DateTime(YEAR + 1, 1, 1) - STEP
intervals = collect(year_start:STEP:year_end)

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
| capacity | 1008.84 | 1008.84 |
| pmax | 0.0 | 1006.45 |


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

![](capacity-unit-count-and-seasonal-pmax-fig-1.png)

## Storage

Named storage follows AEMO's seasonal ratings, as named thermal generators do.
A seasonal rating can be well below the installed capacity.
The Victorian Big Battery has 300 MW installed, and AEMO rates it at 50 MW in summer, on hot days and on typical days, and at 300 MW in winter:

````julia
vbb = only(filter(:name => ==("Victorian Big Battery"), ess_static))
select(DataFrame(vbb), [:id_ess, :name, :tech, :capacity, :pmax, :n])
````

| id_ess | name | tech | capacity | pmax | n |
|--:|:--|:--|--:|--:|--:|
| 48 | Victorian Big Battery | BESS | 300.0 | 300.0 | 1 |


````julia
vbb_pmax = steps_for(2035, "ESS_pmax_sched", :id_ess, vbb.id_ess, :pmax)
vbb_pmax
````

| date | pmax |
|:--|--:|
| 2035-01-01T00:00:00 | 50.0 |
| 2035-04-01T00:00:00 | 300.0 |
| 2035-11-01T00:00:00 | 50.0 |


AEMO has contracted this battery for a system integrity protection scheme (SIPS), together with other batteries:

> "Some of their capacity is held in reserve to inject power on short notice to help stabilise the lines and allowing the lines to operate at higher levels." ([2024 ISP, p. 72](../../../../../data/ISP24/pisp-reports/2024-integrated-system-plan.pdf#page=72))

The inputs workbook gives the Victorian scheme 250 MW of battery storage (note 8 in `Network Capability!B30`).
The 300 MW installed less these 250 MW equals the summer rating of 50 MW.

The workbook gives 31 March 2032 as the end of the agreement, but the ratings do not change after that date.
AEMO's table gives 50 MW for every summer up to FY2032–33, and ParseISP repeats the last rating.
In summer, the schedules therefore give the battery 250 MW less than its installed capacity even after the agreement ends, as the 2045 schedule shows:

````julia
vbb_late = steps_for(2045, "ESS_pmax_sched", :id_ess, vbb.id_ess, :pmax)
vbb_late
````

| date | pmax |
|:--|--:|
| 2045-01-01T00:00:00 | 50.0 |
| 2045-04-01T00:00:00 | 300.0 |
| 2045-11-01T00:00:00 | 50.0 |


Storage also retires.
In Step Change, Goulburn River BESS and Limondale BESS have a `pmax` and an `n` of 0 from 1 July 2045, the date when the `Units` property in AEMO's PLEXOS model becomes 0:

````julia
retiring = filter(:name => in(["Goulburn River BESS", "Limondale BESS"]), ess_static)
storage_retirement = DateTime(2045, 7, 1)
retired_pmax = vcat(
    [
        insertcols!(
            steps_for(2045, "ESS_pmax_sched", :id_ess, row.id_ess, :pmax),
            1,
            :name => row.name,
        ) for row in eachrow(retiring)
    ]...,
)
retired_pmax
````

| name | date | pmax |
|:--|:--|--:|
| Goulburn River BESS | 2045-01-01T00:00:00 | 49.0 |
| Goulburn River BESS | 2045-07-01T00:00:00 | 0.0 |
| Limondale BESS | 2045-01-01T00:00:00 | 50.0 |
| Limondale BESS | 2045-07-01T00:00:00 | 0.0 |


````julia
retired_n = vcat(
    [
        insertcols!(
            steps_for(2045, "ESS_n_sched", :id_ess, row.id_ess, :n),
            1,
            :name => row.name,
        ) for row in eachrow(retiring)
    ]...,
)
retired_n
````

| name | date | n |
|:--|:--|--:|
| Goulburn River BESS | 2045-01-01T00:00:00 | 1 |
| Goulburn River BESS | 2045-07-01T00:00:00 | 0 |
| Limondale BESS | 2045-01-01T00:00:00 | 1 |
| Limondale BESS | 2045-07-01T00:00:00 | 0 |


## What to remember

- `capacity`, `pmin`, and `pmax` are per unit, and `n` counts whole units.
- The limit on a date is `n × pmax`, with the scheduled values of that date. A generator with no rows in `Generator_n_sched` uses its static `n`.
- Thermal New Entrants have static `n = 0`. `Generator_n_sched` gives the number of installed units.
- New Entrant storage keeps `n = 1`, even before any capacity is built. Its power and energy schedules give the total MW and MWh.
- The `pmax` of thermal generators, hydro generators, and named and New Entrant storage follows AEMO's seasonal ratings, on the dates of the hot days, typical summer days, and winter of their region.
- A wind or solar `pmax` follows the weather traces, with one value for each schedule interval.
- Each thermal unit has its own ratings from AEMO's table. Some hydro rows, such as `Upper Tumut`, represent a whole station, and their `pmax` is the total rating of the station's units divided by `n`.
- After the last rating year, each season keeps its last rating until the asset retires. From the retirement date, `n` and `pmax` are 0.
- [Rooftop PV in the Generator tables](rooftop-pv-generators.md) traces both rooftop PV schedules to their AEMO sources.
