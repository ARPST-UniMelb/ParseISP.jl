```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/financial_parameters.jl"
```

# 2024 ISP: Financial parameters

## What this is

`Financial parameters`. Financial parameters (discount rate, weighted average cost of capital, value of customer reliability, and value of emissions reductions) used during cost benefit analysis.


## How it is read

### Discount rate

Table set ranges: title `Financial parameters!B2:B2`; notes `Financial parameters!B3:B5`, `Financial parameters!B10:B10`; table `Financial parameters!B7:E9`.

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

Table set ranges: title `Financial parameters!B12:B12`; notes `Financial parameters!B13:B14`, `Financial parameters!B19:B21`; table `Financial parameters!B16:G17`.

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


### Source notes 1

Text source ranges: title `Financial parameters!B19:B19`; notes `Financial parameters!B20:B21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
financial_parameters_text_01_title = read_source_range("Financial parameters", "B19:B19");
financial_parameters_text_01_notes =
    [read_source_range("Financial parameters", cell_range) for cell_range in ["B20:B21"]];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
