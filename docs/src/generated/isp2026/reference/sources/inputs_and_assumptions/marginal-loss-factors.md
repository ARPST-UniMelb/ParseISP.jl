```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/marginal_loss_factors.jl"
```

# 2026 ISP: Marginal Loss Factors

## What this is

`Marginal Loss Factors`. Marginal loss factors for each generator.


## How it is read

### Existing generator marginal loss factors — column G contains shadow-connection values for 10 existing rows despite the B6 note

Table set ranges: title `Marginal Loss Factors!B10:G10`; notes `Marginal Loss Factors!B3:B4`, `Marginal Loss Factors!B5:B5`, `Marginal Loss Factors!B6:B6`, `Marginal Loss Factors!B8:B8`, `Marginal Loss Factors!G12:G12`, `Marginal Loss Factors!B739:G748`; table `Marginal Loss Factors!B12:G738`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_existing_generator_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "Existing generator marginal loss factors — column G contains shadow-connection values for 10 existing rows despite the B6 note";
    title_range = "B10:G10",
    note_ranges = ["B3:B4", "B5:B5", "B6:B6", "B8:B8", "G12:G12", "B739:G748"],
    table_range = "B12:G738",
)
show_table(marginal_loss_factors_existing_generator_marginal_loss_factors)
````

```@raw html
</details>
```

Existing generator marginal loss factors — column G contains shadow-connection values for 10 existing rows despite the B6 note: 726 rows × 6 columns [Marginal Loss Factors!B12:G738] (showing first 10 of 726 rows)

| IASR ID | TNI Code | Power Station | Status | MLF | Shadow connection point |
|:--|:--|:--|:--|--:|:--|
| BW01 | NBAY | Bayswater | Existing | 0.9637 | missing |
| BW02 | NBAY | Bayswater | Existing | 0.9637 | missing |
| BW03 | NBAY | Bayswater | Existing | 0.9637 | missing |
| BW04 | NBAY | Bayswater | Existing | 0.9637 | missing |
| CALL_B_1 | QCAB | Callide B | Existing | 0.9252 | missing |
| CALL_B_2 | QCAB | Callide B | Existing | 0.9252 | missing |
| CPP_3 | QCAC | Callide C | Existing | 0.9222 | missing |
| CPP_4 | QCAC | Callide C | Existing | 0.9222 | missing |
| ER01 | NEP3 | Eraring | Existing | 0.9846 | missing |
| ER02 | NEP3 | Eraring | Existing | 0.9846 | missing |


### New entrant generator marginal loss factors

Table set ranges: title `Marginal Loss Factors!I10:M10`; notes `Marginal Loss Factors!B3:B4`, `Marginal Loss Factors!B7:B7`; table `Marginal Loss Factors!I12:M536`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_new_entrant_generator_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "New entrant generator marginal loss factors";
    title_range = "I10:M10",
    note_ranges = ["B3:B4", "B7:B7"],
    table_range = "I12:M536",
)
show_table(marginal_loss_factors_new_entrant_generator_marginal_loss_factors)
````

```@raw html
</details>
```

New entrant generator marginal loss factors: 524 rows × 5 columns [Marginal Loss Factors!I12:M536] (showing first 10 of 524 rows)

| IASR ID | Power Station | Status | MLF | Shadow connection point |
|:--|:--|:--|--:|:--|
| BOTN - Cethana - 20h | BOTN - Cethana - 20h | New Entrant | 1 | Tamar Valley CCGT |
| CNSW Battery - 1h | CNSW Battery - 1h | New Entrant | 0.9637 | Bayswater PS Unit 1 |
| CNSW Battery - 2h | CNSW Battery - 2h | New Entrant | 0.9637 | Bayswater PS Unit 1 |
| CNSW Battery - 4h | CNSW Battery - 4h | New Entrant | 0.9637 | Bayswater PS Unit 1 |
| CNSW Battery - 8h | CNSW Battery - 8h | New Entrant | 0.9637 | Bayswater PS Unit 1 |
| CNSW Battery - Distributed Resources | CNSW Battery - Distributed Resources | New Entrant | 0.9637 | Bayswater PS Unit 1 |
| CNSW Biomass | CNSW Biomass | New Entrant | 0.9637 | Bayswater PS Unit 1 |
| CNSW CCGT | CNSW CCGT | New Entrant | 0.9893 | Tallawarra PS |
| CNSW CCGT with CCS | CNSW CCGT with CCS | New Entrant | 0.9893 | Tallawarra PS |
| CNSW OCGT Large | CNSW OCGT Large | New Entrant | 0.9893 | Tallawarra PS |


### New entrant electrolyser marginal loss factors

Table set ranges: title `Marginal Loss Factors!O10:S10`; notes `Marginal Loss Factors!B3:B4`; table `Marginal Loss Factors!O12:S161`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "New entrant electrolyser marginal loss factors";
    title_range = "O10:S10",
    note_ranges = ["B3:B4"],
    table_range = "O12:S161",
)
show_table(marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors)
````

```@raw html
</details>
```

New entrant electrolyser marginal loss factors: 149 rows × 5 columns [Marginal Loss Factors!O12:S161] (showing first 10 of 149 rows)

| IASR ID | Power Station | Status | MLF | Shadow connection point |
|:--|:--|:--|--:|:--|
| N1 to NNSW Flexible Electrolyser Piped for Domestic | N1 to NNSW Flexible Electrolyser Piped for Domestic | New Entrant | 0.8387 | Moree Solar Farm |
| N2 to NNSW Flexible Electrolyser Piped for Domestic | N2 to NNSW Flexible Electrolyser Piped for Domestic | New Entrant | 0.8149 | White Rock Solar Farm |
| N3 to CNSW Flexible Electrolyser Piped for Domestic | N3 to CNSW Flexible Electrolyser Piped for Domestic | New Entrant | 0.9793 | Burrendong Hydro PS |
| N3 to SNW Flexible Electrolyser Piped for Domestic | N3 to SNW Flexible Electrolyser Piped for Domestic | New Entrant | 0.9793 | Burrendong Hydro PS |
| N6 to SNSW Flexible Electrolyser Piped for Domestic | N6 to SNSW Flexible Electrolyser Piped for Domestic | New Entrant | 0.9187 | Bomen Solar Farm |
| N8 to SNSW Flexible Electrolyser Piped for Domestic | N8 to SNSW Flexible Electrolyser Piped for Domestic | New Entrant | 0.9814 | Royalla Solar Farm |
| N9a to CNSW Flexible Electrolyser Piped for Domestic | N9a to CNSW Flexible Electrolyser Piped for Domestic | New Entrant | 0.923 | Wellington Solar Farm |
| N9b to SNW Flexible Electrolyser Piped for Domestic | N9b to SNW Flexible Electrolyser Piped for Domestic | New Entrant | 0.923 | Wellington Solar Farm |
| N12 to SNW Flexible Electrolyser Piped for Domestic | N12 to SNW Flexible Electrolyser Piped for Domestic | New Entrant | 0.9893 | Tallawarra PS |
| Q1 to NQ Flexible Electrolyser Piped for Domestic | Q1 to NQ Flexible Electrolyser Piped for Domestic | New Entrant | 0.9516 | Hughenden Solar Farm |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
