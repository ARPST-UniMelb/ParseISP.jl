```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/rez_augmentations_options.jl"
```

# 2024 ISP: REZ Augmentations Options

## What this is

The `REZ Augmentations Options` worksheet gives the network upgrades that AEMO considers for each renewable energy zone, with the capacity that each one adds, its expected cost, and its lead time.
The added capacity is the increase at times of high summer demand (`REZ Augmentations Options!B4`).
The expected cost is in real 2023 dollars, for the first year in [`REZ Costs forecast`](rez-costs-forecast.md), which also gives the cost in later years.

The `$M/MW` column divides the expected cost by the network capacity that the option adds, and not by the wind and solar capacity that the zone can hold, which [`Build limits`](build-limits.md) gives.
It leaves out the system strength cost in the last column, which AEMO's model adds where that column gives a number, such as \$0.137 million per MW for N1.
In seven rows, AEMO combines the option with another one:

- **Option 1 of Q2 and of Q5:** AEMO divides the cost by the capacity of Options 1 and 2 together, because Option 2 energises the second circuit of the line at no extra cost.
  Option 1 of Q2 costs \$651 million for 500 MW, or \$1.30 million per MW, and the column gives \$0.43 million per MW.
- **Options 1A, 2A, 2B, 3A, and 3B of SWV1:** the `$M/MW` column adds the \$64 million of SWV1 Option 1, which they require, to the expected cost.
  The expected cost column does not include it.

For Option 1 of T3, the `$M/MW` column uses the cost without Marinus Link, \$434 million.
With Marinus Link, the option costs \$201 million, or \$0.29 million per MW.
Two projects are listed under two IDs, so adding both rows counts one project twice: Option 1 of N11 and of N12, and Option 1 of S8 and Option 2 of NSA1.


## How it is read

### QLD

The table is in `REZ Augmentations Options!B11:M34`, its title is in `B10`, and its notes are in `B2:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_qld = parse_table_set(
    "REZ Augmentations Options",
    "QLD";
    title_range = "B10:B10",
    note_ranges = ["B2:B9"],
    table_range = "B11:M34",
)
show_table(rez_augmentations_options_qld)
````

```@raw html
</details>
```

QLD: 23 rows × 12 columns [REZ Augmentations Options!B11:M34] (showing first 10 of 23 rows)

| REZ / Constraint ID | REZ Name | Option | Description | Additional network capacity (MW) | Expected cost (\$ million) | Cost estimate source | Cost estimate class | \$M/MW | Easement Length (km) | Lead time | System strength connection costs (\$M/MW) |
|:--|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|:--|
| Q1 | Far North QLD | Option 1 | • Establish a new 275 kV substation north of Millstream. • Build a 275 kV double-circuit line from Chalumbin to Millstream. • Rebuild the double-circuit Chalumbin–Ross 275 kV line at a higher capacity (possibly timed with asset replacement). • Build additional Chalumbin-Ross 275 kV double-circuit tower but switch as a single-circuit line (energise second line as generation develops) | 1290 | 1836 | AEMO TCD | Class 5b | 1.4233 | 275 | Long | Included as connection cost |
| missing | missing | Option 2 | • Establish a new 275 kV substation in the Lakeland area • Build a double-circuit 275 kV line from Walkamin to the new substation near Lakeland. • Build a new 275 kV Chalumbin–Walkamin single-circuit line. • Rebuild the double-circuit Chalumbin–Ross 275 kV line at a higher capacity (possibly timed with asset replacement). • Build additional Chalumbin-Ross 275 kV double-circuit tower but switch as a single-circuit line (energise second line as generation develops) | 1290 | 2780 | AEMO TCD | Class 5b | 2.155 | 535 | Long | missing |
| Q2 | North Qld Clean Energy Hub | CopperString | CopperString 2032: •\tEstablish a new 500 kV substation south of Townsville (NQ 500 kV Substation) •\tInstall 2x500/275 kV, 1500 MVA transformers at NQ 500kV substation •\tEstablish a new NQ 275 kV substation •\tCut-in the Strathmore to Ross 275kV DCST and SCST lines to the NQ 275kV Substation. •\tEstablish a new 500 kV substation at Hughenden with associated switchgear and bays. •\tEstablish a new 500kV substation (mid-point between NQ 500 kV and Hughenden substations) with associated switchgear and bays. •\tA new 500 kV transmission line from south of Townsville to Hughenden •\tA new 330 kV transmission line from Hughenden to Cloncurry •\tA new 220 kV transmission line from Cloncurry to Mount Isa •\tUp to six new substation sites | 1,500 nominal 2,300 if NQ_x0002_CQ Option 2 is selected. | This project is considered to be anticipated and so is not included as an option here. The scope of the project is listed here for context only. | missing | missing | missing | missing | missing | missing |
| missing | missing | Option 1 | • Establish a 275 kV yard at Kidston substation near Forsayth. • Build a 275 kV double-circuit line from Kidston to Guybal Munjan Substation (energise only a single line until generation in the REZ develops). | 500 | 651 | AEMO TCD | Class 5b | 0.434 | 190 | Medium | Included as connection cost |
| missing | missing | Option 2 | • Energise the second circuit on the line established in Option 1. • Additional reactors if required. Pre-requisite: Q2 Option 1 | 1000 | 0 | AEMO TCD | Class 5b | 0 | N/A | Medium | missing |
| Q3 | Northern Qld | See NQ-CQ subregional augmentations | missing | missing | missing | missing | missing | missing | missing | missing | Included as connection cost |
| Q4 | Isaac | See NQ2 group constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | Included as connection cost |
| Q5 | Barcaldine | Option 1 | • Establish a 275 kV substation in the Barcaldine region • Build a 340 km 275 kV double-circuit line from Lilyvale to Barcaldine (energise only a single line until generation in the REZ develops). | 500 | 1068 | AEMO TCD | Class 5b | 0.7911 | 340 | Long | 0.137 |
| missing | missing | Option 2 | • Energise the second circuit on the  line established in Option 1. • Additional substation bays and reactors. Pre-requisite: Q5 Option 1 | 850 | 0 | AEMO TCD | Class 5b | 0 | N/A | Medium | missing |
| Q6 | Fitzroy | See CQ-GG subregional augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |


### NSW

The table is in `REZ Augmentations Options!B37:M66`, its title is in `B36`, and its notes are in `B2:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_nsw = parse_table_set(
    "REZ Augmentations Options",
    "NSW";
    title_range = "B36:B36",
    note_ranges = ["B2:B9"],
    table_range = "B37:M66",
)
show_table(rez_augmentations_options_nsw)
````

```@raw html
</details>
```

NSW: 29 rows × 12 columns [REZ Augmentations Options!B37:M66] (showing first 10 of 29 rows)

| REZ / Constraint ID | REZ Name | Option | Description | Additional network capacity (MW) | Expected cost (\$ million) | Estimate source | Cost estimate class | \$M/MW | Easement Length (km) | Lead time | System strength connection costs (\$M/MW) |
|:--|:--|:--|:--|--:|:--|:--|:--|--:|:--|:--|:--|
| N1 | North West NSW | Option 1 | • Two new 500 kV circuits from Orana REZ to locality of Gilgandra to locality of Boggabri to locality of Moree. • A new single 500 kV circuit from Orana REZ to Wollar. • New 500/330 kV substations in locality of Boggabri and Moree. • A new 500 kV switching station in locality of Gilgandra. • A new 330 kV single-circuit from Sapphire to locality of Moree. • A new 330 kV circuit from Tamworth to locality of Boggabri. • Line shunt reactors at both ends of Orana REZ-locality of Gilgandra, locality of Gilgandra-locality of Boggabri, locality of Boggabri-locality of Moree 500 kV circuits. | 1660 | 4684 | AEMO TCD | Class 5b | 2.8217 | 810 | Long | 0.137 |
| N2 | New England | Option 1 | •\tNew 330 kV Northern (Hub 10), Central South (Hub 1) and East (Hub 4) switching stations. •\tNew 500 kV built and initially 330 kV operated DCST line from Central (Hub 5) to Central South (Hub1) with Quad Orange conductor. •\tNew 500 kV built and initially 330 kV operated DCST line from Central (Hub 5) to Northern (Hub 10) with Quad Orange conductor. •\tNew 330 kV DCST line between Central (Hub 5) and East (Hub 4) with Twin Olive conductor. | 1000 | 370 | AEMO TCD | Class 5b | 0.37 | 60 | Medium | 0.137 |
| missing | missing | Option 2 | • New North switching station and cuts into Sapphire - Armidale and Dumaresq - Armidale line. • New 500 kV built and initially 330 kV operated double-circuit line from North switching station to Hub 5. • Augment Hub 5 with one additional 500/330 kV transformer. • New 500 kV double-circuit line, strung on one side between Hub 5 to Hub 1. • New 330 kV DCST line from Hub 8 to Hub 5. • New Hub 8 switching station. (Pre-requisite: CNSW-NNSW Option 3) | 1500 | 1004 | AEMO TCD | Class 5b | 0.6693 | 140 | Long | missing |
| missing | missing | Option 3 | • New Hub 9 switching station. • Establish a new Lower Creek 330/132 kV substation with 1 x 330/132 kV 375 MVA transformer. • Rebuild part of Line 965 as 330 kV double-circuit from Armidale to Lower Creek. • Relocate existing 132 kV 200 MVA phase shift transformer on Line 965 from Armidale to Lower Creek. • New 330 kV double-circuit from Lower Creek to Hub 9. • Cut-in of Line 965 at new Lower Creek substation | 900 | 647 | AEMO TCD | Class 5b | 0.7189 | 20 | Medium | missing |
| N3 | Central-West Orana | Central West Orana REZ transmission link | • New Merotherie 500/330 kV substation with 4 x 500/330/33 kV 1,500 MVA transformers. • New 330 kV Uarbry East, Uarbry West, Elong Elong switching stations. • New 500 kV Wollar switching station. • 2 x 500 kV double-circuit line from Wollar to Merotherie. • 330 kV double-circuit line from Merotherie to Uarbry East. • 330 kV double-circuit from Merotherie to Uarbry West. • 2 x 500 kV double-circuit and initially operated at 330 kV from Merotherie to Elong Elong. • 5 x  100 MVAr synchronous condensers at Elong Elong switching station. • 5 x  100 MVAr synchronous condensers at Merotherie substation. • Provision of switchbays for future generator connections. • An additional 330 kV single-circuit line from Bayswater to Liddell. • An additional 330 kV single-circuit line from Mt Piper to Wallerawang. • New 330 kV Uungula switching station and cut into Line 79 Wellington – Wollar • 1 x 330 kV DCST from Elong Elong to Uungula with Twin Olive conductor • 2 x 100 MVAr synchronous condensers at Uarbry West switching station • 3 x 100 MVAr synchronous condensers at Uarbry East switching station Note: Hunter Transmission Project is a pre-requisite for allowing network transfer greater than 3 GW. | 4500 | This project is considered to be anticipated and so is not included as an option here. The scope of the project is listed here for context so that the subsequent options can be understood. Option 1 includes expansions and augmentations to this project. | missing | missing | missing | missing | missing | Included as part of network build |
| missing | missing | Option 1 | • Expand Elong Elong substation with 3 x 500/330/33 kV 1,500MVA transformers • Operate 4 circuits between Elong Elong and Merotherie to 500 kV (Pre-requisite: CWO REZ transmission link project) Note: Hunter Transmission Project will be required to get up to 6 GW total network capacity as pre-requisite. Note: Hunter Transmission Project is a pre-requisite for allowing network transfer greater than 3 GW. Note:  3 x 1,500 MVA transformers provide for 3 GW at Elong Elong however REZ network capacity is limited to 6 GW | 1500 | 243 | AEMO TCD | Class 5b | 0.162 | N/A | Medium | missing |
| missing | missing | Option 2 | • New 330 kV Stubbo switching station and cuts into Wellington - Wollar • New 330 kV single-circuit line between Wollar and Stubbo • Expand Wollar substation with 330 kV busbar and 1 x 500/300/33 kV 1,500 MVA transformer | 500 | 330 | AEMO TCD | Class 5b | 0.66 | 55 | Medium | missing |
| missing | missing | Option 3 | • New 330 kV Burrendong switching station and cuts into Line Wellington - Mt Piper • New Uungula switching station and cuts into Wollar - Wellington • New 330 kV double-circuit line from Burrendong switching station to Uungula | 500 | 273 | AEMO TCD | Class 5b | 0.546 | 45 | Medium | missing |
| N4 | Broken Hill | Option 1 | • 500 kV double-circuit line from Bannaby – Broken Hill (>850 km). • Two mid-point switching stations and reactive plant. | 1750 | 5098 | AEMO TCD | Class 5b | 2.9131 | 849 | Long | 0.137 |
| missing | missing | Option 2 | 500 kV double-circuit HVDC line from Bannaby – Broken Hill (>850 km). • New HVDC converter stationss at Bannaby and Broken Hill | 1750 | 4576 | AEMO TCD | Class 5b | 2.6149 | 850 | Long | missing |


### SA

The table is in `REZ Augmentations Options!B69:M91`, its title is in `B68`, and its notes are in `B2:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_sa = parse_table_set(
    "REZ Augmentations Options",
    "SA";
    title_range = "B68:B68",
    note_ranges = ["B2:B9"],
    table_range = "B69:M91",
)
show_table(rez_augmentations_options_sa)
````

```@raw html
</details>
```

SA: 22 rows × 12 columns [REZ Augmentations Options!B69:M91] (showing first 10 of 22 rows)

| REZ / Constraint ID | REZ Name | Option | Description | Additional network capacity (MW) | Expected cost (\$ million) | Estimate source | Cost estimate class | \$M/MW | Easement Length (km) | Lead time | System strength connection costs (\$M/MW) |
|:--|:--|:--|:--|--:|--:|:--|:--|--:|:--|:--|:--|
| S1 | South East SA | See S1-TBMO transmission limit constraint augmentation and VIC-SESA and SESA-SA sub-regional augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| S2 | Riverland | Option 1 | (Post PEC) : • Co-ordinate new connections through turn in of Bundey – Buronga 330 kV No. 1 and No. 2 lines into a new substation at Riverland. | 700 | 100 | AEMO TCD | Class 5a | 0.1429 | N/A | Short | 0.137 |
| S3 | Mid-North SA | See MN1 group constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| S4 | Yorke Peninsula | Option 1 | • String first circuit of a 275 kV double-circuit line from Blythe West into new Yorke Peninsula substation. Pre-requisite: S3 Option 1 | 450 | 566 | AEMO TCD | Class 5b | 1.2578 | 162 | Medium | 0.137 |
| missing | missing | Option 2 | • String second circuit of a 275 kV double-circuit line from Blythe West into new Yorke Peninsula substation. • Cut in of Templers West into Bundey-Para 275 kV line. Pre-requisite: S3 Option 1, Option 1 | 450 | 156 | AEMO TCD | Class 5b | 0.3467 | 185 | Long | missing |
| S5 | Northern SA | See NSA1 group constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| S6 | Leigh Creek | Option 1 | • Build 275 kV double-circuit line from Davenport to new Leigh Creek substation. | 950 | 838 | AEMO TCD | Class 5b | 0.8821 | 235 | Short | 0.137 |
| S7 | Roxby Downs | Option 1 | • Build 275 kV double-circuit line from Davenport to new Roxby Downs substation. | 950 | 541 | AEMO TCD | Class 5b | 0.5695 | 139 | Short | Included as connection cost |
| S8 | Eastern Eyre Peninsula | Option 1 | • Operate the future Cultana Yadnarie 132 kV double-circuit line (built as part of the Eyre Peninsula Link RIT T) at 275 kV by establishing a 275 kV substation at Yadnarie. | 300 | 100 | ElectraNet | Class 5a | 0.3333 | N/A | Short | Included as connection cost |
| S9 | Western Eyre Peninsula | Option 1 | • 275 kV double-circuit line from Cultana/Corraberra Hill to a new Elliston substation. | 950 | 862 | AEMO TCD | Class 5b | 0.9074 | 254 | Long | 0.137 |


### TAS

The table is in `REZ Augmentations Options!B93:M102`, its title is in `B92`, and its notes are in `B2:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_tas = parse_table_set(
    "REZ Augmentations Options",
    "TAS";
    title_range = "B92:B92",
    note_ranges = ["B2:B9"],
    table_range = "B93:M102",
)
show_table(rez_augmentations_options_tas)
````

```@raw html
</details>
```

TAS: 9 rows × 12 columns [REZ Augmentations Options!B93:M102]

| REZ / Constraint ID | REZ Name | Option | Description | Additional network capacity (MW) | Expected cost (\$ million) | Estimate source | Cost estimate class | \$M/MW | Easement Length (km) | Lead time | System strength connection costs (\$M/MW) |
|:--|:--|:--|:--|--:|:--|:--|:--|--:|:--|:--|:--|
| T1 | North East Tasmania | Option 1 | • 220 kV double-circuit line between a new substation in George Town area, and a new substation in far north-east Tasmania. • 220 kV double-circuit line connecting the new George Town substation to the existing George Town substation. | 800 | 400 | AEMO TCD | Class 5b | 0.5 | 85 | Medium | Included as connection cost |
| missing | missing | missing | • Second 220 kV double-circuit line between the new substations in George Town and far north-east Tasmania, strung one side only. Prerequisite: T1 Option 1 | 800 | 269 | AEMO TCD | Class 5b | 0.3362 | 80 | Long | missing |
| T2 | North West Tasmania | Option 1 | • Build a new 220 kV switching station at Staverton and cut-in all Sheffield-Mersey Forth 220 kV lines at Staverton. • Build a new double-circuit Staverton-Hampshire Hills 220 kV line. • Build new Hampshire Hills wind collector station. | 800 | 304 | AEMO TCD | Class 4 | 0.38 | 59 (without Marinus Link) | Short | Included as connection cost |
| missing | missing | Option 2 | • Build new “Farrell 2” wind collector station on west coast Tasmania (nearby existing Farrell substation) and establish new double-circuit Farrell2-Hampshire Hills 220 kV line. Pre-requisite: TAS-VIC Option 2, T2 Option 1. | 500 | 258 | AEMO TCD | Class 5a | 0.516 | 65 | Long | missing |
| missing | missing | Option 3 | • Build double-circuit West Montagu-Hampshire 220 kV line. • Build a second 220 kV double-circuit line from Hampshire Hills to Burnie to Heybridge. Pre-requisite: TAS-VIC Option 2, T2 Option 1. | 800 | 534 | AEMO TCD | Class 5a | 0.6675 | 132 | Medium | missing |
| T3 | Central Highlands | Option 1 | • Build a Palmerston-Waddamana 220 kV double-circuit line. Prior to (without) MarinusLink: • If before Marinus Link 1, bring forward the rebuild of Palmerston-Sheffield 220 kV line as double-circuit and build 2 x power flow controllers on the 2 x 220 kV transmission lines from Palmerston-Sheffield. With MarinusLink: • If after Marinus Link 1, build 2 x power flow controllers on the 2 x 220 kV transmission lines from Palmerton-Sheffield. | 690 | 201 (with Marinus Link) 434 (without Marinus Link) | AEMO TCD | Class 5a | 0.629 | 0 (with Marinus Link) 0 (without Marinus Link) | Short | Included as connection cost |
| missing | missing | Option 2 | • Build a second Palmerston-Sheffield 220 kV double-circuit line. Pre-requisite: TAS-VIC Option 2, T3 Option 1. | 675 | 274 | AEMO TCD | Class 5a | 0.4059 | 79 | Long | missing |
| T4 | North Tasmania Coast | Option 1 | • Build a new Burnie-Heybridge-Sheffield 220 kV double-circuit line. Pre-requisites: TAS-VIC Option 2. | 1360 | 206 | AEMO TCD | Class 5a | 0.1515 | 53 | Long | Included as connection cost |
| missing | missing | Option 2 | • Build a new George Town-Sheffield 220 kV double-circuit line. • Build 2 x power flow controllers on the 2 x 220 kV double-circuit line between George Town-Hadspen. Pre-requisite: TAS-VIC Option 2. | 900 | 307 | AEMO TCD | Class 5a | 0.3411 | 68 | Long | Included as connection cost |


### VIC

The table is in `REZ Augmentations Options!B105:M126`, its title is in `B104`, and its notes are in `B2:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_vic = parse_table_set(
    "REZ Augmentations Options",
    "VIC";
    title_range = "B104:B104",
    note_ranges = ["B2:B9"],
    table_range = "B105:M126",
)
show_table(rez_augmentations_options_vic)
````

```@raw html
</details>
```

VIC: 21 rows × 12 columns [REZ Augmentations Options!B105:M126] (showing first 10 of 21 rows)

| REZ / Constraint ID | REZ Name | Option | Description | Additional network capacity (MW) | Expected cost (\$ million) | Estimate source | Cost estimate class | \$M/MW | Easement Length (km) | Lead time | System strength connection costs (\$M/MW) |
|:--|:--|:--|:--|--:|--:|:--|:--|--:|--:|:--|:--|
| V2 | Murray River | Option 1 | • New 220 kV double-circuit line between Red Cliffs – Wemen – Kerang. • Establish new substations close to Redcliff and Kerang. Pre-requisite: VNI West (Bulgana) | 800 | 912 | AEMO TCD | Class 5b | 1.14 | 275 | Long | Included as connection cost |
| V3 | Western Victoria | See V3-EAST secondary transmission limit constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| V4 | South West Victoria | See SWV1 group constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| V5 | Gippsland | See SEVIC1 transmission limit constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| V6 | Central North Vic | Option 1 | • New double-circuit 220 kV line from Shepparton to Dederang via Glenrowan. | 250 | 709 | AEMO TCD | Class 5b | 2.836 | 175 | Long | Included as connection cost |
| missing | missing | Option 2 | • New double-circuit 220 kV line from Near Shepparton – Near Bendigo – Near Kerang. | 500 | 1110 | AEMO TCD | Class 5b | 2.22 | 290 | Long | missing |
| missing | missing | Option 3 | • New double-circuit 500 kV line from Shepparton – Near Kerang. | 1500 | 1077 | AEMO TCD | Class 5b | 0.718 | 160 | Long | missing |
| V7 | Gippsland Coast | Option 1 | •\tNew 500 kV double-circuit line from Hazelwood to vicinity of Gippsland coast. •\tTwo 500/220 kV transformers. | 2000 | 684 | AEMO TCD | Class 5b | 0.342 | 16 | Long | Included as connection cost |
| missing | missing | Option 2 | •\tNew 500 kV double-circuit line from Hazelwood to vicinity of Gippsland coast. •\tTwo 500/220 kV transformers. Pre requisite: Option 1 | 6000 | 684 | AEMO TCD | Class 5b | 0.114 | 16 | Long | missing |
| V8 | Southern Ocean | See SWV1 group constraint augmentations | missing | missing | missing | missing | missing | missing | missing | missing | missing |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
