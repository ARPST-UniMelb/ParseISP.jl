```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/generator_reliability_settings.jl"
```

# 2024 ISP: Generator Reliability Settings

## What this is

The `Generator Reliability Settings` worksheet gives how much of the time generators and batteries have unplanned outages, how long a repair takes, and how much capacity is lost in a partial outage.
Full outages of more than five months are in a separate table, and the other rates do not include them.
The rates of existing generators are averages for each technology, so one station can differ from them (`Generator Reliability Settings!B4`).
The outage rates and derating factors of existing generators are fractions although the headers say `%`, so 0.0775 is 7.75%, but the outage rates of new entrants are percentages.
Solar PV and wind have no outage rate, because their generation profiles include the outages (`Generator Reliability Settings!I45`).


## How it is read

### Existing long-duration outages

The table is in `Generator Reliability Settings!B10:D14`, its title is in `B9:D9`, and its notes are in `B3:B5`.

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

The table is in `Generator Reliability Settings!B19:G28`, its title is in `B18:G18`, and its notes are in `B29:G36`.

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

The table is in `Generator Reliability Settings!I19:N40`, its title is in `I18:N18`, and its notes are in `I41:N46`.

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


### Outage rate projections — Existing generators Full Outage Rate Forecast (%)

The table is in `Generator Reliability Settings!B51:L56`, its title is in `B50`, and its notes are in `B6` and `B48`.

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

The table is in `Generator Reliability Settings!B59:L64`, its title is in `B58`, and its notes are in `B6` and `B48`.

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

ParseISP writes the outage rates and the derating factor to `Generator.fullout`, `Generator.partialout`, and `Generator.derate`, and the repair times to `Generator.mttrfull` and `Generator.mttrpart`.
Existing and planned thermal and hydro generators have the rates of FY2023–24, and new thermal units have the new-entrant rates.
`Kogan Gas` and `SA Hydrogen Turbine` also have a new-entrant rate, the one for hydrogen-based gas turbines (`Generator Reliability Settings!I46`).
In `ESS.fullout` and `ESS.mttrfull`, all large-scale batteries and pumped hydro have the new-entrant rates, including the existing ones.
[Fuel prices and outage rates](../../../../../editions/isp2024.md#Fuel-prices-and-outage-rates) explains what these rates leave out.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
