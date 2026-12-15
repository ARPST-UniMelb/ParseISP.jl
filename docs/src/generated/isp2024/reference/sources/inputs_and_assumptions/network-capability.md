```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/network_capability.jl"
```

# 2024 ISP: Network Capability

## What this is

`Network Capability`. Flow Path Transfer Capability (MW) (forward and reverse peak, summer-typical and winter-reference transfer capabilities for ISP flow paths).


## How it is read

### Flow Path Transfer Capability (MW)

Table set ranges: title `Network Capability!B2:B2`; notes `Network Capability!B3:B4`, `Network Capability!B22:B34`; table `Network Capability!B6:J21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_table_01 = parse_table_set(
    "Network Capability",
    "Flow Path Transfer Capability (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B4", "B22:B34"],
    table_range = "B6:J21",
    header_rows = 2,
)
show_table(network_capability_table_01)
````

```@raw html
</details>
```

Flow Path Transfer Capability (MW): 14 rows × 9 columns [Network Capability!B6:J21] (showing first 10 of 14 rows)

| Flow paths (Forward power flow direction) | Forward direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Forward direction capability approximation (MW) - Notes 1,2&3 — Summer Typical | Forward direction capability approximation (MW) - Notes 1,2&3 — Winter Reference | Reverse direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Reverse direction capability approximation (MW) - Notes 1,2&3 — Summer Typical | Reverse direction capability approximation (MW) - Notes 1,2&3 — Winter Reference | Dominant constraints — Forward direction | Dominant constraints — Reverse direction |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| CQ - NQ (Note 10) | 1200 | 1200 | 1400 | 1200 | 1200 | 1400 | Voltage stability in NQ for the loss of NQ or CQ transmission network elements. | Thermal capability of Strathmore to Ross 275 kV line for the loss of the Haughton River to Strathmore 275 kV line. |
| CQ \uad– GG (Note 4) | 700 | 700 | 1050 | 750 | 750 | 1100 | Thermal overload of Calvale to Wurdong 275 kV line | Thermal capacity of Calliope River-Woolooga for the loss of one of the parallel lines |
| SQ – CQ | 1100 | 1100 | 1100 | 2100 | 2100 | 2100 | Thermal capability of Blackwall -South Pine 275 kV line. | Transient stability or voltage stability for a contingency of the Calvale-Halys 275 kV circuit. |
| NNSW – SQ (Northern part of "QNI") | 685 (with QNI Minor) | 745 (with QNI Minor) | 745 (with QNI Minor) | 1,205 (with QNI minor) (Note 5) | 1,165 (with QNI minor) (Note 5 | 1,170 (with QNI minor) (Note 5) | Voltage stability or transient stability for the loss of Kogan Creek generator. | Thermal capability of Armidale-Sapphire and Armidale-Dumaresq 330 kV circuits and dispatch of generation at Sapphire. |
| NNSW – SQ (“Terranora”) | 0 | 50 | 50 | 130 | 150 | 200 | Thermal capability of Lismore 132 kV lines (9U9). | Thermal capability of Mudgeeraba 275/110 kV transformers |
| CNSW – NNSW (Southern part of "QNI") | 910 (with QNI minor) | 910 (with QNI minor) | 910 (with QNI minor) | 930 (with QN Minor) | 930 (with QN Minor) | 1,025 (with QNI Minor) | Voltage stability for an outage of Kogan Creek generator. | Thermal capability of Tamworth-Armidale 330 kV circuits. |
| CNSW \uad– SNW Northern limit | 4,490 (Note 6)(Note 7) | 4,490 (Note 6)(Note 7) | 4,730 (Note 6)(Note 7) | 4,490 (Note 7) | 4,490 (Note 7) | 4,730 (Note 7) | Maximum transfer capability is limited by several 330 kV lines and the most limiting elements are Liddell-Newcastle and Liddell-Tomago 330 kV lines. | - |
| CNSW \uad– SNW Southern limit | 2,540 (Note 6)(Note 7) | 2,540 (Note 6)(Note 7) | 2,720 (Note 6)(Note 7) | 2,540 (Note 7) | 2,540 (Note 7) | 2,720 (Note 7) | Maximum transfer capability is limited by several 330 kV lines and the most limiting element is Bannaby-Sydney West 330 kV line. | - |
| SNSW – CNSW (Northern part of "VNI") | 2,700 (Snowy 2.0 generation or pump load <= 660- Note 11) | 2,700 (Snowy 2.0 generation or pump load <= 660 - Note 11) | 2,950 (Snowy 2.0 generation or pump load <= 660 - Note 11) | 2,320 | 2,320 | 2,590 | Thermal capability of Crookwell-Bannaby, Collector-Marula or  Yass-Marulan 330 kV lines. Prior to HumeLink service, Snowy 2.0 generation or pump load is limited by a transient stability limit. | Thermal capability of Yass-Canberra,  Collector -Yass or Gullen Range-Yass 330 kV line. |
| VIC – SNSW (Southern part of "VNI") | 870 (with VNI minor) | 1,000 (with VNI minor) | 1,000 (with VNI minor) | 400 (with VNI SIPS) - Note 8 (Snowy 2.0 generation or pump load <= 660 - Note 11) | 400 (Snowy 2.0 generation or pump load <= 660 - Note 11) | 400 (Snowy 2.0 generation or pump load <= 660 - Note 11) | Transient stability for a fault on a Hazelwood-South 500 circuit or volage stability in Southern New South Wales for loss of largest load in Victoria. | Voltage stability  in SNSW for loss of the largest generator in Victoria. Prior to HumeLink service, Snowy 2.0 generation or pump load is limited by a transient stability limit. |


Three flow-path names, `CQ – GG (Note 4)` and the `CNSW – SNW` Northern and Southern limits, contain an invisible soft hyphen (U+00AD) before the dash, so they do not equal the same names typed without it.
Several capability cells are text rather than numbers, with the condition or note reference after the value, for example `685 (with QNI Minor)` and `4,490 (Note 6)(Note 7)`.

### Interconnector Transfer Capability (MW)

Table set ranges: title `Network Capability!B36:B36`; notes `Network Capability!B37:J37`, `Network Capability!B47:J53`; table `Network Capability!B39:J46`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_interconnector_transfer_capability = parse_table_set(
    "Network Capability",
    "Interconnector Transfer Capability (MW)";
    title_range = "B36:B36",
    note_ranges = ["B37:J37", "B47:J53"],
    table_range = "B39:J46",
    header_rows = 2,
)
show_table(network_capability_interconnector_transfer_capability)
````

```@raw html
</details>
```

Interconnector Transfer Capability (MW): 6 rows × 9 columns [Network Capability!B39:J46]

| Flow paths (Forward power flow direction) | Forward direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Forward direction capability approximation (MW) - Notes 1,2&3 — Summer Typical | Forward direction capability approximation (MW) - Notes 1,2&3 — Winter Reference | Reverse direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Reverse direction capability approximation (MW) - Notes 1,2&3 — Summer Typical | Reverse direction capability approximation (MW) - Notes 1,2&3 — Winter Reference | Dominant constraints — Forward direction | Dominant constraints — Reverse direction |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| NSW – QLD ("QNI") | 685 (with QNI Minor) | 745 (with QNI Minor) | 745 (with QNI Minor) | 1,205 (with QNI minor) (Note 5) | 1,165 (with QNI minor) (Note 5) | 1,170 (with QNI minor) (Note 5) | Thermal capability of Armidale-Sapphire and Armidale-Dumaresq 330 kV circuits and dispatch of generation at Sapphire. | Thermal capability of Armidale-Sapphire and Armidale-Dumaresq 330 kV circuits and dispatch of generation at Sapphire. |
| NNSW – SQ (“Terranora”) | 0 | 50 | 50 | 130 | 150 | 200 | Thermal capability of Lismore 132kV lines (9U9). | Thermal capability of Mudgeeraba 275/110 kV transformers |
| VIC – NSW | 870 (with VNI minor) | 1,000 (with VNI minor) | 1,000 (with VNI minor) | 400 (with VNI SIPS) (Note 4) | 400 | 400 | Transient stability for a fault on a Hazelwood-South 500 circuit or volage stability in Southern New South Wales for loss of largest load in Victoria. | Voltage stability  in SNSW for loss of the largest generator in Victoria. |
| VIC – SESA (“Heywood”) | 650 | 650 | 650 | 650 | 650 | 650 | Thermal capacity of Heywood-South East 275 kV line or transient stability limit for loss of the largest generator in South Australia or transient stability  limit of loss of South East - Tailem Bend 275 kV line. | Oscillatory stability limit. |
| VIC – CSA (Murraylink) | 220 | 220 | 220 | 100 | 200 | 200 | Murraylink thermal capacity. Assumes high renewable generation in North West Victoria during high ambient temperature. | Thermal capability of 132 kV lines between Robertstown and North West Bend |
| TAS – VIC (Note 6) | 594 | 594 | 594 | 478 | 478 | 478 | Basslink HVDC submarine cable transfer limit. | Basslink HVDC submarine cable transfer limit. |


### Notional transfer capability uplift between the sub-regions for committed and anticipated projects

Table set ranges: title `Network Capability!B55:B55`; notes `Network Capability!B66:B72`; table `Network Capability!B57:H65`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_notional_transfer_capability_uplift = parse_table_set(
    "Network Capability",
    "Notional transfer capability uplift between the sub-regions for committed and anticipated projects";
    title_range = "B55:B55",
    note_ranges = ["B66:B72"],
    table_range = "B57:H65",
    header_rows = 2,
)
show_table(network_capability_notional_transfer_capability_uplift)
````

```@raw html
</details>
```

Notional transfer capability uplift between the sub-regions for committed and anticipated projects: 7 rows × 7 columns [Network Capability!B57:H65]

| Flow paths (Forward power flow direction) (Note 1) | Project EnergyConnect — Forward direction | Project EnergyConnect — Reverse direction | WSB + SIPS + Minor network augmentation(Note 3) — Forward direction | WSB + SIPS + Minor network augmentation(Note 3) — Reverse direction | Minor network augmentation — Forward direction | Minor network augmentation — Reverse direction |
|:--|:--|:--|:--|:--|--:|:--|
| SNSW-CSA | 800 | 800 | missing | missing | missing | missing |
| VIC-SESA | 100 | 100 | missing | missing | missing | missing |
| SESA-CSA | 100 | 100 | missing | missing | missing | missing |
| SNSW-CSA and VIC-SESA combined | 650 (Note 4) | 800 (Note 4) | missing | missing | missing | missing |
| CNSW - SNW | missing | missing | 910 (Note 6) | - (Note 5) | 250 | - (Note 5) |
| SNSW-CNSW | missing | missing | 250 | 0 | 0 | 0 |
| CNSW-NNSW | missing | missing | 0 | 300 | 0 | 0 |


### Common reference temperature and summer typical temperature

Table set ranges: title `Network Capability!B74:B74`; notes `Network Capability!B75:B75`, `Network Capability!B83:B83`; table `Network Capability!B77:E82`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_common_reference_temperature_and_summer_typical_temperature =
    parse_table_set(
        "Network Capability",
        "Common reference temperature and summer typical temperature";
        title_range = "B74:B74",
        note_ranges = ["B75:B75", "B83:B83"],
        table_range = "B77:E82",
    )
show_table(network_capability_common_reference_temperature_and_summer_typical_temperature)
````

```@raw html
</details>
```

Common reference temperature and summer typical temperature: 5 rows × 4 columns [Network Capability!B77:E82]

| Region | Summer 10% POE Demand  Reference Temperature (Peak demand ) | Summer Temperature (Summer Typical) | Winter Reference Temperature (Winter Typical) |
|:--|--:|:--|--:|
| Queensland | 37 | 32 | 15 |
| New South Wales | 42 | 32 | 9 |
| Victoria | 41 | 32 | 8 |
| South Australia | 43 | 35 | 11 |
| Tasmania | 7.7 | N/A (note 1) | 1.2 |


### Transfer Capability - Dynamic - Temperature dependent

Text source ranges: title `Network Capability!B85:B85`; notes `Network Capability!B86:B86`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_text_01_title = read_source_range("Network Capability", "B85:B85");
network_capability_text_01_notes =
    [read_source_range("Network Capability", cell_range) for cell_range in ["B86:B86"]];
````

```@raw html
</details>
```

### Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)

Table set ranges: title `Network Capability!C88:C88`; notes `Network Capability!B85:B86`, `Network Capability!B105:B106`; table `Network Capability!B89:D104`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_vic_sa_murraylink = parse_table_set(
    "Network Capability",
    "Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)";
    title_range = "C88:C88",
    note_ranges = ["B85:B86", "B105:B106"],
    table_range = "B89:D104",
)
show_table(network_capability_vic_sa_murraylink)
````

```@raw html
</details>
```

Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1): 15 rows × 3 columns [Network Capability!B89:D104] (showing first 10 of 15 rows)

| Ambient temperature °C | Forward (MW) | Reverse (MW) |
|:--|--:|--:|
| <33 | 220 | 220 |
| 34 | 220 | 220 |
| 35 | 220 | 220 |
| 36 | 220 | 220 |
| 37 | 220 | 220 |
| 38 | 220 | 220 |
| 39 | 192.5 | 192.5 |
| 40 | 165 | 165 |
| 41 | 137.5 | 137.5 |
| 42 | 110 | 110 |


### Basslink Static Daily Energy Throughput Limit

Table set ranges: title `Network Capability!B108:B108`; notes `Network Capability!B109:B109`; table `Network Capability!B111:C123`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_basslink_static_daily_energy_throughput_limit = parse_table_set(
    "Network Capability",
    "Basslink Static Daily Energy Throughput Limit";
    title_range = "B108:B108",
    note_ranges = ["B109:B109"],
    table_range = "B111:C123",
)
show_table(network_capability_basslink_static_daily_energy_throughput_limit)
````

```@raw html
</details>
```

Basslink Static Daily Energy Throughput Limit: 12 rows × 2 columns [Network Capability!B111:C123] (showing first 10 of 12 rows)

| Month of the year | Static Daily Energy limit (MWh) |
|:--|--:|
| January | 10728 |
| February | 10632 |
| March | 10584 |
| April | 10536 |
| May | 10512 |
| June | 10512 |
| July | 10512 |
| August | 10584 |
| September | 10872 |
| October | 10992 |


### Committed and anticipated project timing

Table set ranges: title `Network Capability!B125:B125`; notes `Network Capability!B126:B126`, `Network Capability!B142:B145`; table `Network Capability!B128:C141`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_committed_and_anticipated_project_timing = parse_table_set(
    "Network Capability",
    "Committed and anticipated project timing";
    title_range = "B125:B125",
    note_ranges = ["B126:B126", "B142:B145"],
    table_range = "B128:C141",
)
show_table(network_capability_committed_and_anticipated_project_timing)
````

```@raw html
</details>
```

Committed and anticipated project timing: 13 rows × 2 columns [Network Capability!B128:C141] (showing first 10 of 13 rows)

| Project (Note 1) | Service Date (Note 1 + Note 2) |
|:--|:--|
| CopperString 2032 (QEJP Stage 4) | 2029-06-30 |
| Project EnergyConnect - Stage 1 | 2024-12-01 |
| Project EnergyConnect - Stage 2 | 2027-07-01 |
| Waratah Super Battery Network Augmentations and SIPS Control | 2025-08-01 |
| Waratah Super Battery Network Augmentation | 2025-08-01 |
| Central-West Orana REZ Transmission Link ( Note 3) | 2028-08-01 |
| Far North Queensland REZ (Note 3) | 2024-04-01 |
| Mortlake Turn-In | 2025-10-01 |
| Koorangie Energy Storage System (KESS) | 2025-06-01 |
| Murray River REZ and Western Victoria REZ minor augmentations | 2025-10-01 |


## How ParseISP uses it

`static`. Read by `network_capability`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
