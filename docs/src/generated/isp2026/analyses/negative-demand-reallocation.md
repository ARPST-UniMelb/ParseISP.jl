```@meta
EditURL = "../../../../literate/isp2026/analysis/negative_demand_reallocation.jl"
```

# 2026 ISP: South Australian negative demand

In AEMO's `OPSO_MODELLING_PVLITE` traces, the demand of South East South Australia (SESA) is negative in some half-hours, and SESA is the only subregion where this happens ([Known issues in AEMO inputs](../reference/known-issues-in-aemo-inputs.md#Demand)).
By default, ParseISP sets these values to zero and lowers the demand of Central South Australia (CSA) and Northern South Australia (NSA) by the same total, so the demand of the region does not change.

This page shows the effect in calendar year 2035, for Step Change, POE50, and reference year 2017.
In that year, SESA's demand is negative in 3,084 of the 17,520 half-hours.
The traces are the files `SA_<subregion>_RefYear_2017_STEP_CHANGE_POE50_OPSO_MODELLING_PVLITE.csv` in AEMO's subregional demand archives.
[ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md#How-ParseISP-calculates-each-schedule) shows how ParseISP calculates the demand outputs from AEMO's traces.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Markdown
using Plots
using Printf
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

SUBREGIONS = ["CSA", "NSA", "SESA"]
YEAR = 2035
REFERENCE_YEAR = 2017
POE = 50
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
````

```@raw html
</details>
```

## Before and after reallocation

The dashed lines are AEMO's traces, and the solid lines are the demand in `Demand_load_modelling_poe50_sched.csv` after the reallocation.
Both include coordinated EV charging (`EVVPP`).
The figure shows the day with SESA's lowest half-hour of 2035, the day before, and the day after.
The panels have different MW scales.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
raw = ParseISP.read_isp2026_operational_demand_traces(
    download_root,
    SCENARIO;
    reference_year = REFERENCE_YEAR,
    poe = POE,
    target_years = [YEAR],
)
before = ParseISP._normalize_halfhour_profiles(filter(:subregion => in(SUBREGIONS), raw))
sort!(before, [:subregion, :date])
after = copy(before)
redirect_stderr(devnull) do
    ParseISP._isp2026_reallocate_negative_demand!(
        after;
        table = :dem_load_modelling,
        reference_year = REFERENCE_YEAR,
        poe = POE,
        window = YEAR,
    )
end

columns = collect(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS)
dates = collect(Date(YEAR, 1, 1):Day(1):Date(YEAR, 12, 31))
times = [DateTime(date) + Minute(30 * (h - 1)) for date in dates for h = 1:48]
series = Dict{String,NamedTuple}()
for subregion in SUBREGIONS
    original = before[before.subregion .== subregion, :]
    adjusted = after[after.subregion .== subregion, :]
    series[subregion] = (
        before = vec(permutedims(Matrix{Float64}(original[:, columns]))),
        after = vec(permutedims(Matrix{Float64}(adjusted[:, columns]))),
    )
end
series["SA total"] = (
    before = sum(series[s].before for s in SUBREGIONS),
    after = sum(series[s].after for s in SUBREGIONS),
)

lowest = argmin(series["SESA"].before)
centre = Date(times[lowest])
selected = findall(t -> centre - Day(1) <= Date(t) <= centre + Day(1), times)
ticks = collect(DateTime(centre-Day(1)):Hour(12):(DateTime(centre+Day(1))+Hour(12)))
panels = []
for name in [SUBREGIONS; "SA total"]
    values = series[name]
    panel = plot(
        times[selected],
        values.after[selected];
        label = "After reallocation",
        color = :dodgerblue3,
        linewidth = 2.5,
        title = name,
        ylabel = "Demand (MW)",
        legend = name == first(SUBREGIONS) ? :topright : false,
        xticks = (ticks, Dates.format.(ticks, "dd u\nHH:MM")),
        gridalpha = 0.15,
    )
    plot!(
        panel,
        times[selected],
        values.before[selected];
        label = "Before (AEMO)",
        color = :darkorange3,
        linestyle = :dash,
        linewidth = 2,
    )
    hline!(panel, [0]; color = :grey55, linewidth = 0.7, label = "")
    push!(panels, panel)
end
plot(
    panels...;
    layout = (4, 1),
    size = (1000, 1050),
    margin = 5Plots.mm,
    plot_title = "SA demand · Step Change · POE50 · reference year 2017 · 2035",
    xlabel = "NEM standard time",
    titlefontsize = 12,
    guidefontsize = 11,
    tickfontsize = 10,
)
````

```@raw html
</details>
```

![](negative-demand-reallocation-fig-1.png)

The SA total is the same before and after, but its division between the subregions is not, so the flows and any unserved energy inside SA can change.

## Values at SESA's minimum

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
comparison = DataFrame(
    "Subregion" => [SUBREGIONS; "SA total"],
    "Before (MW)" => [series[s].before[lowest] for s in [SUBREGIONS; "SA total"]],
    "After (MW)" => [series[s].after[lowest] for s in [SUBREGIONS; "SA total"]],
)
comparison[!, "Change (MW)"] = comparison[!, "After (MW)"] - comparison[!, "Before (MW)"]
sa_change = abs.(series["SA total"].after - series["SA total"].before)
error_mw = maximum(sa_change)
error_text = @sprintf("%.3g", error_mw)
instant = Dates.format(times[lowest], "d U yyyy, HH:MM")
Markdown.parse(
    "SESA's demand is lowest at **$(instant) NEM standard time**, and the table gives " *
    "the values of that half-hour. Over all $(length(times)) half-hours of $(YEAR), SA's " *
    "total changes by at most **$(error_text) MW**, which is floating-point rounding.",
)
````

```@raw html
</details>
```

SESA's demand is lowest at **20 October 2035, 14:30 NEM standard time**, and the table gives the values of that half-hour. Over all 17520 half-hours of 2035, SA's total changes by at most **4.55e-13 MW**, which is floating-point rounding.


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
(
    (headers, body) -> DataFrame([
        header => [row[index] for row in body] for (index, header) in enumerate(headers)
    ])
)(
    names(comparison),
    [
        [
            row[1];
            [replace(@sprintf("%.3f", value), "-0.000" => "0.000") for value in row[2:end]]
        ] for row in eachrow(comparison)
    ],
)
````

```@raw html
</details>
```

| Subregion | Before (MW) | After (MW) | Change (MW) |
|:--|:--|:--|:--|
| CSA | 2427.638 | 2232.407 | -195.231 |
| NSA | 793.625 | 729.802 | -63.823 |
| SESA | -259.055 | 0.000 | 259.055 |
| SA total | 2962.209 | 2962.209 | 0.000 |


## Reallocation method

With `reallocate_negative_demand = true` (the default), ParseISP sets negative subregional demand to zero and reduces positive demand in the same region proportionally.
For one half-hour, let ``P`` be the sum of positive subregional demands and ``D`` the magnitude of their total negative demand.
When ``D > 0``, the adjusted demand is:

```math
d'_s = \begin{cases}
0 & d_s < 0 \\
d_s (1 - D/P) & d_s \geq 0
\end{cases}
```

The regional total stays ``P - D`` in each scenario and POE, and half-hours without negative demand do not change.

ParseISP adjusts `Demand_load` and `Demand_load_modelling` separately, after it subtracts `EVVPP` to calculate `Demand_load`.
`EVVPP_load` and `Demand_icl` do not change.
The regional sums therefore follow the same [demand equations](../../../editions/isp2026-demand-schedules.md#How-ParseISP-calculates-each-schedule) as before, but the two demand values of a subregion can differ by more or less than its `EVVPP_load`.

Pass `reallocate_negative_demand = false` to `build_datasets(ISP26())` to keep AEMO's values in `Demand_load_modelling`.
Both demand schedules can then be negative in SESA.
Changing `reallocate_negative_demand` stops a build into an existing `output_root` with an error, so a build with a different setting needs a separate `output_root`, or `overwrite = true`, which deletes the existing dataset.
