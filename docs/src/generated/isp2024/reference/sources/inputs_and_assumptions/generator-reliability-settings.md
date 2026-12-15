```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/generator_reliability_settings.jl"
```

# 2024 ISP: Generator Reliability Settings

## What this is

`Generator Reliability Settings`. Defines a generators' unplanned outage rate, mean time to repair after an outage, and the derating experienced during a partial outage.


## How it is read

### Overview

Text source ranges: title `Generator Reliability Settings!B2:C2`; notes `Generator Reliability Settings!B3:B7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_overview_title =
    read_source_range("Generator Reliability Settings", "B2:C2");
generator_reliability_settings_overview_notes = [
    read_source_range("Generator Reliability Settings", cell_range) for
    cell_range in ["B3:B7"]
];
````

```@raw html
</details>
```

### Existing long-duration outages

Table set ranges: title `Generator Reliability Settings!B9:D9`; notes `Generator Reliability Settings!B3:B5`; table `Generator Reliability Settings!B10:D14`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_existing_long_duration_outages = parse_table_set(
    "Generator Reliability Settings",
    "existing long-duration outages";
    title_range = "B9:D9",
    note_ranges = ["B3:B5"],
    table_range = "B10:D14",
)
show_table(generator_reliability_settings_existing_long_duration_outages)
````

```@raw html
</details>
```

existing long-duration outages: 4 rows × 3 columns [Generator Reliability Settings!B10:D14]

| Fuel Type | Full outage (% of time) | Mean time to repair (hrs) |
|:--|--:|--:|
| All Coal Average | 0.009 | 5621.5288 |
| OCGT | 0.0077 | 2561.7305 |
| Hydro | 0.001 | 2870.056 |
| Other Gas and Liquid | 0.0049 | 6440.6087 |


### Existing generator outages

Table set ranges: title `Generator Reliability Settings!B18:G18`; notes `Generator Reliability Settings!B29:G36`; table `Generator Reliability Settings!B19:G28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_existing_generator_outages = parse_table_set(
    "Generator Reliability Settings",
    "existing generator outages";
    title_range = "B18:G18",
    note_ranges = ["B29:G36"],
    table_range = "B19:G28",
    header_rows = 2,
)
show_table(generator_reliability_settings_existing_generator_outages)
````

```@raw html
</details>
```

existing generator outages: 8 rows × 6 columns [Generator Reliability Settings!B19:G28]

| Fuel type | Forced Outage Rate (%) — Full outage (% of time) | Forced Outage Rate (%) — Partial outage (% of time) | Mean time to repair (hrs) — Full outage | Mean time to repair (hrs) — Partial outage | Partial Outage Derating Factor (%) |
|:--|--:|:--|--:|:--|:--|
| Brown Coal | 0.0775 | 0.1156 | 90.05 | 12.2 | 0.1791 |
| Black Coal NSW | 0.0631 | 0.3146 | 157.62 | 33.97 | 0.166 |
| Black Coal QLD | 0.0675 | 0.1286 | 185 | 56.42 | 0.2516 |
| OCGT | 0.0721 | 0.0112 | 44.08 | 106.48 | 0.0999 |
| Small peaking plants | 0.0958 | 0.0032 | 150.2 | 189.52 | 0.337 |
| Hydro | 0.0511 | 0.0171 | 38.1 | 473.44 | 0.1518 |
| CCGT + Steam Turbine | 0.0504 | 0.0166 | 61.19 | 40.35 | 0.1521 |
| Batteries | 0.0184 | - | 26.05 | - | - |


### New entrant outages

Table set ranges: title `Generator Reliability Settings!I18:N18`; notes `Generator Reliability Settings!I41:N46`; table `Generator Reliability Settings!I19:N40`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_new_entrant_outages = parse_table_set(
    "Generator Reliability Settings",
    "new entrant outages";
    title_range = "I18:N18",
    note_ranges = ["I41:N46"],
    table_range = "I19:N40",
    header_rows = 2,
)
show_table(generator_reliability_settings_new_entrant_outages)
````

```@raw html
</details>
```

new entrant outages: 20 rows × 3 columns [Generator Reliability Settings!I19:N40] (showing first 10 of 20 rows)

| Fuel type | Forced Outage Rate (%) — Full outage (% of time) | Mean time to repair (hrs) — Full outage |
|:--|--:|--:|
| OCGT (small GT) | 2 | 75 |
| OCGT (large GT) | 2 | 22 |
| CCGT | 3.5 | 54 |
| CCGT with CCS | 3.5 | 54 |
| Biomass | 4 | 22 |
| Large scale Solar PV | missing | missing |
| Solar Thermal (15hrs Storage) | 3 | missing |
| Battery storage (1hr storage) | 2.25 | 48 |
| Battery storage (2hrs storage) | 2.25 | 48 |
| Battery storage (4hrs storage) | 2.25 | 48 |


### Forecast full outage rates

Text source ranges: title `Generator Reliability Settings!B48:B48`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_forecast_full_outage_rates_title =
    read_source_range("Generator Reliability Settings", "B48:B48");
````

```@raw html
</details>
```

### Outage rate projections — Existing generators Full Outage Rate Forecast (%)

Table set ranges: title `Generator Reliability Settings!B50:B50`; notes `Generator Reliability Settings!B6:B6`, `Generator Reliability Settings!B48:B48`; table `Generator Reliability Settings!B51:L56`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_full_outage_rate_forecast = parse_table_set(
    "Generator Reliability Settings",
    "Outage rate projections — Existing generators Full Outage Rate Forecast (%)";
    title_range = "B50:B50",
    note_ranges = ["B6:B6", "B48:B48"],
    table_range = "B51:L56",
)
show_table(generator_reliability_settings_full_outage_rate_forecast)
````

```@raw html
</details>
```

Outage rate projections — Existing generators Full Outage Rate Forecast (%): 5 rows × 11 columns [Generator Reliability Settings!B51:L56]

| Fuel type | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 |
|:--|--:|--:|--:|--:|--:|:--|--:|--:|--:|--:|
| Brown Coal | 0.0775 | 0.0737 | 0.0781 | 0.0785 | 0.081 | See "All Coal Average" | missing | missing | missing | missing |
| Black Coal NSW | 0.0631 | 0.0589 | 0.0611 | 0.0668 | 0.0728 | missing | missing | missing | missing | missing |
| Black Coal QLD | 0.0675 | 0.0694 | 0.0703 | 0.0705 | 0.0719 | missing | missing | missing | missing | missing |
| All Coal Average | missing | missing | missing | missing | missing | 0.0658 | 0.0659 | 0.0658 | 0.0634 | 0.064 |
| CCGT + Steam Turbine | 0.0504 | 0.0499 | 0.0505 | 0.0528 | 0.0547 | 0.055 | 0.0553 | 0.0542 | 0.0565 | 0.057 |


### Outage rate projections — Existing generators Partial Outage Rate Forecast (%)

Table set ranges: title `Generator Reliability Settings!B58:B58`; notes `Generator Reliability Settings!B6:B6`, `Generator Reliability Settings!B48:B48`; table `Generator Reliability Settings!B59:L64`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_partial_outage_rate_forecast = parse_table_set(
    "Generator Reliability Settings",
    "Outage rate projections — Existing generators Partial Outage Rate Forecast (%)";
    title_range = "B58:B58",
    note_ranges = ["B6:B6", "B48:B48"],
    table_range = "B59:L64",
)
show_table(generator_reliability_settings_partial_outage_rate_forecast)
````

```@raw html
</details>
```

Outage rate projections — Existing generators Partial Outage Rate Forecast (%): 5 rows × 11 columns [Generator Reliability Settings!B59:L64]

| Fuel type | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 |
|:--|--:|--:|--:|--:|--:|:--|--:|--:|--:|--:|
| Brown Coal | 0.1156 | 0.1264 | 0.1411 | 0.1589 | 0.1819 | See "All Coal Average" | missing | missing | missing | missing |
| Black Coal NSW | 0.3146 | 0.2866 | 0.2829 | 0.1864 | 0.1961 | missing | missing | missing | missing | missing |
| Black Coal QLD | 0.1286 | 0.1452 | 0.146 | 0.1462 | 0.1471 | missing | missing | missing | missing | missing |
| All Coal Average | missing | missing | missing | missing | missing | 0.1457 | 0.1418 | 0.15 | 0.1364 | 0.1423 |
| CCGT + Steam Turbine | 0.0166 | 0.0166 | 0.0181 | 0.015 | 0.0156 | 0.0156 | 0.0114 | 0.0114 | 0.0073 | 0.0113 |


## How ParseISP uses it

`static`. Read by `existing_generator_reliability`, `new_generator_reliability`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
