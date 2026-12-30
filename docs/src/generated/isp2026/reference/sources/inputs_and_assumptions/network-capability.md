```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/network_capability.jl"
```

# 2026 ISP: Network capability

## What this is

The `Network capability` worksheet gives how much power each [flow path](network-representation.md#Sub-regional-flow-path-representation) between two subregions can transfer in each direction.
It also gives the committed and anticipated projects that change these limits.
The limits are for AEMO's capacity outlook model, at reference temperatures in the region that receives the power (`Network capability!B27:B28`).
[Seasonal ratings and timeslices](../../../../../editions/seasonal-ratings-and-timeslices.md) explains which limit applies on each date.
AEMO's time-sequential model uses constraint equations, in which the limits vary with generation, load, and weather (`Flow path augmentation options!B6`).
[Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.


## How it is read

### Flow-path transfer capability

The table is in `Network capability!B6:K25`, its title is in `B2:K2`, and its notes are in `B3:K4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_flow_path_transfer_capability = parse_table_set(
    "Network capability",
    "Flow-path transfer capability";
    title_range = "B2:K2",
    note_ranges = ["B3:K4"],
    table_range = "B6:K25",
    header_rows = 2,
    expected_rows = 18,
    expected_cols = 10,
)
show_table(network_capability_flow_path_transfer_capability)
````

```@raw html
</details>
```

Flow-path transfer capability: 18 rows × 10 columns [Network capability!B6:K25] (showing first 10 of 18 rows)

| Flow Paths | Forward direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Forward direction capability approximation (MW) - Notes 1,2&3 — Summer typical | Forward direction capability approximation (MW) - Notes 1,2&3 — Winter refernce | Reverse direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Reverse direction capability approximation (MW) - Notes 1,2&3 — Summer typical | Reverse direction capability approximation (MW) - Notes 1,2&3 — Winter refernce | Dominant constraints — Forward direction | Dominant constraints — Reverse direction | Notes |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| CQ-NQ | 1200 | 1200 | 1400 | 800 | 800 | 800 | Voltage stability in NQ for the loss of NQ or CQ transmission network elements. | Thermal capability of Broadsound to Nebo 275 kV line 1 for the loss of second Broadsound to Nebo 275 kV line or thermal capability of Dysart to Peak Downs/Moranbah 132 kV line. | Limits were determined with the inclusion of a minor Strathmore to Ross line upgrade. AEMO is working with Powerlink to further investigate possible voltage or transient stability limits associated with CQ – NQ reverse flow capability. |
| CQ-GG | 700 | 700 | 1050 | 750 | 750 | 1100 | Thermal overload of Calvale to Wurdong 275 kV line | Thermal capacity of Calliope River-Woolooga for the loss of one of the parallel lines | CQ-GG limits are heavily influenced by the amount of generation and northern and central QLD, particularly at Gladstone. The provided transfer limit is a representation with typical generation output from Stanwell and Calvale and reduced generation at Gladstone. This limit will be further reviewed with hourly simulation results. |
| SQ-CQ | 415 | 415 | 850 | 2100 | 2100 | 2100 | Thermal capability of Blackwall -South Pine 275 kV line. | Transient stability or voltage stability for a contingency of the Calvale-Halys 275 kV circuit. | It is assumed Powerlink will establish a new substation at Karana Downs for teeing-in both Blackwall – Rocklea 275 kV lines to South Pine. |
| NNSW-SQ | 950 | 950 | 950 | 1450 | 1450 | 1450 | QNI forward direction maximum transfer capacity of 950 MW (design limit with QNI minor). | Thermal capacity of Sapphire-Armidale 330 kV line for an outage of Dumaresq-Armidale 330 kV line. This assumes no Sapphire wind and/or Tilbuster solar generation. | These transfer limits include the completion of the QNI minor project. QNI minor is currently undergoing inter-network testing to release the designed maximum capacity. QLD to NSW transfer limit influenced by generation output from Sapphire Wind Farm and Tilbuster Solar Farm. |
| NNSW-SQ (Terranora) | 0 | 50 | 50 | 130 | 150 | 200 | Thermal capability of Lismore - Dunoon 132 kV lines. | Thermal capability of Mudgeeraba 275/110 kV transformers | missing |
| CNSW-NNSW | 910 | 910 | 910 | 930 | 930 | 1025 | Voltage stability for an outage of Kogan Creek generator. | Thermal capability of Tamworth-Armidale 330 kV circuits. | missing |
| CNSW-SNW-NTH | 4490 | 4490 | 4730 | 4490 | 4490 | 4730 | Maximum transfer capability is limited by several 330 kV lines and the most limiting elements are Liddell-Newcastle and Liddell-Tomago 330 kV lines. | missing | For long-term capacity outlook modelling, CNSW-SNW transfer limit is represented as two limits. One as CNSW-SNW_South and other as CNSW-SNW_North. AEMO has worked closely with EnergyCo and Transgrid to refine this limit to be used for the long-term capacity outlook model. The transfer limit for this flow path has been formulated for the long-term capacity outlook model and shouldn't be used for other applications. CNSW-SNW transfer limit improvement with Waratah Super Battery (WSB) with a System Integrity Protection Scheme (SIPS) and associated minor network augmentation, are provided in a table below titled 'Notional transfer capability uplift between the sub-regions for committed and anticipated projects'. Central West Orana REZ Network Infrastructure Project also improves CNSW-SNW transfer limit. Power is not expected to frequently flow from SNW to CNSW since the major load centre is SNW. Forward direction transfer limit will be assessed if material importance. |
| CNSW-SNW-STH | 2540 | 2540 | 2720 | 2540 | 2540 | 2720 | Maximum transfer capability is limited by several 330 kV lines and the most limiting element is Bannaby-Sydney West 330 kV line. | missing | For long-term capacity outlook modelling, CNSW-SNW transfer limit is represented as two limits. One as CNSW-SNW_South and other as CNSW-SNW_North. AEMO has worked closely with EnergyCo and Transgrid to refine this limit to be used for the long-term capacity outlook model. The forward limit for this flow path has been formulated for the detailed long-term capacity outlook model and shouldn't be used for other applications. CNSW-SNW transfer limit improvement with Waratah Super Battery (WSB) with a System Integrity Protection Scheme (SIPS) and associated minor network augmentation, are provided in a table below titled 'Notional transfer capability uplift between the sub-regions for committed and anticipated projects'. Central West Orana REZ Network Infrastructure Project also improves CNSW-SNW transfer limit. Power is not expected to frequently flow from SNW to CNSW since the major load centre is SNW. Forward direction transfer limit will be assessed if material importance. |
| SNSW-CNSW | 2700 (Snowy 2.0 generation or pump load <= 660) | 2700 (Snowy 2.0 generation or pump load <= 660) | 2950 (Snowy 2.0 generation or pump load <= 660) | 2,320 | 2,320 | 2,590 | Thermal capability of Crookwell-Bannaby, Collector-Marula or  Yass-Marulan 330 kV lines. Prior to HumeLink service, Snowy 2.0 generation or pump load is limited by a transient stability limit. | Thermal capability of Yass-Canberra,  Collector -Yass or Gullen Range-Yass 330 kV line. | For all forward direction transfer limits - The limit of 660 MW of Snowy 2.0 generation  or pumping load represents with Snowy 2.0 connection to the existing network and prior to HumeLink in service. With HumeLink in service, up to 2,200 MW of Snowy 2.0 generation or pumping load is made available in the modelling. |
| SNSW-CSA | 150 | 150 | 150 | 150 | 150 | 150 | Project EnergyConnect Stage 1 design limit. | Project EnergyConnect Stage 1 design limit. | WNV - SESA and SNSW - CSA combined maximum transfer limit is 750 MW in forward direction (import into SA) and 700 MW in reverse direction (export from SA). This transfer limit will increase with full capacity release of Project EnergyConnect (Stage 2 completion).  Additional transfer capacity is provided in a table below titled 'Notional transfer capability uplift between the sub-regions for committed and anticipated projects'. |


The condition on Snowy 2.0 beside the forward limits of `SNSW-CNSW` and the reverse limits of `WNV-SNSW` applies only until HumeLink is in service (`Network capability!K16`).
AEMO says that the two limits from CNSW to SNW should not be used outside its capacity outlook model (`Network capability!K14:K15`).
The 650 MW of `WNV-SESA` (Heywood) is its design limit, and it operated at 600 MW towards South Australia and 550 MW towards Victoria when AEMO published the workbook (`Network capability!K22`).

### Interconnector transfer capability

The table is in `Network capability!B34:K42`, its title is in `B31:K31`, and its notes are in `B32:K32` and `B43:B46`.

AEMO includes this table for convenience and does not use it in the ISP (`Network capability!B32`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_interconnector_transfer_capability = parse_table_set(
    "Network capability",
    "Interconnector transfer capability";
    title_range = "B31:K31",
    note_ranges = ["B32:K32", "B43:B46"],
    table_range = "B34:K42",
    header_rows = 2,
)
show_table(network_capability_interconnector_transfer_capability)
````

```@raw html
</details>
```

Interconnector transfer capability: 7 rows × 10 columns [Network capability!B34:K42]

| Flow Paths | Forward direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Forward direction capability approximation (MW) - Notes 1,2&3 — Summer typical | Forward direction capability approximation (MW) - Notes 1,2&3 — Winter refernce | Reverse direction capability approximation (MW) - Notes 1,2&3 — Peak demand | Reverse direction capability approximation (MW) - Notes 1,2&3 — Summer typical | Reverse direction capability approximation (MW) - Notes 1,2&3 — Winter refernce | Dominant constraints — Forward direction | Dominant constraints — Reverse direction | Notes |
|:--|--:|--:|--:|:--|:--|:--|:--|:--|:--|
| NNSW-SQ | 950 | 950 | 950 | 1450 | 1450 | 1450 | QNI forward direction maximum transfer capacity of 950 MW (design limit with QNI minor). | Thermal capacity of Sapphire-Armidale 330 kV line for an outage of Dumaresq-Armidale 330 kV line. This assumes no Sapphire wind and/or Tilbuster solar generation. | These transfer limits include the completion of the QNI minor project. QNI minor is currently undergoing inter-network testing to release the designed maximum capacity. QLD to NSW transfer limit influenced by generation output from Sapphire Wind Farm and Tilbuster Solar Farm. |
| NNSW-SQ (Terranora) | 0 | 50 | 50 | 130 | 150 | 200 | Thermal capability of Lismore - Dunoon 132 kV lines. | Thermal capability of Mudgeeraba 275/110 kV transformers | missing |
| SNSW-CSA | 150 | 150 | 150 | 150 | 150 | 150 | Project EnergyConnect Stage 1 design limit. | Project EnergyConnect Stage 1 design limit. | WNV - SESA and SNSW - CSA combined maximum transfer limit is 750 MW in forward direction (import into SA) and 700 MW in reverse direction (export from SA). This transfer limit will increase with full capacity release of Project EnergyConnect (Stage 2 completion).  Additional transfer capacity is provided in a table below titled 'Notional transfer capability uplift between the sub-regions for committed and anticipated projects'. |
| WNV-SNSW | 870 | 1000 | 1000 | 400 (with VNI SIPS) (Snowy 2.0 generation or pump load <= 660) | 400 (Snowy 2.0 generation or pump load <= 660) | 400 (Snowy 2.0 generation or pump load <= 660) | Transient stability for a fault on a Hazelwood-South 500 circuit or volage stability in Southern New South Wales for loss of largest load in Victoria. | Voltage stability  in SNSW for loss of the largest generator in Victoria. Prior to HumeLink service, Snowy 2.0 generation or pump load is limited by a transient stability limit. | The forward direction transfer limits include the completion of the VNI minor project. For peak demand limit in reverse direction - Victoria system integrity protection scheme (SIPS) with 250 MW battery storage in western side of Melbourne raises the thermal capacity in the reverse direction of Victoria-New South Wales interconnector. SSNW to WNV transfer limit during peak periods reduces to 250 MW on conclusion of the VNI SIPS agreement 31 March 2032. For all reverse direction transfer limits - The limit of 660 MW of Snowy 2.0 generation  or pumping load represents with Snowy 2.0 connection to the existing network and prior to HumeLink in service. With HumeLink in service, up to 2,200 MW of Snowy 2.0 generation or pumping load is made available in modelling.Access of Snowy 2.0 generation to Victoria is subject to NSW to VIC interconnetor transfer limit. |
| TAS-SEV | 594 | 594 | 594 | 478 | 478 | 478 | Basslink HVDC submarine cable transfer limit. | Basslink HVDC submarine cable transfer limit. | The TAS - VIC (Basslink) allowable capability is limited by a daily energy throughput limit, as outlined in the table below. APA has advised AEMO of a new Cable Load Prediction System (CLPS) for Basslink that allows for this dynamic capacity on this existing cable between Tasmania and Victoria, increasing peak transfer capacity to its original design transfer capacity (594 MW towards Victoria and 478 MW towards Tasmania). Source: 2023 ESOO update, <https://www.aemo.com.au/-/media/files/electricity/nem/planning_and_forecasting/nem_esoo/2023/may-2024-update-to-the-2023-electricity-statement-of-opportunities.pdf> |
| WNV-SESA | 650 | 650 | 650 | 650 | 650 | 650 | Thermal capability of Heywood-South East 275 kV line or transient stability limit for loss of the largest generator in South Australia or transient stability  limit of loss of South East - Tailem Bend 275 kV line. | Oscillatory stability limit. | Heywood interconnector currently operates at 600 MW forward capability and 550 MW reverse capability. AEMO and ElectraNet work towards to release the transfer capability to its designed capability of 650 MW in both directions. |
| WNV-CSA (Murraylink) | 165 | 220 | 220 | 100 | 200 | 200 | Murraylink thermal capacity. Assumes high renewable generation in North West Victoria during high ambient temperature. | Thermal capability of 132 kV lines between Robertstown and North West Bend | missing |


### Committed-project transfer capability uplift

The table is in `Network capability!B51:N60`, its title is in `B48:N48`, and its notes are in `B49:N49` and `B61:N70`.

Each value adds to the limit of its flow path once the project is in service, and a negative value lowers the limit.
The 250 MW from CNSW to SNW on the Southern limit is in both columns of the Waratah Super Battery and is one increase, so adding both counts it twice.
AEMO also limits the total flow of SNSW-CSA and WNV-SESA ([Joint transfer limits](../../../../../assumptions.md#Joint-transfer-limits)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_committed_project_transfer_capability_uplift = parse_table_set(
    "Network capability",
    "Committed-project transfer capability uplift";
    title_range = "B48:N48",
    note_ranges = ["B49:N49", "B61:N70"],
    table_range = "B51:N60",
    header_rows = 2,
)
show_table(network_capability_committed_project_transfer_capability_uplift)
````

```@raw html
</details>
```

Committed-project transfer capability uplift: 8 rows × 12 columns [Network capability!B51:N60]

| Flow paths (Forward power flow direction) | Project EnergyConnect — Forward direction | Project EnergyConnect — Reverse direction | Waratah Super Battery (WSB) network augmentations and System Integrity Protection Scheme (SIPS) control (Note 1) — Forward direction | Waratah Super Battery (WSB) network augmentations and System Integrity Protection Scheme (SIPS) control (Note 1) — Reverse direction | Waratah Super Battery network augmentations only (without WSB SIPS control) (Note 1) — Forward direction | Waratah Super Battery network augmentations only (without WSB SIPS control) (Note 1) — Reverse direction | Humelink — Forward direction | Humelink — Reverse direction | Western Renewables Link — Forward direction | Western Renewables Link — Reverse direction | Latrobe Valley reconfiguration (post Yallourn Power Station retirement) — Forward direction |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|:--|:--|:--|
| SNSW – CSA (Project EnergyConnect Stage 2) | 650 (Note 2) | 650 (Note 2) | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| WNV – SESA (after completion of Project EnergyConnect Stage 2) | (Note 2) | (Note 2) | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| CNSW – SNW Northern limit | missing | missing | 660 (Note 3) | (Note 4) | missing | missing | missing | missing | missing | missing | missing |
| CNSW – SNW Southern limit | missing | missing | 250 (Note 3) | (Note 4) | 250 | missing | missing | missing | missing | missing | missing |
| SNSW – CNSW | missing | missing | 250 (Note 3) | 0 | 0 | 0 | 2200 | 2200 | missing | missing | missing |
| CNSW – NNSW | missing | missing | 0 | 300 (Note 3) | 0 | 0 | missing | missing | missing | missing | missing |
| MEL – WNV | missing | missing | missing | missing | missing | missing | missing | missing | 695 (Note 5) | 695 (Note 6) | missing |
| SEV – MEL | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | -1775 (Note 7) |


### Sydney Ring generator coefficients

The table is in `Network capability!B75:V84`, its title is in `B72:V72`, and its notes are in `B73:V73`.

The coefficients divide the output of generators between the Northern and Southern limits from CNSW to SNW.
In the existing network, for example, 80% of the output of Bayswater counts towards the Northern limit and 20% towards the Southern limit.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_sydney_ring_generator_coefficients = parse_table_set(
    "Network capability",
    "Sydney Ring generator coefficients";
    title_range = "B72:V72",
    note_ranges = ["B73:V73"],
    table_range = "B75:V84",
    header_rows = 3,
)
show_table(network_capability_sydney_ring_generator_coefficients)
````

```@raw html
</details>
```

Sydney Ring generator coefficients: 7 rows × 21 columns [Network capability!B75:V84]

| Flow paths — (Forward power flow direction) — (Note 1) | Existing Network — CNSW-SNW Northern Limit | Existing Network — CNSW-SNW Southern Limit | WSB + SIPS Contract period — CNSW-SNW Northern Limit | WSB + SIPS Contract period — CNSW-SNW Southern Limit | Humelink — CNSW-SNW Northern Limit | Humelink — CNSW-SNW Southern Limit | Hunter Transmission Project — CNSW-SNW Northern Limit | Hunter Transmission Project — CNSW-SNW Southern Limit | Hunter Transmission Project + CNSW- SNW Option 2 — CNSW-SNW Northern Limit | CNSW-SNW Southern Limit | HumeLink + CNSW- SNW Option 2d — CNSW-SNW Northern Limit | CNSW-SNW Southern Limit (2) | HumeLink + CNSW- SNW Option 3 stage 1 — CNSW-SNW Northern Limit | HumeLink + CNSW- SNW Option 3 stage 1 — CNSW-SNW Southern Limit | HumeLink + CNSW- SNW Option 3 stage 2 — CNSW-SNW Northern Limit | HumeLink + CNSW- SNW Option 3 stage 2 — CNSW-SNW Southern Limit | HumeLink + CNSW- SNW Option 4 — CNSW-SNW Northern Limit | HumeLink + CNSW- SNW Option 4 — CNSW-SNW Southern Limit | CNSW- SNW Option 2 — CNSW-SNW Northern Limit | CNSW- SNW Option 2 — CNSW-SNW Southern Limit |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NNSW generators | 0.8 | 0.2 | 0.8 | 0.2 | 0.8 | 0.2 | 0.85 | 0.15 | 0.86 | 0.14 | 0.87 | 0.13 | 0.81 | 0.19 | 0.83 | 0.17 | 0.83 | 0.17 | 0.81 | 0.19 |
| CNSW generators | 0.67 | 0.33 | 0.67 | 0.33 | 0.66 | 0.34 | 0.75 | 0.25 | 0.75 | 0.25 | 0.8 | 0.2 | 0.77 | 0.23 | 0.65 | 0.35 | 0.65 | 0.35 | 0.66 | 0.34 |
| SNSW generators (330 kV) | 0.3 | 0.7 | 0.3 | 0.7 | 0.3 | 0.7 | 0.34 | 0.66 | 0.34 | 0.66 | 0.34 | 0.66 | 0.17 | 0.83 | 0.17 | 0.83 | 0.17 | 0.83 | 0.32 | 0.68 |
| Bayswater | 0.8 | 0.2 | 0.8 | 0.2 | 0.8 | 0.2 | 0.85 | 0.15 | 0.86 | 0.14 | 0.87 | 0.13 | 0.81 | 0.19 | 0.83 | 0.17 | 0.83 | 0.17 | 0.81 | 0.19 |
| Mount Piper | 0.67 | 0.33 | 0.67 | 0.33 | 0.66 | 0.34 | 0.75 | 0.25 | 0.75 | 0.25 | 0.8 | 0.2 | 0.77 | 0.23 | 0.65 | 0.35 | 0.65 | 0.35 | 0.66 | 0.34 |
| Goulburn River Solar Farm | 0.67 | 0.33 | 0.67 | 0.33 | 0.66 | 0.34 | 0.75 | 0.25 | 0.75 | 0.25 | 0.8 | 0.2 | 0.77 | 0.23 | 0.65 | 0.35 | 0.65 | 0.35 | 0.66 | 0.34 |
| SNSW generators (500 kV) | - | - | - | - | 0.48 | 0.52 | 0.37 | 0.63 | 0.37 | 0.63 | 0.37 | 0.63 | 0.18 | 0.82 | 0.18 | 0.82 | 0.18 | 0.82 | 0.35 | 0.65 |


### Reference temperatures

The table is in `Network capability!B89:E94`, its title is in `B86:E86`, and its notes are in `B87:E87` and `B95:E95`.

Tasmania's demand peaks in cold weather, so its peak-demand temperature is 7.7 °C, and it has no typical summer temperature (`Network capability!B95`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_reference_temperatures = parse_table_set(
    "Network capability",
    "Reference temperatures";
    title_range = "B86:E86",
    note_ranges = ["B87:E87", "B95:E95"],
    table_range = "B89:E94",
)
show_table(network_capability_reference_temperatures)
````

```@raw html
</details>
```

Reference temperatures: 5 rows × 4 columns [Network capability!B89:E94]

| Region | Summer 10% POE demand  reference temperature (Peak demand ) | Summer temperature (Summer typical) | Winter reference temperature (Winter typical) |
|:--|--:|:--|--:|
| Queensland | 37 | 32 | 15 |
| New South Wales | 42 | 32 | 9 |
| Victoria | 41 | 32 | 8 |
| South Australia | 43 | 35 | 11 |
| Tasmania | 7.7 | N/A (note 1) | 1.2 |


### Murraylink dynamic temperature-dependent transfer capability

The table is in `Network capability!B100:D115`, its title is in `B97`, and its notes are in `B98`, `C99:D99`, and `B116:B117`.

AEMO's time-sequential model limits Murraylink by the higher of the temperatures at Red Cliffs and Berri.
The limit is 220 MW in each direction up to 38 °C, falls by 27.5 MW for each degree above 38 °C, and is zero from 46 °C.
ParseISP uses the seasonal limits of the flow-path table instead: 220 MW towards South Australia, or 165 MW at peak demand, and 200 MW towards Victoria, or 100 MW at peak demand.
A study of hourly heat limits therefore needs the temperatures at both places and this table.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_murraylink_dynamic_temperature_dependent_transfer_capability =
    parse_table_set(
        "Network capability",
        "Murraylink dynamic temperature-dependent transfer capability";
        title_range = "B97:B97",
        note_ranges = ["B98:B98", "C99:D99", "B116:B117"],
        table_range = "B100:D115",
    )
show_table(network_capability_murraylink_dynamic_temperature_dependent_transfer_capability)
````

```@raw html
</details>
```

Murraylink dynamic temperature-dependent transfer capability: 15 rows × 3 columns [Network capability!B100:D115] (showing first 10 of 15 rows)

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


### Basslink static daily energy throughput limit

The table is in `Network capability!B122:C134`, its title is in `B119:C119`, and its notes are in `B120:C120`.

The limit covers flow in both directions, and AEMO applies it in its time-sequential model (`Network capability!B120`).
A full day at Basslink's maximum of 594 MW would be 14,256 MWh, so Basslink cannot run at its maximum all day.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_basslink_static_daily_energy_throughput_limit = parse_table_set(
    "Network capability",
    "Basslink static daily energy throughput limit";
    title_range = "B119:C119",
    note_ranges = ["B120:C120"],
    table_range = "B122:C134",
)
show_table(network_capability_basslink_static_daily_energy_throughput_limit)
````

```@raw html
</details>
```

Basslink static daily energy throughput limit: 12 rows × 2 columns [Network capability!B122:C134] (showing first 10 of 12 rows)

| Month of the year | Static daily energy limit (MWh) |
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

The table is in `Network capability!B139:C148`, its title is in `B136:C136`, and its notes are in `B137:C137`.

Each date is when the capacity is released, or when the project enters service if AEMO gives no release date (`Network capability!B151`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_capability_committed_and_anticipated_project_timing = parse_table_set(
    "Network capability",
    "Committed and anticipated project timing";
    title_range = "B136:C136",
    note_ranges = ["B137:C137"],
    table_range = "B139:C148",
)
show_table(network_capability_committed_and_anticipated_project_timing)
````

```@raw html
</details>
```

Committed and anticipated project timing: 9 rows × 2 columns [Network capability!B139:C148]

| Project (Note 1) | Service date (Note 1 + Note 2) |
|:--|:--|
| CopperString | 2032 |
| Project EnergyConnect Stage 2 | 2027-11-01 |
| Humelink | 2027-12-01 |
| Central-West Orana REZ Network Infrastructure Project | 2028-12-01 |
| Victoria Central North REZ minor augmentations | 2028-07-01 |
| Western Renewables Link | 2029-11-01 |
| Hunter-Central Coast REZ Network Infrastructure Project | 2028-07-01 |
| Project Marinus Stage 1 | 2030-12-01 |
| New England REZ Network Infrastructure Project | 2034-01-01 |


## How ParseISP uses it

ParseISP writes the winter limits to `Line.fwcap` and `Line.rvcap`, and the limit on each date to `Line_fwcap_sched` and `Line_rvcap_sched`.
A project in the uplift table changes the limits of an existing line and does not add a line.
Project Marinus Stage 1 and the New England REZ Network Infrastructure Project are not in the uplift table, and have their own lines ([Flow path augmentation options](flow-path-augmentation-options.md)).
The Latrobe Valley reconfiguration and the Waratah Super Battery are not in the timing table, so their dates come from AEMO's PLEXOS models.
The Latrobe Valley reconfiguration lowers the limit from SEV to MEL by 1,775 MW in every season, as in the uplift table and those models.
Note 7 gives other reductions: 1,175 MW at peak demand, 1,560 MW on a typical summer day, and 2,000 MW in winter (`Network capability!B70`).
The increases from the control scheme (SIPS) of the Waratah Super Battery end on 1 July 2030, also the date in those models.
The peak-demand limit from SNSW to WNV falls by 150 MW on 31 March 2032, when the VNI SIPS agreement ends (`Network capability!K18`).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
