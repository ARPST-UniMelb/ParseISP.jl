```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/maximum_capacity.jl"
```

# 2024 ISP: Maximum capacity

## What this is

The `Maximum capacity` worksheet gives the nameplate capacity of each power station and battery, and the unit size of new technologies.
The nameplate capacity is for calculating operating costs, and [`Seasonal ratings`](seasonal-ratings.md) gives the power that is available for dispatch (`Maximum capacity!B3`).
The energy of batteries is before degradation (`Maximum capacity!P64`).
A commissioning date of 1 July 2025 can be AEMO's assumption for a project without a published date (`Maximum capacity!K25`).
Where Marinus Link is built, AEMO adds hydro capacity in Tasmania that the table does not include: 100 MW across the west coast, 150 MW for Tarraleah, and 90 MW for Gordon (`Maximum capacity!B263`).
The table also does not include the 30 MW upgrade of Mt Piper in 2027 (`Maximum capacity!B262`).


## How it is read

### Existing generators

The table is in `Maximum capacity!B8:D260`, its title is in `B7:D7`, and its notes are in `B261:D263`.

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

The table is in `Maximum capacity!F8:I35`, its title is in `F7:I7`, and its notes are in `F36:I36`.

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

The table is in `Maximum capacity!K8:N24`, its title is in `K7:N7`, and its notes are in `K25:N25`.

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

The table is in `Maximum capacity!P8:U62`, its title is in `P7:U7`, and its notes are in `P63:U64`.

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

The table is in `Maximum capacity!W8:AB21`, its title is in `W7:AB7`, and its notes are in `B2` and `W22:AB22`.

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

The table is in `Maximum capacity!AD8:AG27`, its title is in `AD7:AG7`, and its notes are in `B2`, `B5`, and `AD28:AG28`.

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

For batteries, the installed capacity sets `ESS.capacity`, and the energy sets `ESS.emax`.
`ESS_n_sched` counts a planned battery from its commissioning date.
For hydro stations, `Generator.capacity` is the installed capacity divided by the number of units.
For pumped hydro other than Tumut 3, `ESS.capacity` and `ESS.emax` come from [`Storage properties`](storage-properties.md), so Shoalhaven has 240 MW in `ESS` and 247 MW in this worksheet.
The capacity of existing and planned thermal units comes from [`CCGT Unit Max Capacity`](ccgt-unit-max-capacity.md) or from AEMO's PLEXOS model ([Existing and planned projects](../../../../../editions/isp2024-preprocessing.md#Existing-and-planned-projects)).
The capacity of named solar and wind farms and the commissioning dates of planned thermal units also come from the PLEXOS model.
New thermal units have the unit size of their technology.
`Generator_capacity_sched` includes the upgrade of Mt Piper.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
