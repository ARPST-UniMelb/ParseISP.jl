```@meta
EditURL = "../../../../literate/isp2024/tutorials/capacity_unit_count_and_seasonal_pmax.jl"
```

# 2024 ISP: Capacity, unit count, and seasonal pmax

A `Generator` row has two per-unit MW ratings and a unit count.
`capacity` is the installed rating of one unit, independent of weather or season.
`pmax` is the most one unit can produce at a given time, and it changes with the season for a thermal generator and every schedule interval for wind and solar.
For each interval, read `n`, `capacity`, and `pmax` from the scenario's [step schedules](reading-schedules.md). Use the static value for any field with no applicable entry.
With `n` units installed, the row represents `n × capacity` MW of installed power and `n × pmax` MW of available power. Its minimum stable output with all units running is `n × pmin`.
An `ESS` storage row has the same ratings, and its `pmax` also follows seasonal ratings.
[Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md) gives the calendars and which IASR column each date reads.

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
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with build_ISP24_datasets.",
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

In ISP 2024, `investment` identifies New Entrants. For named generators, static `n` counts the units the IASR lists as existing, regardless of the simulation year.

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


- Each existing station has one row. `n` counts its units and `pmax` gives the available power per unit.
- Committed, anticipated, and additional stations such as `Kurri Kurri OCGT` have static `n = 0`. `Generator_n_sched` adds the units at commissioning.
- Each utility-scale solar (`LSPV_*`), wind (`WIND_*`), or rooftop PV (`RTPV_*`) row represents a subregional aggregate with `n = 1`.
- A thermal New Entrant row (`investment = true`) represents identical units in one subregion. Its static `n` is 0 and its static `pmax` is the nameplate power of one unit.

`Generator_n_sched` gives the number of thermal units built under the Core outlook. Until the first unit enters service, `n × pmax = 0` MW.
[Existing, committed, anticipated, and New Entrant assets](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets) lists `n` and `investment` for each type of row.

### A block of new units

`SQ OCGT Large` is a block of 265 MW open-cycle gas turbines in southern Queensland.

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


The 1 January rows are the count carried into 2035, not units built on that day.
In Step Change the block has 1 unit at the start of 2035, and the 1 July row adds 3 more at the start of the 2035–36 financial year.


### From unit count to MW

The block's limits come from multiplying the scheduled count by the per-unit values.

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

Mt Piper is a coal station in New South Wales with two units, `MP1` and `MP2`, of different size.
ParseISP writes one `Generator` row per unit, each with `n = 1`; identical units share one row, as Bayswater's `BW02`, `BW03`, and `BW04` do with `n = 3`.
`MP2`'s nameplate rises to 690 MW on 1 July 2027 in its capacity schedule.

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


The IASR table ends at 2032-33 for Summer Peak and Summer Typical and at 2032 for Winter.
In those last columns it rates `MP1` at 705, 710, and 730 MW, and `MP2` at 675, 680, and 700 MW.
Each row takes its own unit's ratings, so the 2035 schedule holds these last ratings: the lowest on hot days, the middle on typical summer days, and the highest from 1 April to 31 October.

### After the last published rating year

Bairnsdale is a two-unit open-cycle gas station in Victoria; both units retire on 1 July 2042.
Its units have different ratings, so each has its own row; `BDL01` is shown here.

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


Until 1 July 2042, `BDL01`'s `pmax` alternates between 27, 36, and 44 MW, its last IASR ratings.
On 1 July 2042, `n` steps to 0 and `pmax` steps to 0 MW with it.

### New-entrant thermal generators

A new-entrant candidate has no named rating.
ParseISP multiplies its unit size by the IASR technology percentages.
For a large OCGT, the 2024 IASR gives 86.38% in Summer Peak, 92.19% in Summer Typical, and 98.52% in Winter.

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


Each 265 MW unit of `SQ OCGT Large` in southern Queensland can produce about 228.9 MW on hot days, 244.3 MW on typical summer days, and 261.1 MW in winter.
The IASR rates wind and solar at 100% in every season, so their seasonal changes come from the weather traces.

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
January starts partway through the financial year, so its schedule row takes the capacity from the previous July. The July row takes the new financial year's capacity.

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


The static `capacity` covers the existing solar farms.

`Generator_pmax_sched` has one row per schedule interval, and its value follows the sun.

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

![](capacity-unit-count-and-seasonal-pmax-fig-1.png)

## Storage

Named storage follows the same seasonal states.
The Victorian Big Battery has an installed capacity of 300 MW.
The IASR rates it at 50 MW in both summer states and at 300 MW in winter.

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


The 2024 ISP lists the Victorian Big Battery among the batteries contracted for the System Integrity Protection Scheme (SIPS).
Part of their capacity is held in reserve to inject power on short notice ([2024 ISP, p. 72](../../../../../data/ISP24/pisp-reports/2024-integrated-system-plan.pdf#page=72)).
The 2024 inputs workbook gives the Victorian SIPS as 250 MW of battery storage (note 8 in `Network Capability!B30`).
The 50 MW summer rating is the 300 MW installed capacity less those 250 MW.

The same note gives 31 March 2032 as the end of the Victorian SIPS agreement.
The IASR still rates the battery at 50 MW in every summer column up to 2032-33, and ParseISP holds that rating after the last column.
The 2045 schedule therefore still shows 50 MW in summer.

````julia
vbb_late = steps_for(2045, "ESS_pmax_sched", :id_ess, vbb.id_ess, :pmax)
vbb_late
````

| date | pmax |
|:--|--:|
| 2045-01-01T00:00:00 | 50.0 |
| 2045-04-01T00:00:00 | 300.0 |
| 2045-11-01T00:00:00 | 50.0 |


A storage row also stops at retirement.
Goulburn River BESS and Limondale BESS retire on 1 July 2045, the date their PLEXOS `Units` property steps to 0.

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


From 1 July 2045 both batteries have `n` 0 in `ESS_n_sched` and `pmax` 0 MW.

## What to remember

- `capacity`, `pmin`, and `pmax` are per unit, and `n` counts whole units.
- The limit on a date is `n × pmax`, using the schedule value of each on that date.
- Thermal New Entrants have static `n = 0`. `Generator_n_sched` gives the number of installed units.
- New Entrant storage keeps `n = 1`, even before any capacity is built. Its power and energy schedules give the total MW and MWh.
- Thermal generators, hydro generators, and storage take `pmax` from the IASR seasonal ratings on the dates of their region's Hot Day, Typical Summer, and Winter states, and a wind or solar `pmax` changes every schedule interval.
- For a station with several units, the per-unit rating is the station total divided by the number of units in the source data.
- After 2032-33 and 2032, the last rating of each season is held, and `pmax` is 0 MW from the date `n` steps to 0.
- [Rooftop PV in the Generator tables](rooftop-pv-generators.md) traces both rooftop PV schedules to their AEMO sources.
