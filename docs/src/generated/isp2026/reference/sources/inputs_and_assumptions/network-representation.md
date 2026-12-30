```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/network_representation.jl"
```

# 2026 ISP: Network representation

## What this is

The `Network representation` worksheet describes [the network of AEMO's capacity outlook model](../../../analyses/network-map.md#Subregional-boundaries-and-flow-paths).
It gives the lines that cross each boundary between subregions, the reference node of each subregion, and the load and generation that belong to the subregion.
The limits in [Network capability](network-capability.md) apply between the reference nodes of two subregions (`Network representation!B42`).


## How it is read

### Sub-regional flow-path representation

The table is in `Network representation!B5:C22`, its title is in `B2:C2`, and its notes are in `B3:C3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_sub_regional_flow_path_representation = parse_table_set(
    "Network representation",
    "Sub-regional flow-path representation";
    title_range = "B2:C2",
    note_ranges = ["B3:C3"],
    table_range = "B5:C22",
)
show_table(network_representation_sub_regional_flow_path_representation)
````

```@raw html
</details>
```

Sub-regional flow-path representation: 17 rows × 2 columns [Network representation!B5:C22] (showing first 10 of 17 rows)

| Flow path definition | Definition of interconnector or flow path boundaries |
|:--|:--|
| CQ-NQ | Bouldercombe-Nebo 275 kV (1 circuit) Broadsound-Nebo 275 kV (3 circuits) Dysart-Peak Downs/Moranbah 132 kV (1 circuit) Dysart-Eagle Downs 132 kV (1 circuit) |
| CQ-GG | Bouldercombe-Calliope River 275 kV (1 circuit) Raglan-Larcom Creek  275 kV (1 circuit) Calvale-Wurdong 275 kV (1 circuit) Gin Gin-Calliope River 275 kV (2 circuits) Teebar Creek-Wurdong 275 kV (1 circuit) |
| SQ-CQ | Woolooga-Teebar Creek 275 kV (1 circuit) Woolooga-Gin Gin 275 kV (2 circuits) Halys-Calvale 275 kV (2 circuits) |
| NNSW-SQ | Dumaresq-Bulli Creek 330 kV (2 circuits) |
| NNSW-SQ (Terranora) | Terranora-Mudgeeraba 110 kV (2 circuits) |
| CNSW-NNSW | Muswellbrook-Tamworth 330 kV (1 circuit) Liddell-Tamworth 330 kV (1 circuit) Hawks Nest Tee-Taree 132 kV line (1 circuit) Stroud-Taree  132 kV line (1 circuit) |
| CNSW-SNW | Wallerawang-Ingleburn 330 kV (1 circuit) Wallerawang-Sydney South 330 kV (1 circuit) Bayswater-Sydney West \u00ad330 kV (1 circuit) Bayswater-Regentville 330 kV (1 circuit) Liddell-Newcastle 330 kV (1 circuit) Liddell-Tomago 330 kV (1 circuit) Bannaby-Sydney West 330 kV (1 circuit) Marulan-Avon 330 kV (1 circuit) Marulan-Dapto  330 kV (1 circuit) Kangaroo Valley-Dapto 330 kV (1 circuit) Stroud-Brandy Hill 132 kV (1 circuit) Stroud-Tomago 132 kV (1 circuit) Hawks Nest tee-Tomago 132 kV (1 circuit) Singleton - Rothbury 132 kV (1 circuit which is normally open) |
| SNSW-CNSW | Crookwell -Bannaby 330 kV (1 circuit) Yass-Marulan  330 kV (1 circuit) Collector - Marulan 330 kV (1 circuit) Capital-Kangaroo Valley 330 kV (1 circuit) Yass-Cowra 132 kV (2 circuits) |
| SNSW-CSA | Buronga  - Bundey 330 kV (2 circuits) |
| WNV-SNSW | Murray-Upper Tumut 330 kV (1 circuit) Murray-Lower Tumut 330 kV (1 circuit) Wodonga-Jindera 330 kV (1 circuit) Red Cliffs-Buronga 220 kV line (2 circuits) Jindabyne - Guthega 132 kV line (1 circuit) Geehi Dam - Guthega 132 kV line (1 circuit) |


### Sub-regional reference nodes

The table is in `Network representation!B26:D41`, its title is in `B24:D24`, and its notes are in `B42:D42`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_sub_regional_reference_nodes = parse_table_set(
    "Network representation",
    "Sub-regional reference nodes";
    title_range = "B24:D24",
    note_ranges = ["B42:D42"],
    table_range = "B26:D41",
)
show_table(network_representation_sub_regional_reference_nodes)
````

```@raw html
</details>
```

Sub-regional reference nodes: 15 rows × 3 columns [Network representation!B26:D41] (showing first 10 of 15 rows)

| NEM region | ISP sub-region | Sub-regional reference node |
|:--|:--|:--|
| Queensland | Northern Queensland (NQ) | Ross 275 kV |
| missing | Central Queensland (CQ) | Broadsound 275 kV |
| missing | Gladstone Grid (GG) | Calliope River 275 kV |
| missing | Southern Queensland (SQ) | South Pine 275 kV |
| New South Wales | Northern New South Wales (NNSW) | Armidale 330 kV |
| missing | Central New South Wales (CNSW) | Wellington 330 kV |
| missing | Southern NSW (SNSW) | Canberra 330 kV |
| missing | Sydney, Newcastle, Wollongong (SNW) | Sydney West 330 kV |
| Victoria | West and North Victoria (WNV) | Moorabool 220 kV |
| missing | South East Victoria (SEV) | Hazelwood 500 kV |


### Regional topology representation

The table is in `Network representation!B46:D53`, its title is in `B44:D44`, and its notes are in `B45:D45`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_regional_topology_representation = parse_table_set(
    "Network representation",
    "Regional topology representation";
    title_range = "B44:D44",
    note_ranges = ["B45:D45"],
    table_range = "B46:D53",
)
show_table(network_representation_regional_topology_representation)
````

```@raw html
</details>
```

Regional topology representation: 7 rows × 3 columns [Network representation!B46:D53]

| Interconnector | Definition of interconnector in NEM operations | Interconnector representation in PLEXOS capacity outlook model |
|:--|:--|:--|
| Northern New South Wales (NNSW) to Southern Queensland (SQ)  (QNI) | Two 330 kV lines between Bulli Creek in Queensland and Dumaresq in New South Wales. | South Pine in Queensland and Sydney West in New South Wales |
| Northern New South Wales (NNSW) to Southern Queensland (SQ) (Terranora) | Two 110 kV lines between Mudgeeraba in Queensland and Terranora in New South Wales. | South Pine in Queensland and Sydney West in New South Wales |
| SNSW-CSA | Two 330 kV lines between Buronga and Bundy. | Sydney West in New South Wales and Torrens Island in South Australia. |
| WNV-SNSW | The 330 kV line between Murray and Upper Tumut. The 330 kV line between Murray and Lower Tumut. The 330 kV line between Jindera and Wodonga. Two 220 kV lines between Buronga and Red Cliffs. Jindabyne - Guthega 132 kV line (1 circuit) Geehi Dam - Guthega 132 kV line (1 circuit) | Thomastown in Victoria and Sydney West in New South Wales. |
| TAS-SEV | HVDC cable between Loy Yang in Victoria and George Town in Tasmania. | Thomastown in Victoria and Georgetown in Tasmania. |
| WNV- SESA (Heywood) | Two 275 kV lines between Heywood in Victoria and South East in South Australia. | Thomastown in Victoria and Torrens Island in South Australia. |
| WNV-CSA (Murraylink) | HVDC cable between Red Cliffs in Victoria and Monash in South Australia. | Thomastown in Victoria and Torrens Island in South Australia. |


### Regional reference nodes

The table is in `Network representation!B57:D62`, its title is in `B55:D55`, and its notes are in `B63:D63`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_regional_reference_nodes = parse_table_set(
    "Network representation",
    "Regional reference nodes";
    title_range = "B55:D55",
    note_ranges = ["B63:D63"],
    table_range = "B57:D62",
)
show_table(network_representation_regional_reference_nodes)
````

```@raw html
</details>
```

Regional reference nodes: 5 rows × 3 columns [Network representation!B57:D62]

| NEM region | ISP sub-region | Sub-regional reference node |
|:--|:--|:--|
| Queensland | Southern Queensland (SQ) | South Pine 275 kV |
| New South Wales | Sydney, Newcastle, Wollongong (SNW) | Sydney West 330 kV |
| Victoria | Greater Melbourne and Geelong (MEL) | Thomastown 66 kV |
| South Australia | Central South Australia (CSA) | Torrens Island 66 kV |
| Tasmania | Tasmania (TAS) | George Town 220 kV |


### Sub-regional load and generation representation

The table is in `Network representation!B67:D82`, and its title is in `B65:D65`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_sub_regional_load_and_generation_representation = parse_table_set(
    "Network representation",
    "Sub-regional load and generation representation";
    title_range = "B65:D65",
    note_ranges = String[],
    table_range = "B67:D82",
)
show_table(network_representation_sub_regional_load_and_generation_representation)
````

```@raw html
</details>
```

Sub-regional load and generation representation: 15 rows × 3 columns [Network representation!B67:D82] (showing first 10 of 15 rows)

| NEM region / Sub-region | Reference node | Load and generation representation |
|:--|:--|:--|
| Northern Queensland (NQ) | Ross 275 kV | All load and generation including and north of Nebo, Eagle Downs, Peak Downs and Moranbah. |
| Central Queensland (CQ) | Broadsound 275 kV | All load and generation including and north of Calvale, Gin Gin, Teebar Creek substations, except load and generation in NQ and GG sub-regions. |
| Gladstone Grid (GG) | Calliope River 275 kV | All load and generation at Calliope River, Boyne Island, Larcom Creek and Wurdong substations. |
| Southern Queensland (SQ) | South Pine 275 kV | All Queensland load and generation except load and generation in NQ, CQ and GG sub-regions. This includes the Brisbane area. |
| Northern New South Wales (NNSW) | Armidale 330 kV | Load and generation in northern New South Wales, including and north of Tamworth substation. |
| Central New South Wales (CNSW) | Wellington 330 kV | Load and generation in central New South Wales, including and west of Wallerawang, Wollar, Bayswater, Liddell, Muswellbrook and Bannaby substations. |
| Southern NSW (SNSW) | Canberra 330 kV | Load and generation in southern New South Wales, including and south of Gullen Range, and Kangaroo Valley substations. All load and generation in South West New South Wales. |
| Sydney, Newcastle, Wollongong (SNW) | Sydney West 330 kV | All New South Wales region load and generation except load and generation in CNSW, SNSW, NNSW sub-regions. This includes Greater Sydney, Newcastle and Wollongong areas. |
| West and North Victoria (WNV) | Moorabool 220 kV | Load and generation in the north and west of Victoria, including and north and west of Moorabool, Eildon, Dederang, Winchelsea and Bacchus Marsh substations. |
| South East Victoria (SEV) | Hazelwood 500 kV | Load and generation in south east Victoria and Gippsland region including at Hazelwood, Loy Yang, Yallourn, Jeeralang and Morwell substations. |


## How ParseISP uses it

Each subregion is a row of `Bus`, and `Bus.ref` is `true` for the subregions in the table `Regional reference nodes`.
`Line.n_tl` and `Line.n_cir` count the lines and circuits that the first table lists for each flow path ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
