```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/carbon_budgets.jl"
```

# 2026 ISP: Carbon Budgets

## What this is

The `Carbon Budgets` worksheet gives the total emissions, in Mt CO₂-e, that AEMO allows from the NEM in each scenario, and from the electricity sector of NSW, QLD, SA, and VIC.
It also gives the global warming by 2100 that each scenario assumes.
The 2030 budget and the long-term budget of a scenario apply at the same time, and the long-term budget also covers the years to FY2029–30, so the two are not added.
The row for 2035 is an emissions limit for FY2034–35 alone, in Mt CO₂-e, although its label says reduction target.
The 2030 budgets replace the 418 Mt CO₂-e that the 2025 IASR gives for every scenario ([p. 51](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=51)), and AEMO's 2026 ISP PLEXOS models use them.
The percentages in the second table are reductions from 2005 levels in the whole economy of each state (`Carbon Budgets!B13`), and the third table converts them to budgets for its electricity sector (`B23`).
`SA1` and `VIC1` are SA and VIC with a footnote number, because their targets are for calendar years (`B21`).


## How it is read

### NEM-wide carbon budgets

The table is in `Carbon Budgets!B5:E9`, its title is in `B2:E2`, and its notes are in `B3:E3`.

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

The table is in `Carbon Budgets!B15:G19`, its title is in `B12:G12`, and its notes are in `B13:G13` and `B20:G21`.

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

The table is in `Carbon Budgets!B25:D29`, its title is in `B12:G12`, and its notes are in `B23:D23` and `B30:D31`.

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
