```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/maximum_capacity.jl"
```

# 2024 ISP: Maximum capacity

## What this is

`Maximum capacity`. Installed capacity of existing, committed and anticipated generators.


## How it is read

### Workbook description

Text source ranges: title `Maximum capacity!B2:B2`; notes `Maximum capacity!B3:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_description_title = read_source_range("Maximum capacity", "B2:B2");
maximum_capacity_description_notes =
    [read_source_range("Maximum capacity", cell_range) for cell_range in ["B3:B5"]];
````

```@raw html
</details>
```

### Existing generators

Table set ranges: title `Maximum capacity!B7:D7`; notes `Maximum capacity!B261:D263`; table `Maximum capacity!B8:D260`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_existing = parse_table_set(
    "Maximum capacity",
    "existing generators";
    title_range = "B7:D7",
    note_ranges = ["B261:D263"],
    table_range = "B8:D260",
)
show_table(maximum_capacity_existing)
````

```@raw html
</details>
```

existing generators: 252 rows × 3 columns [Maximum capacity!B8:D260] (showing first 10 of 252 rows)

| Generator | Region | Installed capacity (MW) |
|:--|:--|--:|
| Bayswater | NSW | 2715 |
| Callide B | QLD | 700 |
| Callide C | QLD | 844 |
| Eraring | NSW | 2880 |
| Gladstone | QLD | 1680 |
| Kogan Creek | QLD | 744 |
| Millmerran | QLD | 852 |
| Mt Piper | NSW | 1390 |
| Stanwell | QLD | 1460 |
| Tarong | QLD | 1400 |


### Committed projects

Table set ranges: title `Maximum capacity!F7:I7`; notes `Maximum capacity!F36:I36`; table `Maximum capacity!F8:I35`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_committed = parse_table_set(
    "Maximum capacity",
    "committed projects";
    title_range = "F7:I7",
    note_ranges = ["F36:I36"],
    table_range = "F8:I35",
)
show_table(maximum_capacity_committed)
````

```@raw html
</details>
```

committed projects: 27 rows × 4 columns [Maximum capacity!F8:I35] (showing first 10 of 27 rows)

| Generator | Region | Installed capacity (MW) | Commissioning date |
|:--|:--|--:|:--|
| Kurri Kurri OCGT | NSW | 750 | 2024-12-01 |
| Tallawarra B\* | NSW | 320 | 2024-02-01 |
| Kidston | QLD | 250 | 2025-02-01 |
| Snowy 2.0 | NSW | 2200 | 2028-12-01 |
| Girgarre Solar Farm | VIC | 93.48 | 2024-12-01 |
| Glenrowan Solar Farm | VIC | 126.5 | 2024-05-01 |
| Mannum Solar Farm 2\* | SA | 29.99 | 2024-02-01 |
| Metz Solar Farm | NSW | 135 | 2023-04-01 |
| Riverina Solar Farm | NSW | 32.4 | 2025-06-01 |
| Sebastopol Solar Farm | NSW | 90 | 2023-01-01 |


### Anticipated projects

Table set ranges: title `Maximum capacity!K7:N7`; notes `Maximum capacity!K25:N25`; table `Maximum capacity!K8:N24`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_anticipated = parse_table_set(
    "Maximum capacity",
    "anticipated projects";
    title_range = "K7:N7",
    note_ranges = ["K25:N25"],
    table_range = "K8:N24",
)
show_table(maximum_capacity_anticipated)
````

```@raw html
</details>
```

anticipated projects: 16 rows × 4 columns [Maximum capacity!K8:N24] (showing first 10 of 16 rows)

| Generator | Region | Installed capacity (MW) | Indicative commissioning date |
|:--|:--|--:|:--|
| SA Hydrogen Turbine | SA | 200 | 2025-12-01 |
| Borumba | QLD | 1998 | 2031-09-01 |
| Aramara Solar Farm | QLD | 101.4 | 2026-06-01 |
| Banksia Solar Farm | QLD | 60 | 2025-09-01 |
| Culcairn Solar Farm | NSW | 349.98 | 2025-07-01 |
| Cultana Solar Farm | SA | 357.45 | 2026-07-01 |
| Derby Solar Farm | VIC | 95.1 | 2025-03-01 |
| Frasers Solar Farm | VIC | 77 | 2025-10-01 |
| Horsham Solar Farm | VIC | 118.8 | 2025-07-01 |
| Lockhart Hybrid Facility - Solar | NSW | 10 | 2025-04-01 |


### Existing committed and anticipated batteries

Table set ranges: title `Maximum capacity!P7:U7`; notes `Maximum capacity!P63:U64`; table `Maximum capacity!P8:U62`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_batteries = parse_table_set(
    "Maximum capacity",
    "existing committed and anticipated batteries";
    title_range = "P7:U7",
    note_ranges = ["P63:U64"],
    table_range = "P8:U62",
)
show_table(maximum_capacity_batteries)
````

```@raw html
</details>
```

existing committed and anticipated batteries: 54 rows × 6 columns [Maximum capacity!P8:U62] (showing first 10 of 54 rows)

| Storage | Region | Installed capacity (MW) | Energy (MWh) | Indicative commissioning date | Project status |
|:--|:--|--:|--:|:--|:--|
| Adelaide Desalination Plant BESS | SA | 6.27 | 12.6 | missing | Existing |
| Aldoga BESS Stage 1 | QLD | 400 | 400 | 2025-11-01 | Anticipated |
| Ballarat Energy Storage System | VIC | 30 | 30 | missing | Existing |
| Blyth BESS | SA | 200 | 400 | 2024-12-01 | Anticipated |
| Bolivar Waste Water Treatment BESS | SA | 2.46 | 5.04 | missing | Existing |
| Bouldercombe Battery project | QLD | 50 | 100 | missing | Existing |
| Broken Hill BESS | NSW | 50 | 50 | 2024-01-01 | Committed |
| Bulgana Green Power Hub BESS | VIC | 20 | 34 | missing | Existing |
| Bungama Solar BESS | SA | 150 | 300 | 2025-10-01 | Anticipated |
| Capital Battery | NSW | 100.32 | 200 | 2023-12-01 | Committed |


### Generator nameplate capacity — Additional projects

Table set ranges: title `Maximum capacity!W7:AB7`; notes `Maximum capacity!B2:B2`, `Maximum capacity!W22:AB22`; table `Maximum capacity!W8:AB21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_additional = parse_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — Additional projects";
    title_range = "W7:AB7",
    note_ranges = ["B2:B2", "W22:AB22"],
    table_range = "W8:AB21",
)
show_table(maximum_capacity_additional)
````

```@raw html
</details>
```

Generator nameplate capacity — Additional projects: 13 rows × 6 columns [Maximum capacity!W8:AB21] (showing first 10 of 13 rows)

| Policy | Project | Region | Installed capacity (MW) | Energy (MWh) | Indicative commissioning date |
|:--|:--|:--|--:|--:|:--|
| LTESA Round 1 | Coppabella Wind Farm | NSW | 289.8 | missing | 2025-07-01 |
| VRET2 | Derby Solar Project BESS | VIC | 85 | 100 | 2025-07-01 |
| VRET2 | Fulham Solar Farm BESS | VIC | 64.8 | 116 | 2025-07-01 |
| VRET2 | Fulham Solar Farm | VIC | 100.8 | missing | 2025-07-01 |
| LTESA Round 1 | Goulburn River BESS | NSW | 49 | 392 | 2025-07-01 |
| VRET2 | Horsham Solar Farm BESS | VIC | 50.01 | 100 | 2025-07-01 |
| VRET2 | Kiamal Solar Farm – Stage 2 | VIC | 150.04 | missing | 2026-04-01 |
| VRET2 | Kiamal Solar Farm – Stage 2 BESS | VIC | 150.04 | 300 | 2026-04-01 |
| QEJP | Kogan Gas | QLD | 200 | missing | 2026-07-01 |
| LTESA Round 1 | Limondale BESS | NSW | 50 | 400 | 2025-07-01 |


### Generator nameplate capacity — New generation technologies

Table set ranges: title `Maximum capacity!AD7:AG7`; notes `Maximum capacity!B2:B2`, `Maximum capacity!B5:B5`, `Maximum capacity!AD28:AG28`; table `Maximum capacity!AD8:AG27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_new_technologies = parse_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — New generation technologies";
    title_range = "AD7:AG7",
    note_ranges = ["B2:B2", "B5:B5", "AD28:AG28"],
    table_range = "AD8:AG27",
)
show_table(maximum_capacity_new_technologies)
````

```@raw html
</details>
```

Generator nameplate capacity — New generation technologies: 19 rows × 4 columns [Maximum capacity!AD8:AG27] (showing first 10 of 19 rows)

| Generator type | Unit size (MW) | Number of units | Total plant size (MW) |
|:--|:--|--:|--:|
| OCGT (small GT) | 49 | 5 | 245 |
| OCGT (large GT) | 265 | 1 | 265 |
| CCGT | 409 | 1 | 409 |
| CCGT with CCS | 409 | 1 | 409 |
| Biomass | 30 | 1 | 30 |
| Large scale Solar PV | - | missing | missing |
| Solar Thermal (15hrs storage) | - | missing | missing |
| Battery storage (1hr storage) | - | missing | missing |
| Battery storage (2hrs storage) | - | missing | missing |
| Battery storage (4hrs storage) | - | missing | missing |


## How ParseISP uses it

`static`. Read by `anticipated_generator_maximum_capacity`, `bess_maximum_capacity`, `committed_generator_maximum_capacity`, `existing_generator_maximum_capacity`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
