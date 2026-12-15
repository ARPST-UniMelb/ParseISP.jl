```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/ccgt_unit_max_capacity.jl"
```

# 2024 ISP: CCGT Unit Max Capacity

## What this is

`CCGT Unit Max Capacity`.


## How it is read

### CCGTs Modelled as separate gas and steam turbines  (Time-Sequential Model)

Text source ranges: title `CCGT Unit Max Capacity!B2:B2`; notes `CCGT Unit Max Capacity!B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ccgt_unit_max_capacity_text_01_title = read_source_range("CCGT Unit Max Capacity", "B2:B2");
ccgt_unit_max_capacity_text_01_notes =
    [read_source_range("CCGT Unit Max Capacity", cell_range) for cell_range in ["B3:B4"]];
````

```@raw html
</details>
```

### CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators

Table set ranges: title `CCGT Unit Max Capacity!B6:B6`; notes `CCGT Unit Max Capacity!B2:B4`; table `CCGT Unit Max Capacity!B7:E23`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ccgt_unit_max_capacity_existing_generators = parse_table_set(
    "CCGT Unit Max Capacity",
    "CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators";
    title_range = "B6:B6",
    note_ranges = ["B2:B4"],
    table_range = "B7:E23",
)
show_table(ccgt_unit_max_capacity_existing_generators)
````

```@raw html
</details>
```

CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators: 16 rows × 4 columns [CCGT Unit Max Capacity!B7:E23] (showing first 10 of 16 rows)

| Generator Station | Generating Unit | Technology Type | Max Capacity (MW) |
|:--|:--|:--|--:|
| Condamine | CPSA_GT1 | CCGT - Gas Turbine | 43.7 |
| Condamine | CPSA_GT2 | CCGT - Gas Turbine | 43.7 |
| Condamine | CPSA_ST | CCGT - Steam Turbine | 57 |
| Darling Downs | DDPS1_GT1 | CCGT - Gas Turbine | 121.5 |
| Darling Downs | DDPS1_GT2 | CCGT - Gas Turbine | 121.5 |
| Darling Downs | DDPS1_GT3 | CCGT - Gas Turbine | 121.5 |
| Darling Downs | DDPS1_ST | CCGT - Steam Turbine | 280 |
| Osborne | OsborneGT | CCGT - Gas Turbine | 118 |
| Osborne | OsborneST | CCGT - Steam Turbine | 62 |
| Pelican Point | PPCCGTGT1 | CCGT - Gas Turbine | 179 |


## How ParseISP uses it

`static`. Read by `ccgt_unit_maximum_capacity`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
