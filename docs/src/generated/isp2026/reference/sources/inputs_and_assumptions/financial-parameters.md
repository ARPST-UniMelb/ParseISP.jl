```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/financial_parameters.jl"
```

# 2026 ISP: Financial parameters

## What this is

The `Financial parameters` worksheet gives the discount rate, the weighted average cost of capital (WACC), the value of customer reliability (VCR), and the value of emissions reduction (VER) that AEMO uses in its cost-benefit analysis.
The rates are before tax and in real terms ([2025 IASR, pp. 157–158](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=157)), and they are fractions, so 0.07 is 7%.
AEMO uses the WACC of each technology to turn its capital cost into annual payments (`Financial parameters!B11`), and one discount rate to calculate present values (`B3`).
`Demand.voll` is the VCR of each region ([Value of lost load](../../../../../editions/output-data-model.md#Value-of-lost-load)).
The VER is in real 2025 dollars ([2025 IASR, p. 159](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=159)).


## How it is read

### Discount rate (%)

The table is in `Financial parameters!B6:F7`, its title is in `B2:F2`, and its notes are in `B3:F4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_discount_rate = parse_table_set(
    "Financial parameters",
    "Discount rate (%)";
    title_range = "B2:F2",
    note_ranges = ["B3:F4"],
    table_range = "B6:F7",
)
show_table(financial_parameters_discount_rate)
````

```@raw html
</details>
```

Discount rate (%): 1 rows × 4 columns [Financial parameters!B6:F7]

| Value 1 | Lower Bound | Central | Upper Bound |
|:--|--:|--:|--:|
| Discount rate (%) | 0.03 | 0.07 | 0.1 |


### Weighted average cost of capital (WACC)

The table is in `Financial parameters!B13:F38`, its title is in `B10:F10`, and its notes are in `B11:F11`, `C13`, and `B39:F41`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_weighted_average_cost_of_capital = parse_table_set(
    "Financial parameters",
    "Weighted average cost of capital (WACC)";
    title_range = "B10:F10",
    note_ranges = ["B11:F11", "C13:C13", "B39:F41"],
    table_range = "B13:F38",
)
show_table(financial_parameters_weighted_average_cost_of_capital)
````

```@raw html
</details>
```

Weighted average cost of capital (WACC): 25 rows × 5 columns [Financial parameters!B13:F38] (showing first 10 of 25 rows)

| Technology type | Notes | Slower Growth | Step Change | Accelerated Transition |
|:--|:--|--:|--:|--:|
| OCGT (small GT) | missing | 0.08 | 0.09 | 0.1 |
| OCGT (large GT) | missing | 0.08 | 0.09 | 0.1 |
| CCGT | A | 0.095 | 0.105 | 0.12 |
| CCGT with CCS | A | 0.095 | 0.105 | 0.12 |
| Biomass | A | 0.095 | 0.105 | 0.12 |
| Large scale Solar PV | missing | 0.065 | 0.07 | 0.08 |
| Solar Thermal (16hrs storage) | A | 0.095 | 0.105 | 0.12 |
| Battery storage (1hr storage) | missing | 0.075 | 0.08 | 0.095 |
| Battery storage (2hrs storage) | missing | 0.075 | 0.08 | 0.095 |
| Battery storage (4hrs storage) | missing | 0.075 | 0.08 | 0.095 |


### Value of Customer Reliability (\$/MWh, real 2025)

The table is in `Financial parameters!B47:G48`, its title is in `B43:G43`, and its notes are in `B44:G45` and `B49:G51`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_value_of_customer_reliability = parse_table_set(
    "Financial parameters",
    "Value of Customer Reliability (\$/MWh, real 2025)";
    title_range = "B43:G43",
    note_ranges = ["B44:G45", "B49:G51"],
    table_range = "B47:G48",
)
show_table(financial_parameters_value_of_customer_reliability)
````

```@raw html
</details>
```

Value of Customer Reliability (\$/MWh, real 2025): 1 rows × 6 columns [Financial parameters!B47:G48]

| Value 1 | New South Wales | Queensland | South Australia | Tasmania | Victoria |
|:--|--:|--:|--:|--:|--:|
| Value of customer reliability (\$/MWh, real 2025) | 31428.0583 | 26164.646 | 33856.5439 | 19295.7914 | 36356.1567 |


### Value of emissions reduction (\$/tonne CO2-e)

The table is in `Financial parameters!B57:C88`, its title is in `B54:C54`, and its notes are in `B55:C55` and `B89:C90`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_value_of_emissions_reduction = parse_table_set(
    "Financial parameters",
    "Value of emissions reduction (\$/tonne CO2-e)";
    title_range = "B54:C54",
    note_ranges = ["B55:C55", "B89:C90"],
    table_range = "B57:C88",
)
show_table(financial_parameters_value_of_emissions_reduction)
````

```@raw html
</details>
```

Value of emissions reduction (\$/tonne CO2-e): 31 rows × 2 columns [Financial parameters!B57:C88] (showing first 10 of 31 rows)

| Financial year | VER (\$/tonne CO2-e) |
|:--|--:|
| 2024-25 | 76.6428 |
| 2025-26 | 81.9285 |
| 2026-27 | 86.6856 |
| 2027-28 | 91.4428 |
| 2028-29 | 97.2571 |
| 2029-30 | 105.7142 |
| 2030-31 | 115.7571 |
| 2031-32 | 125.7999 |
| 2032-33 | 136.8999 |
| 2033-34 | 148.5285 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
