```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/affine_heat_rates.jl"
```

# 2024 ISP: Affine Heat rates

## What this is

The `Affine Heat rates` worksheet divides the fuel use of each thermal unit into two parts, at the higher heating value (`Affine Heat rates!B3`).
The no-load heat input applies in every hour that the unit is online, and the marginal heat rate applies to each MWh that it generates.
A unit with a no-load heat input therefore uses more fuel per MWh at low output than at full output, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) gives the formula.
For the steam turbine of a combined-cycle station, the marginal heat rate is for exhaust heat from the gas turbines, and not for fuel (`Affine Heat rates!B4`).


## How it is read

### Existing affine heat rates

The table is in `Affine Heat rates!B7:F184`, its title is in `B6:F6`, and its notes are in `B3:B4` and `B185:F185`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
affine_heat_rates_existing_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "existing affine heat rates";
    title_range = "B6:F6",
    note_ranges = ["B3:B4", "B185:F185"],
    table_range = "B7:F184",
)
show_table(affine_heat_rates_existing_affine_heat_rates)
````

```@raw html
</details>
```

existing affine heat rates: 177 rows × 5 columns [Affine Heat rates!B7:F184] (showing first 10 of 177 rows)

| Station | Generating Unit | Technology Type | No load heat input (GJ/h) | Marginal heat rate (GJ/MWh) |
|:--|:--|:--|--:|--:|
| Bayswater | BW01 | Steam Sub Critical | 420.42 | 8.8118 |
| Bayswater | BW02 | Steam Sub Critical | 420.42 | 8.8118 |
| Bayswater | BW03 | Steam Sub Critical | 420.42 | 8.8118 |
| Bayswater | BW04 | Steam Sub Critical | 420.42 | 8.8118 |
| Callide B | CALL_B_1 | Steam Sub Critical | 222.95 | 8.5233 |
| Callide B | CALL_B_2 | Steam Sub Critical | 222.95 | 8.5233 |
| Callide C | CPP_3 | Steam Super Critical | 286.65 | 8.6653 |
| Callide C | CPP_4 | Steam Super Critical | 286.65 | 8.6653 |
| Eraring | ER01 | Steam Sub Critical | 458.64 | 8.9121 |
| Eraring | ER02 | Steam Sub Critical | 458.64 | 8.9121 |


### New entrant affine heat rates

The table is in `Affine Heat rates!H7:K13`, its title is in `H6:K6`, and its notes are in `B3` and `H14:K14`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "new entrant affine heat rates";
    title_range = "H6:K6",
    note_ranges = ["B3:B3", "H14:K14"],
    table_range = "H7:K13",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)
````

```@raw html
</details>
```

new entrant affine heat rates: 6 rows × 4 columns [Affine Heat rates!H7:K13]

| Technology | Unit nominal capacity (MW) | No load heat input (GJ/h) | Marginal heat rate (GJ/MWh) |
|:--|--:|--:|--:|
| OCGT (small GT) | 49 | 133.2669 | 7.4705 |
| OCGT (large GT) | 265 | 720.7293 | 8.2115 |
| CCGT | 409 | 390.1276 | 6.2954 |
| CCGT with CCS | 409 | 390.1276 | 8.0093 |
| Biomass | 30 | 39.8 | 16.0433 |
| Hydrogen reciprocating engines | 17.6 | 0 | 11.7031 |


### Committed anticipated affine heat rates

The table is in `Affine Heat rates!B188:F193`, its title is in `B187:F187`, and its notes are in `B3` and `B194:F194`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
affine_heat_rates_committed_anticipated_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "committed anticipated affine heat rates";
    title_range = "B187:F187",
    note_ranges = ["B3:B3", "B194:F194"],
    table_range = "B188:F193",
)
show_table(affine_heat_rates_committed_anticipated_affine_heat_rates)
````

```@raw html
</details>
```

committed anticipated affine heat rates: 5 rows × 5 columns [Affine Heat rates!B188:F193]

| Station | Generating Unit | Technology Type | No load heat input (GJ/h) | Marginal heat rate (GJ/MWh) |
|:--|:--|:--|--:|--:|
| Tallawarra B | Tallawarra B | OCGT | 870.3147 | 8.2115 |
| Kurri Kurri | Kurri Kurri 1 | OCGT | 1019.9 | 8.2115 |
| Kurri Kurri | Kurri Kurri 2 | OCGT | 1019.9 | 8.2115 |
| Kogan Gas | Kogan Gas | Hydrogen-based gas turbines | 543.9467 | 10.0003 |
| SA Hydrogen Turbine | SA Hydrogen Turbine | Hydrogen-based gas turbines | 543.9467 | 10.0003 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
