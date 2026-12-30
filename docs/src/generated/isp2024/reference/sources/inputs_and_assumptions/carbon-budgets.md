```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/carbon_budgets.jl"
```

# 2024 ISP: Carbon Budgets

## What this is

The `Carbon Budgets` worksheet gives the total emissions, in Mt CO₂-e, that AEMO allows from the NEM in each scenario, and from the electricity sector of NSW, QLD, SA, and VIC.
It also gives the global warming by 2100 that each scenario assumes.
The 2030 budget and the long-term budget of a scenario apply at the same time, and the long-term budget also covers the years to FY2029–30, so the two are not added.
AEMO calculates the state budgets from targets for the whole economy of each state (`Carbon Budgets!B18`).
`VIC1` is VIC with a footnote number.


## How it is read

### Cumulative NEM-wide carbon budgets

The table is in `Carbon Budgets!B7:E10`, its title is in `B2`, and its notes are in `B3:B5` and `B11:B14`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
carbon_budgets_cumulative_nem_wide = parse_table_set(
    "Carbon Budgets",
    "Cumulative NEM-wide carbon budgets";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B11:B14"],
    table_range = "B7:E10",
)
show_table(carbon_budgets_cumulative_nem_wide)
````

```@raw html
</details>
```

Cumulative NEM-wide carbon budgets: 3 rows × 4 columns [Carbon Budgets!B7:E10]

| Value 1 | Green Energy Exports | Step Change | Progressive Change |
|:--|:--|:--|:--|
| Global mean temperature increase by 2100 (ºC) | 1.5°C | 1.8°C | 2.6°C |
| Federal government’s 2030 carbon budget - NEM carbon budget for FYE 2025-2030 (Mt CO2-e)2 | 630 | 630 | 630 |
| Long-term temperature-linked carbon budget -  NEM carbon budget for FYE 2025-52 (Mt CO2-e) | 357 | 681 | 1203 |


### Cumulative state-based carbon budgets

The table is in `Carbon Budgets!B21:E25`, its title is in `B16`, and its notes are in `B17:B19` and `B26:B27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
carbon_budgets_cumulative_state_based = parse_table_set(
    "Carbon Budgets",
    "Cumulative state-based carbon budgets";
    title_range = "B16:B16",
    note_ranges = ["B17:B19", "B26:B27"],
    table_range = "B21:E25",
)
show_table(carbon_budgets_cumulative_state_based)
````

```@raw html
</details>
```

Cumulative state-based carbon budgets: 4 rows × 4 columns [Carbon Budgets!B21:E25]

| State | 2024-25 to 2029-30 | 2030-31 to 2051-52 | 2024-25 to 2051-52 |
|:--|:--|:--|:--|
| NSW | 212 | 241 | Not Applicable |
| QLD | 269 | 252 | Not Applicable |
| SA | Not Applicable | Not Applicable | 65 |
| VIC1 | 212 | 151 | Not Applicable |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
