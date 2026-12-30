```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/rez_augmentations_options.jl"
```

# 2026 ISP: REZ augmentations options

## What this is

The `REZ augmentations options` worksheet gives the network upgrades that AEMO considers for each renewable energy zone, with the capacity that each one adds, its expected cost, and its lead time.
The added capacity is the increase at times of high summer demand (`REZ augmentations options!B4`).
The expected cost is that of Step Change in FY2025–26, in real 2025 dollars.
[`REZ cost forecasts`](rez-cost-forecasts.md) gives the cost in the other scenarios and years.
Eight options have a different cost there, and that page lists them.

The `$M/MW` column divides the expected cost by the network capacity that the option adds, and not by the wind and solar capacity that the zone can hold, which [`Build limits - REZs`](build-limits-rezs.md) gives.
Some rows are easy to misread:

- **A `$M/MW` of 0:** Option 2 of Q5 uses the line that Option 1 pays for, and Option 5 of SWQLD1 costs \$947 million but does not raise the limit.
- **Projects under two IDs:** Option 1 of N11 and N12, Option 2 of N5 and SWNSW2, Option 2a of N9b and HCC1, and Option 1 of WV1 and WV2 are four projects, so adding all eight rows counts each project twice.
- **DN2 and DN3:** this worksheet uses DN2 for Marulan and DN3 for Yass, but [`Renewable energy zones`](renewable-energy-zones.md) uses DN2 for Yass and DN3 for Marulan.
  Joining the two worksheets by ID gives each of these zones the project of the other.

[Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) describes the flow paths between subregions, whose upgrades are in [`Flow path augmentation options`](flow-path-augmentation-options.md).


## How it is read

### Queensland REZ augmentation options

The table is in `REZ augmentations options!B11:O37`, its title is in `B10:O10`, and its notes are in `B4:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_queensland_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "Queensland REZ augmentation options";
    title_range = "B10:O10",
    note_ranges = ["B4:B9"],
    table_range = "B11:O37",
)
show_table(rez_augmentations_options_queensland_rez_augmentation_options)
````

```@raw html
</details>
```

Queensland REZ augmentation options: 26 rows × 13 columns [REZ augmentations options!B11:O37] (showing first 10 of 26 rows)

| REZ / constraint ID | REZ name | Option | Augmentation description | Pre-requisite options | Additional network capacity (MW) | Additional import capacity (MW) | Expected cost (\$2025 million) | Cost estimate source | Cost estimate class | \$M/MW | Easement length (km) | Lead time |
|:--|:--|:--|:--|:--|--:|:--|:--|:--|:--|--:|:--|:--|
| Q1 | Far North QLD | Option 1 | • Establish a new 275 kV substation in the Lakeland area • Build a double-circuit 275 kV line from Walkamin to the new substation near Lakeland • Build a new 275 kV Chalumbin to Walkamin single-circuit line • Rebuild the double-circuit Chalumbin to Ross 275 kV line at a higher capacity (possibly timed with asset replacement) • Build additional Chalumbin to Ross 275 kV double-circuit tower but switch as a single-circuit line (energise second line as generation develops) | missing | 1290 | 1290 | 4166.8836 | AEMO TCD | Class 5b(±50%) | 3.2301 | 486 | Long: (7 years) |
| Q2 | Hughenden Hub | CopperString 2032 | The CopperString project consists of: • Establish a new 330 kV substation south of Townsville (NQ 330 kV Substation). • Install 2 x 330/275 kV, 1,500 MVA transformers at NQ 330 kV substation. • Establish a new NQ 275kV Substation. • Cut-in the Strathmore to Ross 275kV double-circuit line to the NQ 275kV substation. • Establish a new 330 kV substation at Hughenden with associated switchgear • Establish a new 330 kV substation (mid-point between NQ 330 kV and Hughenden substations) with associated switchgear and bays. • A new 330 kV transmission line from south of Townsville to Hughenden. • Associated static and dynamic reactive plant. Note: Queensland Investment Corporation (QIC) will deliver the Eastern Link of CopperString with major construction commencing by 2028 and commercial operations by 2032 (subject to approvals). QIC is beginning work to deliver the Western Link. In the immediate term, QIC will partner with the private sector to support local generation and storage solutions, enabling affordable and reliable energy for the North West Power System. | missing | 1400 | N/A | This project is considered to be anticipated and so is not included as an option here. The scope of the project is listed here for context only. | AEMO TCD (2024 ISP) | missing | missing | missing | missing |
| missing | missing | Option 1 | • Establish a 275 kV yard at Kidston substation near Forsayth • Build a 275 kV double-circuit line from Kidston to Guybal Munjan substation (energise only a single line until generation in the REZ develops, then energise the second line) | missing | 500 | N/A | 1093.8172 | AEMO TCD | Class 5b(±50%) | 2.1876 | 190 | Long: (10 years) |
| missing | missing | Option 2 | • Establish a 275 kV yard at Kidston substation near Forsayth • Build a 275 kV double-circuit line from Kidston to Guybal Munjan substation | Q2 Option 1 | 1000 | N/A | 1137.3255 | AEMO TCD | Class 5b(±50%) | 1.1373 | 190 | Long: (10 years) |
| Q3 | Northern Qld | See NQ1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |
| Q4 | Isaac | See CQ1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |
| Q5 | Barcaldine | Option 1 | • Establish a 275 kV substation in the Barcaldine region • Build a 340 km 275 kV double-circuit line from Lilyvale to Barcaldine (energise only a single line until generation in the REZ develops) | missing | 500 | N/A | 1649.1621 | AEMO TCD | Class 5b(±50%) | 3.2983 | 340 | Long: (7 years) |
| missing | missing | Option 2 | • Energise the second circuit on the line established in Option 1 • Additional substation bays and reactors if required | Q5 Option 1 | 850 | N/A | missing | AEMO TCD | Class 5b(±50%) | 0 | - | Medium: (6 years) |
| Q6 | Fitzroy | See CQ-GG and SQ-CQ flow path augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |
| Q7 | Wide Bay | See SQ1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |


### New South Wales REZ augmentation options

The table is in `REZ augmentations options!B40:O77`, its title is in `B39:O39`, and its notes are in `B4:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_new_south_wales_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "New South Wales REZ augmentation options";
    title_range = "B39:O39",
    note_ranges = ["B4:B9"],
    table_range = "B40:O77",
)
show_table(rez_augmentations_options_new_south_wales_rez_augmentation_options)
````

```@raw html
</details>
```

New South Wales REZ augmentation options: 37 rows × 13 columns [REZ augmentations options!B40:O77] (showing first 10 of 37 rows)

| REZ / constraint ID | REZ name | Option | Augmentation description | Pre-requisite options | Additional network capacity (MW) | Additional import capacity (MW) | Expected cost (\$2025 million) | Cost estimate source | Cost estimate class | \$M/MW | Easement length (km) | Lead time |
|:--|:--|:--|:--|:--|--:|:--|:--|:--|:--|--:|--:|:--|
| N1 | North West NSW | Option 1 | • Two new 500 kV circuits from Central-West Orana REZ to locality of Gilgandra to locality of Boggabri to locality of Moree. • A new single 500 kV circuit from Central-West Orana REZ to Wollar. • New 500/330 kV substations in locality of Boggabri and Moree. • A new 500 kV switching station in locality of Gilgandra. • A new 330 kV single-circuit from Sapphire to locality of Moree. • A new 330 kV circuit from Tamworth to locality of Boggabri. • Line shunt reactors at both ends of Central-West Orana REZ-locality of Gilgandra, locality of Gilgandra-locality of Boggabri, locality of Boggabri-locality of Moree 500 kV circuits. | Central West Orana REZ Network Infrastructure project | 1660 | 1660 | 5964.0457 | AEMO TCD | Class 5b(±50%) | 3.5928 | 796 | Long: (7 years) |
| N2 | New England | Option 2 | • New South 330kV (Hub 2) switching station • New 330 kV DCST line from South (Hub 2) switching station to Central South (Hub 1) with Twin Olive conductor | CNSW-NNSW Option 1 | 500 | N/A | 231.1651 | AEMO TCD | Class 5b(±50%) | 0.4623 | 30 | Long: (9 years) |
| missing | missing | Option 3 | • New Hub 9 switching station. • Establish a new Lower Creek 330/132 kV substation with 1 x 330/132 kV 375 MVA transformer. • Rebuild part of Line 965 as 330 kV double-circuit from Armidale to Lower Creek. • Relocate existing 132 kV 200 MVA phase shift transformer on Line 965 from Armidale to Lower Creek. • New 330 kV double-circuit from Lower Creek to Hub 9. • Cut-in of Line 965 at new Lower Creek substation | missing | 900 | N/A | 916.895 | AEMO TCD | Class 5b(±50%) | 1.0188 | 121 | Medium: (6 years) |
| N3 | Central-West Orana | Central West Orana REZ Network Infrastructure project | • New Merotherie 500/330 kV substation with 4 x 500/330/33 kV 1,500 MVA transformers. • New 330 kV Elong Elong switching stations. • New 500 kV Barigan Creek switching station. • 2 x 500 kV double-circuit lines from Barigan Creek to Merotherie with Quad Orange conductor. • 2 x 500 kV double-circuit lines and initially operated at 330 kV from Merotherie to Elong Elong with Quad Orange conductor. • 3 x 250 MVAr synchronous condensers at Elong Elong switching station. • 4 x 250 MVAr synchronous condensers at Merotherie substation. • Provision of switch bays for future generator connections (cost estimation is not required) • An additional 330 kV single-circuit line from Bayswater to Liddell. • An additional 330 kV single-circuit line from Mt Piper to Wallerawang. \*possible expansion to Uungula/Burrendong is subject to a separate and future project authorisation process | missing | 4500 | 2000 | This project is considered to be anticipated and so is not included as an option here. The scope of the project is listed here for context so that the subsequent options can be understood. Option 1 includes expansions and augmentations to this project. | missing | missing | missing | missing | missing |
| missing | missing | Option 1 | •  Construct Merotherie-B 500/330kV substation with 3 x 500/330/33kV 1500 MVA transformers (at least 2 km away from Merotherie substation – re-named as Merotherie-A). •  Terminate one of the existing 500 kV DCST transmission lines between Merotherie – Barigan Creek at Merotherie-B and Wollar 500 kV substations respectively •  Construct a DCST 500 kV transmission line between Merotherie-A and Merotherie-B 500 kV substations •  Expand Elong Elong as 500/330 KV substation with 3 x  500/330/33kV 1500MVA Txs, •  Operate Merotherie – Elong Elong transmission lines at 500kV •  Terminate one of the 500 kV DCST transmission line from Merotherie -  Elong-Elong at Merotherie-B | Central West Orana REZ Network Infrastructure project | 1500 | N/A | 855.1862 | AEMO TCD | Class 5b(±50%) | 0.5701 | 13 | Medium: (7 years) |
| missing | missing | Option 2 | • New Tooraweenah 500/330 kV Hub with 3 x 500/330/33 kV 1,500 MVA transformers • New 500 kV DCST line from Tooraweenah to Merotherie with Quad Orange conductor • Augment Merotherie 500 kV substation | N3 Option 1 | 2100 | N/A | 1151.6696 | AEMO TCD | Class 5b(±50%) | 0.5484 | 30 | Long: (8 years) |
| missing | missing | Option 3 | • New 330 kV Burrendong A and Burrendong B substations • New 500kV built and 330 kV operated double circuit lines from Elong Elong to Burrendong A Energy Hub • New 330 kV DCST line between Burrendong A and Burrendong B with Twin Olive conductor | N3 Option 1 | 1400 | N/A | 656.8585 | AEMO TCD | Class 5b(±50%) | 0.4692 | 121 | Long: (7 years) |
| N4 | Broken Hill | Option 1 | • New 330 kV Western NSW switching station with 4x diameters, and cut in to both the Buronga - SA (PEC) lines • New 330 kV Broken Hill REZ Energy Hub 1 switching station with 2x diameters • New 139 km 500 kV constructed 330 kV energised DCST transmission line from Western NSW switching station to Broken Hill REZ Energy Hub 1 switching station | Project EnergyConnect | 800 | N/A | 1296.2372 | AEMO TCD | Class 5b(±50%) | 1.6203 | 139 | Long: (7 years) |
| missing | missing | Option 2 | 500 kV double-circuit HVDC line from Bannaby – Broken Hill (>850 km). • New HVDC converter stationss at Bannaby and Broken Hill | missing | 1750 | N/A | 5621.1886 | AEMO TCD | Class 5b(±50%) | 3.2121 | 932 | Long: (9 years) |
| missing | missing | Option 3 | • New 500 kV Moulamein switching station with 4x diameters, and cut in to the Dinawan - VIC (VNI West) lines • Expansion of the Western NSW site to a 500/330 kV substation with 4x diameters of 500 kV, and 2x 1,500 MVA 500/330 kV transformers • Expansion of the Broken Hill REZ Energy Hub 1 to a 500/330 kV substation with 1x additional diameter of 330 kV,  3x 1,500 MVA 500/330 kV transformers, and a 3x diameter 500 kV switchyard • New 261 km 500 kV DCST transmission line from Moulamein 500 kV switching station to Western NSW 500/330 kV substation • Energisation of 139 km line developed under Option 1 to 500 kV operation | Project EnergyConnect, WNV-SNSW Option 1 - VNI West, N4 Option 1 | 1600 | N/A | 2670.2431 | AEMO TCD | Class 5b(±50%) | 1.6689 | 261 | Long: (9 years) |


### South Australia REZ augmentation options

The table is in `REZ augmentations options!B80:O96`, its title is in `B79:O79`, and its notes are in `B4:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_south_australia_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "South Australia REZ augmentation options";
    title_range = "B79:O79",
    note_ranges = ["B4:B9"],
    table_range = "B80:O96",
)
show_table(rez_augmentations_options_south_australia_rez_augmentation_options)
````

```@raw html
</details>
```

South Australia REZ augmentation options: 16 rows × 13 columns [REZ augmentations options!B80:O96] (showing first 10 of 16 rows)

| REZ / constraint ID | REZ name | Option | Augmentation description | Pre-requisite options | Additional network capacity (MW) | Additional import capacity (MW) | Expected cost (\$2025 million) | Cost estimate source | Cost estimate class | \$M/MW | Easement length (km) | Lead time |
|:--|:--|:--|:--|:--|--:|:--|--:|:--|:--|--:|--:|:--|
| S1 | South East SA | See WNV-SESA and SESA-CSA sub-regional augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |
| S2 | Riverland | Option 1 | • Co-ordinate new connections through turn in of Bundey – Buronga 330 kV No. 1 and No. 2 lines into a new substation at Riverland. • 2x 275/132 kV Tx at new Riverland substation | missing | 700 | N/A | 152.248 | AEMO TCD | Class 5b(±50%) | 0.2175 | 0 | Short: (4 years) |
| S3 | Mid-North SA | See MN1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |
| S4 | Yorke Peninsula | Option 1 | • String first circuit of a 275 kV double-circuit line from Blythe West into new Yorke Peninsula substation. | MN1 Option 1 | 450 | N/A | 646.4501 | AEMO TCD | Class 5b(±50%) | 1.4366 | 148 | Medium: (6 years) |
| missing | missing | Option 2 | • String second circuit of a 275 kV double-circuit line from Blythe West into new Yorke Peninsula substation. • 2x 275/132 kV Tx at new Yorke Peninsula substation • Cut in of Templers West into Bundey-Para 275 kV line. | MN1 Option 1, S4 Option 1 | 450 | N/A | 198.0095 | AEMO TCD | Class 5b(±50%) | 0.44 | 0 | Long: (7 years) |
| S5 | Northern SA | See NSA1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing |
| S6 | Roxby Downs | Option 1 | • Build 275 kV double-circuit line from Davenport to new Roxby Downs substation. • 2x 275/132 kV Tx at new Roxby Downs substation | missing | 950 | N/A | 1365.2311 | AEMO TCD | Class 5b(±50%) | 1.4371 | 254 | Short: (5 years) |
| S7 | Eastern Eyre Peninsula | Option 1 | • A new Yadnarie North substation with two new 275/132 kV transformers. • Operate the Cultana-Yadnarie 132 kV double-circuit line (built as part of the Eyre Peninsula Link RIT-T [footnote]) at 275 kV. • Reconnect 132 kV connections to 275 kV at both Yadnarie North and Cultana. | missing | 300 | 300 | 179 | ElectraNet | Class 4(-30% to +50%) | 0.5967 | 0 | Short: (4 years) |
| S8 | Western Eyre Peninsula | Option 1 | • 275 kV double-circuit line from Cultana East to a new Elliston substation. • 2x 275/132 kV Tx at new Elliston substation | missing | 950 | N/A | 1474.1991 | AEMO TCD | Class 5b(±50%) | 1.5518 | 285 | Long: (7 years) |
| missing | missing | Option 2 | • 275 kV single-circuit line from Yadnarie to a new Elliston substation. • 2x 275/132 kV Tx at new Elliston substation | S7 Option 1 | 500 | N/A | 683.7624 | AEMO TCD | Class 5b(±50%) | 1.3675 | 160 | Long: (7 years) |


### Tasmania REZ augmentation options

The table is in `REZ augmentations options!B99:O110`, its title is in `B98:O98`, and its notes are in `B4:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_tasmania_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "Tasmania REZ augmentation options";
    title_range = "B98:O98",
    note_ranges = ["B4:B9"],
    table_range = "B99:O110",
)
show_table(rez_augmentations_options_tasmania_rez_augmentation_options)
````

```@raw html
</details>
```

Tasmania REZ augmentation options: 11 rows × 13 columns [REZ augmentations options!B99:O110] (showing first 10 of 11 rows)

| REZ / constraint ID | REZ name | Option | Augmentation description | Pre-requisite options | Additional network capacity (MW) | Additional import capacity (MW) | Expected cost (\$2025 million) | Cost estimate source | Cost estimate class | \$M/MW | Easement length (km) | Lead time |
|:--|:--|:--|:--|:--|--:|:--|--:|:--|:--|--:|--:|:--|
| T1 | North East Tasmania | Option 1 | •  Build new substation at Long Reach, cutting into transmission lines from George Town to Sheffield and Hadspen substations • Build new Far North East wind collector station • 220 kV double-circuit line between new Long Reach substation and new substation in far north-east Tasmania. | missing | 800 | N/A | 820.9029 | AEMO TCD | Class 5b(±50%) | 1.0261 | 117 | Long: (8 years) |
| missing | missing | Option 2 | • Second 220 kV double-circuit line between the new substations in Long Reach and far north-east Tasmania, strung one side only. Prerequisite: T1 Option 1 | T1 Option 1 | 800 | N/A | 615.1283 | AEMO TCD | Class 5b(±50%) | 0.7689 | 112 | Long: (8 years) |
| T2 | North West Tasmania | Option 1 | • Build a new double-circuit 220 kV Burnie-Hamsphire Hills 220 kV line • Build a new Hampshire Hills wind collector station. | TAS-SEV Option 1 | 800 | N/A | 245.4103 | AEMO TCD | Class 5b(±50%) | 0.3068 | 30 | Short: (4 years) |
| missing | missing | Option 1A | • Build a new Hampshire Hills wind collector station. | TAS-SEV Option 1, TAS-SEV Option 2 | 800 | N/A | 40 | AEMO TCD | Class 5b(±50%) | 0.05 | 0 | Long: (8 years) |
| missing | missing | Option 2 | • Build new “Farrell 2” wind collector station on west coast Tasmania (nearby existing Farrell substation) • Build new double-circuit Farrell2-Hampshire Hills 220 kV line. • Build a second 220 kV double-circuit line from Hampshire Hills to Burnie to Heybridge. | TAS-SEV Option 2, T2 Option 1 | 800 | N/A | 825.0468 | AEMO TCD | Class 5b(±50%) | 1.0313 | 95 | Long: (8 years) |
| missing | missing | Option 3 | • Build double-circuit West Montagu-Hampshire 220 kV line. • Build a second 220 kV double-circuit line from Hampshire Hills to Burnie to Heybridge. | TAS-SEV Option 2, T2 Option 1 | 800 | N/A | 1009.5757 | AEMO TCD | Class 5b(±50%) | 1.262 | 132 | Long: (8 years) |
| T3 | Central Highlands | Option 1 | (ISP Candidate Option) • Build a Palmerston-Waddamana 220 kV double-circuit line. | TAS-SEV Option 1 | 555 | 555 | 621 | TasNetworks | Class 4(-30% to +50%) | 1.1189 | 60 | Medium: (6 years) |
| missing | missing | Option 1A | - Convert Waddamana-Palmerston 110 kV line to 220 kV operation (line did previously operate at 220 kV) - Re-string with HTLS conductor - Re-build 3 km 220 kV transmission line with High Temperature and Low Sag conductor. - Install 220/110 kV transformer at Waddamana Substation | TAS-SEV Option 1 | 555 | 555 | 224 | TasNetworks | Class 4(-30% to +50%) | 0.4036 | 0 | Short: (4 years) |
| missing | missing | Option 2 | - Re-build Palmerston-Hadspen-George Town 220 kV transmission line | T3 Option 1 or T3 Option 1A | 690 | 690 | 523.8848 | AEMO TCD | Class 5b(±50%) | 0.7593 | 84 | Long: (8 years) |
| T4 | North Tasmania Coast | Option 1 | •Build a second Burnie-Heybridge -Sheffield 220 kV double-circuit line | TAS-SEV Option 2 | 1360 | N/A | 381.5348 | AEMO TCD | Class 5b(±50%) | 0.2805 | 51 | Long: (8 years) |


### Victoria REZ augmentation options

The table is in `REZ augmentations options!B113:O137`, its title is in `B112:O112`, and its notes are in `B4:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
rez_augmentations_options_victoria_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "Victoria REZ augmentation options";
    title_range = "B112:O112",
    note_ranges = ["B4:B9"],
    table_range = "B113:O137",
)
show_table(rez_augmentations_options_victoria_rez_augmentation_options)
````

```@raw html
</details>
```

Victoria REZ augmentation options: 24 rows × 14 columns [REZ augmentations options!B113:O137] (showing first 10 of 24 rows)

| REZ / constraint ID | REZ name | Option | Augmentation description | Pre-requisite options | Additional network capacity (MW) | Additional import capacity (MW) | Expected cost (\$2025 million) | Cost estimate source | Cost estimate class | \$M/MW | Easement length (km) | Lead time | Notes |
|:--|:--|:--|:--|:--|--:|:--|--:|:--|:--|--:|:--|:--|:--|
| V1 | North West VIC | Refer to NW1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing | missing |
| V3 | Western Victoria | Refer to WV1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing | missing |
| V4 | Western Victoria | Refer to WV1 group constraint augmentations | missing | missing | missing | N/A | missing | missing | missing | missing | missing | missing | missing |
| WV1 | Group Constraint - South West Victoria | Option 1 | Rebuild existing single circuit to high-capacity 220 kV double circuit from Murra Warra to Horsham to Ballarat. | WNV-SNSW Option 1 - VNI West, Western Renewables Link | 600 | N/A | 1350 | VicGrid | Class 5(-50% to +100%) | 2.25 | 211 | Long: (9 years) | missing |
| WV2 | Group constraint for generation around V3 post WRL (pre VNI West) | Option1 | Rebuild existing single circuit to high-capacity 220 kV double circuit from Murra Warra to Horsham to Ballarat. | WNV-SNSW Option 1 - VNI West, Western Renewables Link | 600 | N/A | 1350 | VicGrid | Class 5(-50% to +100%) | 2.25 | 211 | Long: (9 years) | missing |
| V5 | South West VIC | Refer to SWV1 group constraint augmentations | Refer to SWV1 group constraint augmentations | missing | missing | N/A | missing | missing | missing | missing | missing | missing | missing |
| V6 | Gippsland Onshore | Refer to SEV-MEL flow path options | Refer to SEV-MEL flow path options | missing | missing | N/A | missing | missing | missing | missing | missing | missing | AEMO is aware that some distribution networks have progressed RIT-Ds in sub-transmission networks to enable the connection of new generation, which may not be captured in the ISP due to model tractability and complexity. Connection Enablement: Morwell South area - <https://www.ausnetservices.com.au/-/media/project/ausnet/corporate-website/files/about/regulatory-investment-test/2025/ce-mwts-south_fpar.pdf?rev=4de75e3c9f874ec3b3a7a2124ded0918&hash=C36AE9AC87C006EF8629C3FBAE734713> Connection Enablement: Morwell East area - <https://www.aer.gov.au/system/files/2025-02/ASD%20-%20AusNet%20-%20MWTS-TGN%20FPAR%20-%20310125%20-%20PUBLIC.pdf> Morwell East Stage 2 - <https://www.aer.gov.au/system/files/2025-02/ASD%20-%20AusNet%20-%20MWTS%20East%20Stage%202%20Business%20case%20-%20310125%20-%20PUBLIC.pdf> |
| V7 | Central North VIC | Option 1 | Rebuild existing single circuit to high-capacity 220 kV double circuit from Shepparton to Dederang via Glenrowan. | missing | 250 | 250 | 990 | VicGrid | Class 5(-50% to +100%) | 3.96 | 155 | Long: (8 years) | missing |
| missing | missing | Option 2 | Rebuild existing single circuit to high-capacity 220 kV double circuit from Shepparton – Near Bendigo. | missing | 500 | N/A | 790 | VicGrid | Class 5(-50% to +100%) | 1.58 | 133 | Long: (8 years) | missing |
| V8 | Gippsland Offshore | Option 1 | 500 kV double circuit radial line from Loy Yang to Giffard. | missing | 2000 | N/A | 1500 | VicGrid | Class 5(-50% to +100%) | 0.75 | 55 | Short: (5 years) | As advised by VicGrid, AEMO has used the upper bound of the range from the Draft ENOR for the purposes of use in the ISP modelling. VicGrid is undertaking further assessment of this project and will publish the updated costs later this year. |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
