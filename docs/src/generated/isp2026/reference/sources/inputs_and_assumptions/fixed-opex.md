```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/fixed_opex.jl"
```

# 2026 ISP: Fixed OPEX

## What this is

`Fixed OPEX`. Fixed operating cost regardless of output for each generator or generator class.


## How it is read

### Existing generator fixed OPEX

Table set ranges: title `Fixed OPEX!B5:E5`; notes `Fixed OPEX!B734:E739`; table `Fixed OPEX!B6:E733`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fixed_opex_existing_generator_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "Existing generator fixed OPEX";
    title_range = "B5:E5",
    note_ranges = ["B734:E739"],
    table_range = "B6:E733",
)
show_table(fixed_opex_existing_generator_fixed_opex)
````

```@raw html
</details>
```

Existing generator fixed OPEX: 726 rows × 4 columns [Fixed OPEX!B6:E733] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology | Fixed OPEX (\$/kW/year)4 |
|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | 28 |
| BW02 | Bayswater | Steam Sub Critical | 28 |
| BW03 | Bayswater | Steam Sub Critical | 28 |
| BW04 | Bayswater | Steam Sub Critical | 28 |
| CALL_B_1 | Callide B | Steam Sub Critical | 38 |
| CALL_B_2 | Callide B | Steam Sub Critical | 38 |
| CPP_3 | Callide C | Steam Super Critical | 52 |
| CPP_4 | Callide C | Steam Super Critical | 52 |
| ER01 | Eraring | Steam Sub Critical | 28 |
| ER02 | Eraring | Steam Sub Critical | 28 |


### New entrant fixed OPEX

Table set ranges: title `Fixed OPEX!G5:I5`; notes `Fixed OPEX!G29:I32`; table `Fixed OPEX!G6:I28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "New entrant fixed OPEX";
    title_range = "G5:I5",
    note_ranges = ["G29:I32"],
    table_range = "G6:I28",
)
show_table(fixed_opex_new_entrant_fixed_opex)
````

```@raw html
</details>
```

New entrant fixed OPEX: 21 rows × 3 columns [Fixed OPEX!G6:I28] (showing first 10 of 21 rows)

| Technology Type | Base value (\$/kW/year)) | Unit |
|:--|--:|:--|
| OCGT (small GT) | 17.6858 | \$ |
| OCGT (large GT) | 14.3234 | \$ |
| CCGT | 15.303 | \$ |
| CCGT with CCS | 22.9545 | \$ |
| Biomass | 187.4538 | \$ |
| Large scale Solar PV | 12.2196 | \$ |
| Solar Thermal (16hrs storage) | 124.3212 | \$ |
| Battery storage (1hr storage) | 9.1647 | \$ |
| Battery storage (2hrs storage) | 13.5434 | \$ |
| Battery storage (4hrs storage) | 21.588 | \$ |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
