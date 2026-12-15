```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/first_of_a_kind_premium.jl"
```

# 2026 ISP: First-of-a-kind premium

## What this is

`First-of-a-kind premium`. Premiums applied to emerging generation technologies to reflect the tendency of first-of-a-kind installations to exceed estimated costs.


## How it is read

### First-of-a-kind premium factors

Table set ranges: title `First-of-a-kind premium!B2:D2`; notes `First-of-a-kind premium!B3:D5`; table `First-of-a-kind premium!B7:D11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
first_of_a_kind_premium_first_of_a_kind_premium_factors = parse_table_set(
    "First-of-a-kind premium",
    "First-of-a-kind premium factors";
    title_range = "B2:D2",
    note_ranges = ["B3:D5"],
    table_range = "B7:D11",
)
show_table(first_of_a_kind_premium_first_of_a_kind_premium_factors)
````

```@raw html
</details>
```

First-of-a-kind premium factors: 4 rows × 3 columns [First-of-a-kind premium!B7:D11]

| Technology | Cost premium - first year of development | Cost premium - second year of development |
|:--|--:|--:|
| CCGT with CCS | 0.42 | 0.21 |
| Solar Thermal (16hrs storage) | 0.37 | 0.18 |
| Wind - offshore (fixed) | 0.63 | 0.31 |
| Wind - offshore (floating) | 0.63 | 0.31 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
