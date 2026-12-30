```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/other_hydrogen_assumptions.jl"
```

# 2026 ISP: Other hydrogen assumptions

## What this is

The `Other hydrogen assumptions` worksheet gives the heat content of hydrogen, and the electricity use, water cost, and minimum utilisation of electrolysers.
The electricity for the conversion to ammonia, which AEMO assumes only for exports (`Other hydrogen assumptions!B20`), and the balance of plant (`Other hydrogen assumptions!B33`) are in addition to the electricity that makes the hydrogen.
The minimum utilisation factor and the balance of plant are fractions although their titles say `%`, so 0.75 is 75% and 0.054 is 5.4%.


## How it is read

### Hydrogen heat content (GJ/t)

The table is in `Other hydrogen assumptions!B4:C5`, its title is in `B2:C2`, and its notes are in `B3:C3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_hydrogen_heat_content = parse_table_set(
    "Other hydrogen assumptions",
    "Hydrogen heat content (GJ/t)";
    title_range = "B2:C2",
    note_ranges = ["B3:C3"],
    table_range = "B4:C5",
)
show_table(other_hydrogen_assumptions_hydrogen_heat_content)
````

```@raw html
</details>
```

Hydrogen heat content (GJ/t): 1 rows × 2 columns [Other hydrogen assumptions!B4:C5]

| Value 1 | GJ/t |
|:--|--:|
| Hydrogen heat content | 142 |


### Electrolyser electricity consumption rate (kWh/kg H2) by technology and financial year

The table is in `Other hydrogen assumptions!B9:AF11`, its title is in `B7:AF7`, and its notes are in `B8:AF8`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_electrolyser_electricity_consumption_rate = parse_table_set(
    "Other hydrogen assumptions",
    "Electrolyser electricity consumption rate (kWh/kg H2) by technology and financial year";
    title_range = "B7:AF7",
    note_ranges = ["B8:AF8"],
    table_range = "B9:AF11",
)
show_table(other_hydrogen_assumptions_electrolyser_electricity_consumption_rate)
````

```@raw html
</details>
```

Electrolyser electricity consumption rate (kWh/kg H2) by technology and financial year: 2 rows × 31 columns [Other hydrogen assumptions!B9:AF11]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Proton Exchange Membrane (PEM) | 57.8196 | 56.7594 | 55.7185 | 54.6968 | 53.6937 | 52.7091 | 51.7425 | 50.7937 | 49.8623 | 48.9479 | 48.0503 | 47.1692 | 46.3042 | 45.4551 | 44.6215 | 43.8033 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 |
| Alkaline Electrolyser (AE) | 53.5162 | 52.7894 | 52.0725 | 51.3653 | 50.6677 | 49.9796 | 49.3008 | 48.6313 | 47.9708 | 47.3193 | 46.6767 | 46.0428 | 45.4174 | 44.8006 | 44.1922 | 43.592 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 | 43 |


### Water cost for hydrogen production (\$/MWh of hydrogen production load, real 2025 dollars) by technology and financial year

The table is in `Other hydrogen assumptions!B15:AF17`, its title is in `B13:AF13`, and its notes are in `B14:AF14`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_water_cost_for_hydrogen_production = parse_table_set(
    "Other hydrogen assumptions",
    "Water cost for hydrogen production (\$/MWh of hydrogen production load, real 2025 dollars) by technology and financial year";
    title_range = "B13:AF13",
    note_ranges = ["B14:AF14"],
    table_range = "B15:AF17",
)
show_table(other_hydrogen_assumptions_water_cost_for_hydrogen_production)
````

```@raw html
</details>
```

Water cost for hydrogen production (\$/MWh of hydrogen production load, real 2025 dollars) by technology and financial year: 2 rows × 31 columns [Other hydrogen assumptions!B15:AF17]

| Technology | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Proton Exchange Membrane (PEM) | 2.2996 | 2.3425 | 2.3863 | 2.4309 | 2.4763 | 2.5225 | 2.5696 | 2.6176 | 2.6665 | 2.7164 | 2.7671 | 2.8188 | 2.8714 | 2.9251 | 2.9797 | 3.0354 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 |
| Alkaline Electrolyser (AE) | 2.4845 | 2.5187 | 2.5534 | 2.5885 | 2.6242 | 2.6603 | 2.6969 | 2.734 | 2.7717 | 2.8098 | 2.8485 | 2.8878 | 2.9275 | 2.9678 | 3.0087 | 3.0501 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 | 3.0921 |


### Ammonia-conversion electricity adjustment (kWh/kg H2) by financial year

The table is in `Other hydrogen assumptions!B21:AF22`, its title is in `B19:AF19`, and its notes are in `B20:AF20` and `B23`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment = parse_table_set(
    "Other hydrogen assumptions",
    "Ammonia-conversion electricity adjustment (kWh/kg H2) by financial year";
    title_range = "B19:AF19",
    note_ranges = ["B20:AF20", "B23:B23"],
    table_range = "B21:AF22",
)
show_table(other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment)
````

```@raw html
</details>
```

Ammonia-conversion electricity adjustment (kWh/kg H2) by financial year: 1 rows × 31 columns [Other hydrogen assumptions!B21:AF22]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Inflexible load additional to the PEM consumption above | 6.7901 | 6.7394 | 6.6891 | 6.6391 | 6.5895 | 6.5404 | 6.4915 | 6.4431 | 6.395 | 6.3472 | 6.2998 | 6.2528 | 6.2061 | 6.1598 | 6.1138 | 6.0681 | 6.0228 | 5.9779 | 5.9332 | 5.8889 | 5.845 | 5.8013 | 5.758 | 5.715 | 5.6724 | 5.63 | 5.588 | 5.5463 | 5.5049 | 5.5049 |


### Minimum annual electrolyser utilisation factor (%) by financial year

The table is in `Other hydrogen assumptions!B29:AF30`, its title is in `B26:AF26`, and its notes are in `B27:AF28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_minimum_annual_electrolyser_utilisation_factor = parse_table_set(
    "Other hydrogen assumptions",
    "Minimum annual electrolyser utilisation factor (%) by financial year";
    title_range = "B26:AF26",
    note_ranges = ["B27:AF28"],
    table_range = "B29:AF30",
)
show_table(other_hydrogen_assumptions_minimum_annual_electrolyser_utilisation_factor)
````

```@raw html
</details>
```

Minimum annual electrolyser utilisation factor (%) by financial year: 1 rows × 31 columns [Other hydrogen assumptions!B29:AF30]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Minimum annual electrolyser utilisation factor (%) | 0.75 | 0.75 | 0.75 | 0.75 | 0.75 | 0.75 | 0.75 | 0.738 | 0.726 | 0.714 | 0.702 | 0.69 | 0.678 | 0.666 | 0.654 | 0.642 | 0.63 | 0.618 | 0.606 | 0.594 | 0.582 | 0.57 | 0.558 | 0.546 | 0.534 | 0.522 | 0.51 | 0.498 | 0.486 | 0.474 |


### Electrolyser balance of plant (% of total electrolyser capacity) for domestic- and export-focused electrolysers

The table is in `Other hydrogen assumptions!B34:C35`, its title is in `B32:C32`, and its notes are in `B33:C33`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
other_hydrogen_assumptions_electrolyser_balance_of_plant = parse_table_set(
    "Other hydrogen assumptions",
    "Electrolyser balance of plant (% of total electrolyser capacity) for domestic- and export-focused electrolysers";
    title_range = "B32:C32",
    note_ranges = ["B33:C33"],
    table_range = "B34:C35",
)
show_table(other_hydrogen_assumptions_electrolyser_balance_of_plant)
````

```@raw html
</details>
```

Electrolyser balance of plant (% of total electrolyser capacity) for domestic- and export-focused electrolysers: 1 rows × 2 columns [Other hydrogen assumptions!B34:C35]

| Value 1 | % of capacity |
|:--|--:|
| % of total electrolysers capacity in MW (for both domestic-focused and export-focused electrolysers) | 0.054 |


## How ParseISP uses it

ParseISP uses the `Alkaline Electrolyser (AE)` electricity consumption rate to convert hydrogen demand to MWh in `Electrolyser_energy_sched`.
It multiplies the flexible electrolyser capacity in each renewable energy zone by the balance-of-plant share to get the baseload in MW in `Electrolyser_load_sched` ([Electrolysers and arc furnaces](../../../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
