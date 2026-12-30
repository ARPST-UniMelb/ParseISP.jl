```@meta
EditURL = "../../../../literate/isp2026/analysis/winter_energy_limits.jl"
```

# 2026 ISP: A winter week with little wind and sun

In winter the sun is weaker and wind can stay low for days, while daily demand is about as high as in summer.
AEMO describes the risk of such periods:

> "Long dark and still conditions typically can last for hours or a whole day and are problematic for system operability when they persist for multiple days. These weather conditions are most likely to occur during winter and cause longer VRE lulls when lower solar generation coincides with still wind conditions." ([2026 ISP Appendix A4, p. 32](../../../../../data/ISP26/pisp-reports/a4-system-operability.pdf#page=32))

In the 2040 winter week when wind and solar fall furthest short of demand, batteries and pumped hydro have enough power for the peak shortfall, but not enough energy for the whole week, even if they start it full.
Gas generators can supply part of the remaining energy, but each group of them shares a daily gas budget.
The comparison uses these inputs:

- Year: 2040, from the `schedule-2040` folder.
- Scenario: Step Change.
- Demand: `Demand_load_modelling_poe10_sched.csv`, AEMO's modelling demand for a 10% chance that the year's peak demand is exceeded ([POE](../../../concepts.md)), before rooftop PV and including coordinated EV charging.
- Weather: reference year 2017, repeated in every financial year.

Available wind and solar is the most that these generators can produce in each half-hour.
The storage and gas figures also show the most that the assets can supply, and a model can dispatch less.

!!! tip "Run this study yourself"
    Click **Show source code** above any figure or table to view or copy the Julia code behind it.
    Every code block below runs in standard Julia after you install `ParseISP`, `DataFrames`, `Plots`, and `StatsPlots` and build this dataset from your study folder:

    ```julia
    using ParseISP

    build_datasets(ISP26();
        downloadpath         = joinpath("data", "ISP26", "pisp-downloads"),
        output_root          = joinpath("data", "ISP26", "pisp-datasets"),
        scenarios            = [2],
        reftrace             = [2017],
        poe                  = [10],
        years                = [2030, 2035, 2040, 2045],
        remove_trace_formats = [:zip, :csv],
    )
    ```

    `remove_trace_formats = [:zip, :csv]` deletes AEMO's original trace files.
    `ParseISP` saves compact copies of the traces in Parquet and only uses the Parquet files during builds.
    Remove the `remove_trace_formats` line to keep the originals too, which takes around 230 GB for the full 2026 ISP.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP
using Plots
using Statistics
using StatsPlots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
reftrace_tag = "ref2017"
YEAR = 2040
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
WINTER = (6, 7, 8)
VRE_COLOURS =
    Dict("Rooftop PV" => "#eb6834", "Wind" => "#2a78d6", "Utility solar" => "#eda100")
VRE_ORDER = ["Rooftop PV", "Wind", "Utility solar"]
MONTH_TICKS =
    ([Date(YEAR, month, 1) for month = 1:12], [Dates.monthabbr(month) for month = 1:12])

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP26()).",
)

function schedule_table(year, table)
    frame = ParseISP.read_table(
        joinpath(dataset_root, "ODP", reftrace_tag, "schedule-$(year)"),
        table,
    )
    return frame[frame.scenario .== SCENARIO, :]
end

function latest_on(schedule, key, day)
    rows = sort(schedule[schedule.date .<= DateTime(day), :], :date)
    return Dict(row[key] => row.value for row in eachrow(combine(groupby(rows, key), last)))
end

function value_on(schedule, key, static, column, day)
    latest = latest_on(schedule, key, day)
    return [
        get(latest, id, value) for (id, value) in zip(static[!, key], static[!, column])
    ]
end

generator = ParseISP.read_table(dataset_root, "Generator")
ess = ParseISP.read_table(dataset_root, "ESS")
gas_offtake = ParseISP.read_table(dataset_root, "GasOfftake")
````

```@raw html
</details>
```

## Wind, sun, and demand through the year

Each subregion has one `WIND_*`, one `LSPV_*`, and one `RTPV_*` row in `Generator`, for its wind, utility solar, and rooftop PV.
`Generator_pmax_sched.csv` gives the available MW of each row.
For each half-hour ``t``, the sums over the 15 subregions are NEM demand ``D_t`` and available wind and solar ``V_t``.
Residual demand is the part of demand that wind and solar cannot meet, so storage, hydro, gas, coal, and demand response have to supply it.
The surplus is the wind and solar above demand:

```math
\mathrm{residual}_t = \max(D_t - V_t,\ 0), \qquad \mathrm{surplus}_t = \max(V_t - D_t,\ 0)
```

A day can have both a surplus at midday and residual demand at night.
The residual demand of such a day is larger than its total demand minus its total wind and solar.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
vre = select(
    subset(generator, :name => ByRow(name -> occursin(r"^(WIND|LSPV|RTPV)_", name))),
    :id_gen,
    :name =>
        ByRow(
            name -> Dict(
                "WIND" => "Wind",
                "LSPV" => "Utility solar",
                "RTPV" => "Rooftop PV",
            )[first(split(name, "_"))],
        ) => :kind,
)

function nem_half_hours(year)
    pmax = schedule_table(year, "Generator_pmax_sched")
    available = innerjoin(pmax, vre; on = :id_gen)
    by_kind = unstack(
        combine(groupby(available, [:date, :kind]), :value => sum => :mw),
        :date,
        :kind,
        :mw,
    )
    demand = combine(
        groupby(schedule_table(year, "Demand_load_modelling_poe10_sched"), :date),
        :value => sum => :demand,
    )
    half_hours = sort(innerjoin(demand, by_kind; on = :date), :date)
    half_hours.vre = sum(eachcol(half_hours[:, VRE_ORDER]))
    half_hours.residual = max.(half_hours.demand .- half_hours.vre, 0.0)
    half_hours.surplus = max.(half_hours.vre .- half_hours.demand, 0.0)
    return half_hours, pmax
end

half_hours, pmax_2040 = nem_half_hours(YEAR)

daily = combine(
    groupby(transform(half_hours, :date => ByRow(Date) => :day), :day),
    [:demand, :vre, :residual, :surplus, VRE_ORDER...] .=>
        (mw -> sum(mw) * 0.5 / 1000) .=>
            [:demand, :vre, :residual, :surplus, VRE_ORDER...],
)

year_plot = areaplot(
    daily.day,
    Matrix(daily[:, VRE_ORDER]);
    label = permutedims(VRE_ORDER),
    fillcolor = permutedims([VRE_COLOURS[k] for k in VRE_ORDER]),
    linewidth = 0,
    fillalpha = 0.85,
    ylabel = "GWh per day",
    title = "NEM demand and available wind and solar, $(YEAR)",
    legend = :outerright,
    xticks = MONTH_TICKS,
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(year_plot, daily.day, daily.demand; label = "Demand", color = :black, linewidth = 2)
vspan!(
    year_plot,
    [Date(YEAR, 6, 1), Date(YEAR, 9, 1)];
    color = :grey,
    alpha = 0.12,
    label = "June to August",
)
year_plot
````

```@raw html
</details>
```

![](winter-energy-limits-fig-1.png)

On average, available wind and solar are higher than demand in every month except May, June, and July.
From June to August there is less solar, and wind changes from week to week, so on more than half of the days demand is higher than all the available wind and solar.
The table gives the average day of each month:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
monthly = combine(
    groupby(transform(daily, :day => ByRow(month) => :month), :month),
    :demand => (x -> round(Int, mean(x))) => "Average daily demand (GWh)",
    :vre => (x -> round(Int, mean(x))) => "Average daily wind and solar (GWh)",
    :residual => (x -> round(Int, mean(x))) => "Average daily residual demand (GWh)",
    :surplus => (x -> round(Int, mean(x))) => "Average daily surplus (GWh)",
)
monthly.Month = Dates.monthabbr.(monthly.month)
select(monthly, :Month, Not(:month, :Month))
````

```@raw html
</details>
```

| Month | Average daily demand (GWh) | Average daily wind and solar (GWh) | Average daily residual demand (GWh) | Average daily surplus (GWh) |
|:--|--:|--:|--:|--:|
| Jan | 893 | 1156 | 105 | 368 |
| Feb | 906 | 1161 | 115 | 369 |
| Mar | 870 | 984 | 135 | 249 |
| Apr | 824 | 932 | 145 | 253 |
| May | 865 | 816 | 202 | 153 |
| Jun | 886 | 716 | 278 | 108 |
| Jul | 908 | 903 | 157 | 152 |
| Aug | 890 | 948 | 160 | 217 |
| Sep | 854 | 985 | 134 | 266 |
| Oct | 848 | 1282 | 60 | 495 |
| Nov | 860 | 1245 | 92 | 477 |
| Dec | 870 | 1176 | 100 | 406 |


In nine months the surplus is larger than the residual demand, and storage can move part of it into the night.
In May, June, and July the residual demand is larger, so the surplus cannot cover it, even if storage had no losses.
In June the residual demand is more than twice the surplus.

## The winter week with the largest energy gap

A week's energy gap ``G`` sums demand minus available wind and solar over the week's half-hours, each ``\Delta t = 0.5`` h long:

```math
G = \sum_t (D_t - V_t)\,\Delta t = \sum_t \mathrm{residual}_t\,\Delta t - \sum_t \mathrm{surplus}_t\,\Delta t
```

``G`` is the energy that wind and solar cannot supply over the week, even if storage moved every surplus MWh, without losses, to a half-hour with residual demand.
The selected week is the seven consecutive days within June to August with the largest energy gap.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
winter_days = daily[month.(daily.day) .∈ Ref(WINTER), :]
week_totals = [
    sum(winter_days.demand[start:(start+6)] .- winter_days.vre[start:(start+6)]) for
    start = 1:(nrow(winter_days)-6) if
    winter_days.day[start+6] - winter_days.day[start] == Day(6)
]
week_start = winter_days.day[argmax(week_totals)]
week_end = week_start + Day(6)
in_week = week_start .<= Date.(half_hours.date) .<= week_end
week = half_hours[in_week, :]
event = (
    first_day = week_start,
    last_day = week_end,
    residual_gwh = sum(week.residual) * 0.5 / 1000,
    surplus_gwh = sum(week.surplus) * 0.5 / 1000,
    gap_gwh = sum(week.demand .- week.vre) * 0.5 / 1000,
    peak_residual_mw = maximum(week.residual),
)
DataFrame(
    Metric = [
        "Week",
        "Demand (GWh)",
        "Available wind and solar (GWh)",
        "Residual demand (GWh)",
        "Surplus (GWh)",
        "Energy gap (GWh)",
        "Peak half-hour residual demand (MW)",
    ],
    Value = Any[
        "$(Dates.format(week_start, "d u")) to $(Dates.format(week_end, "d u yyyy"))",
        round(Int, sum(week.demand) * 0.5 / 1000),
        round(Int, sum(week.vre) * 0.5 / 1000),
        round(Int, event.residual_gwh),
        round(Int, event.surplus_gwh),
        round(Int, event.gap_gwh),
        round(Int, event.peak_residual_mw),
    ],
)
````

```@raw html
</details>
```

| Metric | Value |
|:--|:--|
| Week | 13 Jun to 19 Jun 2040 |
| Demand (GWh) | 6101 |
| Available wind and solar (GWh) | 4243 |
| Residual demand (GWh) | 2302 |
| Surplus (GWh) | 444 |
| Energy gap (GWh) | 1858 |
| Peak half-hour residual demand (MW) | 33379 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
shown = Date.(half_hours.date) .∈ Ref((week_start-Day(1)):Day(1):(week_end+Day(1)))
context = half_hours[shown, :]
week_plot = areaplot(
    context.date,
    Matrix(context[:, VRE_ORDER]) ./ 1000;
    label = permutedims(VRE_ORDER),
    fillcolor = permutedims([VRE_COLOURS[k] for k in VRE_ORDER]),
    linewidth = 0,
    fillalpha = 0.85,
    ylabel = "GW",
    title = "Half-hourly NEM demand and available wind and solar",
    legend = :outerright,
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(
    week_plot,
    context.date,
    max.(context.demand, context.vre) ./ 1000;
    fillrange = context.vre ./ 1000,
    fillcolor = :black,
    fillalpha = 0.25,
    linewidth = 0,
    label = "Residual demand",
)
plot!(
    week_plot,
    context.date,
    context.demand ./ 1000;
    label = "Demand",
    color = :black,
    linewidth = 2,
)
vline!(
    week_plot,
    [DateTime(week_start), DateTime(week_end + Day(1))];
    color = :black,
    linestyle = :dash,
    label = "Selected week",
)
week_plot
````

```@raw html
</details>
```

![](winter-energy-limits-fig-2.png)

Rooftop PV is not subtracted from this demand, which is highest around midday on each day.
At night, wind is the only one of the three sources, and on every night of the week it falls below half of demand.
On 16 and 17 June there is no surplus at all, so storage cannot charge from wind and solar even at midday.

## Storage: enough power, not enough energy

An `ESS` row's discharge limit is `n × pmax` (MW) and the energy it can hold is `n × emax` (MWh).
The `VPP_CER_*` rows are coordinated customer storage: customer batteries in virtual power plants and vehicle-to-grid EVs.
Other `BESS` rows are utility batteries, and `PS` rows are pumped hydro.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_class(row) =
    startswith(row.name, "VPP_CER_") ? "Coordinated customer storage" :
    row.tech == "PS" ? "Pumped hydro" : "Utility batteries"
storage = select(ess, :id_ess, AsTable([:name, :tech]) => ByRow(storage_class) => :class)
for (column, table) in
    (:n => "ESS_n_sched", :pmax => "ESS_pmax_sched", :emax => "ESS_emax_sched")
    schedule = schedule_table(YEAR, table)
    storage[!, column] = value_on(schedule, :id_ess, ess, column, week_start)
end
storage_by_class = combine(
    groupby(storage, :class),
    [:n, :pmax] => ((n, p) -> sum(n .* p) / 1000) => :gw,
    [:n, :emax] => ((n, e) -> sum(n .* e) / 1000) => :gwh,
)
storage_by_class = storage_by_class[
    indexin(
        ["Pumped hydro", "Utility batteries", "Coordinated customer storage"],
        storage_by_class.class,
    ),
    :,
]
storage_rows = vcat(
    storage_by_class,
    DataFrame(
        class = "Total",
        gw = sum(storage_by_class.gw),
        gwh = sum(storage_by_class.gwh),
    ),
)
DataFrame(
    "Storage" => storage_rows.class,
    "Discharge (GW)" => round.(storage_rows.gw; digits = 1),
    "Energy (GWh)" => round.(Int, storage_rows.gwh),
    "Hours at full discharge" => round.(storage_rows.gwh ./ storage_rows.gw; digits = 1),
)
````

```@raw html
</details>
```

| Storage | Discharge (GW) | Energy (GWh) | Hours at full discharge |
|:--|--:|--:|--:|
| Pumped hydro | 7.9 | 482 | 61.2 |
| Utility batteries | 34.5 | 115 | 3.3 |
| Coordinated customer storage | 12.4 | 36 | 2.9 |
| Total | 54.9 | 633 | 11.5 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
STORAGE_COLOURS = ["#1baf7a" "#2a78d6" "#e87ba4"]
storage_gwh = sum(storage_by_class.gwh)
left_gwh = event.gap_gwh - storage_gwh
power_bar = groupedbar(
    ["Storage", "Peak half-hour residual demand"],
    [storage_by_class.gw' 0; 0 0 0 event.peak_residual_mw/1000];
    bar_position = :stack,
    label = permutedims([storage_by_class.class; ""]),
    color = [STORAGE_COLOURS "#000000"],
    linewidth = 0,
    ylabel = "GW",
    title = "Power",
    legend = :topright,
    ylims = (0, 1.25 * max(sum(storage_by_class.gw), event.peak_residual_mw / 1000)),
)
energy_bar = groupedbar(
    ["Storage", "Week's residual demand"],
    [storage_by_class.gwh' 0 0 0; 0 0 0 event.surplus_gwh storage_gwh left_gwh];
    bar_position = :stack,
    label = [
        "" "" "" "Surplus shifted by storage" "Full store at the start, E" "Left for other sources, G − E"
    ],
    color = [STORAGE_COLOURS "#bdbdbd" "#6e6e6e" "#000000"],
    linewidth = 0,
    ylabel = "GWh",
    title = "Energy",
    legend = :topleft,
    ylims = (0, 1.25 * max(sum(storage_by_class.gwh), event.residual_gwh)),
)
storage_plot = plot(
    power_bar,
    energy_bar;
    layout = (1, 2),
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
storage_plot
````

```@raw html
</details>
```

![](winter-energy-limits-fig-3.png)

Storage has enough power when its total discharge limit is at least the peak half-hour residual demand:

```math
\sum n \times p_{\max} \ \ge\ \max_t \mathrm{residual}_t
```

Across the NEM in the selected week, storage can discharge up to 54.9 GW and residual demand peaks at 33.4 GW, so total power is not the limit.

The energy panel assumes that storage starts the week full, with ``E = \sum n \times e_{\max}``, and shifts the entire week's surplus to half-hours with residual demand.
With no storage losses or transmission limits, the minimum energy that hydro, gas, coal, and demand response must supply is

```math
\sum_t \mathrm{residual}_t\,\Delta t - \Bigl(E + \sum_t \mathrm{surplus}_t\,\Delta t\Bigr) = G - E
```

For the selected week, ``G - E`` is 1,858 − 633 = 1,225 GWh, an average of 7.3 GW over all 168 hours.
Storage losses and transmission limits can increase the amount that other sources must supply.
Hydro reservoirs have a similar energy limit set by inflows, described in [Hydro storage, energy limits, and cascades](../reference/hydro-storage-and-cascades.md).

## Gas: a daily budget for each group of generators

Generators can use only the gas that other customers leave:

> "The daily gas fuel limit for gas-powered generation in each zone is calculated as the total supply capacity (including supply, storage and infrastructure capacity limitations) minus the forecast consumption from residential, commercial and industrial demand in that zone." ([2025 IASR, p. 206](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=206))

`GasOfftake.csv` groups gas generators by supply zone, and `GasOfftake_limit_sched.csv` gives the daily gas budget in GJ for each of the 11 groups.
The groups overlap. For example, every generator in the Melbourne group also belongs to the Southern group, so its gas use counts towards both budgets.
Adding the budgets of all groups therefore counts some gas more than once.
The daily budgets are the same for every reference year and POE, so a reference year with little wind has no more gas than any other.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
limits = schedule_table(YEAR, "GasOfftake_limit_sched")
groups = unique(gas_offtake[:, [:id_goft, :name]])
shown_groups = ["Southern", "Melbourne", "Gippsland", "Moomba"]
budget_plot = plot(
    ylabel = "TJ per day",
    title = "Daily gas budget, $(YEAR)",
    legend = :outerright,
    xticks = MONTH_TICKS,
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
for (name, colour) in zip(shown_groups, ["#6250d6", "#e34948", "#eda100", "#008300"])
    id = only(groups.id_goft[groups.name .== name])
    rows = sort(limits[limits.id_goft .== id, :], :date)
    days = Date(YEAR, 1, 1):Day(1):Date(YEAR, 12, 31)
    budget = [rows.value[findlast(<=(DateTime(day)), rows.date)] / 1000 for day in days]
    plot!(budget_plot, days, budget; label = name, color = colour, linewidth = 2)
end
vspan!(
    budget_plot,
    [week_start, week_end + Day(1)];
    color = :grey,
    alpha = 0.2,
    label = "Selected week",
)
budget_plot
````

```@raw html
</details>
```

![](winter-energy-limits-fig-4.png)

On average, the Southern and Melbourne budgets are highest from January to March and lowest in August.
A week like the selected one would have less gas in August: the Southern budget is 1,155 TJ on 9 August, and 1,745 TJ on 13 June.

A generator at full output for one hour burns `hrate × n × pmax` GJ, where `hrate` is its average heat rate (GJ/MWh), `n` its unit count, and `pmax` its power per unit (MW).
The table uses the values of 13 June, the first day of the selected week.
Dividing a group's budget by the sum over its members gives the hours per day that all members could run at full output.
Gladstone, the eleventh group, is not in the table, because its members are New Entrants that have no units in 2040.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas = select(generator, :id_gen, :hrate)
gas.n =
    value_on(schedule_table(YEAR, "Generator_n_sched"), :id_gen, generator, :n, week_start)
gas.pmax = value_on(pmax_2040, :id_gen, generator, :pmax, week_start)
members = innerjoin(gas_offtake, gas; on = :id_gen)
hours = combine(
    groupby(members, [:id_goft, :name]),
    [:n, :pmax] => ((n, p) -> sum(n .* p)) => :mw,
    [:hrate, :n, :pmax] => ((h, n, p) -> sum(h .* n .* p)) => :gj_per_hour,
)
hours.budget = getindex.(Ref(latest_on(limits, :id_goft, week_start)), hours.id_goft)
hours = sort(hours[hours.mw .> 0, :], :mw; rev = true)
hours.full_output_hours = hours.budget ./ hours.gj_per_hour
DataFrame(
    "Group" => hours.name,
    "Members' n × pmax (MW)" => round.(Int, hours.mw),
    "Budget (TJ/day)" => round.(Int, hours.budget ./ 1000),
    "Hours at full output" => round.(hours.full_output_hours; digits = 1),
)
````

```@raw html
</details>
```

| Group | Members' n × pmax (MW) | Budget (TJ/day) | Hours at full output |
|:--|--:|--:|--:|
| Southern | 12176 | 1745 | 13.0 |
| Melbourne | 3763 | 1233 | 29.9 |
| Moomba | 3664 | 714 | 17.9 |
| Northern | 2550 | 2898 | 107.2 |
| Gippsland | 1452 | 810 | 52.4 |
| Newcastle | 1372 | 110 | 7.2 |
| Colongra | 712 | 40 | 5.0 |
| Kurri Kurri | 660 | 60 | 8.3 |
| Port Campbell | 584 | 612 | 93.0 |
| NQGP | 246 | 310 | 161.0 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hours_plot = bar(
    hours.name,
    min.(hours.full_output_hours, 48);
    color = "#e34948",
    linewidth = 0,
    label = false,
    ylabel = "Hours per day",
    title = "Hours at full output the daily gas budget allows, $(Dates.format(week_start, "d u yyyy"))",
    xrotation = 30,
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 10Plots.mm,
)
hline!(hours_plot, [24]; color = :black, linestyle = :dash, label = "24 hours")
hours_plot
````

```@raw html
</details>
```

![](winter-energy-limits-fig-5.png)

A bar below the dashed line means the group cannot run all its members at full output all day.
Southern's members have the largest combined `pmax` of any group, and its budget allows them about half a day at full output.
Bars above 48 hours are cut at 48.

## The worst winter week in other years

The same selection in other years shows how the winter energy gap and storage energy change together.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
trend = DataFrame(year = Int[], gap_gwh = Float64[], storage_gwh = Float64[])
for year in (2030, 2035, 2040, 2045)
    year_half_hours = year == YEAR ? half_hours : first(nem_half_hours(year))
    year_daily = combine(
        groupby(transform(year_half_hours, :date => ByRow(Date) => :day), :day),
        [:demand, :vre] => ((d, v) -> sum(d .- v) * 0.5 / 1000) => :gap,
    )
    winter_rows = year_daily[month.(year_daily.day) .∈ Ref(WINTER), :]
    totals = [
        sum(winter_rows.gap[start:(start+6)]) for start = 1:(nrow(winter_rows)-6) if
        winter_rows.day[start+6] - winter_rows.day[start] == Day(6)
    ]
    start_day = winter_rows.day[argmax(totals)]
    n = value_on(schedule_table(year, "ESS_n_sched"), :id_ess, ess, :n, start_day)
    emax = value_on(schedule_table(year, "ESS_emax_sched"), :id_ess, ess, :emax, start_day)
    push!(trend, (year, maximum(totals), sum(n .* emax) / 1000))
end
trend_plot = groupedbar(
    string.(trend.year),
    [trend.gap_gwh trend.storage_gwh];
    label = ["Worst winter week's energy gap" "Storage energy"],
    color = ["#000000" "#1baf7a"],
    linewidth = 0,
    ylabel = "GWh",
    title = "Worst winter week's energy gap and storage energy, Step Change",
    ylims = (0, 1.1 * maximum(trend.gap_gwh)),
    legend = :outerright,
    size = (1100, 430),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
trend_plot
````

```@raw html
</details>
```

![](winter-energy-limits-fig-6.png)

From 2030 to 2045, storage energy grows and the energy gap of the worst winter week shrinks, but the gap stays more than twice the storage energy.
At full discharge in 2040, batteries are empty after about three hours and pumped hydro after about two and a half days.
For the rest of the week, the available energy depends on the gas budgets, hydro inflows, and the remaining coal.

[Reading schedules](../tutorials/reading-schedules.md) explains the step schedules this page reads, and [Capacity, unit count, and seasonal pmax](../tutorials/capacity-unit-count-and-seasonal-pmax.md) explains `n × pmax`.
