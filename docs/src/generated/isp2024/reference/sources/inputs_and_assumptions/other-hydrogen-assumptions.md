```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/other_hydrogen_assumptions.jl"
```

# 2024 ISP: Other hydrogen assumptions

## What this is

The `Other hydrogen assumptions` worksheet gives the heat content of hydrogen, and the electricity use, lead time, and life of electrolysers.
The electricity for the conversion to ammonia, which AEMO assumes only for exports (`Other hydrogen assumptions!B14`), and the baseload (`Other hydrogen assumptions!B20`) are in addition to the electricity that makes the hydrogen.
The baseload is a fraction although its title says `%`, so 0.045 is 4.5%.


## How it is read

### Hydrogen heat content

The table is in `Other hydrogen assumptions!B5:C6`, its title is in `B3`, and its notes are in `B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_hydrogen_heat_content = parse_table_set(
    "Other hydrogen assumptions",
    "hydrogen heat content";
    title_range = "B3:B3",
    note_ranges = ["B4:B4"],
    table_range = "B5:C6",
)
show_table(other_hydrogen_assumptions_hydrogen_heat_content)
````

```@raw html
</details>
```

hydrogen heat content: 1 rows × 2 columns [Other hydrogen assumptions!B5:C6]

| Value 1 | GJ/t |
|:--|--:|
| Hydrogen heat content | 142 |


### Electrolysers electricity consumption rate (kWh/kg H2)

The table is in `Other hydrogen assumptions!B10:AH11`, its title is in `B8`, and its notes are in `B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_electrolyser_electricity_consumption_rate = parse_table_set(
    "Other hydrogen assumptions",
    "electrolysers electricity consumption rate (kWh/kg H2)";
    title_range = "B8:B8",
    note_ranges = ["B9:B9"],
    table_range = "B10:AH11",
)
show_table(other_hydrogen_assumptions_electrolyser_electricity_consumption_rate)
````

```@raw html
</details>
```

electrolysers electricity consumption rate (kWh/kg H2): 1 rows × 33 columns [Other hydrogen assumptions!B10:AH11]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Proton Exchange Membrane (PEM) | 63.8089 | 62.3861 | 60.995 | 59.635 | 58.3052 | 57.0052 | 55.7341 | 54.4913 | 53.2763 | 52.0883 | 50.9269 | 49.7913 | 48.6811 | 47.5956 | 46.5343 | 45.4967 | 44.4822 | 43.4903 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 |


### Electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2)

The table is in `Other hydrogen assumptions!B15:AH16`, its title is in `B13`, and its notes are in `B14` and `B17`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment = parse_table_set(
    "Other hydrogen assumptions",
    "electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2)";
    title_range = "B13:B13",
    note_ranges = ["B14:B14", "B17:B17"],
    table_range = "B15:AH16",
)
show_table(other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment)
````

```@raw html
</details>
```

electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2): 1 rows × 33 columns [Other hydrogen assumptions!B15:AH16]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Inflexible load additional to the PEM consumption above | 6.9444 | 6.8926 | 6.8411 | 6.7901 | 6.7394 | 6.6891 | 6.6391 | 6.5895 | 6.5404 | 6.4915 | 6.4431 | 6.395 | 6.3472 | 6.2998 | 6.2528 | 6.2061 | 6.1598 | 6.1138 | 6.0681 | 6.0228 | 5.9779 | 5.9332 | 5.8889 | 5.845 | 5.8013 | 5.758 | 5.715 | 5.6724 | 5.63 | 5.588 | 5.5463 | 5.5049 |


### Electrolysers baseload (%) by domestic and export applications

The table is in `Other hydrogen assumptions!B21:C23`, its title is in `B19`, and its notes are in `B20`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_electrolyser_baseload_by_application = parse_table_set(
    "Other hydrogen assumptions",
    "electrolysers baseload (%) by domestic and export applications";
    title_range = "B19:B19",
    note_ranges = ["B20:B20"],
    table_range = "B21:C23",
)
show_table(other_hydrogen_assumptions_electrolyser_baseload_by_application)
````

```@raw html
</details>
```

electrolysers baseload (%) by domestic and export applications: 2 rows × 2 columns [Other hydrogen assumptions!B21:C23]

| Value 1 | % of capacity |
|:--|--:|
| % of total electrolysers capacity in MW - Domestic applications | 0.045 |
| % of total electrolysers capacity in MW - Export applications | 0.02 |


### PEM Electrolyser technical parameters

The table is in `Other hydrogen assumptions!B27:H28`, its title is in `B25`, and its notes are in `B26` and `B29:B35`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_pem_electrolyser_technical_parameters = parse_table_set(
    "Other hydrogen assumptions",
    "PEM Electrolyser technical parameters";
    title_range = "B25:B25",
    note_ranges = ["B26:B26", "B29:B35"],
    table_range = "B27:H28",
)
show_table(other_hydrogen_assumptions_pem_electrolyser_technical_parameters)
````

```@raw html
</details>
```

PEM Electrolyser technical parameters: 1 rows × 7 columns [Other hydrogen assumptions!B27:H28]

| Technology | Lead time for development (years)1 | Lead time (years)2 | Construction time (years)3 | Total lead time (years) | Economic Life (years)4 | Technical Life (years)5 |
|:--|--:|--:|--:|--:|--:|--:|
| Proton Exchange Membrane (PEM) | 2 | 2 | 0.5 | 5 | 10 | 25 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
