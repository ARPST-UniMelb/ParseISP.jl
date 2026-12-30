```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/build_limits.jl"
```

# 2024 ISP: Build limits

## What this is

The `Build limits` worksheet gives how much wind and solar AEMO's model can build in each renewable energy zone (REZ), and how much power the network can transfer out of each zone.


## How it is read

### Initial Build limits (MW)

"Resource limits can be exceeded if a land use penalty factor is incurred by the model, up to an assumed land use limit" ([2023 ISP Methodology, p. 22](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=22)).
The penalty is \$0.29 million per MW in the zones on land.
Where the land use limit is lower than the resource limit, as for wind in N2, AEMO raises it to the resource limit.
`High` and `Medium` are two classes of wind resource, each with its own limit, so the wind limit of a zone is their sum.
Offshore, the worksheet gives limits for six zones, but AEMO's published PLEXOS models can build only fixed turbines, and only in V7 and V8, and in Green Energy Exports also in N11.
For N11 (Illawarra Coast), the worksheet gives the limits that AEMO modelled, 148 MW of fixed and 5,696 MW of floating turbines. With the offshore wind area declared as of 15 June 2024, the limits would be 0 MW and 4,452 MW (`Build limits!B65`).

The transmission limits are "total transmission limits rather than surplus hosting capacity" ([2023 Inputs, Assumptions and Scenarios Report, p. 135](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=135)), so existing farms use part of them.
Q9 (Banana) has the subregion SQ here, but [Renewable Energy Zones](renewable-energy-zones.md) and AEMO's PLEXOS models give CQ.

The table is in `Build limits!B6:Y50`, its title is in `B2`, and its notes are in `B3:B4` and `B51:B66`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_initial = parse_table_set(
    "Build limits",
    "Initial Build limits (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B4", "B51:B66"],
    table_range = "B6:Y50",
    header_rows = 2,
)
show_table(build_limits_initial)
````

```@raw html
</details>
```

Initial Build limits (MW): 43 rows × 24 columns [Build limits!B6:Y50] (showing first 10 of 43 rows)

| REZ ID | REZ Name | Region | NTNDP zone | ISP Sub-region | Wind generation total limits (MW) — High | Wind generation total limits (MW) — Medium | Wind generation total limits (MW) — Offshore -fixed | Wind generation total limits (MW) — Offshore -floating | Solar PV plus Solar thermal Limits (MW) — Solar | REZ resource limit violation penalty factor (\$M/MW) | REZ Transmission Network limit (Note 1) — Peak demand | REZ Transmission Network limit (Note 1) — Summer Typical | REZ Transmission Network limit (Note 1) — Winter Reference | Indicative transmission expansion cost (\$M/MW)2 (Note 13) | Indicative transmission expansion cost (\$M/MW) (Note 10) — Tranche 2 | Indicative transmission expansion cost (\$M/MW) (Note 10) — Tranche 3 | Distance to nearest load centre (km) -  Green Energy Exports scenario | Indicative transmission expansion cost - Green Energy Export scenario (\$M/MW) (Note 13) | Land use limits in MW — Wind | Land use limits in MW — Solar | Land use limits in MW Green Energy Exports scenario — Wind | Land use limits in MW Green Energy Exports scenario — Solar | Land area (km2)9 |
|:--|:--|:--|:--|:--|--:|--:|:--|:--|--:|--:|:--|--:|--:|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| Q1 | Far North QLD | QLD | NQ | NQ | 570 | 1710 | missing | missing | 1100 | 0.2887 | 750 | 750 | 750 | 1.42 | missing | missing | 370 | 0.6648 | 6764.1667 | 16234 | 33820.836 | 81170 | 32468 |
| Q2 | North Qld Clean Energy Hub | QLD | NQ | NQ | 4700 | 13900 | missing | missing | 8000 | 0.2887 | 700 | 700 | 700 | 0.43 | missing | missing | 292 | 0.5246 | 27529.7917 | 66071.5 | 137648.9693 | 330357.5 | 132143 |
| Q3 | Northern Qld | QLD | NQ | NQ | 0 | 0 | missing | missing | 3400 | 0.2887 | Modelled as part of NQ-CQ sub-regional limit | missing | missing | - | missing | missing | 49 | 0.088 | 2087.7083 | 5010.5 | 10438.5425 | 25052.5 | 10021 |
| Q4 | Isaac | QLD | NQ | CQ | 1000 | 2800 | missing | missing | 6900 | 0.2887 | See Group Constraint NQ2 | missing | missing | - | missing | missing | 160 | 0.2875 | 12925.4167 | 31021 | 64627.0885 | 155105 | 62042 |
| Q5 | Barcaldine | QLD | CQ | CQ | 1000 | 2900 | missing | missing | 8000 | 0.2887 | 85 | 85 | 85 | 0.79 | missing | missing | 415 | 0.7456 | 5320.8333 | 12770 | 26604.1688 | 63850 | 25540 |
| Q6 | Fitzroy | QLD | CQ | CQ | 900 | 2600 | missing | missing | 7533 | 0.2887 | Modelled as part of CQ-SQ sub-regional limit (Note 11) | missing | missing | 0 | missing | missing | 181 | 0.3252 | 4921.4583 | 11811.5 | 24607.2936 | 59057.5 | 23623 |
| Q7 | Wide Bay | QLD | SQ | SQ | 300 | 800 | missing | missing | 2200 | 0.2887 | See Grouip Constraint SQ1 | missing | missing | 0 | missing | missing | 66 | 0.1186 | 2907.7083 | 6978.5 | 14538.5428 | 34892.5 | 13957 |
| Q8 | Darling Downs | QLD | SWQ | SQ | 1400 | 4200 | missing | missing | 6992 | 0.2887 | See Transmission Limit SWQLD1 | missing | missing | 0 | missing | missing | 147 | 0.2641 | 9618.9583 | 23085.5 | 48094.7955 | 115427.5 | 46171 |
| Q9 | Banana | QLD | CQ | SQ | 900 | 2500 | missing | missing | 6100 | 0.2887 | 150 | 150 | 150 | 0 (Included in connection costs) | missing | missing | 238 | 0.4276 | 11423.5417 | 27416.5 | 57117.7129 | 137082.5 | 54833 |
| N1 | North West NSW | NSW | NNS | NNSW | 0 | 0 | missing | missing | 6385 | 0.2887 | 171 | 171 | 171 | 2.82 | missing | missing | 205 (Note 8) | 0.3683 | 4755 | 11412 | 23775.0019 | 57060 | 22824 |


### REZ transmission modifiers due to committed and anticipated network augmentations

Each increase adds to the limit of a zone or a group when its project is complete, so Project EnergyConnect raises the limit of S2 from 130 MW to 930 MW.
For Central-West Orana (N3), the table gives the 3,000 MW that are possible before the Hunter Transmission Project, and [`REZ Augmentations Options`](rez-augmentations-options.md) gives 4,500 MW with it.

The table is in `Build limits!B70:I79`, its title is in `B68`, and its notes are in `B80:B82`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rez_transmission_modifiers = parse_table_set(
    "Build limits",
    "REZ transmission modifiers due to committed and anticipated network augmentations";
    title_range = "B68:B68",
    note_ranges = ["B80:B82"],
    table_range = "B70:I79",
    header_rows = 2,
)
show_table(build_limits_rez_transmission_modifiers)
````

```@raw html
</details>
```

REZ transmission modifiers due to committed and anticipated network augmentations: 8 rows × 8 columns [Build limits!B70:I79]

| REZ ID | REZ | Project EnergyConnect | Western Renewables Link | Central-West Orana REZ Transmission Link | The Victorian Government RDP: Mortlake turn in Project (Note 2) — Mortlake turn in Project† | The Victorian Government RDP: The network augmentation project (Note 2) — The network augmentation project† | CopperString 2032 |
|:--|:--|:--|:--|:--|:--|:--|--:|
| N3 | Central-West Orana | missing | missing | 3,000 MW | missing | missing | missing |
| N5 | South West NSW | 800 MW | missing | missing | missing | missing | missing |
| V2 | Murray River | 400 MW | missing | missing | missing | 112 MW | missing |
| V3 | Western Victoria | missing | 1,460 MW | missing | missing | - | missing |
| SWV1 | South West Victoria | missing | missing | missing | 1,100 MW (Note 1) | 81 MW (Note 2) | missing |
| V6 | Central North Victoria | missing | missing | missing | missing | 12 MW (Note 2) | missing |
| S2 | Riverland | 800 MW | missing | missing | missing | missing | missing |
| Q2 | North Qld Clean Energy Hub | missing | missing | missing | missing | missing | 1500 |


### REZ Group Constraints Summary

In each group, the generation, loads, and flows, each multiplied by the factor in front of it, together stay within the limit of the group.
A zone such as Q5 has its own limit and is also in a group, and then both limits apply.

The table is in `Build limits!B86:I126`, its title is in `B84`, and its notes are in `B127:B129`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rez_group_constraints_summary = parse_table_set(
    "Build limits",
    "REZ Group Constraints Summary";
    title_range = "B84:B84",
    note_ranges = ["B127:B129"],
    table_range = "B86:I126",
    header_rows = 2,
)
show_table(build_limits_rez_group_constraints_summary)
````

```@raw html
</details>
```

REZ Group Constraints Summary: 39 rows × 8 columns [Build limits!B86:I126] (showing first 10 of 39 rows)

| Term | Description | Group Constraint ID | Transmission-limited total build — Summer Peak | Transmission-limited total build — Summer Typical | Transmission-limited total build — Winter Reference | Indicative transmission expansion cost (\$M/MW) | Indicative transmission expansion cost (\$M/MW) (2) |
|:--|:--|:--|--:|--:|--:|:--|:--|
| -CQ-NQ | North Queensland to Central Queensland flow | NQ2 | 2500 | 2500 | 2750 | 0.43 | 0.72 (Apply from 2,900 MW) |
| Q4 | Isaac | missing | missing | missing | missing | missing | missing |
| Q5 | Barcaldine | missing | missing | missing | missing | missing | missing |
| -0.5 x SQ-CQ | Central Queensland - South Queensland | SQ1(Before Queensland SuperGrid) | 1400 | 1400 | 1400 | 0.49 | missing |
| Q7 | Wide Bay | missing | missing | missing | missing | missing | missing |
| Q7 | Wide Bay | SQ1 (After Queensland SuperGrid) | 5700 | 5700 | 5700 | - | missing |
| 0.42 x Q8 | Darling Downs | missing | missing | missing | missing | missing | missing |
| -0.82 x CQ-SQ | CQ-SQ sub-regional flow | missing | missing | missing | missing | missing | missing |
| 0.75 x BPH | Borumba Pumped Hydro | missing | missing | missing | missing | missing | missing |
| 0.51 x Q8_Coal | Existing South West Queensland coal and gas generation (Tarong, Tarong North, Kogan Creek, Darling Downs, Braemar) | missing | missing | missing | missing | missing | missing |


### REZ Transmission Limit Constraint Summary

The table is in `Build limits!B133:I146`, its title is in `B131`, and its notes are in `B147:B150`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rez_transmission_limit_constraint_summary = parse_table_set(
    "Build limits",
    "REZ Transmission Limit Constraint Summary";
    title_range = "B131:B131",
    note_ranges = ["B147:B150"],
    table_range = "B133:I146",
    header_rows = 2,
)
show_table(build_limits_rez_transmission_limit_constraint_summary)
````

```@raw html
</details>
```

REZ Transmission Limit Constraint Summary: 12 rows × 8 columns [Build limits!B133:I146] (showing first 10 of 12 rows)

| Term | Description | Constraint ID | Transmission-limited total build — Summer Peak | Transmission-limited total build — Summer Typical | Transmission-limited total build — Winter Reference | Indicative transmission expansion cost (\$M/MW) | Indicative transmission expansion cost (\$M/MW) — Tranche 2 |
|:--|:--|:--|--:|--:|--:|--:|:--|
| V5 | Gippsland | SEVIC1 | 6000 | 6000 | 6000 | 0.1485 | missing |
| V7 | Gippsland Coast | missing | missing | missing | missing | missing | missing |
| TAS-VIC | Basslink and Marinuslink | missing | missing | missing | missing | missing | missing |
| Existing gen | Existing coal and gas in SE VIC (Note 1) | missing | missing | missing | missing | missing | missing |
| Q8 | Darling Downs | SWQLD1 | 5300 | 5300 | 5300 | 0.06 | 0.12 (apply from 6,160 MW) |
| 1.5 x NSW-QLD | NSW to Queensland Interconnector | missing | missing | missing | missing | missing | missing |
| -0.3 x CQ-SQ | CQ-SQ sub-regional flow | missing | missing | missing | missing | missing | missing |
| 0.6 x Existing gen | Existing coal and gas in Q8 (Note 2) | missing | missing | missing | missing | missing | missing |
| 1.5 x MM | Millmerran coal units | missing | missing | missing | missing | missing | missing |
| 0.5 x BPH | Borumba Pumped Hydro | missing | missing | missing | missing | missing | missing |


### REZ Secondary Transmission Limit Summary

The table is in `Build limits!B154:I179`, its title is in `B152`, and its notes are in `B180:B181`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_rez_secondary_transmission_limit_summary = parse_table_set(
    "Build limits",
    "REZ Secondary Transmission Limit Summary";
    title_range = "B152:B152",
    note_ranges = ["B180:B181"],
    table_range = "B154:I179",
    header_rows = 2,
)
show_table(build_limits_rez_secondary_transmission_limit_summary)
````

```@raw html
</details>
```

REZ Secondary Transmission Limit Summary: 22 rows × 7 columns [Build limits!B154:I179] (showing first 10 of 22 rows)

| Term | Description | Constraint ID | Transmission-limited total build — Summer Peak | Transmission-limited total build — Summer Typical | Transmission-limited total build — Winter Reference | Indicative transmission expansion cost (\$M/MW) |
|:--|:--|:--|--:|--:|--:|--:|
| Limondale SF | Existing BESS and solar generation in South West New South Wales area (Note 1) | SWNSW1 | 940 | 940 | 940 | 0.28 |
| Limondale 2 SF | missing | missing | missing | missing | missing | missing |
| Sunraysia SF | missing | missing | missing | missing | missing | missing |
| Coleambally SF | missing | missing | missing | missing | missing | missing |
| Finley SF | missing | missing | missing | missing | missing | missing |
| Darlington Pt SF | missing | missing | missing | missing | missing | missing |
| Hillston SF | missing | missing | missing | missing | missing | missing |
| Darlington Point BESS | missing | missing | missing | missing | missing | missing |
| Riverina BESS 1 & 2 | missing | missing | missing | missing | missing | missing |
| Elaine WF | Existing wind generation in Western Victoria East of Ballarat | V3-EAST | 600 | 600 | 800 | 0.27 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
