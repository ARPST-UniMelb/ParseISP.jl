```@meta
EditURL = "../../../../literate/isp2024/reference/parameters_and_mappings.jl"
```

# 2024 ISP: Parameters and mappings

ParseISP combines values published by AEMO with package-defined identifiers, defaults, aliases, and source-to-output mappings.
This page gives the scenario IDs, the buses, and the historical year that the rolling trace `4006` uses for each financial year.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames
using Dates

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
````

```@raw html
</details>
```

## Scenario identifiers and source labels

The `scenarios` keyword and the `scenario` column of every schedule use the ID.
AEMO's trace files use other names for two of the scenarios.
Progressive Change is `NetZero2050` in the hydro files, and Green Energy Exports is `HydrogenSuperpower` in the hydro files and `HYDROGEN_EXPORT` in the demand files.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
scenario_spec = ParseISP.source_spec(:scenarios_scenario_definitions, 2024)
inputs_path = ParseISP.source_path(download_root, scenario_spec)
source_labels = ParseISP.read_xlsx_cells(inputs_path, scenario_spec)[1, 2:end]
scenario_mappings = sort!(
    DataFrame(
        scenario_id = [
            ParseISP.ISP24_SCENARIO_ID_BY_NAME[label] for label in source_labels
        ],
        scenario_name = source_labels,
        hydro_label = [
            ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO[label] for label in source_labels
        ],
        demand_trace_label = [
            ParseISP.ISP24_DEMAND_LABEL_BY_SCENARIO[label] for label in source_labels
        ],
    ),
    :scenario_id,
)
scenario_mappings
````

```@raw html
</details>
```

| scenario_id | scenario_name | hydro_label | demand_trace_label |
|--:|:--|:--|:--|
| 1 | Progressive Change | NetZero2050 | PROGRESSIVE_CHANGE |
| 2 | Step Change | StepChange | STEP_CHANGE |
| 3 | Green Energy Exports | HydrogenSuperpower | HYDROGEN_EXPORT |


## Bus and area constants

Each of the 12 subregions is one bus.
ParseISP sets the bus IDs, the area IDs, and the coordinates.
The coordinates are one representative point in each subregion, and not always AEMO's reference node.
For TAS, for example, the coordinates are in Hobart, while the reference node is George Town 220 kV ([`Network representation`](sources/inputs_and_assumptions/network-representation.md)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
bus_aliases = collect(keys(ParseISP.NAME_BY_BUS))
bus_area_mappings = DataFrame([
    (
        bus_id = index,
        name = alias,
        alias = ParseISP.NAME_BY_BUS[alias],
        area = ParseISP.AREA_BY_BUS[alias],
        area_id = ParseISP.AREA_ID_BY_NAME[Symbol(ParseISP.AREA_BY_BUS[alias])],
        latitude = ParseISP.COORDINATES_BY_BUS[alias][1],
        longitude = ParseISP.COORDINATES_BY_BUS[alias][2],
    ) for (index, alias) in enumerate(bus_aliases)
])
bus_area_mappings
````

```@raw html
</details>
```

| bus_id | name | alias | area | area_id | latitude | longitude |
|--:|:--|:--|:--|--:|--:|--:|
| 1 | NQ | Northern Queensland | QLD | 1 | -17.7938 | 145.564 |
| 2 | CQ | Central Queensland | QLD | 1 | -22.8242 | 149.404 |
| 3 | GG | Gladstone Grid | QLD | 1 | -23.8429 | 151.249 |
| 4 | SQ | Southern Queensland | QLD | 1 | -27.4766 | 153.03 |
| 5 | NNSW | Northern New South Wales | NSW | 2 | -30.5047 | 151.652 |
| 6 | CNSW | Central New South Wales | NSW | 2 | -33.4833 | 150.158 |
| 7 | SNW | Sydney, Newcastle & Wollongong | NSW | 2 | -33.865 | 151.209 |
| 8 | SNSW | Southern New South Wales | NSW | 2 | -35.111 | 147.36 |
| 9 | VIC | Victoria | VIC | 3 | -37.7661 | 144.943 |
| 10 | TAS | Tasmania | TAS | 4 | -42.8806 | 147.325 |
| 11 | CSA | Central South Australia | SA | 5 | -34.8027 | 138.522 |
| 12 | SESA | South East South Australia | SA | 5 | -37.6047 | 140.837 |


## Reference trace 4006 weather-year mapping

With `reftrace = [4006]`, each financial year has the weather of one historical year.
AEMO explains this method in the [2024 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5), and gives the sequence in [Table 1 on p. 6](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6).
The table below gives the historical year for demand, rooftop PV, solar, and wind.
ParseISP names each historical year by the calendar year in which it ends: `2019` is AEMO's `2018-19`, and gives the weather from 1 July 2024 to 30 June 2025.

The same historical year repeats across several financial years.
FY2029–30, FY2034–35, FY2043–44, and FY2048–49 all have the weather of `2015`, so a difference between two of these years does not come from solar or wind weather.

Hydro inflow uses the same years, except that FY2029–30 and FY2043–44 have the dry year FY2006–07.
[Creating RefYear4006](../../../editions/isp2024-preprocessing.md#Creating-RefYear4006) gives the source of each kind of trace, and `ParseISP.ISP24_REFTRACE4006_SEQUENCE` gives the sequence in Julia.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
schedule_start, schedule_end = ParseISP._isp_schedule_bounds(ISP24())
weather_year_mapping = DataFrame([
    (
        financial_year_start = Date(y, 7, 1),
        financial_year_end = Date(y + 1, 6, 30),
        reference_year_ending = ParseISP._isp_reftrace_selector(
            ISP24(),
            Date(y, 7, 1),
            :reference,
        ),
    ) for y = year(schedule_start):(year(schedule_end)-1)
])
weather_year_mapping
````

```@raw html
</details>
```

| financial_year_start | financial_year_end | reference_year_ending |
|:--|:--|--:|
| 2024-07-01 | 2025-06-30 | 2019 |
| 2025-07-01 | 2026-06-30 | 2020 |
| 2026-07-01 | 2027-06-30 | 2021 |
| 2027-07-01 | 2028-06-30 | 2022 |
| 2028-07-01 | 2029-06-30 | 2023 |
| 2029-07-01 | 2030-06-30 | 2015 |
| 2030-07-01 | 2031-06-30 | 2011 |
| 2031-07-01 | 2032-06-30 | 2012 |
| 2032-07-01 | 2033-06-30 | 2013 |
| 2033-07-01 | 2034-06-30 | 2014 |
| 2034-07-01 | 2035-06-30 | 2015 |
| 2035-07-01 | 2036-06-30 | 2016 |
| 2036-07-01 | 2037-06-30 | 2017 |
| 2037-07-01 | 2038-06-30 | 2018 |
| 2038-07-01 | 2039-06-30 | 2019 |
| 2039-07-01 | 2040-06-30 | 2020 |
| 2040-07-01 | 2041-06-30 | 2021 |
| 2041-07-01 | 2042-06-30 | 2022 |
| 2042-07-01 | 2043-06-30 | 2023 |
| 2043-07-01 | 2044-06-30 | 2015 |
| 2044-07-01 | 2045-06-30 | 2011 |
| 2045-07-01 | 2046-06-30 | 2012 |
| 2046-07-01 | 2047-06-30 | 2013 |
| 2047-07-01 | 2048-06-30 | 2014 |
| 2048-07-01 | 2049-06-30 | 2015 |
| 2049-07-01 | 2050-06-30 | 2016 |
| 2050-07-01 | 2051-06-30 | 2017 |
| 2051-07-01 | 2052-06-30 | 2018 |


## Related pages

[2024 ISP build-out defaults](buildout-defaults.md) gives the values that ParseISP uses for the technologies in a build-out workbook.
[2024 ISP: Source data](source-data.md) lists the worksheet and cell range of each table, and [2024 ISP: Sources, parameters, and mappings](../../shared/source-material/coverage-and-ownership.md) lists the other parameters and mappings.
