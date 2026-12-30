```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/first_of_a_kind_premium.jl"
```

# 2026 ISP: First-of-a-kind premium

## What this is

The `First-of-a-kind premium` worksheet gives the extra cost that AEMO adds to the [build cost](build-costs.md) of four emerging technologies, because first projects tend to cost more than estimated (`First-of-a-kind premium!B3`).
The values are fractions of the build cost, so 0.63 adds 63%.
The two years in the table are the first years in which AEMO's model builds the technology, and not calendar years:

> "The factors will be applied to the capacity of each relevant technology on the first year they are developed in the modelling, before halving in the second year and finally reducing to zero for all subsequent developments." ([2025 Inputs, Assumptions and Scenarios Report, p. 134](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=134))


## How it is read

### First-of-a-kind premium factors

The table is in `First-of-a-kind premium!B7:D11`, its title is in `B2:D2`, and its notes are in `B3:D5`.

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
