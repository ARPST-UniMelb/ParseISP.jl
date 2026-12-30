```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/gpg_min_stable_level.jl"
```

# 2024 ISP: GPG Min Stable Level

## What this is

The `GPG Min Stable Level` worksheet gives the minimum stable level of combined-cycle units, gas-fired steam turbines, and one open-cycle gas turbine (`QPS5`), for AEMO's time-sequential model.
[`Generation limits`](generation-limits.md) gives the levels of coal units (`GPG Min Stable Level!B5`).


## How it is read

### Existing minimum stable levels

The table is in `GPG Min Stable Level!B9:E34`, and its title is in `B8:E8`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_min_stable_level_existing_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "existing minimum stable levels";
    title_range = "B8:E8",
    note_ranges = String[],
    table_range = "B9:E34",
)
show_table(gpg_min_stable_level_existing_minimum_stable_levels)
````

```@raw html
</details>
```

existing minimum stable levels: 25 rows × 4 columns [GPG Min Stable Level!B9:E34] (showing first 10 of 25 rows)

| Generator Station | Generating Unit | Technology Type | Min Stable Level (MW) |
|:--|:--|:--|--:|
| Condamine | CPSA_GT1 | CCGT - Gas Turbine | 20 |
| Condamine | CPSA_GT2 | CCGT - Gas Turbine | 20 |
| Condamine | CPSA_ST | CCGT - Steam Turbine | 13.1 |
| Darling Downs | DDPS1_GT1 | CCGT - Gas Turbine | 58.3 |
| Darling Downs | DDPS1_GT2 | CCGT - Gas Turbine | 58.3 |
| Darling Downs | DDPS1_GT3 | CCGT - Gas Turbine | 58.3 |
| Darling Downs | DDPS1_ST | CCGT - Steam Turbine | 38.9 |
| Newport | NPS | Gas-powered steam turbine | 100 |
| Osborne | OsborneGT | CCGT - Gas Turbine | 90 |
| Osborne | OsborneST | CCGT - Steam Turbine | 20 |


### New entrant minimum stable levels (% of nameplate)

The table gives fractions, although its heading says `% of nameplate`, so 0.46 for a CCGT means 46%.

The table is in `GPG Min Stable Level!G9:H12`, its title is in `G8:H8`, and its notes are in `B5` and `G13:H13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_min_stable_level_new_entrant_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "new entrant minimum stable levels (% of nameplate)";
    title_range = "G8:H8",
    note_ranges = ["B5:B5", "G13:H13"],
    table_range = "G9:H12",
)
show_table(gpg_min_stable_level_new_entrant_minimum_stable_levels)
````

```@raw html
</details>
```

new entrant minimum stable levels (% of nameplate): 3 rows × 2 columns [GPG Min Stable Level!G9:H12]

| Technology | Min Stable Level (% of nameplate) |
|:--|--:|
| CCGT | 0.46 |
| CCGT with CCS | 0.46 |
| Biomass | 0.4 |


## How ParseISP uses it

ParseISP writes the levels to `Generator.pmin`, and multiplies the new-entrant fractions by the unit size.
Some existing and planned units are in neither this worksheet nor `Generation limits`, and ParseISP assumes their level.
Units with `fuel` `Natural Gas` and `tech` `OCGT` have 33% of `capacity`, units with `fuel` `Diesel` or `Water` have 20%, and the others have 0.
New open-cycle gas turbines also have 0.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
