```@meta
EditURL = "../../../../literate/isp2026/analysis/hydro_inflow_by_financial_year.jl"
```

# 2026 ISP: Hydro inflow by financial year

AEMO's 2026 ISP `RefYear5000` hydro traces give each financial year the natural inflow of one hydrological year.
The totals below compare the financial years, first over all sources and then by NEM region, and measure how dry AEMO's dry year is against the other years.

## Which year is the dry year

[2026 ISP PLEXOS Model Instructions, p. 6, Table 1](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6) gives each planning year one hydrological reference year.
Planning year 2025–26 takes the 2006–07 dry year, 2026–27 takes 2010–11, and the 16-year sequence then repeats.
The Tasmanian and half-hourly traces start on 1 July 2026, so they do not cover 2025–26. Within them, the dry year appears once, as its repeat in **2041–42**.
The model XML defines a `Run Mode` attribute with `Normal` and `Dry` values, but no object in the model sets it, so it does not change the inflows.
[Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) shows the hydrological year of every planning year.

## Data

The inflows come from the 22 natural inflow traces in `2026 ISP Model/2026 ISP Step Change/Traces/hydro/`.

| Trace family | Storages | Interval |
|---|---|---|
| `DailyNaturalInflow_*` | 10 Tasmanian storages | Daily |
| `HalfHourlyNaturalInflow_*` | Blowering, Dartmouth, Eildon, Hume Dam, Koombaloomba Dam, Kuranda Weir | Half-hourly |
| `MonthlyNaturalInflow_*` | 6 Snowy storages | Daily rows holding one value per month |

Every value is a rate in m³/s.
All three scenarios use the same inflows. The figures use Step Change.
`MaxEnergyYear_RefYear5000_Flat.csv` holds annual energy limits rather than inflows, and [Annual energy limits](#Annual-energy-limits) compares it separately.

Every trace covers the 25 financial years from 2026–27 to 2050–51.
The 16-year sequence repeats inside them: 2042–43 to 2050–51 repeat 2026–27 to 2034–35, and 2040–41 repeats 2035–36, both using 2019–20.
The comparison counts each hydrological year once, at the first financial year that uses it, which leaves 15 financial years from 2026–27 to 2041–42.
Every mean and rank below is over these 15 years.
Two gaps fall inside the dry year. Every Tasmanian trace skips 28 June 2042, and Kuranda Weir skips 1 July to 3 August 2041.
Each missing day holds the previous value, as in ParseISP's hydro schedule.
The Snowy net inflows include negative values, which are kept as published.

Each financial year is summed in two units:

- **Volume (GL)**: the daily mean rate × 86,400 s, summed over the year.
- **Energy equivalent (GWh)**: the same rate × the storage's released `Efficiency Incr` (MW per m³/s) × 24 h, summed over the year. `ParseISP.HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S` and `ParseISP.HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S` hold the coefficients.

The two units rank the years differently.
A cubic metre at Poatina (25.9 MW per m³/s) is worth about 100 times one at Hume Dam (0.24 MW per m³/s), so volume is dominated by the large low-head Murray storages, and energy by high-head Tasmania and Snowy.
The energy equivalent uses only the head storage's coefficient, so it understates the energy a cascade can generate. The Tasmanian comparison quantifies the difference.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Plots
using Printf
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

SCENARIO = 2
FIRST_FY = 2026
LAST_FY = 2050
FINANCIAL_YEARS = collect(FIRST_FY:LAST_FY)
DRY_FY = 2041
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]
REGIONS = ["QLD", "NSW", "VIC", "TAS"]
VOLUME_COLOR = "#2a78d6"
ENERGY_COLOR = "#eb6834"

financial_year(date) = month(date) >= 7 ? year(date) : year(date) - 1
fy_label(start) = "$(start)–$(lpad(string(mod(start + 1, 100)), 2, '0'))"
rounded(table, digits) = transform(
    table,
    names(table, Float64) .=> (column -> round.(column; digits));
    renamecols = false,
)

function hydro_year_label(start)
    token = ParseISP._isp_hydro_clock_year(2026, start)
    token isa Integer ? fy_label(token - 1) : "2006–07 dry"
end
````

```@raw html
</details>
```

Read one trace as one rate per day. A half-hourly trace keeps its daily mean and its last half-hour, because a missing day holds the last value before it.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function read_daily_rates(path, scenario)
    family = ParseISP._isp2026_hydro_trace_family(basename(path))
    table =
        family === :daily ? ParseISP.read_isp2026_hydro_daily_trace(path, scenario) :
        family === :half_hourly ?
        ParseISP.read_isp2026_hydro_halfhourly_trace(path, scenario) :
        ParseISP.read_isp2026_hydro_daily_value_trace(path, scenario)
    dates = Date.(table.Year, table.Month, table.Day)
    if family === :half_hourly
        rates = Matrix{Float64}(table[!, HALF_HOURS])
        mean_rate, last_rate = vec(mean(rates; dims = 2)), rates[:, end]
    else
        mean_rate = Float64.(table[!, family === :daily ? :Inflows : :value])
        last_rate = mean_rate
    end
    return (
        storage = String(table.hydro_asset[1]),
        family,
        rates = Dict(zip(dates, zip(mean_rate, last_rate))),
    )
end
````

```@raw html
</details>
```

Fill each missing day with the last value before it, as ParseISP's step schedule does.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function filled_daily_rates(rates, first_day, last_day)
    days = collect(first_day:Day(1):last_day)
    values = Float64[]
    filled = Date[]
    held = nothing
    for day in days
        if haskey(rates, day)
            push!(values, rates[day][1])
            held = rates[day][2]
        else
            held === nothing && error("trace has no value on or before $(day)")
            push!(values, held)
            push!(filled, day)
        end
    end
    return days, values, filled
end

trace_paths(scenario) = filter(
    path -> !startswith(basename(path), "MaxEnergyYear"),
    ParseISP.discover_isp2026_hydro_trace_files(download_root, scenario),
)

traces =
    Dict(scenario => read_daily_rates.(trace_paths(scenario), scenario) for scenario = 1:3)
scenarios_identical = all(
    [trace.rates for trace in traces[scenario]] == [trace.rates for trace in traces[SCENARIO]]
    for scenario = 1:3
)
scenarios_identical || error("2026 ISP hydro inflow traces differ between scenarios")

window_start, window_end = Date(FIRST_FY, 7, 1), Date(LAST_FY + 1, 6, 30)
daily = DataFrame(storage = String[], family = Symbol[], date = Date[], rate = Float64[])
filled_days =
    DataFrame(storage = String[], first_day = Date[], last_day = Date[], days = Int[])
for trace in traces[SCENARIO]
    days, values, filled = filled_daily_rates(trace.rates, window_start, window_end)
    append!(
        daily,
        DataFrame(
            storage = trace.storage,
            family = trace.family,
            date = days,
            rate = values,
        ),
    )
    isempty(filled) ||
        push!(filled_days, (trace.storage, first(filled), last(filled), length(filled)))
end
EFFICIENCY = merge(
    ParseISP.HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S,
    ParseISP.HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S,
)
daily.fy = financial_year.(daily.date)
daily.gl = daily.rate .* 86_400 ./ 1e6
daily.gwh = daily.rate .* getindex.(Ref(EFFICIENCY), daily.storage) .* 24 ./ 1e3
COMPARED_FYS = unique(hydro_year_label, FINANCIAL_YEARS)
N_YEARS = length(COMPARED_FYS)
filter!(:fy => in(COMPARED_FYS), daily)
````

```@raw html
</details>
```

Rank 1 is the driest year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rank_from_driest(values, value) = count(<(value), values) + 1
````

```@raw html
</details>
```

The filled days are:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
combine(
    groupby(filled_days, [:first_day, :last_day, :days]),
    :storage => (storages -> join(sort(storages), ", ")) => :storages,
)
````

```@raw html
</details>
```

| first_day | last_day | days | storages |
|:--|:--|--:|:--|
| 2042-06-28 | 2042-06-28 | 1 | AnthonyPieman, Gordon, JohnButters, LowerDerwent, MerseyForthLower, MerseyForthUpper, Poatina, Tarraleah, Trevallyn, Tungatinah |
| 2041-07-01 | 2041-08-03 | 34 | Kuranda Weir |


## All sources by financial year

The figure sets each financial year against the mean of the 15 years, in volume and in energy equivalent.
Each label gives the financial year and, in brackets, its hydrological year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
totals = combine(groupby(daily, :fy), :gl => sum => :volume_gl, :gwh => sum => :energy_gwh)
totals.hydro_year = hydro_year_label.(totals.fy)
totals.volume_pct = 100 .* totals.volume_gl ./ mean(totals.volume_gl)
totals.energy_pct = 100 .* totals.energy_gwh ./ mean(totals.energy_gwh)
totals.volume_rank = rank_from_driest.(Ref(totals.volume_gl), totals.volume_gl)
totals.energy_rank = rank_from_driest.(Ref(totals.energy_gwh), totals.energy_gwh)

function totals_figure(totals)
    x = 1:nrow(totals)
    dry = findfirst(==(DRY_FY), totals.fy)
    labels =
        ["$(fy_label(fy)) ($(hydro)) " for (fy, hydro) in zip(totals.fy, totals.hydro_year)]
    figure = plot(;
        size = (1300, 560),
        ylabel = "% of $(N_YEARS)-year mean",
        xticks = (x, labels),
        xrotation = 60,
        xtickfontsize = 7,
        legend = :topright,
        grid = :y,
        gridalpha = 0.25,
        framestyle = :axes,
        bottom_margin = 14Plots.mm,
        left_margin = 6Plots.mm,
        ylims = (0, 1.08 * maximum([totals.volume_pct; totals.energy_pct])),
    )
    vspan!(figure, [dry - 0.5, dry + 0.5]; color = "#d9d8d4", alpha = 0.6, label = "")
    bar!(
        figure,
        x .- 0.2,
        totals.volume_pct;
        bar_width = 0.38,
        color = VOLUME_COLOR,
        linecolor = :white,
        label = "Volume (GL)",
    )
    bar!(
        figure,
        x .+ 0.2,
        totals.energy_pct;
        bar_width = 0.38,
        color = ENERGY_COLOR,
        linecolor = :white,
        label = "Energy equivalent (GWh)",
    )
    hline!(figure, [100]; color = :black, linestyle = :dash, linewidth = 1, label = "")
    annotate!(
        figure,
        dry,
        1.04 * maximum([totals.volume_pct; totals.energy_pct]),
        text("2006–07 dry year", 8, :center),
    )
    return figure
end

totals_figure(totals)
````

```@raw html
</details>
```

![](hydro-inflow-by-financial-year-fig-1.png)

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
dry_total = only(eachrow(totals[totals.fy .== DRY_FY, :]))
first_year = only(eachrow(totals[totals.fy .== FIRST_FY, :]))
year_name(row) = "$(fy_label(row.fy)) ($(row.hydro_year))"
summary = DataFrame(
    measure = ["Energy equivalent (GWh)", "Volume (GL)"],
    dry_year_total = [dry_total.energy_gwh, dry_total.volume_gl],
    dry_year_pct_of_mean = [dry_total.energy_pct, dry_total.volume_pct],
    dry_year_rank = [dry_total.energy_rank, dry_total.volume_rank],
    driest_year = year_name.([
        totals[argmin(totals.energy_gwh), :],
        totals[argmin(totals.volume_gl), :],
    ]),
    wettest_year = year_name.([
        totals[argmax(totals.energy_gwh), :],
        totals[argmax(totals.volume_gl), :],
    ]),
    fy2026_27_pct_of_mean = [first_year.energy_pct, first_year.volume_pct],
)
rounded(summary, 1)
````

```@raw html
</details>
```

| measure | dry_year_total | dry_year_pct_of_mean | dry_year_rank | driest_year | wettest_year | fy2026_27_pct_of_mean |
|:--|--:|--:|--:|:--|:--|--:|
| Energy equivalent (GWh) | 9535.7 | 79.2 | 1 | 2041–42 (2006–07 dry) | 2026–27 (2010–11) | 124.8 |
| Volume (GL) | 15369.3 | 90.7 | 3 | 2036–37 (2020–21) | 2038–39 (2022–23) | 106.3 |


The rank counts from the driest year, so rank 1 is the driest of the 15.

- In energy, 2041–42 is the driest year, about a fifth below the mean.
- In volume, it ranks only third driest, about a tenth below the mean. 2036–37 (2020–21 hydrology) carries the least water.
- 2026–27, the first year of the traces, takes the 2010–11 hydrology. It is the wettest year in energy, about a quarter above the mean.


## Checks against AEMO's tables

The Snowy monthly traces start on 1 July 2020, so they also cover 2025–26, the planning year Table 1 gives the dry year.
The table compares the six Snowy storages in 2025–26 with 2041–42, and 2041–42 with the closest other year in the window.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
snowy = DataFrame(storage = String[], fy = Int[], gl = Float64[])
for trace in traces[SCENARIO]
    trace.family === :daily_value || continue
    for (day, (rate, _)) in trace.rates
        FIRST_FY - 1 <= financial_year(day) <= LAST_FY &&
            push!(snowy, (trace.storage, financial_year(day), rate * 86_400 / 1e6))
    end
end
snowy_years =
    unstack(combine(groupby(snowy, [:storage, :fy]), :gl => sum => :gl), :storage, :fy, :gl)
largest_difference(fy) =
    maximum(abs.(snowy_years[!, string(fy)] .- snowy_years[!, string(DRY_FY)]))
rounded(
    DataFrame(
        comparison = [
            "2025–26 against 2041–42",
            "Closest other financial year against 2041–42",
        ],
        largest_storage_difference_gl = [
            largest_difference(FIRST_FY - 1),
            minimum(largest_difference(fy) for fy in COMPARED_FYS if fy != DRY_FY),
        ],
    ),
    3,
)
````

```@raw html
</details>
```

| comparison | largest_storage_difference_gl |
|:--|--:|
| 2025–26 against 2041–42 | 0.0 |
| Closest other financial year against 2041–42 | 162.148 |


2041–42 repeats 2025–26 exactly, and every other year differs from it by more than 100 GL in at least one storage.


The inputs workbook's [Hydro Scheme Inflows](../reference/sources/inputs_and_assumptions/hydro-scheme-inflows.md) sheet gives each hydro scheme's annual inflow for every hydrological year, including a `2007 (Dry)` row.
Six of its blocks are single storages with a half-hourly trace.
The next table compares each of those storages, in each of the 15 financial years, with the workbook row for that year's hydrological year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inputs_workbook = ParseISP.read_isp2026_inputs_workbook(
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm"),
)
scheme_inflows = ParseISP.read_isp2026_hydro_scheme_inflows(inputs_workbook)
scheme_total(scheme, token) = only(
    scheme_inflows[
        (scheme_inflows.hydro_source .== scheme) .& (string.(
            scheme_inflows."Reference Year (FYE)",
        ) .== string(token)),
        "Annual Total",
    ],
)
SCHEME_OF_STORAGE = Dict(
    "Blowering" => "Blowering",
    "Hume Dam" => "Hume",
    "Eildon" => "Eildon",
    "Dartmouth" => "Dartmouth",
    "Koombaloomba Dam" => "Kareeya",
    "Kuranda Weir" => "Barron Gorge (Kuranda Weir)",
)
first_cycle = FIRST_FY:(FIRST_FY+15)
storage_years =
    combine(groupby(daily, [:storage, :fy]), :gl => sum => :gl, :gwh => sum => :gwh)
scheme_check = filter(
    row -> haskey(SCHEME_OF_STORAGE, row.storage) && row.fy in first_cycle,
    storage_years,
)
scheme_check.workbook_gl = [
    scheme_total(
        SCHEME_OF_STORAGE[row.storage],
        ParseISP._isp_hydro_clock_year(2026, row.fy),
    ) for row in eachrow(scheme_check)
]
scheme_check.difference_pct =
    100 .* abs.(scheme_check.gl .- scheme_check.workbook_gl) ./ scheme_check.workbook_gl
worst = combine(
    groupby(scheme_check, :storage),
    :difference_pct => maximum => :largest_difference_pct,
    [:difference_pct, :fy] =>
        ((difference, fy) -> fy_label(fy[argmax(difference)])) => :in_financial_year,
)
rounded(sort(worst, :storage), 2)
````

```@raw html
</details>
```

| storage | largest_difference_pct | in_financial_year |
|:--|--:|:--|
| Blowering | 0.31 | 2039–40 |
| Dartmouth | 0.0 | 2033–34 |
| Eildon | 0.0 | 2032–33 |
| Hume Dam | 0.0 | 2033–34 |
| Koombaloomba Dam | 0.0 | 2038–39 |
| Kuranda Weir | 2.76 | 2041–42 |


Each trace is within 0.4% of its workbook row in every year.
The exception is Kuranda Weir in 2041–42, where the 34 held days put the year about 3% above the workbook value.


The workbook also gives the Hydro Tasmania scheme inflow in GWh.
The last table compares it with the energy equivalent of the 10 Tasmanian traces in each of the 15 years.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
tasmania_storages =
    Set(trace.storage for trace in traces[SCENARIO] if trace.family === :daily)
tasmania = combine(
    groupby(
        filter(
            row -> row.storage in tasmania_storages && row.fy in first_cycle,
            storage_years,
        ),
        :fy,
    ),
    :gwh => sum => :trace_gwh,
)
tasmania.workbook_gwh = [
    scheme_total("Hydro Tasmania Scheme", ParseISP._isp_hydro_clock_year(2026, fy)) for
    fy in tasmania.fy
]
tasmania.ratio = tasmania.trace_gwh ./ tasmania.workbook_gwh
rounded(
    DataFrame(
        smallest_ratio = minimum(tasmania.ratio),
        largest_ratio = maximum(tasmania.ratio),
        driest_by_trace = fy_label(tasmania.fy[argmin(tasmania.trace_gwh)]),
        driest_by_workbook = fy_label(tasmania.fy[argmin(tasmania.workbook_gwh)]),
    ),
    3,
)
````

```@raw html
</details>
```

| smallest_ratio | largest_ratio | driest_by_trace | driest_by_workbook |
|--:|--:|:--|:--|
| 0.834 | 0.865 | 2041–42 | 2041–42 |


The energy equivalent is about 85% of the workbook's scheme inflow in every year, so it ranks the years the same way but understates the energy the cascade generates.


## Annual energy limits

`MaxEnergyYear_RefYear5000_Flat.csv` gives an annual energy limit in GWh for 41 hydro units, with one row per financial year.
ParseISP applies it only to the units without an inflow trace, such as the Kiewa stations and Lake Echo.
Its `Year` column names the year the financial year ends, so row 2027 is 2026–27.
Rows 2020 and 2025 are identical, and read as ending years both are the 2019–20 hydrological year, which the 16-year cycle holds twice.
Read as starting years, they would be 2020–21 and the 2006–07 dry year.
The table sums the limits of all units, leaving out the Trevallyn `_summer` and `_winter` columns, from 2025–26 to 2041–42.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
max_energy_path = only(
    filter(
        path -> startswith(basename(path), "MaxEnergyYear"),
        ParseISP.discover_isp2026_hydro_trace_files(download_root, SCENARIO),
    ),
)
max_energy = ParseISP.read_isp2026_hydro_max_energy_year(max_energy_path, SCENARIO)
unit_columns = filter(
    column -> !endswith(column, "_summer") && !endswith(column, "_winter"),
    names(max_energy)[(findfirst(==("Year"), names(max_energy))+1):end],
)
annual = DataFrame(
    year_label = max_energy.Year,
    fy = max_energy.Year .- 1,
    total_gwh = [
        sum(skipmissing(collect(row[unit_columns]))) for row in eachrow(max_energy)
    ],
)
annual_mean = mean(annual.total_gwh[in.(annual.fy, Ref(COMPARED_FYS))])
annual.pct_of_mean = 100 .* annual.total_gwh ./ annual_mean
annual_cycle = filter(row -> FIRST_FY - 1 <= row.fy <= DRY_FY, annual)
rounded(
    select(
        annual_cycle,
        :year_label,
        :fy => ByRow(fy_label) => :financial_year,
        :fy => ByRow(hydro_year_label) => :hydro_year,
        :total_gwh,
        :pct_of_mean,
    ),
    1,
)
````

```@raw html
</details>
```

| year_label | financial_year | hydro_year | total_gwh | pct_of_mean |
|--:|:--|:--|--:|--:|
| 2026 | 2025–26 | 2006–07 dry | 3283.5 | 65.9 |
| 2027 | 2026–27 | 2010–11 | 5911.6 | 118.6 |
| 2028 | 2027–28 | 2011–12 | 5195.9 | 104.3 |
| 2029 | 2028–29 | 2012–13 | 4154.9 | 83.4 |
| 2030 | 2029–30 | 2013–14 | 6394.0 | 128.3 |
| 2031 | 2030–31 | 2014–15 | 4598.7 | 92.3 |
| 2032 | 2031–32 | 2015–16 | 5130.6 | 102.9 |
| 2033 | 2032–33 | 2016–17 | 5552.5 | 111.4 |
| 2034 | 2033–34 | 2017–18 | 4597.3 | 92.2 |
| 2035 | 2034–35 | 2018–19 | 5212.0 | 104.6 |
| 2036 | 2035–36 | 2019–20 | 5127.9 | 102.9 |
| 2037 | 2036–37 | 2020–21 | 4329.7 | 86.9 |
| 2038 | 2037–38 | 2021–22 | 5202.2 | 104.4 |
| 2039 | 2038–39 | 2022–23 | 6298.2 | 126.4 |
| 2040 | 2039–40 | 2023–24 | 3768.4 | 75.6 |
| 2041 | 2040–41 | 2019–20 | 5127.9 | 102.9 |
| 2042 | 2041–42 | 2006–07 dry | 3283.5 | 65.9 |


The limits are lowest in the dry year, at about two thirds of the mean, in rows 2026 and 2042, which are 2025–26 and 2041–42.
Read as a starting year, row 2026 would place the drought in 2026–27.
Read as an ending year, 2026–27 is row 2027, one of the higher limits.


## By region

Each storage is assigned to the NEM region of the stations it feeds.
`ParseISP.HYDRO2026_TRACE_GENERATORS` and `ParseISP.HYDRO2026_ESS_TRACE_GENERATORS` list those stations, and the built `Generator.csv`, `ESS.csv`, and `Bus.csv` give their regions.
Hume Dam feeds one station in NSW and one in VIC, so its inflow is split by their capacity, as ParseISP's hydro schedule splits it.
Geehi feeds the Murray stations, which sit in the VIC region although the storage is in New South Wales.
Tantangara and Talbingo feed Snowy 2.0 and Tumut 3, both in NSW.
South Australia has no hydro inflow trace.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
isdir(dataset_root) || error(
    "Built 2026 static tables not found in $(dataset_root); build them with " *
    "build_ISP26_datasets first.",
)
area_names = Dict(id => String(name) for (name, id) in pairs(ParseISP.AREA_ID_BY_NAME))
bus_region = Dict(
    row.id_bus => area_names[row.id_area] for
    row in eachrow(ParseISP.read_table(dataset_root, "Bus"))
)
station_rows = vcat(
    select(
        ParseISP.read_table(dataset_root, "Generator"),
        :alias,
        :id_bus,
        [:capacity, :n] => ByRow(*) => :capacity,
    ),
    select(
        ParseISP.read_table(dataset_root, "ESS"),
        :alias,
        :id_bus,
        [:capacity, :n] => ByRow(*) => :capacity,
    ),
)
station_rows.region = [bus_region[id] for id in station_rows.id_bus]
members =
    merge(ParseISP.HYDRO2026_TRACE_GENERATORS, ParseISP.HYDRO2026_ESS_TRACE_GENERATORS)
storage_regions = DataFrame(storage = String[], region = String[], share = Float64[])
for (storage, aliases) in members
    stations = station_rows[in.(station_rows.alias, Ref(Set(aliases))), :]
    nrow(stations) == length(aliases) ||
        error("$(storage): not every member station is in the static tables")
    by_region = combine(groupby(stations, :region), :capacity => sum => :capacity)
    for row in eachrow(by_region)
        share = nrow(by_region) == 1 ? 1.0 : row.capacity / sum(by_region.capacity)
        push!(storage_regions, (storage, row.region, share))
    end
end

regional = innerjoin(daily, storage_regions; on = :storage)
regional.gl .*= regional.share
regional.gwh .*= regional.share
by_region = combine(
    groupby(regional, [:region, :fy]),
    :gl => sum => :volume_gl,
    :gwh => sum => :energy_gwh,
)
transform!(
    groupby(by_region, :region),
    :volume_gl => (v -> 100 .* v ./ mean(v)) => :volume_pct,
    :energy_gwh => (v -> 100 .* v ./ mean(v)) => :energy_pct,
)
sort!(by_region, [:region, :fy])
sort(
    combine(
        groupby(storage_regions, :region),
        :storage => (storages -> join(sort(storages), ", ")) => :storages,
    ),
    :region,
)
````

```@raw html
</details>
```

| region | storages |
|:--|:--|
| NSW | Blowering, Guthega, Hume Dam, Talbingo, Tantangara, Tumut, Tumut 2 |
| QLD | Koombaloomba Dam, Kuranda Weir |
| TAS | AnthonyPieman, Gordon, JohnButters, LowerDerwent, MerseyForthLower, MerseyForthUpper, Poatina, Tarraleah, Trevallyn, Tungatinah |
| VIC | Dartmouth, Eildon, Geehi, Hume Dam |


The heat map gives each region's energy equivalent as a percentage of that region's own 15-year mean.
Brown cells are drier than the region's mean, and blue cells are wetter.
The colour scale stops at 50% and 150%, and the number in each cell gives the value.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function region_heatmap(by_region)
    matrix = [
        only(
            by_region[(by_region.region .== region) .& (by_region.fy .== fy), :energy_pct],
        ) for region in REGIONS, fy in COMPARED_FYS
    ]
    figure = heatmap(
        1:N_YEARS,
        1:length(REGIONS),
        clamp.(matrix, 50, 150);
        color = cgrad(:BrBG),
        clims = (50, 150),
        size = (1300, 360),
        xticks = (1:N_YEARS, fy_label.(COMPARED_FYS)),
        yticks = (1:length(REGIONS), REGIONS),
        xrotation = 60,
        xtickfontsize = 7,
        colorbar_title = "% of region mean",
        bottom_margin = 8Plots.mm,
        left_margin = 4Plots.mm,
        framestyle = :box,
    )
    for (i, _) in enumerate(REGIONS), (j, _) in enumerate(COMPARED_FYS)
        value = matrix[i, j]
        annotate!(
            figure,
            j,
            i,
            text(@sprintf("%.0f", value), 6, abs(value - 100) > 35 ? :white : :black),
        )
    end
    dry = findfirst(==(DRY_FY), COMPARED_FYS)
    plot!(
        figure,
        [dry - 0.5, dry + 0.5, dry + 0.5, dry - 0.5, dry - 0.5],
        [0.5, 0.5, length(REGIONS) + 0.5, length(REGIONS) + 0.5, 0.5];
        color = :black,
        linewidth = 2,
        label = "",
    )
    return figure
end

region_heatmap(by_region)
````

```@raw html
</details>
```

![](hydro-inflow-by-financial-year-fig-2.png)

The table gives the dry year in each region, with its rank among the 15 years (1 is the driest).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function dry_year_row(region)
    rows = by_region[by_region.region .== region, :]
    dry = rows[rows.fy .== DRY_FY, :][1, :]
    driest = rows[argmin(rows.energy_gwh), :]
    return (
        region = region,
        energy_gwh = dry.energy_gwh,
        energy_pct_of_mean = dry.energy_pct,
        energy_rank = rank_from_driest(rows.energy_gwh, dry.energy_gwh),
        volume_gl = dry.volume_gl,
        volume_pct_of_mean = dry.volume_pct,
        volume_rank = rank_from_driest(rows.volume_gl, dry.volume_gl),
        driest_energy_year = "$(fy_label(driest.fy)) ($(hydro_year_label(driest.fy)))",
    )
end
dry_by_region = DataFrame(dry_year_row.(REGIONS))
rounded(dry_by_region, 1)
````

```@raw html
</details>
```

| region | energy_gwh | energy_pct_of_mean | energy_rank | volume_gl | volume_pct_of_mean | volume_rank | driest_energy_year |
|:--|--:|--:|--:|--:|--:|--:|:--|
| QLD | 1232.8 | 103.8 | 12 | 1465.8 | 97.4 | 10 | 2031–32 (2015–16) |
| NSW | 1153.5 | 75.7 | 2 | 4099.2 | 85.6 | 5 | 2030–31 (2014–15) |
| VIC | 1944.3 | 105.2 | 10 | 5525.1 | 112.9 | 12 | 2027–28 (2011–12) |
| TAS | 5205.1 | 69.5 | 1 | 4279.2 | 74.3 | 1 | 2041–42 (2006–07 dry) |


The dry year is a Tasmanian and Snowy drought.
Tasmania has its driest year, and NSW, whose inflow is mostly the Snowy storages, its second driest.
Victoria and Queensland are above their means in 2041–42.

The table below gives each storage's inflow in 2026–27 and 2041–42 as a percentage of that storage's 15-year mean, with each year's rank from the driest.
It shows where the regional totals come from.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia

storage_label = Dict(
    group.storage[1] => join(sort(group.region), ", ") for
    group in groupby(storage_regions, :storage)
)
function storage_row(group)
    year_pct(fy) = 100 * only(group.gl[group.fy .== fy]) / mean(group.gl)
    year_rank(fy) = rank_from_driest(group.gl, only(group.gl[group.fy .== fy]))
    return (
        region = storage_label[group.storage[1]],
        storage = group.storage[1],
        mean_gl = mean(group.gl),
        fy2026_27_pct = year_pct(FIRST_FY),
        fy2026_27_rank = year_rank(FIRST_FY),
        fy2041_42_pct = year_pct(DRY_FY),
        fy2041_42_rank = year_rank(DRY_FY),
    )
end
storages = sort(
    DataFrame(storage_row.(collect(groupby(storage_years, :storage)))),
    [:region, :storage],
)
rounded(storages, 1)
````

```@raw html
</details>
```

| region | storage | mean_gl | fy2026_27_pct | fy2026_27_rank | fy2041_42_pct | fy2041_42_rank |
|:--|:--|--:|--:|--:|--:|--:|
| NSW | Blowering | 1418.8 | 68.6 | 2 | 84.2 | 5 |
| NSW | Guthega | 261.6 | 142.2 | 14 | 46.4 | 1 |
| NSW | Talbingo | 122.7 | 194.2 | 15 | 11.8 | 1 |
| NSW | Tantangara | 220.5 | 189.5 | 15 | 20.8 | 1 |
| NSW | Tumut | 705.4 | 83.9 | 6 | 118.0 | 11 |
| NSW | Tumut 2 | 19.9 | 168.0 | 15 | 31.3 | 1 |
| NSW, VIC | Hume Dam | 4075.3 | 93.8 | 7 | 92.5 | 6 |
| QLD | Koombaloomba Dam | 715.2 | 185.3 | 15 | 132.0 | 13 |
| QLD | Kuranda Weir | 789.1 | 240.7 | 14 | 66.1 | 8 |
| TAS | AnthonyPieman | 1825.1 | 104.0 | 10 | 80.3 | 1 |
| TAS | Gordon | 1110.8 | 102.3 | 9 | 84.1 | 2 |
| TAS | JohnButters | 549.0 | 99.7 | 9 | 79.1 | 1 |
| TAS | LowerDerwent | 198.2 | 102.5 | 8 | 59.1 | 2 |
| TAS | MerseyForthLower | 465.2 | 128.2 | 15 | 70.4 | 2 |
| TAS | MerseyForthUpper | 111.2 | 121.1 | 14 | 63.5 | 1 |
| TAS | Poatina | 172.5 | 141.4 | 15 | 46.5 | 1 |
| TAS | Tarraleah | 521.5 | 100.4 | 9 | 97.5 | 4 |
| TAS | Trevallyn | 412.8 | 189.3 | 14 | 31.2 | 1 |
| TAS | Tungatinah | 392.7 | 116.7 | 11 | 53.9 | 2 |
| VIC | Dartmouth | 809.6 | 11.6 | 1 | 287.8 | 15 |
| VIC | Eildon | 1072.9 | 23.2 | 1 | 64.2 | 3 |
| VIC | Geehi | 974.2 | 151.6 | 15 | 63.8 | 1 |


In the dry year, Dartmouth has its largest inflow of the 15 years, about three times its mean, and the workbook's `2007 (Dry)` row gives the same value.
This runs against the observed record. Total River Murray system inflow in the 2006–07 water year was 935 GL ([River Murray Water Resources Report, Issue 8, 12 October 2007](https://www.waterconnect.sa.gov.au/Content/Flow%20Reports/DEW/RM-Flow-Report-20071012.pdf)), the lowest in 116 years ([Issue 4, 17 August 2007](https://www.waterconnect.sa.gov.au/Content/Flow%20Reports/DEW/RM-Flow-Report-20070817.pdf)).
Dartmouth Reservoir is one of the system's main storages. Its published inflow peaks in that year, when River Murray system inflow was at its lowest.
Dartmouth and Eildon instead have their smallest inflow in 2026–27, but the wet Murray stations fed by Geehi keep Victoria's total above its mean in that year.


## Through the dry year

The figure sets the monthly energy equivalent of the dry year against the range of the 15 years in each region.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
by_month = combine(
    groupby(transform(regional, :date => ByRow(month) => :month), [:region, :fy, :month]),
    :gwh => sum => :energy_gwh,
)
MONTH_ORDER = [7:12; 1:6]
MONTH_LABELS = [first(Dates.monthabbr(m)) for m in MONTH_ORDER]

function monthly_panel(region)
    rows = by_month[by_month.region .== region, :]
    month_values(m) = rows[rows.month .== m, :]
    low = [minimum(month_values(m).energy_gwh) for m in MONTH_ORDER]
    high = [maximum(month_values(m).energy_gwh) for m in MONTH_ORDER]
    average = [mean(month_values(m).energy_gwh) for m in MONTH_ORDER]
    dry = [
        only(month_values(m)[month_values(m).fy .== DRY_FY, :energy_gwh]) for
        m in MONTH_ORDER
    ]
    x = 1:12
    panel = plot(
        x,
        low;
        fillrange = high,
        fillalpha = 0.25,
        color = VOLUME_COLOR,
        linealpha = 0,
        label = "Range of $(N_YEARS) years",
        title = region,
        titlefontsize = 10,
        xticks = (x, MONTH_LABELS),
        ylabel = "GWh",
        legend = region == "TAS" ? :top : false,
        legendfontsize = 7,
        grid = :y,
        gridalpha = 0.25,
    )
    plot!(
        panel,
        x,
        average;
        color = VOLUME_COLOR,
        linewidth = 2,
        label = "$(N_YEARS)-year mean",
    )
    plot!(
        panel,
        x,
        dry;
        color = ENERGY_COLOR,
        linewidth = 2,
        marker = :circle,
        markersize = 3,
        markerstrokewidth = 0,
        label = "2041–42 (2006–07 dry)",
    )
    return panel
end

plot(
    monthly_panel.(REGIONS)...;
    layout = (1, 4),
    size = (1300, 340),
    left_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
````

```@raw html
</details>
```

![](hydro-inflow-by-financial-year-fig-3.png)

Split at 1 January, the dry year's shortfall is already present in its first half.
The table gives each half of the dry year as a percentage of the same half's 15-year mean in energy, and its rank among the 15 years (1 is the lowest).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
half_year(date) = month(date) >= 7 ? "Jul–Dec" : "Jan–Jun"
function half_year_shares(table, key)
    halves = combine(
        groupby(transform(table, :date => ByRow(half_year) => :half), [key, :half, :fy]),
        :gwh => sum => :gwh,
    )
    return combine(groupby(halves, [key, :half])) do rows
        dry = only(rows.gwh[rows.fy .== DRY_FY])
        (pct = 100 * dry / mean(rows.gwh), rank = rank_from_driest(rows.gwh, dry))
    end
end
all_regions = transform(regional, :region => ByRow(_ -> "All") => :region)
region_halves =
    vcat(half_year_shares(all_regions, :region), half_year_shares(regional, :region))
snowy = transform(
    daily[daily.family .== :daily_value, :],
    :storage => ByRow(_ -> "Snowy") => :region,
)
append!(region_halves, half_year_shares(snowy, :region))
storage_halves = half_year_shares(daily, :storage)
half_table = DataFrame(region = ["All"; REGIONS; "Snowy"])
for half in ["Jul–Dec", "Jan–Jun"],
    (column, label) in ((:pct, "% of mean"), (:rank, "rank"))

    rows = region_halves[region_halves.half .== half, :]
    half_table[!, "$(half) $(label)"] =
        [only(rows[rows.region .== region, column]) for region in half_table.region]
end
rounded(half_table, 0)
````

```@raw html
</details>
```

| region | Jul–Dec % of mean | Jul–Dec rank | Jan–Jun % of mean | Jan–Jun rank |
|:--|--:|--:|--:|--:|
| All | 77.0 | 3 | 82.0 | 3 |
| QLD | 142.0 | 13 | 86.0 | 8 |
| NSW | 64.0 | 1 | 92.0 | 8 |
| VIC | 130.0 | 14 | 78.0 | 3 |
| TAS | 64.0 | 2 | 80.0 | 4 |
| Snowy | 65.0 | 2 | 71.0 | 2 |


TAS and NSW already have their lowest or second-lowest July to December of the 15 years.
The Murray storages behave differently. Geehi, Hume Dam, and Eildon stay above 80% of their mean before January, then have their second-lowest January to June.
The VIC total is above its mean in the first half because Dartmouth's dry-year inflow is the largest of the 15 years in both halves.
Across all sources, April and June are the lowest months of the 15 years.

The Snowy row sums the six Snowy storages, which feed stations in both NSW and VIC. Snowy inflow is low in both halves.
The NSW January to June total is near its mean only because Tumut's January inflow is the largest of the 15 years.
Talbingo, which feeds Tumut 3, has its lowest January to June.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
pick(table, key, value, half, column) =
    only(table[(table[!, key] .== value) .& (table.half .== half), column])
murray = ["Geehi", "Hume Dam", "Eildon"]
monthly_all = combine(
    groupby(transform(daily, :date => ByRow(month) => :month), [:fy, :month]),
    :gwh => sum => :gwh,
)
monthly_rows(table, m) =
    combine(groupby(filter(:date => d -> month(d) == m, table), :fy), :gwh => sum => :gwh)
is_lowest(rows) = only(rows.gwh[rows.fy .== DRY_FY]) == minimum(rows.gwh)
lowest_months = [m for m = 1:12 if is_lowest(monthly_all[monthly_all.month .== m, :])]
````

```@raw html
</details>
```
