```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/auxiliary.jl"
```

# 2026 ISP: Auxiliary

## What this is

`Auxiliary`. Auxiliary (self) load for each generator or generator class.


## How it is read

### Existing, committed, anticipated, and additional generators auxiliary load (% of generation)

Table set ranges: title `Auxiliary!B5:E5`; notes `Auxiliary!B3:B3`, `Auxiliary!B733:E736`; table `Auxiliary!B6:E732`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "Existing, committed, anticipated, and additional generators auxiliary load (% of generation)";
        title_range = "B5:E5",
        note_ranges = ["B3:B3", "B733:E736"],
        table_range = "B6:E732",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
)
````

```@raw html
</details>
```

Existing, committed, anticipated, and additional generators auxiliary load (% of generation): 726 rows × 4 columns [Auxiliary!B6:E732] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology | Auxiliary load (% of generation) |
|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | 5.7918 |
| BW02 | Bayswater | Steam Sub Critical | 5.7918 |
| BW03 | Bayswater | Steam Sub Critical | 5.7918 |
| BW04 | Bayswater | Steam Sub Critical | 5.7918 |
| CALL_B_1 | Callide B | Steam Sub Critical | 6.671 |
| CALL_B_2 | Callide B | Steam Sub Critical | 6.671 |
| CPP_3 | Callide C | Steam Super Critical | 6.671 |
| CPP_4 | Callide C | Steam Super Critical | 6.671 |
| ER01 | Eraring | Steam Sub Critical | 5.7918 |
| ER02 | Eraring | Steam Sub Critical | 5.7918 |


### New entrant auxiliary load

Table set ranges: title `Auxiliary!G5:H5`; notes `Auxiliary!B3:B3`, `Auxiliary!G28:H29`; table `Auxiliary!G6:H27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "New entrant auxiliary load";
    title_range = "G5:H5",
    note_ranges = ["B3:B3", "G28:H29"],
    table_range = "G6:H27",
)
show_table(auxiliary_new_entrant_auxiliary_load)
````

```@raw html
</details>
```

New entrant auxiliary load: 21 rows × 2 columns [Auxiliary!G6:H27] (showing first 10 of 21 rows)

| Generator | Auxiliary load (% of generation) |
|:--|--:|
| OCGT (small GT) | 1.5 |
| OCGT (large GT) | 1.1 |
| CCGT | 2.5 |
| CCGT with CCS | 9.2 |
| Biomass | 7.3 |
| Large scale Solar PV | 2.9 |
| Solar Thermal (16hrs storage) | 6.7 |
| Battery storage (1hr storage) | 0.85 |
| Battery storage (2hrs storage) | 0.95 |
| Battery storage (4hrs storage) | 1.2 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
