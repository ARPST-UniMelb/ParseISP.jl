```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/variable_opex.jl"
```

# 2024 ISP: Variable OPEX

## What this is

`Variable OPEX`. Variable operating cost per MWh of output for each generator or generator class.


## How it is read

### Overview

Text source ranges: title `Variable OPEX!B2:B2`; notes `Variable OPEX!B3:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variable_opex_overview_title = read_source_range("Variable OPEX", "B2:B2");
variable_opex_overview_notes =
    [read_source_range("Variable OPEX", cell_range) for cell_range in ["B3:B3"]];
````

```@raw html
</details>
```

### Existing, committed, anticipated, and additional generators (\$/MWh sent out, real 2023 dollars)

Table set ranges: title `Variable OPEX!B5:D5`; notes `Variable OPEX!B2:B3`, `Variable OPEX!B78:D83`; table `Variable OPEX!B6:D77`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variable_opex_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Variable OPEX",
    "existing, committed, anticipated, and additional generators (\\\$/MWh sent out, real 2023 dollars)";
    title_range = "B5:D5",
    note_ranges = ["B2:B3", "B78:D83"],
    table_range = "B6:D77",
    header_rows = 2,
)
show_table(variable_opex_existing_committed_anticipated_and_additional_generators)
````

```@raw html
</details>
```

existing, committed, anticipated, and additional generators (\$/MWh sent out, real 2023 dollars): 70 rows × 3 columns [Variable OPEX!B6:D77] (showing first 10 of 70 rows)

| Generator | Technology | Variable OPEX (\$/MWh sent out)1 |
|:--|:--|--:|
| Bayswater | Steam Sub Critical | 5.1012 |
| Eraring | Steam Sub Critical | 5.1012 |
| Liddell | Steam Sub Critical | 5.1012 |
| Mt Piper | Steam Sub Critical | 5.1012 |
| Vales Point B | Steam Sub Critical | 5.1012 |
| Callide B | Steam Sub Critical | 5.0237 |
| Callide C | Steam Super Critical | 5.0237 |
| Gladstone | Steam Sub Critical | 5.0237 |
| Kogan Creek | Steam Super Critical | 5.0237 |
| Millmerran | Steam Super Critical | 5.0237 |


### New entrant technologies after applying locational cost factors (\$/MWh sent out, real 2023 dollars)

Table set ranges: title `Variable OPEX!F5:U5`; notes `Variable OPEX!B2:B3`, `Variable OPEX!F27:U31`; table `Variable OPEX!F6:U26`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "new entrant technologies after applying locational cost factors (\\\$/MWh sent out, real 2023 dollars)";
    title_range = "F5:U5",
    note_ranges = ["B2:B3", "F27:U31"],
    table_range = "F6:U26",
    header_rows = 2,
)
show_table(variable_opex_new_entrant_variable_opex)
````

```@raw html
</details>
```

new entrant technologies after applying locational cost factors (\$/MWh sent out, real 2023 dollars): 19 rows × 16 columns [Variable OPEX!F6:U26] (showing first 10 of 19 rows)

| Generator | Variable OPEX (\$/MWh sent out) — NSW Low | Variable OPEX (\$/MWh sent out) — NSW Medium | Variable OPEX (\$/MWh sent out) — NSW High | Variable OPEX (\$/MWh sent out) — QLD Low | Variable OPEX (\$/MWh sent out) — QLD Medium | Variable OPEX (\$/MWh sent out) — QLD High | Variable OPEX (\$/MWh sent out) — SA Low | Variable OPEX (\$/MWh sent out) — SA Medium | Variable OPEX (\$/MWh sent out) — SA High | Variable OPEX (\$/MWh sent out) — TAS Low | Variable OPEX (\$/MWh sent out) — TAS Medium | Variable OPEX (\$/MWh sent out) — TAS High | Variable OPEX (\$/MWh sent out) — VIC Low | Variable OPEX (\$/MWh sent out) — VIC Medium | Variable OPEX (\$/MWh sent out) — VIC High |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | 12.8316 | 13.8581 | 15.013 | 12.8316 | 14.3714 | 16.0395 | 12.8316 | 14.3714 | 15.9112 | 12.8316 | 13.9864 | 15.013 | 12.8316 | 13.2165 | 13.4732 |
| OCGT (large GT) | 7.8059 | 8.4304 | 9.1329 | 7.8059 | 8.7426 | 9.7574 | 7.8059 | 8.7426 | 9.6793 | 7.8059 | 8.5084 | 9.1329 | 7.8059 | 8.0401 | 8.1962 |
| CCGT | 3.9564 | 4.2729 | 4.629 | 3.9564 | 4.4312 | 4.9455 | 3.9564 | 4.4312 | 4.9059 | 3.9564 | 4.3125 | 4.629 | 3.9564 | 4.0751 | 4.1542 |
| CCGT with CCS | 7.699 | 8.3149 | 9.0078 | 7.699 | 8.6228 | 9.6237 | 7.699 | 8.6228 | 9.5467 | 7.699 | 8.3919 | 9.0078 | 7.699 | 7.9299 | 8.0839 |
| Biomass | 10.3294 | 11.1558 | 12.0854 | 10.3294 | 11.569 | 12.9118 | 10.3294 | 11.569 | 12.8085 | 10.3294 | 11.2591 | 12.0854 | 10.3294 | 10.6393 | 10.8459 |
| Large scale Solar PV | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Solar Thermal (15hrs storage) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Battery storage (1hr storage) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Battery storage (2hrs storage) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Battery storage (4hrs storage) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
