```@meta
EditURL = "../../../../literate/isp2026/tutorials/fixed_demand_by_bus.jl"
```

# 2026 ISP: Fixed demand by bus

The fixed demand of a bus is the sum of three loads in MW, which ParseISP writes in separate schedules:

| Load | Schedule | Key | Step |
| --- | --- | --- | --- |
| Subregional demand, POE50 | `Demand_load_poe50_sched.csv` | `id_dem` | Every half-hour |
| Arc furnaces for green steel | `Demand_furnace_sched.csv` | `id_dem` | Financial year |
| Electrolyser baseload | `Electrolyser_load_sched.csv` | `id_ely` | Financial year |

The subregional demand does not have rooftop PV subtracted, so a model also needs the available rooftop PV in the `RTPV_<subregion>` rows of `Generator_pmax_sched.csv` ([Which output contains each component](../../../editions/isp2026-demand-schedules.md#Which-output-contains-each-component)).

The sum leaves out two loads that a model can move to other hours: flexible electrolysers ([Electrolysers and arc furnaces](../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)) and coordinated EV charging, `EVVPP` ([Choosing demand schedules](../../../editions/isp2026-demand-schedules.md#Choosing-demand-schedules)).
It also leaves out AEMO's estimate of interconnector losses, for models that calculate the losses from flows.
A model that keeps AEMO's half-hourly `EVVPP` charging, instead of optimising it, uses `Demand_load_modelling_poe50_sched.csv` in place of `Demand_load_poe50_sched.csv`.

The example is for Step Change, reference year 2017, and planning year 2045.

````julia
using DataFrames
using Dates
using Plots
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
schedule_dir = joinpath(dataset_root, "ODP", "ref2017", "schedule-2045")
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
START = DateTime(2045, 1, 1)
STOP = DateTime(2045, 12, 31, 23, 30)
HALF_HOUR = (T = Minute, L = 30)

read_static(name) = ParseISP.read_table(dataset_root, name)
read_schedule(name) = ParseISP.read_table(schedule_dir, name)
````

## Expand a step schedule to half-hours

`Demand_furnace_sched` and `Electrolyser_load_sched` have a row only when a value changes, and the first row of each ID gives the value at the start of the folder's year.
`ParseISP.filterSortTimeseriesData` repeats each value in every half-hour until the next row ([Reading schedules](reading-schedules.md#Filling-a-step-schedule-onto-a-time-grid)).
It returns one column per ID, which `stack` turns into one row per ID and half-hour.

````julia
function half_hourly(name, id_field, ids)
    wide = ParseISP.filterSortTimeseriesData(
        read_schedule(name),
        HALF_HOUR,
        START,
        STOP,
        DataFrame(),
        "",
        SCENARIO,
        String(id_field),
        ids,
    )
    long = stack(wide, Not(:date); variable_name = id_field, value_name = :mw)
    long[!, id_field] = parse.(Int, long[!, id_field])
    return long
end
````

The `NSA` arc furnace shows the expansion: its single schedule row below becomes 17,520 half-hourly values.

````julia
demand = read_static("Demand")
nsa_dem = only(filter(:name => ==("DEM_NSA"), demand)).id_dem
furnace_sched = read_schedule("Demand_furnace_sched")
furnace_rows =
    filter(row -> row.id_dem == nsa_dem && row.scenario == SCENARIO, furnace_sched)
select(furnace_rows, :date, :value)
````

| date | value |
|:--|--:|
| 2045-01-01T00:00:00 | 116.778 |


````julia
furnace_mw = half_hourly("Demand_furnace_sched", :id_dem, unique(furnace_sched.id_dem))
nsa_half_hours = filter(:id_dem => ==(nsa_dem), furnace_mw)
around_july = DateTime(2045, 6, 30, 23):Minute(30):DateTime(2045, 7, 1, 0, 30)
filter(:date => in(around_july), nsa_half_hours)
````

| date | id_dem | mw |
|:--|--:|--:|
| 2045-06-30T23:00:00 | 15 | 116.778 |
| 2045-06-30T23:30:00 | 15 | 116.778 |
| 2045-07-01T00:00:00 | 15 | 116.778 |
| 2045-07-01T00:30:00 | 15 | 116.778 |


## Sum each load per bus

`Demand_load_poe50_sched` already has a row for every half-hour, so it needs no expansion.
`Demand.id_bus` gives the bus of the demand and arc-furnace rows, and `Electrolyser.id_bus` that of the electrolyser rows.

````julia
electrolyser = read_static("Electrolyser")
baseload = filter(:type => ==("BASELOAD"), electrolyser)

demand_load = filter(:scenario => ==(SCENARIO), read_schedule("Demand_load_poe50_sched"))
demand_load = filter(:date => d -> START <= d <= STOP, demand_load)
baseload_mw = half_hourly("Electrolyser_load_sched", :id_ely, baseload.id_ely)

function per_bus(table, static, id_field, name)
    joined = innerjoin(table, select(static, id_field, :id_bus); on = id_field)
    return combine(groupby(joined, [:id_bus, :date]), :mw => sum => name)
end

rename!(demand_load, :value => :mw)
by_bus = outerjoin(
    per_bus(demand_load, demand, :id_dem, :demand),
    per_bus(furnace_mw, demand, :id_dem, :furnace),
    per_bus(baseload_mw, baseload, :id_ely, :electrolyser_baseload);
    on = [:id_bus, :date],
)
for column in (:demand, :furnace, :electrolyser_baseload)
    by_bus[!, column] = coalesce.(by_bus[!, column], 0.0)
end
by_bus.fixed_demand = by_bus.demand .+ by_bus.furnace .+ by_bus.electrolyser_baseload
````

A bus with no arc furnace or electrolyser has no row in those schedules, so its value is 0 MW.
The table gives each bus's mean over the 17,520 half-hours of 2045.

````julia
bus = read_static("Bus")
means = combine(
    groupby(by_bus, :id_bus),
    [:demand, :furnace, :electrolyser_baseload, :fixed_demand] .=>
        (mw -> round(sum(mw) / length(mw); digits = 1)) .=>
            [:demand_mw, :furnace_mw, :electrolyser_baseload_mw, :fixed_demand_mw],
)
means = sort!(innerjoin(select(bus, :id_bus, :name => :bus), means; on = :id_bus), :id_bus)
means
````

| id_bus | bus | demand_mw | furnace_mw | electrolyser_baseload_mw | fixed_demand_mw |
|--:|:--|--:|--:|--:|--:|
| 1 | NQ | 1840.6 | 0.0 | 1.9 | 1842.4 |
| 2 | CQ | 1066.7 | 0.0 | 9.3 | 1076.0 |
| 3 | GG | 2080.5 | 0.0 | 0.0 | 2080.5 |
| 4 | SQ | 5898.0 | 0.0 | 9.3 | 5907.3 |
| 5 | NNSW | 745.3 | 0.0 | 6.7 | 752.0 |
| 6 | CNSW | 1105.9 | 0.0 | 5.9 | 1111.8 |
| 7 | SNW | 9993.8 | 0.0 | 44.6 | 10038.4 |
| 8 | SNSW | 1343.2 | 0.0 | 5.4 | 1348.6 |
| 9 | MEL | 6633.4 | 0.0 | 0.0 | 6633.4 |
| 10 | SEV | 480.3 | 0.0 | 9.5 | 489.8 |
| 11 | WNV | 1906.0 | 0.0 | 71.4 | 1977.4 |
| 12 | TAS | 1431.0 | 0.0 | 6.2 | 1437.2 |
| 13 | CSA | 1914.0 | 0.0 | 3.8 | 1917.8 |
| 14 | SESA | 222.5 | 0.0 | 1.6 | 224.2 |
| 15 | NSA | 900.0 | 116.8 | 4.5 | 1021.3 |


## Plot one week

In Step Change, `NSA` is the only bus with an arc-furnace load in 2045.
The figure shows its three loads and their sum for the week of 1 to 7 July 2045.
The arc furnace and the electrolyser baseload are constant, and together they add about 122 MW to every half-hour of the week.

````julia
nsa_bus = only(filter(:name => ==("NSA"), bus)).id_bus
week = sort!(
    filter(
        row ->
            row.id_bus == nsa_bus &&
            DateTime(2045, 7, 1) <= row.date < DateTime(2045, 7, 8),
        by_bus,
    ),
    :date,
)
figure = plot(;
    title = "NSA fixed demand, Step Change, POE50, 1 to 7 July 2045",
    ylabel = "MW",
    legend = :outerbottom,
    legend_column = 4,
    size = (1000, 500),
    margin = 4Plots.mm,
)
for (column, label, color) in (
    (:demand, "Demand_load_poe50", :steelblue),
    (:furnace, "Demand_furnace", :darkorange),
    (:electrolyser_baseload, "Electrolyser_load", :seagreen),
)
    plot!(figure, week.date, week[!, column]; label, color, linewidth = 1.5)
end
plot!(figure, week.date, week.fixed_demand; label = "Sum", color = :black, linewidth = 2.5)
figure
````

![](fixed-demand-by-bus-fig-1.png)

## Electrolyser baseload by REZ

`Electrolyser` has one `BASELOAD` row for each renewable energy zone (REZ) with electrolysers: `id_rez` is the REZ, and `id_bus` is the bus that the REZ connects to.
Several REZs can connect to one bus, so the baseload of a bus is the sum of its REZs.
The table and figure give the values on 1 July 2045, the start of FY2045–46.

````julia
july = filter(:date => ==(DateTime(2045, 7, 1)), baseload_mw)
rez_load = innerjoin(select(baseload, :id_ely, :id_rez, :id_bus), july; on = :id_ely)
rez_load = sort!(
    innerjoin(rez_load, select(bus, :id_bus, :name => :bus); on = :id_bus),
    [:id_bus, :id_rez],
)
rez_by_bus = combine(
    groupby(rez_load, [:id_bus, :bus]),
    :id_rez => (rez -> join(rez, ", ")) => :rezs,
    :mw => (mw -> round(sum(mw); digits = 2)) => :baseload_mw,
)
rez_by_bus
````

| id_bus | bus | rezs | baseload_mw |
|--:|:--|:--|--:|
| 1 | NQ | Q1, Q10 | 1.91 |
| 2 | CQ | Q4, Q6 | 9.56 |
| 4 | SQ | Q7, Q8 | 9.28 |
| 5 | NNSW | N1, N2 | 7.02 |
| 6 | CNSW | N3, N9a | 6.23 |
| 7 | SNW | N12, N9b | 46.03 |
| 8 | SNSW | N6, N8 | 5.56 |
| 10 | SEV | V6 | 9.51 |
| 11 | WNV | V1, V2, V5, V7 | 72.67 |
| 12 | TAS | T1, T3 | 6.32 |
| 13 | CSA | S2, S3 | 4.01 |
| 14 | SESA | S1 | 1.73 |
| 15 | NSA | S5, S7 | 4.91 |


Each bar is one bus, and each segment is one REZ.
A REZ without baseload in FY2045–46, such as Q1 or V7, has no segment.

````julia
positions = Dict(id => index for (index, id) in enumerate(rez_by_bus.id_bus))
bottom = zeros(nrow(rez_by_bus))
figure = plot(;
    title = "Electrolyser baseload by bus, Step Change, 1 July 2045",
    ylabel = "MW",
    xticks = (1:nrow(rez_by_bus), rez_by_bus.bus),
    legend = false,
    size = (1000, 550),
    margin = 4Plots.mm,
)
for row in eachrow(rez_load)
    index = positions[row.id_bus]
    bar!(
        figure,
        [index],
        [bottom[index] + row.mw];
        fillrange = [bottom[index]],
        bar_width = 0.7,
        linecolor = :white,
    )
    row.mw > 0 && annotate!(figure, index, bottom[index] + row.mw / 2, text(row.id_rez, 7))
    bottom[index] += row.mw
end
plot!(figure; ylims = (0, 1.1 * maximum(bottom)))
figure
````

![](fixed-demand-by-bus-fig-2.png)
