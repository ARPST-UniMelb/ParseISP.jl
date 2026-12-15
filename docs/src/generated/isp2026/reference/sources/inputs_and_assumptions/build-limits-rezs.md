```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/build_limits_rezs.jl"
```

# 2026 ISP: Build limits - REZs

## What this is

`Build limits - REZs`. Modelled limitations for REZs impacting build constraints within the expansion modelling.


## How it is read

### Initial REZ resource limits

Table set ranges: title `Build limits - REZs!B2:Q2`; notes `Build limits - REZs!B3:Q4`, `Build limits - REZs!B60:Q62`; table `Build limits - REZs!B6:Q59`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_initial_rez_resource_limits = parse_table_set(
    "Build limits - REZs",
    "Initial REZ resource limits";
    title_range = "B2:Q2",
    note_ranges = ["B3:Q4", "B60:Q62"],
    table_range = "B6:Q59",
    header_rows = 2,
)
show_table(build_limits_rezs_initial_rez_resource_limits)
````

```@raw html
</details>
```

Initial REZ resource limits: 52 rows × 16 columns [Build limits - REZs!B6:Q59] (showing first 10 of 52 rows)

| REZ ID | REZ Name | Wind generation total limits (MW) — High | Wind generation total limits (MW) — Medium | Wind generation total limits (MW) — Offshore -fixed | Wind generation total limits (MW) — Offshore -floating | Solar PV plus Solar thermal Limits (MW) — Solar | REZ resource limit violation penalty factor (\$M/MW) | Land use limits in MW — Wind | Land use limits in MW — Solar | Land use limits in MW Accelerated Transition scenario — Wind | Land use limits in MW Accelerated Transition scenario — Solar | Land area (km2) (additional table note 1) | Connections pipeline to 2029-30 (MW) (additional table note 2) — Wind | Connections pipeline to 2029-30 (MW) (additional table note 2) — Solar | Notes |
|:--|:--|--:|--:|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|
| Q1 | Far North QLD | 570 | 1710 | missing | missing | 1100 | 0.3 | 6764.1667 | 16234 | 33820.836 | 81170 | 32468 | 0 | 0 | missing |
| Q2 | Hughenden Hub | 4700 | 13900 | missing | missing | 8000 | 0.3 | 27529.7917 | 66071.5 | 137648.9693 | 330357.5 | 132143 | 0 | 0 | missing |
| Q3 | Northern Qld | missing | missing | missing | missing | 3400 | 0.3 | 2087.7083 | 5010.5 | 10438.5425 | 25052.5 | 10021 | 400 | 706.3471 | missing |
| Q4 | Isaac | 400 | 1000 | missing | missing | 2500 | 0.3 | 3937.5 | 9450 | 19687.5016 | 47250 | 18900 | 276 | 159.9971 | missing |
| Q5 | Barcaldine | 1000 | 2900 | missing | missing | 8000 | 0.3 | 5320.8333 | 12770 | 26604.1688 | 63850 | 25540 | 0 | 0 | missing |
| Q6 | Fitzroy | 900 | 2600 | missing | missing | 7533 | 0.3 | 4921.4583 | 11811.5 | 24607.2936 | 59057.5 | 23623 | 1031 | 324.3184 | missing |
| Q7 | Wide Bay | 300 | 800 | missing | missing | 2200 | 0.3 | 2907.7083 | 6978.5 | 14538.5428 | 34892.5 | 13957 | 0 | 1330.734 | missing |
| Q8a | Darling Downs | 560 | 1680 | missing | missing | 2796.8 | 0.3 | 3206.3194 | 7695.1667 | 16031.5985 | 38475.8333 | 15390.3333 | 922.2 | 2054.663 | DD refers to area around the Darling Downs REZ in the Queensland REZ Roadmap. Pipeline limits combined with wider REZ area |
| Q8b | Southern Downs | 420 | 1260 | missing | missing | 2097.6 | 0.3 | 3206.3194 | 7695.1667 | 16031.5985 | 38475.8333 | 15390.3333 | 922.2 | 2054.663 | SD refers to area around the Southern Downs REZ in the Queensland REZ Roadmap. Pipeline limits combined with wider REZ area |
| Q8c | Western Downs | 420 | 1260 | missing | missing | 2097.6 | 0.3 | 3206.3194 | 7695.1667 | 16031.5985 | 38475.8333 | 15390.3333 | 922.2 | 2054.663 | WD refers to area around the Western Downs and Tarong REZ in the Queensland REZ Roadmap. Pipeline limits combined with wider REZ area |


### Initial REZ transmission limits

Table set ranges: title `Build limits - REZs!B64:N64`; notes `Build limits - REZs!B116:N119`; table `Build limits - REZs!B66:N115`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_initial_rez_transmission_limits = parse_table_set(
    "Build limits - REZs",
    "Initial REZ transmission limits";
    title_range = "B64:N64",
    note_ranges = ["B116:N119"],
    table_range = "B66:N115",
    header_rows = 2,
)
show_table(build_limits_rezs_initial_rez_transmission_limits)
````

```@raw html
</details>
```

Initial REZ transmission limits: 48 rows × 13 columns [Build limits - REZs!B66:N115] (showing first 10 of 48 rows)

| REZ ID | REZ name | Additional constraint information | REZ transmission network limit — Peak demand | REZ transmission network limit — Summer typical | REZ transmission network limit — Winter reference | Electrolyser import limit | Indicative transmission expansion cost (\$M/MW) — Tranche 1 | Indicative transmission expansion cost (\$M/MW) — Tranche 2 | Indicative transmission expansion cost (\$M/MW) — Tranche 2 conditions | Indicative transmission expansion cost (\$M/MW) — Tranche 3 | Indicative transmission expansion cost (\$M/MW) — Tranche 3 conditions | Notes |
|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|:--|:--|
| Q1 | Far North QLD | missing | 750 | 750 | 750 | Modelled as part of Q1_Hydrogen limit | 3.2301 | missing | missing | missing | missing | missing |
| Q2 | Hughenden Hub | missing | 700 | 700 | 700 | N/A | 2.1876 | 1.1373 | Apply after 500 MW | missing | missing | missing |
| Q3 | Northern Qld | Modelled as part of Group Constraint NQ1 | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| Q4 | Isaac | Modelled as part of the Group Constraint CQ1 | missing | missing | missing | Modelled as part of Q4_Hydrogen limit | missing | missing | missing | missing | missing | missing |
| Q5 | Barcaldine | missing | 85 | 85 | 85 | N/A | 3.2983 | missing | missing | missing | missing | missing |
| Q6 | Fitzroy | Modelled as part of SQ-CQ sub-regional limit | missing | missing | missing | missing | missing | missing | missing | missing | missing | A REZ network limit of 3,000 MW has also been modelled for the Accelerated Transition Exports scenario for Q6 to reflect changes in power flow direction associated with significant Hydrogen demand in the CQ sub-region |
| Q7 | Wide Bay | Modelled as part of Group Constraint SQ1 | missing | missing | missing | Modelled as part of Q7_Hydrogen limit | missing | missing | missing | missing | missing | missing |
| Q8 | Darling Downs | See Transmission Limit SWQLD1 | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| Q9 | Banana | missing | 150 | 150 | 150 | N/A | Included in connection costs | missing | missing | missing | missing | Q9 expansion is considered in its connection costs |
| Q10 | Collinsville | Modelled as part of CQ-NQ sub-regional limit | missing | missing | missing | N/A | missing | missing | missing | missing | missing | High generation in Q10 may also result in northerly flow. |


### REZ transmission modifiers

Table set ranges: title `Build limits - REZs!B121:F121`; notes none; table `Build limits - REZs!B123:F132`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_rez_transmission_modifiers = parse_table_set(
    "Build limits - REZs",
    "REZ transmission modifiers";
    title_range = "B121:F121",
    note_ranges = String[],
    table_range = "B123:F132",
)
show_table(build_limits_rezs_rez_transmission_modifiers)
````

```@raw html
</details>
```

REZ transmission modifiers: 9 rows × 4 columns [Build limits - REZs!B123:F132]

| REZ ID | REZ Name | Augmentation name | REZ Transmission limit increase (MW) |
|:--|:--|:--|--:|
| N3 | Central-West Orana | Central-West Orana REZ Network Infrastructure Project | 4500 |
| N5 | South West NSW | Project EnergyConnect | 800 |
| V1 | North West VIC | Project EnergyConnect | 400 |
| V2 | Central Highlands VIC | Western Renewables Link | 310 |
| S2 | Riverland | Project EnergyConnect | 800 |
| Q2 | Hughenden Hub | CopperString 2032 | 1500 |
| SWNSW1 | Secondary Transmission Limit - South West NSW | Project EnergyConnect | 400 |
| N9 | Hunter-Central Coast | Hunter-Central Coast REZ Network Infrastructure Project | 600 |
| N2 | New England REZ | New England REZ Network Infrastructure Project | 6000 |


### REZ group constraints

Table set ranges: title `Build limits - REZs!B136:K136`; notes none; table `Build limits - REZs!B138:K265`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_rez_group_constraints = parse_table_set(
    "Build limits - REZs",
    "REZ group constraints";
    title_range = "B136:K136",
    note_ranges = String[],
    table_range = "B138:K265",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_group_constraints)
````

```@raw html
</details>
```

REZ group constraints: 126 rows × 10 columns [Build limits - REZs!B138:K265] (showing first 10 of 126 rows)

| Term | Description | Group constraint ID | Transmission-limited total build — Summer peak | Transmission-limited total build — Summer typical | Transmission-limited total build — Winter reference | Import limit | Indicative transmission expansion cost (\$M/MW) | Indicative transmission expansion cost (\$M/MW) Tranche 2 | Notes |
|:--|:--|:--|--:|--:|--:|:--|--:|--:|:--|
| Q1 | Far North QLD | NQ1 | 2420 | 2420 | 2650 | N/A | 2.6458 | 1.605 | Limit assumes Powerlink upgrades limiting 8km of line into Ross from Strathmore 275kV. |
| Q2 | Hughenden Hub | missing | missing | missing | missing | missing | missing | missing | missing |
| Q3 | Northern QLD | missing | missing | missing | missing | missing | missing | missing | missing |
| - CQ-NQ | Central Queensland - North Queensland | CQ1 | 1700 | 1700 | 2070 | N/A | 0.3335 | 0.8434 | missing |
| Q4 | Isaac | missing | missing | missing | missing | missing | missing | missing | missing |
| -0.5 \* SQ-CQ | Central Queensland - South Queensland flow | SQ1 | 1400 | 1400 | 1400 | N/A | 0.8349 | 0.9398 | missing |
| Q7 | Wide Bay | missing | missing | missing | missing | missing | missing | missing | missing |
| -0.76 \* SQ-CQ | Central Queensland - South Queensland flow | SQ1 (After Borumba PHES Connection) | 3800 | 3800 | 3800 | N/A | 0.8349 | 0.9398 | This reflects an increase of 2,400 MW to the RHS of this group constraint. |
| Q7 | Wide Bay | missing | missing | missing | missing | missing | missing | missing | missing |
| 0.85 \* BPH | Borumba Pumped Hydro | missing | missing | missing | missing | missing | missing | missing | missing |


### REZ transmission limit constraints

Table set ranges: title `Build limits - REZs!B267:K267`; notes none; table `Build limits - REZs!B269:K317`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_rez_transmission_limit_constraints = parse_table_set(
    "Build limits - REZs",
    "REZ transmission limit constraints";
    title_range = "B267:K267",
    note_ranges = String[],
    table_range = "B269:K317",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_transmission_limit_constraints)
````

```@raw html
</details>
```

REZ transmission limit constraints: 47 rows × 10 columns [Build limits - REZs!B269:K317] (showing first 10 of 47 rows)

| Term | Description | Group constraint ID | Transmission-limited total build — Summer peak | Transmission-limited total build — Summer typical | Transmission-limited total build — Winter reference | Import limit | Indicative transmission expansion cost (\$M/MW) | Indicative transmission expansion cost (\$M/MW) Tranche 2 | Notes |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|:--|
| 0.14 \* WD | Generation in Western Downs area | SWQLD1 | 3000 | 3000 | 3000 | N/A | 0.0691 | 1.2197 | Assumes installation of a SPS or runback scheme for management of post-contingent flows. WD area includes: Tarong, Tarong North, Tarong BESS, Borumba Pumped Hydro, Coopers Gap WF, Wambo WF, WD new entrant VRE DD area includes:Chinchilla BESS, Ulinda Park BESS, Wandoan South BESS, Western Downs BESS, Kogan Creek, Kogan Gas, Condamine, Darling Downs, Darling Downs SF, Braemar, Braemar 2, Roma, Bluegrass SF, Columboola SF, Edenvale SF, Gangarri SF, Wandoan South SF, Western Downs SF, Dulacca WF, DD new entrant VRE SD area includes:Milmerran, SD new entrant VRE |
| 0.43 \* DD | Generation in Darling Downs area | missing | missing | missing | missing | missing | missing | missing | missing |
| SD | Generation in Southern Downs area | missing | missing | missing | missing | missing | missing | missing | missing |
| 0.84 \* NSW-QLD | North New South Wales to South Queensland flow (QNI) | missing | missing | missing | missing | missing | missing | missing | missing |
| -0.11 \* SQ-CQ | Central Queensland - South Queensland flow | missing | missing | missing | missing | missing | missing | missing | missing |
| N9a | missing | N9a_Hydrogen | N/A | N/A | N/A | 1020 | missing | missing | missing |
| NNSW-SQ | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| Q7 | missing | Q7_Hydrogen | N/A | N/A | N/A | 1050 | missing | missing | missing |
| 0.5 \* SQ-CQ | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| Q1 | missing | Q1_Hydrogen | N/A | N/A | N/A | 490 | missing | missing | missing |


### REZ secondary transmission limits

Table set ranges: title `Build limits - REZs!B319:K319`; notes none; table `Build limits - REZs!B321:K335`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_rez_secondary_transmission_limits = parse_table_set(
    "Build limits - REZs",
    "REZ secondary transmission limits";
    title_range = "B319:K319",
    note_ranges = String[],
    table_range = "B321:K335",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_secondary_transmission_limits)
````

```@raw html
</details>
```

REZ secondary transmission limits: 13 rows × 8 columns [Build limits - REZs!B321:K335] (showing first 10 of 13 rows)

| Term | Description | Group constraint ID | Transmission-limited total build — Summer peak | Transmission-limited total build — Summer typical | Transmission-limited total build — Winter reference | Import limit | Notes |
|:--|:--|:--|--:|--:|--:|:--|:--|
| Limondale SF | Existing BESS and solar generation in South West New South Wales area | SWNSW1 | 1200 | 1200 | 1200 | N/A | Limodale 1, Limondale 2 and Sunraysia SFs are mapped as being in the N5 REZ only, following the update to the REZ geographical boundary. |
| Limondale 2 SF | missing | missing | missing | missing | missing | missing | missing |
| Sunraysia SF | missing | missing | missing | missing | missing | missing | missing |
| Coleambally SF | missing | missing | missing | missing | missing | missing | missing |
| Finley SF | missing | missing | missing | missing | missing | missing | missing |
| Darlington Pt SF | missing | missing | missing | missing | missing | missing | missing |
| Hillston SF | missing | missing | missing | missing | missing | missing | missing |
| Darlington Point BESS | missing | missing | missing | missing | missing | missing | missing |
| Riverina BESS 1 & 2 | missing | missing | missing | missing | missing | missing | missing |
| Broken Hill SF | Existing generation in Broken Hill area | missing | missing | missing | missing | missing | missing |


### Non-REZ connections pipeline build limits

Table set ranges: title `Build limits - REZs!B337:E337`; notes `Build limits - REZs!B355:E356`; table `Build limits - REZs!B338:E354`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_non_rez_connections_pipeline_build_limits = parse_table_set(
    "Build limits - REZs",
    "Non-REZ connections pipeline build limits";
    title_range = "B337:E337",
    note_ranges = ["B355:E356"],
    table_range = "B338:E354",
    header_rows = 2,
)
show_table(build_limits_rezs_non_rez_connections_pipeline_build_limits)
````

```@raw html
</details>
```

Non-REZ connections pipeline build limits: 15 rows × 4 columns [Build limits - REZs!B338:E354] (showing first 10 of 15 rows)

| Sub-region | Connections pipeline build limits to 2029-30 (MW) — Wind | Connections pipeline build limits to 2029-30 (MW) — Solar | Connections pipeline build limits to 2029-30 (MW) — Battery |
|:--|--:|--:|--:|
| NQ | 0 | 0 | 1344 |
| GG | 0 | 0 | 400 |
| CQ | 0 | 313 | 1069 |
| SQ | 0 | 818 | 2474 |
| NNSW | 0 | 1488.3 | 1118.7 |
| CNSW | 400 | 443.88 | 2925.62 |
| SNW | 0 | 0 | 1640 |
| SNSW | 1730 | 1275.06 | 2371.44 |
| SEV | 0 | 32.4 | 517.6 |
| MEL | 0 | 0 | 905 |


### REZ technology-specific access-right limits

Table set ranges: title `Build limits - REZs!B358:G358`; notes `Build limits - REZs!B364:G368`; table `Build limits - REZs!B360:G363`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rezs_rez_technology_specific_access_right_limits = parse_table_set(
    "Build limits - REZs",
    "REZ technology-specific access-right limits";
    title_range = "B358:G358",
    note_ranges = ["B364:G368"],
    table_range = "B360:G363",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_technology_specific_access_right_limits)
````

```@raw html
</details>
```

REZ technology-specific access-right limits: 2 rows × 6 columns [Build limits - REZs!B360:G363]

| REZ ID | REZ Name | Technology-specific access rights limits (Note 1) (Note 2) — Wind | Technology-specific access rights limits (Note 1) (Note 2) — Solar | Technology-specific access rights limits (Note 1) (Note 2) — Battery | Notes |
|:--|:--|--:|--:|--:|:--|
| N3 | Central-West Orana | 2951 | 2500 | 2200 | EnergyCo has awarded 7.7 GW of generation and storage projects under its access rights scheme (Note 3). |
| N5 | South West NSW | 3260 | 300 | 705 | EnergyCo has awarded 3.56 GW of generation and storage projects under its access rights scheme (Note 4). |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
