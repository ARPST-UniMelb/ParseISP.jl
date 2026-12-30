```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/heat_rates.jl"
```

# 2024 ISP: Heat rates

## What this is

The `Heat rates` worksheet gives the average fuel use of thermal generators for each MWh generated, at the higher heating value (`Heat rates!B3`).
At low output, most generators use more fuel per MWh, and [`Affine Heat rates`](affine-heat-rates.md) gives the values for that calculation (`Heat rates!B4`).


## How it is read

### Existing, committed, anticipated, and additional generators

The table is in `Heat rates!B8:D69`, its title is in `B7:D7`, and its notes are in `B3:B4` and `B70:D73`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
heat_rates_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Heat rates",
    "existing, committed, anticipated, and additional generators";
    title_range = "B7:D7",
    note_ranges = ["B3:B4", "B70:D73"],
    table_range = "B8:D69",
)
show_table(heat_rates_existing_committed_anticipated_and_additional_generators)
````

```@raw html
</details>
```

existing, committed, anticipated, and additional generators: 61 rows × 3 columns [Heat rates!B8:D69] (showing first 10 of 61 rows)

| Generator | Technology | Heat rate (GJ/MWh) |
|:--|:--|--:|
| Bayswater | Steam Sub Critical | 9.4488 |
| Eraring | Steam Sub Critical | 9.5491 |
| Mt Piper | Steam Sub Critical | 9.2545 |
| Vales Point B | Steam Sub Critical | 9.6774 |
| Callide B | Steam Sub Critical | 9.1603 |
| Callide C | Steam Super Critical | 9.3023 |
| Gladstone | Steam Sub Critical | 9.4737 |
| Kogan Creek | Steam Super Critical | 8.802 |
| Millmerran | Steam Super Critical | 9.2072 |
| Stanwell | Steam Sub Critical | 9.068 |


### New entrant heat rates

The table is in `Heat rates!F8:G14`, its title is in `F7:G7`, and its notes are in `B3:B4` and `F15:G16`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
heat_rates_new_entrant_heat_rates = parse_table_set(
    "Heat rates",
    "new entrant heat rates";
    title_range = "F7:G7",
    note_ranges = ["B3:B4", "F15:G16"],
    table_range = "F8:G14",
)
show_table(heat_rates_new_entrant_heat_rates)
````

```@raw html
</details>
```

new entrant heat rates: 6 rows × 2 columns [Heat rates!F8:G14]

| Technology | Heat rate (GJ/MWh) |
|:--|--:|
| OCGT (small GT) | 10.1902 |
| OCGT (large GT) | 10.9312 |
| CCGT | 7.2492 |
| CCGT with CCS | 8.9631 |
| Biomass | 17.37 |
| Hydrogen reciprocating engines | 11.7031 |


## How ParseISP uses it

`Generator.hrate` contains these values, and [Generator gas consumption](../../../../isp2026/reference/output-tables.md#Generator-gas-consumption) shows how to calculate the fuel use from them.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
