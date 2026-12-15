```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/gpg_min_stable_level.jl"
```

# 2024 ISP: GPG Min Stable Level

## What this is

`GPG Min Stable Level`. Minimum Stable Level (Time-Sequential Model) — Existing generators (minimum stable level, MW; existing CCGT and gas-fired steam turbine units).


## How it is read

### Overview

Text source ranges: title `GPG Min Stable Level!B2:B2`; notes `GPG Min Stable Level!B3:C6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_min_stable_level_overview_title = read_source_range("GPG Min Stable Level", "B2:B2");
gpg_min_stable_level_overview_notes =
    [read_source_range("GPG Min Stable Level", cell_range) for cell_range in ["B3:C6"]];
````

```@raw html
</details>
```

### Existing minimum stable levels

Table set ranges: title `GPG Min Stable Level!B8:E8`; notes none; table `GPG Min Stable Level!B9:E34`.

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

Table set ranges: title `GPG Min Stable Level!G8:H8`; notes `GPG Min Stable Level!B5:B5`, `GPG Min Stable Level!G13:H13`; table `GPG Min Stable Level!G9:H12`.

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

`static`. Read by `gpg_minimum_stable_generation`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
