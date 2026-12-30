```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/network_representation.jl"
```

# 2024 ISP: Network representation

## What this is

The `Network representation` worksheet describes the network of AEMO's capacity outlook model.
It gives the lines that cross each boundary between subregions, the reference node of each subregion, and the load and generation that belong to the subregion.
The limits in [Network Capability](network-capability.md) apply between the reference nodes of two subregions (`Network representation!B34`).


## How it is read

### Sub-regional flow-path representation

The table is in `Network representation!B3:C17`, and its title is in `B2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_sub_regional_flow_path_representation = parse_table_set(
    "Network representation",
    "sub-regional flow-path representation";
    title_range = "B2:B2",
    note_ranges = String[],
    table_range = "B3:C17",
)
show_table(network_representation_sub_regional_flow_path_representation)
````

```@raw html
</details>
```

sub-regional flow-path representation: 14 rows × 2 columns [Network representation!B3:C17] (showing first 10 of 14 rows)

| Flow path definition | Definition of interconnector or Flow path boundaries |
|:--|:--|
| CQ - NQ | Strathmore - Ross 275 kV line (2 circuits) Strathmore - Haughton River 275 kV line (1 circuit) Strathmore  - Clare South  132 kV (1 circuit) King Creek - Clare South 132 kV line (1 circuit) |
| CQ – GG | Bouldercombe – Calliope River 275 kV (1 circuit) Raglan – Larcom Creek  275 kV (1 circuit) Calvale – Wurdong 275 kV (1 circuit) Gin Gin – Calliope River 275 kV (2 circuits) Teebar Creek – Wurdong 275 kV (1 circuit) |
| CQ – SQ | Woolooga – Teebar Creek 275 kV (1 circuit) Woolooga – Gin Gin 275 kV (2 circuits) Halys – Calvale 275 kV (2 circuits) |
| NNSW – SQ (Queensland – New South Wales interconnector, or QNI ) | Dumaresq – Bulli Creek 330 kV (2 circuits) |
| NNSW – SQ (Terranora) | Terranora – Mudgeeraba 110 kV (2 circuits) |
| CNSW – NNSW | Muswellbrook – Tamworth 330 kV (1 circuit) Liddell – Tamworth 330 kV (1 circuit) Haws Nest Tee – Taree 132 kV line (1 circuit) Stroud – Taree  132 kV line (1 circuit) |
| SNSW – CNSW | Crookwell  – Bannaby 330 kV (1 circuit) Yass – Marulan  330 kV (1 circuit) Collector - Marulan 330 kV (1 circuit) Capital – Kangaroo Valley 330 kV (1 circuit) Yass – Cowra 132 kV (2 circuits) |
| CNSW – SNW | Wallerawang – Ingleburn 330 kV (1 circuit) Wallerawang – Sydney South 330 kV (1 circuit) Bayswater – Sydney West \u00ad330 kV (1 circuit) Bayswater – Regentville 330 kV (1 circuit) Liddell – Newcastle 330 kV (1 circuit) Liddell – Tomago 330 kV (1 circuit) Bannaby – Sydney West 330 kV (1 circuit) Marulan – Avon 330 kV (1 circuit) Marulan – Dapto  330 kV (1 circuit) Kangaroo Valley – Dapto 330 kV (1 circuit) Stroud – Brandy Hill 132 kV (1 circuit) Stroud – Tomago 132 kV (1 circuit) Hawks Nest tee – Tomago 132 kV (1 circuit) Singleton - Rothbury 132 kV (1 circuit which is normally open) |
| VIC – SNSW | Murray – Upper Tumut 330 kV (1 circuit) Murray – Lower Tumut 330 kV (1 circuit) Wodonga – Jindera 330 kV (1 circuit) Red Cliffs – Buronga 220 kV line (circuit) Jindabyne - Guthega 132 kV line (1 circuit) Geehi Dam - Guthega 132 kV line (1 circuit) |
| SNSW – CSA | Buronga  - Bundy 330 kV (2 circuits) |


### Sub-regional reference nodes

The table is in `Network representation!B21:D33`, its title is in `B20`, and its notes are in `B34:D34`.

The table abbreviates CSA as `SA` and SESA as `CESA`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_sub_regional_reference_nodes = parse_table_set(
    "Network representation",
    "sub-regional reference nodes";
    title_range = "B20:B20",
    note_ranges = ["B34:D34"],
    table_range = "B21:D33",
)
show_table(network_representation_sub_regional_reference_nodes)
````

```@raw html
</details>
```

sub-regional reference nodes: 12 rows × 3 columns [Network representation!B21:D33] (showing first 10 of 12 rows)

| NEM Region | ISP Sub-region | Sub-region Reference Node |
|:--|:--|:--|
| Queensland | Northern Queensland (NQ) | Chalumbin 275 kV |
| missing | Central Queensland (CQ) | Broadsound 275 kV |
| missing | Gladstone Grid (GG) | Calliope River 275 kV |
| missing | South Queensland (SQ) | South Pine 275 kV |
| New South Wales | Northern New South Wales (NNSW) | Armidale 330 kV |
| missing | Central New South Wales (CNSW) | Wellington 330 kV |
| missing | South NSW (SNSW) | Canberra 330 kV |
| missing | Sydney, New Castle, Wollongong (SNW) | Sydney West 330 kV |
| Victoria | Victoria (VIC) | Thomastown 66 kV |
| South Australia | Central South Australia (SA) | Torrens Island 66 kV |


### Regional topology representation

The table is in `Network representation!B39:D49`, its title is in `B37`, and its notes are in `B38:D38`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_regional_topology_representation = parse_table_set(
    "Network representation",
    "regional topology representation";
    title_range = "B37:B37",
    note_ranges = ["B38:D38"],
    table_range = "B39:D49",
)
show_table(network_representation_regional_topology_representation)
````

```@raw html
</details>
```

regional topology representation: 8 rows × 3 columns [Network representation!B39:D49]

| Interconnector | Definition of interconnector in NEM operations | Interconnector representation in PLEXOS Capacity outlook model |
|:--|:--|:--|
| Queensland-New South Wales (QNI) | Two 330 kV lines between Bulli Creek in Queensland and Dumaresq in New South Wales. | South Pine in Queensland and Sydney West in New South Wales |
| Queensland-New South Wales (Terranora) | Two 110 kV lines between Mudgeeraba in Queensland and Terranora in New South Wales. | South Pine in Queensland and Sydney West in New South Wales |
| Victoria-New South Wales (VNI) (Existing network) | The 330 kV line between Murray and Upper Tumut. The 330 kV line between Murray and Lower Tumut. The 330 kV line between Jindera and Wodonga. The 220 kV line between Buronga and Red Cliffs. Jindabyne - Guthega 132 kV line (1 circuit) Geehi Dam - Guthega 132 kV line (1 circuit) | Thomastown in Victoria and Sydney West in New South Wales. |
| Victoria-New South Wales (VNI) (With Project EnergyConnect) | The 330 kV line between Murray and Upper Tumut. The 330 kV line between Murray and Lower Tumut. The 330 kV line between Jindera and Wodonga. Two 330 kV lines between Buronga and Dinawan The 220 kV line between Buronga and Broken Hill The 220 kV line between Buronga and Balranald Jindabyne - Guthega 132 kV line (1 circuit) Geehi Dam - Guthega 132 kV line (1 circuit) | Thomastown in Victoria and Sydney West in New South Wales. |
| Victoria to South Australia (Heywood) (Existing network) | Two 275 kV lines between Heywood in Victoria and South East in South Australia. | Thomastown in Victoria and Torrens Island in South Australia. |
| Victoria to South Australia (with Project EnergyConnect) | Two 275 kV lines between Heywood in Victoria and South East in South Australia. Two 330 kV lines between Buronga and Bundy. | Thomastown in Victoria and Torrens Island in South Australia. |
| Victoria to South Australia (Murraylink) | HVDC cable between Red Cliffs in Victoria and Monash in South Australia. | Thomastown in Victoria and Torrens Island in South Australia. |
| Victoria-Tasmania (Basslink) | HVDC cable between Loy Yang in Victoria and George Town in Tasmania. | Thomastown in Victoria and Georgetown in Tasmania. |


### Regional reference nodes

The table is in `Network representation!B53:D58`, its title is in `B52`, and its notes are in `B59:D59`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_regional_reference_nodes = parse_table_set(
    "Network representation",
    "regional reference nodes";
    title_range = "B52:B52",
    note_ranges = ["B59:D59"],
    table_range = "B53:D58",
)
show_table(network_representation_regional_reference_nodes)
````

```@raw html
</details>
```

regional reference nodes: 5 rows × 3 columns [Network representation!B53:D58]

| NEM Region | ISP Sub-region | Regional Reference Node |
|:--|:--|:--|
| Queensland | South Queensland (SQ) | South Pine 275 kV |
| New South Walks | Sydney, New Castle, Wollongong (SNW) | Sydney West 330 kV |
| Victoria | Victoria (VIC) | Thomastown 66 kV |
| South Australia | Central South Australia (CSA) | Torrens Island 66 kV |
| Tasmania | Tasmania (TAS) | George Town 220 kV |


### Sub-regional load and generation representation

The table is in `Network representation!B63:D75`, and its title is in `B62`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_representation_sub_regional_load_and_generation_representation = parse_table_set(
    "Network representation",
    "sub-regional load and generation representation";
    title_range = "B62:B62",
    note_ranges = String[],
    table_range = "B63:D75",
)
show_table(network_representation_sub_regional_load_and_generation_representation)
````

```@raw html
</details>
```

sub-regional load and generation representation: 12 rows × 3 columns [Network representation!B63:D75] (showing first 10 of 12 rows)

| NEM Region / Sub-region | Reference Node | Load and generation representation |
|:--|:--|:--|
| North Queensland  (NQ) | Chalumbin 275 kV | All load and generation including and north of Ross, Clare South, and Haughton River. |
| Central Queensland (CQ) | Broadsound 275 kV | All load and generation including and north of Calvale, Gin Gin, Teebar Creek substations, except load and generation in NQ and GG sub-regions. |
| Gladstone grid (GG) | Calliope River 275 kV | All load and generation at Calliope River, Boyne Island, Larcom Creek and Wurdong substations. |
| South Queensland (SQ) | South Pine 275 kV | All Queensland load and generation except load and generation in NQ, CQ and GG sub-regions. |
| Northern New South Wales (NNSW) | Armidale 330 kV | Within NSW, all load and generation including and north of Tamworth substation. |
| Central New South Wales (CNSW) | Wellington 330 kV | Within NSW, all load and generation including west of Wallerawang and Wollar substations. Load and generation at Bayswater, Liddell and Muswellbrook substations. Load and generation at Bannaby substation. |
| South NSW (SNSW) | Canberra 330 kV | Within NSW, all load and generation including and south of Gullen Range, Marulan and Kangaroo Valley substations. All load and generation in South West NSW. |
| Sydney, Newcastle and Wollongong (SNW) | Sydney West 330 kV | All NSW region load and generation except CNSW, SNSW and NNSW sub-region load and generation. |
| Victoria (VIC) | Thomastown 66 kV | All load and generation within Victoria |
| South Australia (CSA) | Torrens Island 66 kV | All load and generation within South Australia except in SESA sub-region. |


## How ParseISP uses it

Each subregion is a row of `Bus`, and `Bus.ref` is `true` for the subregions in the table `Regional reference nodes`.
`Line.n_tl` and `Line.n_cir` count the lines and circuits that the first table lists for each flow path ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
