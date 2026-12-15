```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/power_system_constraints.jl"
```

# 2024 ISP: Power System Constraints

## What this is

`Power System Constraints`.


## How it is read

### Power System Constraints - Synchronous Generating Units

Text source ranges: title `Power System Constraints!B2:B2`; notes `Power System Constraints!B3:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_constraints_text_01_title =
    read_source_range("Power System Constraints", "B2:B2");
power_system_constraints_text_01_notes =
    [read_source_range("Power System Constraints", cell_range) for cell_range in ["B3:B3"]];
````

```@raw html
</details>
```

### Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports

Table set ranges: title `Power System Constraints!B6:B6`; notes `Power System Constraints!B2:B3`, `Power System Constraints!B38:B42`; table `Power System Constraints!B7:G20`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_constraints_all_scenarios_except_green_energy_exports = parse_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports";
    title_range = "B6:B6",
    note_ranges = ["B2:B3", "B38:B42"],
    table_range = "B7:G20",
    header_rows = 2,
)
show_table(power_system_constraints_all_scenarios_except_green_energy_exports)
````

```@raw html
</details>
```

Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports: 12 rows × 6 columns [Power System Constraints!B7:G20] (showing first 10 of 12 rows)

| Year | Coal unit commitment requirements1 — QLD | Coal unit commitment requirements1 — NSW | Coal unit commitment requirements1 — VIC | Coal unit commitment requirements1 — TAS2 | Gas unit commitment requirements1 — SA |
|:--|--:|--:|--:|:--|--:|
| 2022-23 | 11 | 7 | 5 | - | 2 |
| 2023-24 | 11 | 7 | 5 | - | 2 |
| 2024-25 | 11 | 7 | 5 | - | 1 |
| 2025-26 | 8 | 5 | 3 | - | 1 |
| 2026-27 | 6 | 3 | 2 | - | 0 |
| 2027-28 | 4 | 2 | 2 | - | 0 |
| 2028-29 | 3 | 2 | 1 | - | 0 |
| 2029-30 | 2 | 1 | 1 | - | 0 |
| 2030-31 | 1 | 1 | 0 | - | 0 |
| 2031-32 | 1 | 0 | 0 | - | 0 |


### Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports

Table set ranges: title `Power System Constraints!B22:B22`; notes `Power System Constraints!B2:B3`, `Power System Constraints!B38:B42`; table `Power System Constraints!B23:G36`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_constraints_green_energy_exports = parse_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports";
    title_range = "B22:B22",
    note_ranges = ["B2:B3", "B38:B42"],
    table_range = "B23:G36",
    header_rows = 2,
)
show_table(power_system_constraints_green_energy_exports)
````

```@raw html
</details>
```

Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports: 12 rows × 6 columns [Power System Constraints!B23:G36] (showing first 10 of 12 rows)

| Year | Coal unit commitment requirements1 — QLD | Coal unit commitment requirements1 — NSW | Coal unit commitment requirements1 — VIC | Coal unit commitment requirements1 — TAS2 | Gas unit commitment requirements1 — SA |
|:--|--:|--:|--:|:--|--:|
| 2022-23 | 11 | 7 | 5 | - | 2 |
| 2023-24 | 11 | 7 | 5 | - | 2 |
| 2024-25 | 11 | 7 | 5 | - | 1 |
| 2025-26 | 5 | 3 | 2 | - | 1 |
| 2026-27 | 2 | 1 | 1 | - | 0 |
| 2027-28 | 1 | 0 | 0 | - | 0 |
| 2028-29 | 0 | 0 | 0 | - | 0 |
| 2029-30 | 0 | 0 | 0 | - | 0 |
| 2030-31 | 0 | 0 | 0 | - | 0 |
| 2031-32 | 0 | 0 | 0 | - | 0 |


### Notes

Text source ranges: title `Power System Constraints!B38:B38`; notes `Power System Constraints!B39:G43`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_constraints_notes_title =
    read_source_range("Power System Constraints", "B38:B38");
power_system_constraints_notes_notes = [
    read_source_range("Power System Constraints", cell_range) for cell_range in ["B39:G43"]
];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
