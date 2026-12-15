```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/carbon_budgets.jl"
```

# 2026 ISP: Carbon Budgets

## What this is

`Carbon Budgets`. Global mean temperature increases by 2100 aligned with each scenario, and cumulative carbon budgets over the period to 2050.


## How it is read

### NEM-wide carbon budgets

Sets cumulative NEM-wide carbon budgets by scenario.

Table set ranges: title `Carbon Budgets!B2:E2`; notes `Carbon Budgets!B3:E3`; table `Carbon Budgets!B5:E9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
carbon_budgets_nem_wide_carbon_budgets = parse_table_set(
    "Carbon Budgets",
    "NEM-wide carbon budgets";
    title_range = "B2:E2",
    note_ranges = ["B3:E3"],
    table_range = "B5:E9",
)
show_table(carbon_budgets_nem_wide_carbon_budgets)
````

```@raw html
</details>
```

NEM-wide carbon budgets: 4 rows × 4 columns [Carbon Budgets!B5:E9]

| Value 1 | Slower Growth | Step Change | Accelerated Transition |
|:--|:--|:--|:--|
| Global mean temperature increase by 2100 (°C) | 2.6°C | 1.8°C | 1.5°C |
| Long-term temperature-linked carbon budget - NEM carbon budget from 2026-27 to 2049-50 (Mt CO2-e) | 727 | 583 | 303 |
| Federal Government's 2030 carbon budget from 2026-27 to 2029-30 | 321 | 290 | 240 |
| Federal Government's 2035 emissions reduction target in 2034-35 | 24 | 23 | 8 |


### State carbon targets

Records jurisdictional carbon targets used by the workbook.

Table set ranges: title `Carbon Budgets!B12:G12`; notes `Carbon Budgets!B13:G13`, `Carbon Budgets!B20:G21`; table `Carbon Budgets!B15:G19`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
carbon_budgets_state_carbon_targets = parse_table_set(
    "Carbon Budgets",
    "State carbon targets";
    title_range = "B12:G12",
    note_ranges = ["B13:G13", "B20:G21"],
    table_range = "B15:G19",
)
show_table(carbon_budgets_state_carbon_targets)
````

```@raw html
</details>
```

State carbon targets: 4 rows × 6 columns [Carbon Budgets!B15:G19]

| State | 2025 | 2030 | 2035 | 2045 | 2050 |
|:--|:--|:--|:--|:--|:--|
| NSW | missing | 50% reduction | 70% reduction | missing | Net zero |
| QLD | missing | 30% reduction | 75% reduction | missing | Net zero |
| SA1 | missing | 60% reduction | missing | missing | Net zero |
| VIC1 | 28-33% reduction | 45-50% reduction | 75-80% reduction | Net zero | missing |


### Converted state carbon budgets

Expresses state carbon targets in the workbook carbon-budget form.

Table set ranges: title `Carbon Budgets!B12:G12`; notes `Carbon Budgets!B23:D23`, `Carbon Budgets!B30:D31`; table `Carbon Budgets!B25:D29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
carbon_budgets_converted_state_carbon_budgets = parse_table_set(
    "Carbon Budgets",
    "Converted state carbon budgets";
    title_range = "B12:G12",
    note_ranges = ["B23:D23", "B30:D31"],
    table_range = "B25:D29",
)
show_table(carbon_budgets_converted_state_carbon_budgets)
````

```@raw html
</details>
```

Converted state carbon budgets: 4 rows × 3 columns [Carbon Budgets!B25:D29]

| State | 2026-27 to 2029-30 | 2030-31 to 2049-50 |
|:--|--:|--:|
| NSW | 126 | 228 |
| QLD | 175 | 248 |
| SA1 | 7 | 15 |
| VIC1 | 123 | 139 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
