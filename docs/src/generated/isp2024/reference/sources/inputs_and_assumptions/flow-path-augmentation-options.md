```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/flow_path_augmentation_options.jl"
```

# 2024 ISP: Flow Path Augmentation options

## What this is

The `Flow Path Augmentation options` worksheet gives the projects that can raise the transfer limits between subregions, with their cost and lead time.
Each increase adds to the limits in [Network Capability](network-capability.md) (`Flow Path Augmentation options!B5`).
The costs are in millions of real 2023 dollars, and AEMO assumes an operation and maintenance cost of 1% of the capital cost (`Flow Path Augmentation options!B102`).
Most costs have class 5b, and can be 50% too low or too high (`Flow Path Augmentation options!B99`).
The lead times start at the final 2024 ISP: short is 3 to 5 years, medium is 6 to 7 years, and long is more than 7 years (`Flow Path Augmentation options!B100`).


## How it is read

### Central Queensland (CQ) to North Queensland (NQ)

The table is in `Flow Path Augmentation options!B11:O14`, and its title is in `B10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_01 = parse_table_set(
    "Flow Path Augmentation options",
    "Central Queensland (CQ) to North Queensland (NQ)";
    title_range = "B10:B10",
    note_ranges = String[],
    table_range = "B11:O14",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_01)
````

```@raw html
</details>
```

Central Queensland (CQ) to North Queensland (NQ): 2 rows × 14 columns [Flow Path Augmentation options!B11:O14]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|
| CQ-NQ | Existing CQ-NQ path | To accommodate more renewable generation in REZ Q1, Q2 and Q3 | CQ-NQ Option 1 | •\tConstruct an additional 275 kV double-circuit line from Ross to Strathmore to Nebo, initially switching one side only. | CQ to NQ | 1100 | 1100 | 1239 | AEMO (TCD) | Class 5b | 350 | Medium | Q3: 1,100 |
| missing | missing | missing | CQ-NQ Option 2 | •\tEstablish 500 kV substations at locality of northern part of CQ. •\tSubstation works at Townsville 500kV (established as part of CopperString project) •\t2 x 1,500 MVA 500 / 275 kV transformers at northern CQ substation •\tEstablish a 500 kV double-circuit steel tower (DCST) line from CQ to northern CQ substations. •\tEstablish a 500 kV DCST line from northern CQ to NQ substations. •\tSpecial protection scheme for transfer limit increase(similar to Virtual transmission line). Cost of this Network Service Agreement (NSA) excluded. Prerequisite: CQ-SQ Option 5 (QEJP) | missing | 3000 | 3000 | 4184 | AEMO (TCD) | Class 5b | 750 | Long | Q3: 3,000 Q2: 800 NQ2: 3,000 |


### Central Queensland (CQ) to Gladstone Grid (GG)

The table is in `Flow Path Augmentation options!B18:O20`, and its title is in `B17`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_02 = parse_table_set(
    "Flow Path Augmentation options",
    "Central Queensland (CQ) to Gladstone Grid (GG)";
    title_range = "B17:B17",
    note_ranges = String[],
    table_range = "B18:O20",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_02)
````

```@raw html
</details>
```

Central Queensland (CQ) to Gladstone Grid (GG): 1 rows × 14 columns [Flow Path Augmentation options!B18:O20]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|
| CQ-GG | Existing CQ-GG path | Increase thermal capability of transmission lines to supply Boyne Island load and load supplied from Calliope River, Gladstone and Larcom Creek substations following retirement of generators in Gladstone and increased generation from North Queensland. | CQ-GG Option 1 | •\tNew 275 kV high-capacity double-circuit line between Calvale and Calliope River. •\tRebuild Calliope River to Larcom Creek 275 kV high-capacity double-circuit line. •\tRebuild Larcom Creek to Bouldercombe 275 kV high-capacity double-circuit line. •\tA new (third) 275/132 kV transformer at Calliope River. | CQ to GG | 2600 | 500 | 1300 | Powerlink | Class 5b | 0 | 2030-31 (See note 10) | - |


### Southern Queensland (SQ) to Central Queensland (CQ)

The table is in `Flow Path Augmentation options!B23:O29`, and its title is in `B22`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_03 = parse_table_set(
    "Flow Path Augmentation options",
    "Southern Queensland (SQ) to Central Queensland (CQ)";
    title_range = "B22:B22",
    note_ranges = String[],
    table_range = "B23:O29",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_03)
````

```@raw html
</details>
```

Southern Queensland (SQ) to Central Queensland (CQ): 5 rows × 14 columns [Flow Path Augmentation options!B23:O29]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting & generation capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|:--|:--|:--|--:|:--|:--|
| SQ-CQ | West of the existing SQ-CQ path | Increase voltage and transient capability of the SQ-CQ corridor for an outage of Calvale-Halys 275 kV circuit. | SQ-CQ Option 1 | •\tA new 275 kV double-circuit line between Calvale and Wandoan South. •\t275 kV line shunt reactors at both ends of Calvale – Wandoan South 275 kV circuits. | SQ to CQ | 900 | 900 | 820 | AEMO (TCD) | Class 5b | 250 | December 2028 (5 years from project approval) | Q6: 900 |
| missing | Existing SQ-CQ path | missing | SQ-CQ Option 2 | •\tMid-point switching substation on the existing Calvale–Halys 275 kV double-circuit line. | missing | 0 | 300 | 77 | AEMO (TCD) | Class 5b | 0 | Short | - |
| missing | missing | missing | SQ-CQ Option 3 | •\tNon-network option – a Virtual Transmission Line option with a 300 MW energy storage system north of Calvale and south of Halys. | missing | 300 | 300 | Non-network option costs to be provided by interested parties | missing | missing | missing | missing | Q6: 300 |
| missing | West of the existing SQ-CQ path | missing | SQ-CQ Option 4 | • A 1,500 MW HVDC bi-pole overhead transmission line from Calvale to South West Queensland. • A new 1,500 HVDC bipole converter station in locality of Calvale. • A new 1,500 HVDC bipole converter station in South West Queensland. • AC network connection between HVDC converter station and 275 kV substation in Calvale. • AC network connection between HVDC converter station and 275 kV AC network in South West Queensland. | missing | 1500 | 1500 | 1853 | AEMO (TCD) | Class 5b | 250 | Long | Q6: 1,500 |
| missing | East of existing SQ-CQ path | missing | SQ-CQ Option 5 | • Establish 500 kV Halys substation (with 3x500/275 kV 1,500 MVA transformers). • Establish 500 kV substations west of Gladstone (CQ 500kV substation) and Woolooga West (each with 2x500/275 kV 1,500 MVA transformers). • Establish CQ 275 kV substation. • Install dynamic reactive support at CQ substation. • Establish a 500 kV double-circuit line between Halys and Woolooga West substations. • Establish a 500 kV double-circuit line between Woolooga West to CQ substations. • Establish a 275 kV double-circuit line from Woolooga West to existing Woolooga Substation. • Cut the Calliope River to Calvale circuits into the CQ 275kV substation. • Cut the Bouldercombe to Larcom Creek circuits into the CQ 275 kV substation. • Install 2x 275 kV power flow control at existing Woolooga substation on existing 275 kV eastern corridor to South Pine • Special protection scheme for transfer limit increase (similar to Virtual transmission line). Cost of this NSA excluded. Prerequisite: CQ-GG Option 1 (GGR) | missing | 3150 | 3150 | 3287 | AEMO (TCD) | Class 5b | 492 | Jun-31 (See note 10) | Q1-Q6 path: 3,000 (should there be no transmission constraints further north) Access to Borumba pumped hydro generation and storage of 1,998 MW |


### Northern NSW (NNSW) to Southern Queensland (SQ)

The table is in `Flow Path Augmentation options!B32:O38`, and its title is in `B31`.

Where a cost has two parts, the cost of the option is the sum of its NSW works and QLD works.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_04 = parse_table_set(
    "Flow Path Augmentation options",
    "Northern NSW (NNSW) to Southern Queensland (SQ)";
    title_range = "B31:B31",
    note_ranges = String[],
    table_range = "B32:O38",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_04)
````

```@raw html
</details>
```

Northern NSW (NNSW) to Southern Queensland (SQ): 5 rows × 14 columns [Flow Path Augmentation options!B32:O38]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|:--|:--|:--|--:|:--|:--|
| NNSW-SQ | Near Queensland-New South Wales Interconnector (QNI) path | Increase thermal capacity and, voltage and transient stability limits of 330 kV and 275 kV lines between Armidale and Braemar. | NNSW–SQ Option 1 | Option 1: • A new 330 kV single-circuit line from locality of New England Hub 5 to Dumaresq to Bulli Creek to Braemar. • A new 330/275 kV transformer at Braemar. • 330 kV Line shunt reactor at New England Hub 5, Dumaresq, Bulli Creek, and Braemar for the New England Hub 5 – Dumaresq - Bulli Creek - Braemar 330 kV circuits. (Pre-requisite: Cut-in both Tamworth-Armidale 330 kV lines to a new substation in locality of New England Hub 5). | NNSW to SQ | 730 | 900 | 930 (NSW works) 964 (QLD works) | Powerlink & Transgrid preparatory activity | Class 5 | 460.5 | Medium | - |
| missing | missing | missing | NNSW–SQ Option 2 | • A new 330 kV double-circuit line from locality of New England Hub 5 to Dumaresq to Bulli Creek to Braemar. • A new 330/275 kV transformer at Braemar. • 330 kV Line shunt reactors at New England Hub 5, Dumaresq, Bulli Creek, and Braemar, for the 330 kV lines between New England Hub 5 and Braemar (via Dumaresq and Bulli Creek). (Pre-requisite: Cut-in both Tamworth-Armidale 330 kV lines to a new substation in locality of New England Hub 5). | missing | 1260 | 1700 | 1,210 (NSW works) 1,309 (QLD works) | Powerlink & Transgrid preparatory activity | Class 5 | 460.5 | Medium | - |
| missing | missing | missing | NNSW–SQ Option 3 | •\tA Virtual Transmission Line option with a  200 MW energy storage system south of Armidale and north of Braemar. | missing | 200 | 200 | Non-network option costs to be provided by interested parties | missing | missing | missing | missing | - |
| missing | West of Queensland-New South Wales Interconnector (QNI) path | missing | NNSW–SQ Option 4 | •\tA 2,000 MW HVDC bi-pole overhead transmission between a new substation in North West New South Wales (NWNSW) REZ and Halys. •\tA new 2,000 HVDC bipole converter station in North West New South Wales •\tA new 2,000 HVDC bipole converter station in locality of Halys. •\tAC network connection between HVDC converter station and 275 kV substation in Halys. •\tAC network connection between HVDC converter station and ac network in in NWNSW REZ. •\tA new 330 kV line between NWNSW REZ and Tamworth. | missing | 1800 | 2000 | 4279 | AEMO (TCD) | Class 5b | 765 | Long | - |
| missing | missing | missing | NNSW–SQ Option 5 | • Establish a new substation in NNSW and to New England REZ Hub 5. • A new 500/275 kV transformer at Halys substation • A new 1x500 kV double-circuit line between Halys and new Dumaresq 500kV substation  in NNSW. • A new 1x500 kV double-circuit line between Dumaresq and New England REZ Hub 5). • 2x 500/330 kV transformers connecting to 330kV Dumaresq Pre-requisite: CQ-SQ Option 5 (QEJP), CNSW-NNSW Option 1. | missing | 3000 | 2250 | 2,600 (NSW works) 2,659 (QLD works) | Powerlink & Transgrid preparatory activity | Class 5 | 616 | Long | SWQLD1 : 700 |


### Central NSW to Northern NSW

The table is in `Flow Path Augmentation options!B41:O47`, and its title is in `B40`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_05 = parse_table_set(
    "Flow Path Augmentation options",
    "Central NSW to Northern NSW";
    title_range = "B40:B40",
    note_ranges = String[],
    table_range = "B41:O47",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_05)
````

```@raw html
</details>
```

Central NSW to Northern NSW: 5 rows × 14 columns [Flow Path Augmentation options!B41:O47]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|
| CNSW-NNSW | Near the existing CNSW-NNSW corridor | Increase thermal capacity and, voltage and transient stability limits of 330 kV lines between Liddell and Armidale. Provide access to Renewable generation in N1 and N2 REZ. | CNSW-NNSW Option 1 (Note 12) | •\tNew Central (Hub 5) 500/330 kV substation with 3 x 500/330/33 kV 1,500 MVA transformers cut into existing line between Tamworth and Armidale. •\tNew 500 kV DCST line between Central (Hub 5) and Bayswater with Quad Orange conductor. •\t4 x 500 kV 150 MVAr line shunt reactors (in total) are required for 500kV DCST line between Central Hub 5 and Bayswater. •\tNew 4 x 330 kV 340 MVA phase shifting transformers at Central (Hub 5). | CNSW to NNSW | 3000 | 3000 | 1834 | AEMO (TCD) | Class 5b | 225 | Sep-28 (See note 10) | N2: 2,000 |
| missing | missing | missing | CNSW-NNSW Option 2 (Note 12) | •\tExpand Northern (Hub 10) switching station to 500/330kV substation with 3 x 500/330/33kV 1,500 MVA transformers and cut into the existing 330 kV lines between Armidale to Sapphire/Dumaresq •\tExpand Central South (Hub 1) switching station to 500/330 kV substation with 3 x 500/330/33 kV 1,500 MVA transformers. •\tNew 500 kV DCST from Central South (Hub 1) to Bayswater with Quad Orange conductor •\tOperate line between Central Hub 5 and Central South Hub 1 from 330 kV to 500 kV. •\tOperate line between Central Hub 5 and Northern Hub 10 from 330 kV to 500 kV. •\t4 x 500 kV 150 MVAr line shunt reactors (in total) are required for 500 kV double-circuit line between Central South (Hub 1) and Bayswater. | missing | 3000 | 3000 | 1493 | AEMO (TCD) | Class 5b | 217 | Long | N2: 3,000 |
| missing | missing | missing | CNSW-NNSW Option 3 | •\tNew Central South (Hub 1) 500/330 kV substation in New England with 3 x 500/330/33 kV 1,500 MVA transformers. •\tNew 330 kV Central (Hub5) switching station in New England and cut into the existing lines between Tamworth and Armidale. •\tNew 500 kV built and initially 330 kV operated double-circuit line from Hub 5 to Hub 1 •\tNew 500 kV double-circuit line between Hub 1 and Bayswater with Quad Orange conductor. •\t4 x 500 kV 150 MVAr line shunt reactors (in total) are required for 500 kV double-circuit line between Hub 1 and Bayswater. •\tRebuild portion of Line 86 from Hub 5 to Tamworth as 330 kV double-circuit line. •\tRebuild Line 88 Tamworth - Muswellbrook and Line 83 Liddell - Muswellbrook as 330 kV double-circuit line. •\tAugment Hub 5, Tamworth, Muswellbrook and Liddell to accommodate additional lines. | missing | 3600 | 3600 | 2452 | AEMO (TCD) | Class 5b | 225 | Long | N1+N2: 3,600 |
| missing | missing | missing | CNSW-NNSW Option 4 | •\t2,000 MW bi-pole HVDC transmission system between locality Bayswater and locality of Hub 5. •\tA new 330 kV double-circuit line from a new substation in locality of Hub 5 to Armidale. •\tReconnect both Tamworth-Armidale 330 kV lines from Armidale to a new substation in locality of Hub 5. | missing | 1750 | 2000 | 2544 | AEMO (TCD) | Class 5b | 280 | Long | N2: 2,000 |
| missing | West of the existing CNSW-NNSW corridor | missing | CNSW-NNSW Option 5 | •\tA 2,000 MW bi-pole HVDC transmission system between locality of Wollar and locality of Boggabri. •\tA new 330 kV AC line between locality of Boggabri and Tamworth. | missing | 1750 | 2000 | 2796 | AEMO (TCD) | Class 5b | 350 | Long | N1: 2,000 |


### Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW)

The table is in `Flow Path Augmentation options!B50:O62`, and its title is in `B49`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_06 = parse_table_set(
    "Flow Path Augmentation options",
    "Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW)";
    title_range = "B49:B49",
    note_ranges = String[],
    table_range = "B50:O62",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_06)
````

```@raw html
</details>
```

Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW): 11 rows × 14 columns [Flow Path Augmentation options!B50:O62] (showing first 10 of 11 rows)

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|--:|:--|:--|
| CNSW-SNW | Northern side of Sydney | Retirement of coal-powered generation in New South Wales. | CNSW-SNW Option 1 | Sydney Ring Northern 500 kV loop or the Hunter Transmission Project (HTP): • New switching stations near the existing Bayswater and Eraring substations. • A new 500 kV double-circuit line between near Eraring substation and near Bayswater substation. • 500 kV connections between Bayswater and near Bayswater substations, and between Eraring and near Eraring substations. • Two 500/330 kV 1,500 MVA transformers at near Eraring substation. •Line reactors on 500 kV transmission lines between near Eraring and near Bayswater (See Note 11). Note: when Central West Orana REZ exceeds 3 gigawatts (GW), this option should be considered to transfer this additional generation to SNW. | CNSW to SNW | 5,000 (This capacity increase for accommodation of additional new generation from North of Bayswater and 2/3 generation from Central West NSW) | NA | 1099 | AEMO (TCD) (Note 6) | Class 5b | 110 | Dec-28 (See note 10) | N10: 2,000 |
| missing | Southern side of Sydney | missing | CNSW-SNW Option 2 | SNW Southern Loop: •\tEstablish a new substation in the locality of South Creek with 2 x 500/330/33 kV, 1500 MVA transformers. •\tConnect the new substation in the locality of South Creek into Eraring – Kemps Creek 500 kV lines  and Bayswater – Sydney West and Regentville – Sydney West 330 kV lines. •\tA new 500 kV double-circuit lines from Bannaby to the new substation in the locality of South Creek. •\tRebuild the section of existing Bannaby – Sydney West 330 kV line from locality of South Creek to Sydney West to double-circuit line. •\tAugment the existing Bannaby and Sydney West substations. •\tLine reactors on 500 kV transmission lines between Bannaby and locality of South Creek. | missing | 4,500 (This capacity increase for accommodation of additional new generation from South of Bannaby and 1/3 generation from Central West NSW | NA | 1550 | Transgrid | Class 5b | 114 | Medium | N11: 2,000 |
| missing | missing | missing | CNSW-SNW Option 2b | A new 330 kV double-circuit line from Bannaby to near Greendale Rd, adjacent to existing Line 39. • New underground to overhead transition stations at near Greendale Rd and Luddenham Rd. • New 330 kV underground cables connecting Greendale Rd and Luddenham Rd transition stations. • A new 330 kV double-circuit line from near Luddenham Rd to Sydney West substation, adjacent to existing Line 39. • Augment the existing Bannaby and Sydney West substations. | missing | 1,200 (This capacity increase is for accommodation of additional new generation from south of Bannaby) | NA | 893 | AEMO (TCD) | Class 5b | 114 | Medium | missing |
| missing | missing | missing | CNSW-SNW Option 2d | Greater Western Sydney switching station and modular power flow controllers in the Greater Western Sydney region. • New 330kV switching station in the Greater Western Sydney region. • Rearrangement of existing 330kV lines 39, 76, and 77 into the new switching station. • New modular power flow controllers at the new switching station. | missing | 0 (This option improves power flow sharing between the northern and southern segments of the CNSW-SNW flow paths. This allows more generation to be transferred to Sydney from SNSW.) | NA | 221 | Transgrid | Class 5b | 0 | 2028-09-01 | missing |
| missing | Northern and Southern sides of Sydney | missing | CNSW-SNW Option 3 | Both SNW Northern 500 kV loop and SNW Southern 500 kV loop: • CNSW-SNW Option 1. • CNSW-SNW Option 2. | missing | 8,600 (No restriction to generation dispatch from north, south and west of SNW) (This capacity increase of 8,600 MW  consists of maximum generation of 5,000 MW from NNSW and 4,500 MW from SSNW) | NA | 2649 | AEMO (TCD) (Note 6) | Class 5b | 219 | Long | N10: 2,000 N11: 2,000 |
| missing | Northern and Southern sides of Sydney | missing | CNSW-SNW Option 3d | Both SNW Northern 500 kV loop and Option 2d: • CNSW-SNW Option 1. • CNSW-SNW Option 2d. | missing | 5,000 (This capacity increase is for accommodation of additional new generation from North of Bayswater and 2/3 generation from Central-West NSW and sharing) | NA | 1320 | AEMO (TCD) and Transgrid | Class 5b | 110 | Dec-28 (See note 10) | REZ N10: 2,000 |
| missing | Northern side of Sydney | missing | CNSW-SNW Option 4 | •\tA new 500 kV substation near Eraring. •\tA new 500 kV double-circuit line between substation near Eraring and Eraring. •\tA new 500 kV double-circuit line between Wollar South and new Eraring substation. •\tTwo 500/330 kV 1,500 MVA transformers at Kemps Creek. •\t1 x 330 kV single-circuit line between Vales Pt and new Eraring. •\t1 x 330 kV single-circuit line between Vales Pt and Munmorah. •\tThermal upgrade for Line 24 Vales Pt – Eraring and 92 Newcastle – Vales Point. •\t1 x 330 kV single-circuit line between Liddell – Newcastle. •\t1 x 330 kV single-circuit line between Eraring – Newcastle. •\tLine reactors on 500 kV transmission lines. Pre-requisite: CNSW-SNW Option 1, N3 REZ Option 1. | missing | 4,400 (This capacity increase is for accommodation of additional new generation from Central West NSW) | NA | 2470 | AEMO (TCD) | Class 5b | 418 | Long | N10: 2,000 |
| missing | Bayswater to Newcastle | Hydrogen scenario - To provide access to port near Newcastle. | H-Newcastle (This is not an alternative option to supply SNW) | To provide access to port new Newcastle: •\tThree new 500 kV lines from Bayswater to Newcastle. •\tFour new 500/330 kV transformers at Newcastle. •\tLine shunt reactors at each of the new 500 kV lines. | missing | 5000 | 5000 | 1663 | AEMO (TCD) | Class 5b | 210 | Long | - |
| missing | Bannaby to Dapto | Hydrogen scenario - To provide access to port near Dapto. | H-Dapto (This is not an alternative option to supply SNW) | To provide access to port near Dapto: •\tThree new 500 kV lines from Bannaby to Dapto. •\tFour new 500/330 kV transformers at Dapto. •\tLine shunt reactors at each of the new 500 kV lines. | missing | 5000 | 5000 | 1420 | AEMO (TCD) | Class 5b | 194 | Long | - |
| missing | Northern side of Sydney | Retirement of coal-powered generation in New South Wales. | CNSW-SNW Option 6a | •\tA new 500 kV double-circuit line between substation near Eraring and Bayswater substation. •\tTwo 500/330 kV 1,500 MVA transformers either at Eraring substation or new substation near Eraring •\tTwo 500/330 kV 1,500 MVA transformers at Kemps Creek •\t1 x 330 kV SCST line between Vales Pt and Eraring •\t1 x 330 kV SCST line between Vales Pt and Munmorah •\tThermal upgrade for Line 24 Vales Pt – Eraring and 92 Newcastle – Vales Point •\t1 x 330 kV SCST line between Liddell – Newcastle •\t1 x 330 kV SCST line between Eraring – Newcastle Pre-requisite: CNSW-SNW Option 1. | missing | 4,400 (This capacity increase is for accommodation of additional new generation from NNSW and CNSW) | NA | 1833 | AEMO (TCD) | Class 5b | 263 | Long | - |


### Southern NSW to Central NSW

The table is in `Flow Path Augmentation options!B65:O70`, and its title is in `B64`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_07 = parse_table_set(
    "Flow Path Augmentation options",
    "Southern NSW to Central NSW";
    title_range = "B64:B64",
    note_ranges = String[],
    table_range = "B65:O70",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_07)
````

```@raw html
</details>
```

Southern NSW to Central NSW: 4 rows × 14 columns [Flow Path Augmentation options!B65:O70]

| Flow path | Development flow path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting & generation capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|:--|:--|:--|--:|:--|:--|
| SNSW-CNSW | HumeLink | To provide access to Snowy 2.0 generation to load centres in SNW. | SNSW-CNSW Option 1 (HumeLink) | •\tNew Gugaa 500/330 kV substation and 330 kV double-circuit connection to the existing Wagga Wagga 330 kV substation. •\tThree new 500 kV transmission circuits between: -\tMaragle and Bannaby 500 kV substations. -\tMaragle and Gugaa 500 kV substations. -\tGugaaand Bannaby 500 kV substations. •\tThree 500/330 kV 1,500 MVA transformers at Maragle substation. •\tTwo 500/330 kV 1,500 MVA transformers at new Gugaa substation. •\t500 kV Line shunt reactors at the ends of Maragle – Bannaby, Maragle – Gugaa and Gugaa – Bannaby 500 kV lines. •\tAugmenting the substations at Maragle, Wagga Wagga and Bannaby to accommodate the additional transmission lines and transformers. | SNSW to CNSW | 2200 | 2200 | 4892 (See note 6) | Transgrid | Class 3 | 360 | 2026-27 (See note 10) | N6+N7:2200 N6:1,500 N5:800 Access to Snowy 2.0 generation and storage of 2,200 MW. |
| missing | Wagga Wagga to Bannaby | Increased import from Victoria and South Australia with high existing and Snowy 2.0 hydro generation | SNSW-CNSW Option 2 | •\tA 2000 MW bi-pole overhead transmission line from locality of Bannaby to locality of Wagga Wagga. •\tA new 2,000 MW bipole converter station in locality of Bannaby. •\tA new 2,000 MW bipole converter station in locality of Wagga Wagga. •\tAC network connection between new HVDC converter station in the locality of Bannaby and the existing Bannaby 500 kV substation. •\tAC network connection between HVDC converter station in the locality of Wagga Wagga and a future Wagga Wagga 500 kV substation. Pre-requisite: HumeLink | missing | 2000 | 2000 | 2450 | AEMO (TCD) | Class 5b | 260 | Long | N6: 2,000 |
| missing | missing | missing | SNSW-CNSW Option 3 | •\tAn additional new 500 kV double-circuit line from Dinawan to Near Wagga Wagga. •\tAn additional new 500 kV double-circuit line from Near Wagga Wagga to Bannaby. •\t4 additional new 500/330/33 kV 1500 MVA transformers at Dinawan. Pre-requisite: HumeLink, VNI West, SNW Southern 500 kV loop | missing | 6000 | 6000 | 3014 | AEMO (TCD) | Class 5b | 481 | Long | N5+N6: 6,000 |
| missing | missing | missing | SNSW-CNSW Option 4 | •\tAn additional new 500 kV single-circuit line from Dinawan to Near Wagga Wagga. •\tAn additional new 500 kV single-circuit line from Near Wagga Wagga to Bannaby. •\t2 additional new 500/330/33 kV 1500 MVA transformers at Dinawan. Pre-requisite: HumeLink, VNI West, SNW Southern 500 kV loop. | missing | 3000 | 3000 | 2370 | AEMO (TCD) | Class 5b | 481 | Long | N5+N6: 3,000 |


### Victoria to Southern NSW

The table is in `Flow Path Augmentation options!B73:O75`, and its title is in `B72`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_08 = parse_table_set(
    "Flow Path Augmentation options",
    "Victoria to Southern NSW";
    title_range = "B72:B72",
    note_ranges = String[],
    table_range = "B73:O75",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_08)
````

```@raw html
</details>
```

Victoria to Southern NSW: 1 rows × 14 columns [Flow Path Augmentation options!B73:O75]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|:--|:--|:--|--:|:--|:--|
| VIC-SNSW | West of VNI 330 kV path | Increase thermal capacity and, voltage and stability limit of VIC-NSW interconnector. Provide route diversity of existing VNI 330 kV corridor | VIC-SNSW Option 1 - VNI West (Kerang) | •\tA new 500 kV double-circuit overhead line from Bulgana to near Kerang to Dinawan. •\tSeries compensation on both 500 kV lines between Bulgana to near Kerang. •\tUpgrade Dinawan – Gugaa double-circuit line from 330 kV to 500 kV operation (lines build at 500 kV as part of Project EnergyConnect). •\tEstablish Dinawan 500 kV switchyard with two 500/330 kV 1,500 MVA transformers. •\tNew terminal station near Kerang with two 500/220 kV 1,000 MVA transformers. •\t220 kV connections from the new terminal station near Kerang to the existing 220 kV lines near Kerang. •\tModular power flow controllers or other equipment to prevent overloading on 330 kV lines between Upper/Lower Tumut and South Morang and 220 kV lines between Dederang and Thomastown. •\t500 kV line shunt reactors at both ends of the three following 500 kV circuits: (i) Bulgana – near Kerang, (ii) near Kerang – Dinawan and (iii) Dinawan – Gugaa. •\tTwo new 500 kV bays and line exits at the Bulgana. •\tUp to +/- 400 MVAr dynamic reactive compensation at the new 220 kV terminal station near Kerang. | VIC to SNSW | 1935 | 1669 | 3614 (Note 9) | AEMO (Victorian Planning) &Transgrid | Class 4 | 438 | Long | V2: 1,580 V3 (WRL timing): 1,460 V3 (WRL & VNI timing): 200 N5: 900 |


### Tasmania to Victoria

The table is in `Flow Path Augmentation options!B78:O81`, and its title is in `B77`.

When Project Marinus is built, AEMO also raises the capacity of hydro generators in Tasmania by 100 MW on the west coast, 150 MW for Tarraleah, and 90 MW for Gordon (`Flow Path Augmentation options!B101`).
The costs leave out \$267 million for design and approval, which government grants and shareholder funding cover (`Flow Path Augmentation options!B104`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_09 = parse_table_set(
    "Flow Path Augmentation options",
    "Tasmania to Victoria";
    title_range = "B77:B77",
    note_ranges = String[],
    table_range = "B78:O81",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_09)
````

```@raw html
</details>
```

Tasmania to Victoria: 2 rows × 13 columns [Flow Path Augmentation options!B78:O81]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million) - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| TAS-VIC | Proposed Marinus Link path (path between Burnie area and Latrobe Valley area) | Access to high quality wind resources in Tasmania and deep storage capability of Tasmanian hydro generation. | TAS-VIC Option 1 (Project Marinus Stage 1) | •A 750 MW monopole HVDC link between Burnie area in Tasmania  and Hazelwood area in Victoria. • A new 750 MW HVDC monopole converter station in Burnie area. • A new 750 MW HVDC monopole converter station in Hazelwood area. • A new 220 kV switching station at Heybridge adjacent to the converter station. • A new double-circuit 220 kV transmission line between Sheffield, Heybridge and Burnie • A new 220 kV double-circuit line from Palmerston to Sheffield with decommissioning of existing the single-circuit line. • A new 500 kV connection from converter station in Hazelwood area. • Decommission existing Sheffield – Burnie 220 kV line. Note: HVDC interconnector components are referred to as Marinus Link 1 | TAS to VIC | 750 Basslink and Marinus Link 1 combined transfer limit 1,344 (Note 4) | 750 Basslink and Marinus Link 1 combined transfer limit 978 | 3,840 (See note 7) | TasNetworks Marinuslink | Class 4 | \~90 (underground cable) 0 (HVAC new easement) | Dec-30 (See note 7) |
| missing | missing | missing | TAS-VIC Option 2 (Project Marinus Stage 2) | • An additional 750 MW monopole HVDC link between Burnie area in Tasmania and Hazelwood area in Victoria. • An additional new 750 MW HVDC monopole converter station in Burnie area. • An additional new 750 MW HVDC monopole converter station in Hazelwood area. • A new 220 kV switching station at Staverton. • A new double-circuit 220 kV transmission line from Staverton to Burnie via Hampshire • Cut-in both Sheffield-Mersey Forth double-circuit 220 kV lines at Staverton. • Capacity increase of the four Sheffield–Staverton 220 kV transmission circuits. • A new 500 kV connection from converter station in Hazelwood area. Pre-requisite: TAS-VIC Option 1 (Project Marinus Stage 1) Note: HVDC interconnector components are referred to as Marinus Link 2 | missing | 750 Basslink and Marinus Link1&2 combined transfer limit 2,094 | 750 Basslink and Marinus Link1&2 combined transfer limit 1,728 | 2,735 (See note 7) Note: This part is estimated to cost an additional \$235  million if completed more than 2 years after Stage 1 | TasNetworks Marinuslink | Class 4 | 0 (underground cable) \~94 (HVAC new easement) | Dec-32 (See note 7) |


### Victoria to South East South Australia

The table is in `Flow Path Augmentation options!B85:O88`, and its title is in `B84`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_10 = parse_table_set(
    "Flow Path Augmentation options",
    "Victoria to South East South Australia";
    title_range = "B84:B84",
    note_ranges = String[],
    table_range = "B85:O88",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_10)
````

```@raw html
</details>
```

Victoria to South East South Australia: 2 rows × 14 columns [Flow Path Augmentation options!B85:O88]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million - Note 2) | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|--:|:--|:--|
| VIC-SESA | Near existing VIC-SESA corridor | Increased generation in SA | VIC-SESA Option 1 | •\tBuild a 275 kV double-circuit line from an offshore collection node in South East SA to Heywood terminal station. •\t2x1,000 MVA 500/275 kV transformers at Heywood terminal station. •\tNew offshore collection terminal station. | VIC to SESA | 1,640 (Note 8) | 1,640 (Note 8) | 892 | AEMO (TCD) | Class 5b | 240 | Long | S1: 1,640 |
| missing | missing | missing | VIC-SESA Option 2 | •\tBuild a 500 kV double-circuit line from an offshore collection node in South East SA to Heywood terminal station. •\tNew offshore collection terminal station. •\t2x 1500 MVA 500/275 kV transformers at offshore collection terminal station. | missing | 3,000 (Note 8) | 3,000 (Note 8) | 1363 | AEMO (TCD) | Class 5b | 240 | Long | S1: 3,000 |


### South East South Australia to Central South Australia

The table is in `Flow Path Augmentation options!B92:O94`, and its title is in `B91`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_table_11 = parse_table_set(
    "Flow Path Augmentation options",
    "South East South Australia to Central South Australia";
    title_range = "B91:B91",
    note_ranges = String[],
    table_range = "B92:O94",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_11)
````

```@raw html
</details>
```

South East South Australia to Central South Australia: 1 rows × 14 columns [Flow Path Augmentation options!B92:O94]

| Flow path | Development path | Development Driver | Option Name | Augmentation Description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate (\$2023, \$ million - Note 2 | Cost estimate source | Cost estimate class | Easement length in km | Lead time or Earliest in Service Date - Notes 3 & 4 | Additional REZ hosting capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|
| SESA-CSA | East of existing SESA-CSA corridor | Increased power transfer capability with Victoria | SESA-CSA Option 1 | •\tBuild a 500 kV double-circuit line from Bundey terminal station to an offshore collection node in South East SA. •\t2x 1,500 MVA 500/275 kV transformers at Bundey terminal station. •\tNew offshore collection terminal station. •\t2x 1,500 MVA 500/275 kV transformers at offshore collection terminal station. | SESA to CSA | 3000 | 3000 | 1807 | AEMO (TCD) | Class 5b | 290 | Long | S1: 3,000 S1-TBMO: 3,000 |


## How ParseISP uses it

Each option is a row of `Line`, with its increases in `Line.fwcap` and `Line.rvcap`, and 0 MW where AEMO gives `NA`.
In `Line_fwcap_sched` and `Line_rvcap_sched`, an option [stays at zero capacity until it is built](../../../tutorials/reading-schedules.md#A-step-from-a-network-upgrade).
The Core outlook gives the financial year in which the development path builds an option in each scenario.
The option starts on 1 July, unless AEMO's PLEXOS model raises the limits of the flow path on a later day of that financial year.
An option that the development path does not build stays at 0 MW in every year.
`SQ-CQ Option 3` and `NNSW–SQ Option 3` are batteries whose cost AEMO does not give, and have `false` in `Line.active` and `Line.investment`.
`Line.n_tl` and `Line.n_cir` count the lines and circuits that the `Augmentation Description` adds between the two subregions ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
