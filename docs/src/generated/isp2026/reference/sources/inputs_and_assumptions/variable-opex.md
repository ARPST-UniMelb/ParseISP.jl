```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/variable_opex.jl"
```

# 2026 ISP: Variable OPEX

## What this is

The `Variable OPEX` worksheet gives the operating and maintenance cost for each MWh sent out (`Variable OPEX!E6`), without fuel (`Variable OPEX!B3`), in real 2025 dollars.
The costs of existing and planned units already include a [locational cost factor](locational-cost-factors.md) (`Variable OPEX!B738`), and the base values of new technologies do not.
Wind, solar, pumped hydro, and electrolysers have 0 because AEMO includes their variable cost in [Fixed OPEX](fixed-opex.md) (`Variable OPEX!G31:G32`).


## How it is read

### Existing generator variable OPEX

The table is in `Variable OPEX!B6:E733`, its title is in `B5:E5`, and its notes are in `B734:E738`.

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

The table is in `Variable OPEX!G6:H28`, its title is in `G5:H5`, and its notes are in `G29:H32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "New entrant variable OPEX";
    title_range = "G5:H5",
    note_ranges = ["G29:H32"],
    table_range = "G6:H28",
)
show_table(variable_opex_new_entrant_variable_opex)
````

```@raw html
</details>
```

New entrant variable OPEX: 21 rows × 2 columns [Variable OPEX!G6:H28] (showing first 10 of 21 rows)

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


## How ParseISP uses it

ParseISP writes the costs of generators to `Generator.cvom`, and `Generator.cvar` includes them too.
For new thermal units, ParseISP multiplies the base value by the factor of the technology in their cost zone ([Locational Cost Factors](locational-cost-factors.md#How-ParseISP-uses-it)).
[Operating cost](../../../tutorials/operating-cost.md) shows how to combine this cost with the fuel cost, which is for energy generated.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
