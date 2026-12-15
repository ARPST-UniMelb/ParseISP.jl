```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/hydrogen_demand_export_steel.jl"
```

# 2024 ISP: Hydrogen demand_Export&Steel

## What this is

`Hydrogen demand_Export&Steel`.


## How it is read

### Total hydrogen export from NEM electrolysers (Mt of H2)

Text source ranges: title `Hydrogen demand_Export&Steel!B4:B4`; notes `Hydrogen demand_Export&Steel!B5:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_text_02_title =
    read_source_range("Hydrogen demand_Export&Steel", "B4:B4");
hydrogen_demand_export_and_steel_text_02_notes = [
    read_source_range("Hydrogen demand_Export&Steel", cell_range) for
    cell_range in ["B5:B5"]
];
````

```@raw html
</details>
```

### Consultant forecast mapping

Table set ranges: title `Hydrogen demand_Export&Steel!B7:B7`; notes none; table `Hydrogen demand_Export&Steel!B8:E9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_consultant_forecast_mapping = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(hydrogen_demand_export_and_steel_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 4 columns [Hydrogen demand_Export&Steel!B8:E9]

| Value 1 | Progressive Change | Step Change | Green Energy Exports |
|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Orchestrated Step Change | Hydrogen Export |


### Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change

Table set ranges: title `Hydrogen demand_Export&Steel!B11:B11`; notes `Hydrogen demand_Export&Steel!B4:B5`; table `Hydrogen demand_Export&Steel!B12:AH13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_export_progressive_change = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change";
    title_range = "B11:B11",
    note_ranges = ["B4:B5"],
    table_range = "B12:AH13",
)
show_table(hydrogen_demand_export_and_steel_export_progressive_change)
````

```@raw html
</details>
```

Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change: 1 rows × 33 columns [Hydrogen demand_Export&Steel!B12:AH13]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NEM | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change

Table set ranges: title `Hydrogen demand_Export&Steel!B15:B15`; notes `Hydrogen demand_Export&Steel!B4:B5`; table `Hydrogen demand_Export&Steel!B16:AH17`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_export_step_change = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change";
    title_range = "B15:B15",
    note_ranges = ["B4:B5"],
    table_range = "B16:AH17",
)
show_table(hydrogen_demand_export_and_steel_export_step_change)
````

```@raw html
</details>
```

Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change: 1 rows × 33 columns [Hydrogen demand_Export&Steel!B16:AH17]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NEM | 0 | 0 | 0 | 0 | 0 | 0.0041 | 0.0164 | 0.0431 | 0.0657 | 0.0822 | 0.0924 | 0.1027 | 0.1027 | 0.113 | 0.1233 | 0.1335 | 0.1335 | 0.1474 | 0.1541 | 0.1541 | 0.1643 | 0.1746 | 0.1746 | 0.1849 | 0.1952 | 0.1952 | 0.2054 | 0.2157 | 0.226 | 0.2362 | 0.2465 | 0.2465 |


### Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports

Table set ranges: title `Hydrogen demand_Export&Steel!B19:B19`; notes `Hydrogen demand_Export&Steel!B4:B5`; table `Hydrogen demand_Export&Steel!B20:AH21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_export_green_energy_exports = parse_table_set(
    "Hydrogen demand_Export&Steel",
    "Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports";
    title_range = "B19:B19",
    note_ranges = ["B4:B5"],
    table_range = "B20:AH21",
)
show_table(hydrogen_demand_export_and_steel_export_green_energy_exports)
````

```@raw html
</details>
```

Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports: 1 rows × 33 columns [Hydrogen demand_Export&Steel!B20:AH21]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NEM | 0 | 0 | 0 | 0 | 0 | 0.1023 | 0.2454 | 0.4602 | 0.6872 | 0.9715 | 1.0943 | 1.2272 | 1.3806 | 1.5545 | 1.7386 | 1.9635 | 2.209 | 2.4749 | 2.7919 | 3.1294 | 3.5283 | 3.968 | 4.4589 | 5.0111 | 5.635 | 6.3406 | 7.1281 | 8.0178 | 9.0098 | 10.1348 | 11.3927 | 12.8142 |


### Additional hydrogen demand for green steel production (Mt of H2)

Text source ranges: title `Hydrogen demand_Export&Steel!B23:B23`; notes `Hydrogen demand_Export&Steel!B24:B24`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_text_03_title =
    read_source_range("Hydrogen demand_Export&Steel", "B23:B23");
hydrogen_demand_export_and_steel_text_03_notes = [
    read_source_range("Hydrogen demand_Export&Steel", cell_range) for
    cell_range in ["B24:B24"]
];
````

```@raw html
</details>
```

### Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports

Table set ranges: title `Hydrogen demand_Export&Steel!B26:B26`; notes `Hydrogen demand_Export&Steel!B23:B24`; table `Hydrogen demand_Export&Steel!B27:AH28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_green_steel_hydrogen_green_energy_exports =
    parse_table_set(
        "Hydrogen demand_Export&Steel",
        "Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports";
        title_range = "B26:B26",
        note_ranges = ["B23:B24"],
        table_range = "B27:AH28",
    )
show_table(hydrogen_demand_export_and_steel_green_steel_hydrogen_green_energy_exports)
````

```@raw html
</details>
```

Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports: 1 rows × 33 columns [Hydrogen demand_Export&Steel!B27:AH28]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NEM | 0 | 0 | 0 | 0 | 0 | 0.0476 | 0.0953 | 0.2893 | 0.3976 | 0.5148 | 0.5339 | 0.5564 | 0.5768 | 0.6079 | 0.646 | 0.7061 | 0.7558 | 0.8391 | 0.8746 | 0.9149 | 0.961 | 1.0144 | 1.0769 | 1.1511 | 1.2406 | 1.2406 | 1.2406 | 1.2406 | 1.2406 | 1.2406 | 1.2406 | 1.2406 |


### Electricity demand for green steel production (TWh)

Text source ranges: title `Hydrogen demand_Export&Steel!B31:B31`; notes `Hydrogen demand_Export&Steel!B32:B33`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_text_04_title =
    read_source_range("Hydrogen demand_Export&Steel", "B31:B31");
hydrogen_demand_export_and_steel_text_04_notes = [
    read_source_range("Hydrogen demand_Export&Steel", cell_range) for
    cell_range in ["B32:B33"]
];
````

```@raw html
</details>
```

### Electricity demand for green steel production (TWh) — Green Energy Exports

Table set ranges: title `Hydrogen demand_Export&Steel!B35:B35`; notes `Hydrogen demand_Export&Steel!B31:B33`; table `Hydrogen demand_Export&Steel!B36:AH37`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_export_and_steel_green_steel_electricity_green_energy_exports =
    parse_table_set(
        "Hydrogen demand_Export&Steel",
        "Electricity demand for green steel production (TWh) — Green Energy Exports";
        title_range = "B35:B35",
        note_ranges = ["B31:B33"],
        table_range = "B36:AH37",
    )
show_table(hydrogen_demand_export_and_steel_green_steel_electricity_green_energy_exports)
````

```@raw html
</details>
```

Electricity demand for green steel production (TWh) — Green Energy Exports: 1 rows × 33 columns [Hydrogen demand_Export&Steel!B36:AH37]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NEM | 0 | 0 | 0 | 0 | 0 | 1.1571 | 2.3168 | 7.0311 | 9.6621 | 10.0834 | 10.5483 | 11.0937 | 11.5895 | 12.345 | 13.2714 | 14.7321 | 15.9395 | 17.9639 | 18.826 | 19.8051 | 20.9265 | 22.2243 | 23.7435 | 25.5466 | 27.7215 | 27.7215 | 27.7215 | 27.7215 | 27.7215 | 27.7215 | 27.7215 | 27.7215 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
