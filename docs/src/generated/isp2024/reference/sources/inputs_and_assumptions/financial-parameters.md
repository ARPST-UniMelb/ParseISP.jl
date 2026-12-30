```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/financial_parameters.jl"
```

# 2024 ISP: Financial parameters

## What this is

The `Financial parameters` worksheet gives the discount rate, the weighted average cost of capital (WACC), and the value of customer reliability (VCR) that AEMO uses in its cost-benefit analysis.
The rates are before tax and in real terms (`Financial parameters!B5`), and they are fractions, so 0.07 is 7%.
AEMO uses the WACC to turn capital costs into annual payments, and the discount rate to calculate present values ([2023 IASR, p. 123](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=123)).
`Demand.voll` is the VCR of each region ([Demand](../../../../../editions/isp2024.md#Demand)).


## How it is read

### Discount rate

The table is in `Financial parameters!B7:E9`, its title is in `B2`, and its notes are in `B3:B5` and `B10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_discount_rate = parse_table_set(
    "Financial parameters",
    "Discount rate";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B10:B10"],
    table_range = "B7:E9",
)
show_table(financial_parameters_discount_rate)
````

```@raw html
</details>
```

Discount rate: 2 rows × 4 columns [Financial parameters!B7:E9]

| Value 1 | Lower bound | Central assumption | Upper bound |
|:--|--:|--:|--:|
| Discount rate (%) | 0.03 | 0.07 | 0.105 |
| WACC, all new generation and transmission (%) | 0.03 | 0.07 | 0.105 |


### Value of customer reliability (VCR)

The table is in `Financial parameters!B16:G17`, its title is in `B12`, and its notes are in `B13:B14` and `B19:B21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_value_of_customer_reliability = parse_table_set(
    "Financial parameters",
    "Value of customer reliability (VCR)";
    title_range = "B12:B12",
    note_ranges = ["B13:B14", "B19:B21"],
    table_range = "B16:G17",
)
show_table(financial_parameters_value_of_customer_reliability)
````

```@raw html
</details>
```

Value of customer reliability (VCR): 1 rows × 6 columns [Financial parameters!B16:G17]

| Value 1 | New South Wales | Queensland | South Australia | Tasmania | Victoria |
|:--|--:|--:|--:|--:|--:|
| Value of customer reliability (\$/MWh, real 2023) | 49215.6544 | 46773.5671 | 50512.6482 | 37577.7646 | 48152.3533 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
