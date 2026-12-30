```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/heat_rates.jl"
```

# 2026 ISP: Heat rates

## What this is

The `Heat rates` worksheet gives the average fuel use of thermal generators for each MWh generated, at the higher heating value (`Heat rates!B3`).
At low output, most generators use more fuel per MWh, and [`Affine Heat rates`](affine-heat-rates.md) gives the values for that calculation (`Heat rates!B4`).


## How it is read

### Existing generator heat rates

The table is in `Heat rates!B8:E734`, its title is in `B7:E7`, and its notes are in `B735:E740`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
heat_rates_existing_generator_heat_rates = parse_table_set(
    "Heat rates",
    "Existing generator heat rates";
    title_range = "B7:E7",
    note_ranges = ["B735:E740"],
    table_range = "B8:E734",
)
show_table(heat_rates_existing_generator_heat_rates)
````

```@raw html
</details>
```

Existing generator heat rates: 726 rows × 4 columns [Heat rates!B8:E734] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology | Heat rate (GJ/MWh) |
|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | 10.0519 |
| BW02 | Bayswater | Steam Sub Critical | 10.0519 |
| BW03 | Bayswater | Steam Sub Critical | 10.0519 |
| BW04 | Bayswater | Steam Sub Critical | 10.0519 |
| CALL_B_1 | Callide B | Steam Sub Critical | 10.0663 |
| CALL_B_2 | Callide B | Steam Sub Critical | 10.0663 |
| CPP_3 | Callide C | Steam Super Critical | 9.8961 |
| CPP_4 | Callide C | Steam Super Critical | 9.8961 |
| ER01 | Eraring | Steam Sub Critical | 10.1586 |
| ER02 | Eraring | Steam Sub Critical | 10.1586 |


### New entrant heat rates

The table is in `Heat rates!H8:I29`, its title is in `H7:I7`, and its notes are in `H30:I31`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
heat_rates_new_entrant_heat_rates = parse_table_set(
    "Heat rates",
    "New entrant heat rates";
    title_range = "H7:I7",
    note_ranges = ["H30:I31"],
    table_range = "H8:I29",
)
show_table(heat_rates_new_entrant_heat_rates)
````

```@raw html
</details>
```

New entrant heat rates: 21 rows × 2 columns [Heat rates!H8:I29] (showing first 10 of 21 rows)

| Technology | Heat rate (GJ/MWh) |
|:--|--:|
| OCGT (small GT) | 10.6487 |
| OCGT (large GT) | 10.9312 |
| CCGT | 7.2492 |
| CCGT with CCS | 9.0396 |
| Biomass | 17.5351 |
| Battery Storage (1hr storage) | 0 |
| Battery Storage (2hrs storage) | 0 |
| Battery Storage (4hrs storage) | 0 |
| Battery Storage (8hrs storage) | 0 |
| Large scale Solar PV | 0 |


## How ParseISP uses it

`Generator.hrate` contains these values, and [Generator gas consumption](../../output-tables.md#Generator-gas-consumption) shows how to calculate the fuel use from them.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
