```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/affine_heat_rates.jl"
```

# 2026 ISP: Affine Heat rates

## What this is

`Affine Heat rates`. Heat rate curves for large thermal units.


## How it is read

### Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)

Table set ranges: title `Affine Heat rates!B6:F6`; notes `Affine Heat rates!B3:B4`, `Affine Heat rates!B191:F192`; table `Affine Heat rates!B7:F190`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
affine_heat_rates_existing_generator_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)";
    title_range = "B6:F6",
    note_ranges = ["B3:B4", "B191:F192"],
    table_range = "B7:F190",
)
show_table(affine_heat_rates_existing_generator_affine_heat_rates)
````

```@raw html
</details>
```

Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh): 183 rows × 5 columns [Affine Heat rates!B7:F190] (showing first 10 of 183 rows)

| IASR ID | Power Station | Technology Type | No load heat input (GJ/h) | Marginal heat rate (GJ/MWh) |
|:--|:--|:--|--:|--:|
| BW01 | Bayswater | Steam Sub Critical | 540 | 9.2338 |
| BW02 | Bayswater | Steam Sub Critical | 540 | 9.2636 |
| BW03 | Bayswater | Steam Sub Critical | 540 | 9.2636 |
| BW04 | Bayswater | Steam Sub Critical | 540 | 9.2636 |
| CALL_B_1 | Callide B | Steam Sub Critical | 504 | 8.6263 |
| CALL_B_2 | Callide B | Steam Sub Critical | 504 | 8.6263 |
| CPP_3 | Callide C | Steam Super Critical | 612 | 8.4527 |
| CPP_4 | Callide C | Steam Super Critical | 453.6 | 8.8161 |
| ER01 | Eraring | Steam Sub Critical | 648 | 9.2586 |
| ER02 | Eraring | Steam Sub Critical | 648 | 9.2586 |


### New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)

Table set ranges: title `Affine Heat rates!H6:K6`; notes `Affine Heat rates!B3:B3`, `Affine Heat rates!H29:K29`; table `Affine Heat rates!H7:K28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)";
    title_range = "H6:K6",
    note_ranges = ["B3:B3", "H29:K29"],
    table_range = "H7:K28",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)
````

```@raw html
</details>
```

New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh): 21 rows × 4 columns [Affine Heat rates!H7:K28] (showing first 10 of 21 rows)

| Technology | Unit nominal capacity (MW) | No load heat input (GJ/h) | Marginal heat rate (GJ/MWh) |
|:--|--:|--:|--:|
| OCGT (small GT) | 33.7 | 141.6426 | 6.4457 |
| OCGT (large GT) | 244.3 | 1358.8416 | 5.3691 |
| CCGT | 380 | 399.4006 | 6.1982 |
| CCGT with CCS | 351.5 | 319.5415 | 8.1306 |
| Biomass | 30 | 39.6332 | 16.214 |
| Large scale Solar PV | 1 | 0 | 0 |
| Solar Thermal (16hrs storage) | 1 | 0 | 0 |
| Battery storage (1hr storage) | 1 | 0 | 0 |
| Battery storage (2hrs storage) | 1 | 0 | 0 |
| Battery storage (4hrs storage) | 1 | 0 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
