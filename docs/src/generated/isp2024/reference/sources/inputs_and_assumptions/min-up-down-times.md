```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/min_up_down_times.jl"
```

# 2024 ISP: Min Up&Down Times

## What this is

`Min Up&Down Times`. Minimum Up and Down Times (Time-Sequential Model) — Existing generators (minimum up/down times, hours).


## How it is read

### Overview

Text source ranges: title `Min Up&Down Times!B2:B2`; notes `Min Up&Down Times!B3:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
min_up_down_times_overview_title = read_source_range("Min Up&Down Times", "B2:B2");
min_up_down_times_overview_notes =
    [read_source_range("Min Up&Down Times", cell_range) for cell_range in ["B3:B5"]];
````

```@raw html
</details>
```

### Existing minimum up and down times

Table set ranges: title `Min Up&Down Times!B7:E7`; notes none; table `Min Up&Down Times!B8:E25`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
min_up_down_times_existing_minimum_up_and_down_times = parse_table_set(
    "Min Up&Down Times",
    "existing minimum up and down times";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E25",
)
show_table(min_up_down_times_existing_minimum_up_and_down_times)
````

```@raw html
</details>
```

existing minimum up and down times: 17 rows × 4 columns [Min Up&Down Times!B8:E25] (showing first 10 of 17 rows)

| Generator Station | Generating Unit | Technology Type | Min Up/Down Time (h) |
|:--|:--|:--|--:|
| Condamine | CPSA_GT1 | CCGT - Gas Turbine | 4 |
| Condamine | CPSA_GT2 | CCGT - Gas Turbine | 4 |
| Darling Downs | DDPS1_GT1 | CCGT - Gas Turbine | 4 |
| Darling Downs | DDPS1_GT2 | CCGT - Gas Turbine | 4 |
| Darling Downs | DDPS1_GT3 | CCGT - Gas Turbine | 4 |
| Newport | NPS | Gas-powered steam turbine | 4 |
| Osborne | OsborneGT | CCGT - Gas Turbine | 4 |
| Pelican Point | PPCCGTGT1 | CCGT - Gas Turbine | 4 |
| Pelican Point | PPCCGTGT2 | CCGT - Gas Turbine | 4 |
| Swanbank E GT | SWAN_E | CCGT | 4 |


### New entrant minimum up and down times in hours

Table set ranges: title `Min Up&Down Times!G7:H7`; notes `Min Up&Down Times!B2:B5`, `Min Up&Down Times!G13:H13`; table `Min Up&Down Times!G8:H12`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
min_up_down_times_new_entrant_minimum_up_and_down_times = parse_table_set(
    "Min Up&Down Times",
    "new entrant minimum up and down times in hours";
    title_range = "G7:H7",
    note_ranges = ["B2:B5", "G13:H13"],
    table_range = "G8:H12",
)
show_table(min_up_down_times_new_entrant_minimum_up_and_down_times)
````

```@raw html
</details>
```

new entrant minimum up and down times in hours: 4 rows × 2 columns [Min Up&Down Times!G8:H12]

| Technology | Min Up/Down Time (h) |
|:--|--:|
| OCGT (small GT) | 1 |
| OCGT (large GT) | 1 |
| CCGT | 4 |
| CCGT with CCS | 4 |


## How ParseISP uses it

`static`. Read by `generator_minimum_up_down_times`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
