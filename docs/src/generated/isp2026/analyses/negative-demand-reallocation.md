```@meta
EditURL = "../../../../literate/isp2026/analysis/negative_demand_reallocation.jl"
```

# 2026 ISP: South Australian negative demand

AEMO's 2026 ISP `OPSO_MODELLING_PVLITE` traces contain negative load in South East South Australia (SESA).
The comparison below uses Step Change, POE50, reference year 2017, and calendar year 2035 for Central South Australia (CSA), Northern South Australia (NSA), and South East South Australia (SESA).
The sources are `SA_<subregion>_RefYear_2017_STEP_CHANGE_POE50_OPSO_MODELLING_PVLITE.csv` from AEMO's 2026 ISP subregional demand archives, read through ParseISP's converted Parquet files.
[Demand schedules](../../../editions/isp2026-demand-schedules.md#ParseISP-demand-schedules) relates the demand outputs to AEMO's other trace components.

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

The original values are the subregional modelling-demand traces, before separating coordinated EV charging (`EVVPP`).
The adjusted values use the same function that prepares `Demand_load_modelling_poe50_sched.csv` with reallocation enabled.
The figure shows three days centred on SESA's lowest half-hour in the selected year, without averaging or smoothing.
Each panel has its own MW scale; the dates and before/after styles are shared.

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

The SA-total curves overlap even when the subregional curves differ.
The changed subregional allocation can affect flows and scarcity within SA.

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
    "At **$(instant) NEM standard time**, the half-hourly values are as follows. " *
    "Across all $(length(times)) half-hours of $(YEAR), the largest absolute change in " *
    "SA's total is **$(error_text) MW** (floating-point rounding).",
)
````

```@raw html
</details>
```

At **20 October 2035, 14:30 NEM standard time**, the half-hourly values are as follows. Across all 17520 half-hours of 2035, the largest absolute change in SA's total is **4.55e-13 MW** (floating-point rounding).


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


These curves show a transformation of the source traces, not a new dispatch simulation or a causal explanation of AEMO's negative values.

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

The regional total remains ``P - D`` at every half-hour, separately for each scenario and POE.
Half-hours without negative demand are unchanged.
Reallocation fails if a region with negative demand has missing or duplicate subregions, missing values, or a negative regional total.

ParseISP applies this step independently to `Demand_load` and `Demand_load_modelling`, after separating `EVVPP`; `EVVPP_load` and `Demand_icl` are unchanged.
Their regional sums retain the [demand identities](../../../editions/isp2026-demand-schedules.md#ParseISP-demand-schedules), but a subregion's two demand values need not differ by its `EVVPP_load`.

Pass `reallocate_negative_demand = false` to `build_ISP26_datasets` to retain AEMO's subregional modelling demand and the unadjusted `EVVPP` split, including negative values.
Use a separate `output_root` or `overwrite = true` when changing the option, because the builder reuses existing schedules by default.
