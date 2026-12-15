```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/gpg_min_stable_level.jl"
```

# 2026 ISP: GPG Min Stable Level

## What this is

`GPG Min Stable Level`. Minimum operating levels for large GPG units.
[Generator operating assumptions](../../../../shared/source-material/generator-operation.md) explains the subject and how ParseISP uses it.


## How it is read

### Existing GPG minimum stable levels

Table set ranges: title `GPG Min Stable Level!B10:E10`; notes none; table `GPG Min Stable Level!B11:E150`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_min_stable_level_existing_gpg_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "Existing GPG minimum stable levels";
    title_range = "B10:E10",
    note_ranges = String[],
    table_range = "B11:E150",
)
show_table(gpg_min_stable_level_existing_gpg_minimum_stable_levels)
````

```@raw html
</details>
```

Existing GPG minimum stable levels: 139 rows × 4 columns [GPG Min Stable Level!B11:E150] (showing first 10 of 139 rows)

| IASR ID | Power Station | Technology Type | Min Stable Level (MW) |
|:--|:--|:--|--:|
| ANGAS1 | Angaston | Reciprocating engine | 3 |
| ANGAS2 | Angaston | Reciprocating engine | 3 |
| BDL01 | Bairnsdale | OCGT (small GT) | 20 |
| BDL02 | Bairnsdale | OCGT (small GT) | 20 |
| BARCALDN | Barcaldine Power Station | OCGT (small GT) | 20 |
| BIPS1_01 | Barker Inlet Power Station | Reciprocating engine | 8 |
| BIPS1_02 | Barker Inlet Power Station | Reciprocating engine | 8 |
| BIPS1_03 | Barker Inlet Power Station | Reciprocating engine | 8 |
| BIPS1_04 | Barker Inlet Power Station | Reciprocating engine | 8 |
| BIPS1_05 | Barker Inlet Power Station | Reciprocating engine | 8 |


### New entrant GPG minimum stable levels

Table set ranges: title `GPG Min Stable Level!G10:H10`; notes `GPG Min Stable Level!G33:H35`; table `GPG Min Stable Level!G11:H32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_min_stable_level_new_entrant_gpg_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "New entrant GPG minimum stable levels";
    title_range = "G10:H10",
    note_ranges = ["G33:H35"],
    table_range = "G11:H32",
)
show_table(gpg_min_stable_level_new_entrant_gpg_minimum_stable_levels)
````

```@raw html
</details>
```

New entrant GPG minimum stable levels: 21 rows × 2 columns [GPG Min Stable Level!G11:H32] (showing first 10 of 21 rows)

| Technology | Min Stable Level (% of nameplate) |
|:--|--:|
| OCGT (small GT) | 0.5 |
| OCGT (large GT) | 0.5 |
| CCGT | 0.46 |
| CCGT with CCS | 0.46 |
| Biomass | 0.4 |
| Large scale Solar PV | 0 |
| Solar Thermal (16hrs storage) | 0.2 |
| Battery storage (1hr storage) | 0 |
| Battery storage (2hrs storage) | 0 |
| Battery storage (4hrs storage) | 0 |


## How ParseISP uses it

`static`. Read by `read_isp2026_gpg_minimum_stable_level`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
