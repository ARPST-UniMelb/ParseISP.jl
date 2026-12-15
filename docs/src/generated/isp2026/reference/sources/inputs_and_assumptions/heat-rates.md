```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/heat_rates.jl"
```

# 2026 ISP: Heat rates

## What this is

`Heat rates`. Efficiency of conversion of fuel to output for thermal generators.


## How it is read

### Existing generator heat rates

Table set ranges: title `Heat rates!B7:E7`; notes none; table `Heat rates!B8:E740`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
heat_rates_existing_generator_heat_rates = parse_table_set(
    "Heat rates",
    "Existing generator heat rates";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E740",
)
show_table(heat_rates_existing_generator_heat_rates)
````

```@raw html
</details>
```

Existing generator heat rates: 732 rows × 4 columns [Heat rates!B8:E740] (showing first 10 of 732 rows)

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

Table set ranges: title `Heat rates!H7:I7`; notes `Heat rates!H30:I31`; table `Heat rates!H8:I29`.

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


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
