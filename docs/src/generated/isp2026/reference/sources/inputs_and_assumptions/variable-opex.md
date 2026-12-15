```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/variable_opex.jl"
```

# 2026 ISP: Variable OPEX

## What this is

`Variable OPEX`. Variable operating cost per MWh of output for each generator or generator class.


## How it is read

### Existing generator variable OPEX

Table set ranges: title `Variable OPEX!B5:E5`; notes `Variable OPEX!B734:E738`; table `Variable OPEX!B6:E733`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variable_opex_existing_generator_variable_opex = parse_table_set(
    "Variable OPEX",
    "Existing generator variable OPEX";
    title_range = "B5:E5",
    note_ranges = ["B734:E738"],
    table_range = "B6:E733",
)
show_table(variable_opex_existing_generator_variable_opex)
````

```@raw html
</details>
```

Existing generator variable OPEX: 726 rows × 4 columns [Variable OPEX!B6:E733] (showing first 10 of 726 rows)

| IASR ID | Power Station / Technology | Technology | Variable OPEX (\$/MWh sent out)1,4 |
|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | 8 |
| BW02 | Bayswater | Steam Sub Critical | 8 |
| BW03 | Bayswater | Steam Sub Critical | 8 |
| BW04 | Bayswater | Steam Sub Critical | 8 |
| CALL_B_1 | Callide B | Steam Sub Critical | 7 |
| CALL_B_2 | Callide B | Steam Sub Critical | 7 |
| CPP_3 | Callide C | Steam Super Critical | 8 |
| CPP_4 | Callide C | Steam Super Critical | 8 |
| ER01 | Eraring | Steam Sub Critical | 8 |
| ER02 | Eraring | Steam Sub Critical | 8 |


### New entrant variable OPEX

Table set ranges: title `Variable OPEX!G5:H5`; notes none; table `Variable OPEX!G6:H32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "New entrant variable OPEX";
    title_range = "G5:H5",
    note_ranges = String[],
    table_range = "G6:H32",
)
show_table(variable_opex_new_entrant_variable_opex)
````

```@raw html
</details>
```

New entrant variable OPEX: 25 rows × 2 columns [Variable OPEX!G6:H32] (showing first 10 of 25 rows)

| Generator | Base value |
|:--|--:|
| OCGT (small GT) | 16.3946 |
| OCGT (large GT) | 8.2482 |
| CCGT | 4.175 |
| CCGT with CCS | 8.1464 |
| Biomass | 10.9365 |
| Large scale Solar PV | 0 |
| Solar Thermal (16hrs storage) | 0 |
| Battery storage (1hr storage) | 0 |
| Battery storage (2hrs storage) | 0 |
| Battery storage (4hrs storage) | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
