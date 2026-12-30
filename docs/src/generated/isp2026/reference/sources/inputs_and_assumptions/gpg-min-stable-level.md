```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/gpg_min_stable_level.jl"
```

# 2026 ISP: GPG Min Stable Level

## What this is

The `GPG Min Stable Level` worksheet gives the minimum stable level of all thermal units except coal units, for AEMO's time-sequential model.
The level usually follows a local limit on air pollution, and a gas turbine can run below it for less than an hour (`GPG Min Stable Level!B4`).
[Generator operating assumptions](../../../../shared/source-material/generator-operation.md) lists the other operating limits of thermal units.


## How it is read

### Existing GPG minimum stable levels

The table is in `GPG Min Stable Level!B11:E150`, and its title is in `B10:E10`.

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

The table gives fractions, although its heading says `% of nameplate`, so 0.46 for a CCGT means 46%.

The table is in `GPG Min Stable Level!G11:H32`, its title is in `G10:H10`, and its notes are in `G33:H35`.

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

ParseISP writes the levels of thermal units to `Generator.pmin`, and multiplies the new-entrant fractions by the unit size.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
