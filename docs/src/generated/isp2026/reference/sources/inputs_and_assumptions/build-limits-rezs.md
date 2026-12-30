```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/build_limits_rezs.jl"
```

# 2026 ISP: Build limits - REZs

## What this is

The `Build limits - REZs` worksheet gives how much wind and solar AEMO's model can build in each renewable energy zone (REZ), and how much power the network can transfer out of each zone.


## How it is read

### Initial REZ resource limits

"Resource limits can be exceeded if a land use penalty factor is incurred by the model, up to an assumed land use limit" ([2025 ISP Methodology, p. 21](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=21)).
The penalty is \$0.3 million per MW in the zones on land, and \$1 million per MW in N0 and V0, which are not REZs and have a resource limit of 0.
Where the land use limit is lower than the resource limit, as for wind in N2, AEMO raises it to the resource limit.
`High` and `Medium` are two classes of wind resource, each with its own limit, so the wind limit of a zone is their sum.
Offshore, the worksheet gives limits for five zones, but AEMO's published PLEXOS models can build only in V8 and V9, and in Accelerated Transition also in N10 and N11.

Until the end of FY2029–30, the connections pipeline is also a build limit for new farms, including committed and anticipated ones.
AEMO's note says that the limit includes existing farms too (`Build limits - REZs!B62`), but its PLEXOS models do not count them, and N4 has a limit of 0 although it contains existing farms.
Q8a, Q8b, and Q8c share one pipeline limit, and so do N9a and N9b, so adding their rows counts the same projects more than once.

The table is in `Build limits - REZs!B6:Q59`, its title is in `B2:Q2`, and its notes are in `B3:Q4` and `B60:Q62`.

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

These are "total transmission limits rather than surplus hosting capacity" ([2025 Inputs, Assumptions and Scenarios Report, p. 172](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=172)), so existing farms use part of them.

The table is in `Build limits - REZs!B66:N115`, its title is in `B64:N64`, and its notes are in `B116:N119`.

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

Each increase adds to the limit of a zone or a group when its project is complete, so Project EnergyConnect raises the limit of S2 from 130 MW to 930 MW.
For CopperString 2032, the table gives 1,500 MW, but [`REZ augmentations options`](rez-augmentations-options.md) and AEMO's PLEXOS models give 1,400 MW.

The table is in `Build limits - REZs!B123:F132`, and its title is in `B121:F121`.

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

In each group, the generation, loads, and flows, each multiplied by the factor in front of it, together stay within the limit of the group.
A zone such as Q1 has its own limit and is also in a group, and then both limits apply.

The table is in `Build limits - REZs!B138:K265`, and its title is in `B136:K136`.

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

The table is in `Build limits - REZs!B269:K317`, and its title is in `B267:K267`.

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

The table is in `Build limits - REZs!B321:K335`, and its title is in `B319:K319`.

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

These limits apply until the end of FY2029–30, and they include committed, anticipated, and other new projects outside the REZs.
AEMO's note says that they include existing projects too (`Build limits - REZs!B356`), but its PLEXOS models do not count the existing solar and wind farms.

The table is in `Build limits - REZs!B338:E354`, its title is in `B337:E337`, and its notes are in `B355:E356`.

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

The three limits of N5 add up to 4,265 MW, more than the 3.56 GW of access rights, because AEMO counts hybrid projects under more than one technology (`Build limits - REZs!B366`).

The table is in `Build limits - REZs!B360:G363`, its title is in `B358:G358`, and its notes are in `B364:G368`.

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
