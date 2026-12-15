```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/flow_path_augmentation_options.jl"
```

# 2026 ISP: Flow path augmentation options

## What this is

`Flow path augmentation options`. Capability, cost and timing for flow path augmentation options.
[Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.


## How it is read

### Physical flow-path option tables

Each repeated block is a separate table set with its own local title and two-row table header.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_flow_path_augmentation_options = [
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 01";
        title_range = "B11:Q11",
        note_ranges = ["B3:Q8"],
        table_range = "B12:Q15",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 02";
        title_range = "B17:Q17",
        note_ranges = ["B3:Q8"],
        table_range = "B18:Q23",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 03";
        title_range = "B25:Q25",
        note_ranges = ["B3:Q8"],
        table_range = "B26:Q34",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 04";
        title_range = "B36:Q36",
        note_ranges = ["B3:Q8"],
        table_range = "B37:Q43",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 05";
        title_range = "B45:Q45",
        note_ranges = ["B3:Q8"],
        table_range = "B46:Q51",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 06";
        title_range = "B53:Q53",
        note_ranges = ["B3:Q8"],
        table_range = "B54:Q65",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 07";
        title_range = "B67:Q67",
        note_ranges = ["B3:Q8"],
        table_range = "B68:Q74",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 08";
        title_range = "B76:Q76",
        note_ranges = ["B3:Q8"],
        table_range = "B77:Q79",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 09";
        title_range = "B81:Q81",
        note_ranges = ["B3:Q8"],
        table_range = "B82:Q86",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 10";
        title_range = "B88:Q88",
        note_ranges = ["B3:Q8"],
        table_range = "B89:Q93",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 11";
        title_range = "B95:Q95",
        note_ranges = ["B3:Q8"],
        table_range = "B96:Q101",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 12";
        title_range = "B103:Q103",
        note_ranges = ["B3:Q8"],
        table_range = "B104:Q110",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 13";
        title_range = "B112:Q112",
        note_ranges = ["B3:Q8"],
        table_range = "B113:Q118",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 14";
        title_range = "B120:Q120",
        note_ranges = ["B3:Q8"],
        table_range = "B121:Q127",
        header_rows = 2,
        expand_merged_data = true,
    ),
]
show_table(flow_path_augmentation_options_flow_path_augmentation_options)
````

```@raw html
</details>
```

Flow-path augmentation option 01: 2 rows × 14 columns [Flow path augmentation options!B12:Q15]

| Flow path | Development path | Development driver | Option name | Augmentation description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Additional REZ transmission capacity provided |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|
| CQ-NQ | South of CQ-NQ path | Increase stability limits in NQ to increase the CQ-NQ flow path limit | CQ-NQ Option 3 | • String the 2nd circuit between Stanwell and Broadsound 275 kV | CQ to NQ | 350 | 500 | 208.9483 | AEMO TCD | Class 5b(±50%) | 0 | Short: (4 years) | CQ1: 600 |
| CQ-NQ | CQ-NQ path | Increase stability limits in NQ to increase the CQ-NQ flow path limit | CQ-NQ Option 4 | • A new 275 kV high-capacity double-circuit line between Bouldercombe and Broadsound • A new 275 kV high-capacity double-circuit line between Broadsound and Nebo • Decommission the existing single circuits Bouldercombe-Broadsound (#820), Bouldercombe-Nebo (#821) and Broadsound-Nebo (#834). | CQ to NQ | 500 | 1000 | 1850.16 | Powerlink | Class 5b(±50%) | 307 | Long: (7 years) | CQ1: 1,600 |


Flow-path augmentation option 02: 4 rows × 14 columns [Flow path augmentation options!B18:Q23]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|
| CQ-GG | Existing CQ-GG path | Increase thermal capability of transmission lines to supply Boyne Island load and load supplied from Calliope River, Gladstone and Larcom Creek substations following retirement of generators in Gladstone and increased generation from NQ and CQ. | CQ-GG Option 1 | • A new 275 kV high-capacity double-circuit line between Calvale and Calliope River • Rebuild Larcom Creek to Bouldercombe 275 kV high-capacity double circuit line • Rebuild Calliope River to Larcom Creek 275 kV high-capacity double-circuit line • A new (third) 275/132 kV transformer at Calliope River • Retain the existing Bouldercombe - Calliope River 275 kV line (#812) until the rebuild of Calliope River to Larcom Creek (retire #812 after completion of project) • New 2 x synchronous condensers at Wurdong substation including a tee of Calliope River - Gin Gin 275 kV line (# 814) into Wurdong • New 200 megavolt amperes reactive (MVAr) capacitor bank at Calliope River, 200 MVAr capacitor bank at Larcom Creek, and 150 MVAr reactor at Calliope River • Install power flow controller at Wurdong substation on Calvale to Wurdong 275 kV line • Wide area monitoring, control and protection scheme Notes: (1) Retain the existing Larcom Creek-Raglan-Bouldercombe 275 kV line (#s 8875 and 811) in service (2) Decommission #812 from Bouldercombe to Calliope River and decommision #8859 from Larcom Creek to Calliope River | missing | CQ to GG | 2600 | 500 | 2707 | Powerlink | Class 5(-20% to +30%) | 194 | Short: (5 years) |
| CQ-GG | Existing CQ-GG path | Increase thermal capability of transmission lines to supply Boyne Island load and load supplied from Calliope River, Gladstone and Larcom Creek substations following retirement of generators in Gladstone and increased generation from NQ and CQ. | CQ-GG Option 2 | • New Gladstone West 275 kV switching station • New 275 kV high capacity double-circuit line between Calvale and Calliope River (switched into Gladstone West) • A new (third) 275/132 kV transformer at Calliope River • 150 MVAr reactor at Gladstone West • 2 synchronous condensers in the Gladstone area • Wide area monitoring, control and protection scheme • Rebuild Bouldercombe - Calliope River 275kV (#812) as a high capacity Bouldercombe - Larcom Creek 275kV double-circuit line (switched into Gladstone West) Notes: (1) Retain the existing Calliope River-Larcom Creek-Raglan-Bouldercombe 275 kV line (#s 8859, 8875 and 811) in service (2) Decommission #812 from Bouldercombe to Gladstone West but retain #812 from Gladstone West to Calliope River | missing | CQ to GG | 2600 | 500 | 2367 | Powerlink | Class 5(-20% to +30%) | 180 | Short: (3 years) |
| CQ-GG | Existing CQ-GG path | To access incresed generation from NQ and CQ to GG | CQ-GG Option 3 | • Rebuild Calliope River to Larcom Creek 275 kV high-capacity double-circuit line • Decommission the section of Line 812 between Gladstone West and Calliope River. | CQ-GG Option 2 | CQ to GG | 600 | 0 | 180.7834 | AEMO TCD | Class 5b(±50%) | 15 | Medium: (6 years) |
| CQ-GG | Existing CQ-GG path | To access incresed generation from NQ and CQ to GG | CQ-GG Option 4 | • Rebuild Calliope River to Wurdong 275 kV line (#818) as high-capacity double-circuit line | CQ-GG Option 1 or CQ-GG Option 2 | CQ to GG | 550 | 1950 | 191.8194 | AEMO TCD | Class 5b(±50%) | 17 | Medium: (6 years) |


Flow-path augmentation option 03: 7 rows × 15 columns [Flow path augmentation options!B26:Q34]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Additional REZ transmission capacity provided |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|:--|
| SQ-CQ | West of the existing SQ-CQ path | Increase transfer capability between SQ and CQ. | SQ-CQ Option 1 | • A new 275 kV double-circuit line between Calvale and Wandoan South • 275 kV line shunt reactors at both ends of Calvale to Wandoan South 275 kV circuits | SQ-CQ Option 7 | SQ to CQ | 900 | 900 | 1323.4198 | AEMO TCD | Class 5b(±50%) | 247 | Long: (9 years) | missing |
| SQ-CQ | Existing SQ-CQ path | Increase transfer capability between SQ-CQ. Mid-point (Auburn River) switching substation. | SQ-CQ Option 2 | • Mid-point switching substation (Auburn River) on the existing Calvale to Halys 275 kV double-circuit line | SQ-CQ Option 7 | SQ to CQ | 0 | 300 | 59.1496 | AEMO TCD | Class 5b(±50%) | 0 | Short: (5 years) | missing |
| SQ-CQ | Existing SQ-CQ path (500 kV operating at 275 kV) | Increase transfer capability between SQ and CQ. Staging of the Central Queensland to Southern Queensland Expansion (formerly Queensland SuperGrid South) by building new 500 kV lines which operate at 275 kV. | SQ-CQ Option 3 | • A new 500 kV double circuit line between mid-point (Auburn River) and Calvale substations, operating at 275 kV. • A new 500 kV double circuit line between mid-point (Auburn River) and Halys substations, operating at 275 kV. • A new 500 kV double circuit line between Cavale and Gladstone West (CQ) 275 kV substations, operating at 275 kV | SQ-CQ Option 2, CQ-GG Option 2, SQ-CQ Option 7 | SQ to CQ | 2800 | 1400 | 3177.1338 | AEMO TCD | Class 5b(±50%) | 366 | Long: (10 years) | missing |
| SQ-CQ | Existing SQ-CQ path | Increase transfer capability between SQ and CQ. Non-network option. | SQ-CQ Option 4 | • Non-network option – virtual transmission line option with a 300 MW energy storage system north of Calvale and south of Halys | SQ-CQ Option 7 | SQ to CQ | 300 | 300 | missing | missing | missing | 0 | Short: (3 years) | missing |
| SQ-CQ | Existing SQ-CQ path | Increase transfer capability between SQ and CQ. Central Queensland to Southern Queensland Expansion (formerly Queensland SuperGrid South). | SQ-CQ Option 5 | • New 500 kV double-circuit line between Halys and Auburn River substations • New 500 kV double-circuit line between Auburn River and Gladstone West substations • Establish 500 KV Halys substation with 3 x 500/275 kV 1,500 MVA transformers • New 500 kV substation west of Gladstone (CQ 500 kV substation) with 3 x 500/275 kV 1,500 MVA transformers • Establish 500 kV substation at Auburn River with 2 x 500/275kV 1,500 MVA transformers • New dynamic reactive support at Gladstone West (CQ) substation | SQ-CQ Option 2, CQ-GG Option 2, SQ-CQ Option 7 | SQ to CQ | 3150 | 1900 | 3751.4172 | AEMO TCD | Class 5b(±50%) | 331 | Short: (5 years) | Q7 Hydrogen: 950 SQ1: 1100 |
| SQ-CQ | Existing SQ-CQ path (operating at 500 kV) | Staging the Central Queensland to Southern Queensland Expansion (formerly Queensland SuperGrid South) by raising the 275 kV circuits to 500 kV. | SQ-CQ Option 6 | • New 500 kV Halys substation with 3 x 500/275 kV 1,500 MVA transformers • New 500 kV substations west of Gladstone (CQ 500 kV substation with 3 x 500/275 kV 1,500 MVA transformers • New 500 kV substation at Auburn River with 2 x 500/275 kV 1,500 MVA transformers • Raise the double-circuit line between Halys and Auburn River substations to 500 kV operation. • Raise the double-circuit line between Auburn River and Gladstone West substations to 500 kV operation • New dynamic reactive support at Gladstone (CQ) west substation | SQ-CQ Option 3, SQ-CQ Option 7 | SQ to CQ | 350 | 500 | 799.5885 | AEMO TCD | Class 5b(±50%) | 0 | Long: (10 years) | SQ1: 1100 |
| SQ-CQ | Existing SQ-CQ path | Increase transfer capability between Blackwall and Karana Downs - this is the critical contingency of SQ-CQ forward transfer limit. | SQ-CQ Option 7 | • New high-capacity double circuit 275 kV between Blackwall and the Karana Downs location. • Rearrange existing 275 kV circuits between Blackwall, South Pine and Rocklea as Blackwall to Rocklea double circuit, and Blackwall to South Pine double circuit. | missing | SQ to CQ | 685 | 0 | 62.7776 | Powerlink | Class 5 (-20% to +30%) | 4 | Medium: (6 years) | missing |


Flow-path augmentation option 04: 5 rows × 14 columns [Flow path augmentation options!B37:Q43]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|
| NNSW-SQ | Near Queensland-New South Wales Interconnector (QNI) path | Increase transfer capability between NNSW and SQ by increasing thermal capacity and, voltage and transient stability limits of 330 kV and 275 kV lines between Armidale and Braemar. | NNSW–SQ Option 1 | • A new 330 kV single-circuit line from New England REZ North (Hub 10) to Dumaresq to Bulli Creek to Braemar. • A new 330/275 kV transformer at Braemar. • 330 kV Line shunt reactors at New England North (Hub 10) , Dumaresq, Bulli Creek, and Braemar, for the 330 kV lines between North (Hub 10)  and Braemar (via Dumaresq and Bulli Creek). | CNSW-NNSW Option 1 | NNSW to SQ | 730 | 900 | 2394.6855 | AEMO TCD | Class 5b(±50%) | 460 | Long: (8 years) |
| NNSW-SQ | missing | Increase transfer capability between NNSW and SQ by increasing thermal capacity and, voltage and transient stability limits of 330 kV and 275 kV lines between Armidale and Braemar. | NNSW–SQ Option 2 | (ISP candidate option) • A new 330 kV double-circuit line from New England North Hub (Hub 10) to Dumaresq to Bulli Creek to Braemar. • New 330/275 kV transformers at Braemar. • 330 kV Line shunt reactors at New England North (Hub 10) , Dumaresq, Bulli Creek, and Braemar, for the 330 kV lines between North (Hub 10)  and Braemar (via Dumaresq and Bulli Creek). | CNSW-NNSW Option 1 | NNSW to SQ | 1260 | 1700 | 2989 | Transgrid & Powerlink prepatory activity | Class 5b(±50%) | 460 | Long: (8 years) |
| NNSW-SQ | missing | Increase transfer capability between NNSW and SQ by increasing thermal capacity and, voltage and transient stability limits of 330 kV and 275 kV lines between Armidale and Braemar. | NNSW–SQ Option 3 | •\tA Virtual Transmission Line option with a  200 MW energy storage system south of Armidale and north of Braemar. | missing | NNSW to SQ | 200 | 200 | missing | missing | missing | 0 | Short: (3 years) |
| NNSW-SQ | West of Queensland-New South Wales Interconnector (QNI) path | Increase transfer capability between NNSW and SQ by increasing thermal capacity and, voltage and transient stability limits of 330 kV and 275 kV lines between Armidale and Braemar. | NNSW–SQ Option 4 | •\tA 2,000 MW HVDC bi-pole overhead transmission between a new substation in North West New South Wales (locality of Boggabri) and Halys. •\tA new 2,000 HVDC bipole converter station in North West New South Wales •\tA new 2,000 HVDC bipole converter station in locality of Halys. •\tAC network connection between HVDC converter station and 275 kV substation in Halys. •\tAC network connection between HVDC converter station and ac network in in NWNSW REZ. •\tA new 330 kV line between locality of Boggabri and Tamworth. | CNSW-NNSW Option 5 | NNSW to SQ | 1800 | 2000 | 9041.4634 | AEMO TCD | Class 5b(±50%) | 601 | Long: (8 years) |
| NNSW-SQ | missing | Increase transfer capability between NNSW and SQ by increasing thermal capacity and, voltage and transient stability limits of 330 kV and 275 kV lines between Armidale and Braemar. | NNSW–SQ Option 5 | • Establish a new substation in NNSW (new Dumaresq) and to New England REZ North (Hub 10). • A new 500kV substation at Halys with 2 x 500/275kV transformers. • A new 1x500 kV double-circuit line between Halys and new Dumaresq 500kV substation in NNSW. • Expand Northern (Hub 10) switching station to 500/330kV substation with 3 x 500/330/33kV 1,500 MVA transformers • A new 1x500 kV double-circuit line between new Dumaresq and New England REZ Northern (Hub 10). • 2x 500/330 kV transformers connecting at new Dumaresq to 330kV Dumaresq 330 kV. | CNSW-NNSW Option 1 | NNSW to SQ | 3000 | 2250 | 5270.664 | Transgrid & Powerlink prepatory activity | Class 5b(±50%) | 520 | Long: (8 years) |


Flow-path augmentation option 05: 4 rows × 15 columns [Flow path augmentation options!B46:Q51]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Additional REZ transmission capacity provided |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|:--|:--|:--|
| CNSW-NNSW | Near the existing CNSW-NNSW corridor | Increase thermal capacity and, voltage and transient stability limits of 330 kV lines between Liddell and Armidale. Provide access to Renewable generation in N1 and N2 REZ | CNSW-NNSW Option 1 | • New 500 kV DCST line between Central B  and Bayswater South Substation with Quad Orange conductor • New Central B Hub 500/330 kV substation with 4 x 500/330/33 kV 1,500 MVA transformers, and cut into the existing 330kV lines between Tamworth and Armidale. • New 4 x 340 MVA phase shifting transformers at Central B. • 4 x 500 kV 150 MVAr line shunt reactors (in total), are required for 500 kV DCST line at Central B  and Bayswater South. • New 330 kV North and East Hubs. • New 500 kV Central South Hub and connection into Central B and Bayswater South 500 kV DCST line. • New 330 kV DCST line between Central B and East with Twin Olive conductor • New Central A Hub 500/330 kV substation with 3 x 500/330/33 kV 1,500 MVA transformers • New 500kV built, 330 kV operated DCST line between  Central A and North with Quad Orange conductor • Reterminate 500 kV DCST line between Central B and Bayswater South to Bayswater • New 500 kV DCST line between Central A  and Bayswater South Substation with Quad Orange conductor • New 500 kV DCST line between Central A  and Central B Hub with Quad Orange conductor • Additional New 330 kV DCST line between Central B and East with Twin Olive conductor • 4 x 500 kV 150 MVAr line shunt reactors (in total), are required for 500 kV DCST line at Central A and  Bayswater Note: EnergyCo is  currently progressing the competitive procurement process to appoint a network operator to design, build, finance, operate, and maintain new transmission infrastructure in the New England REZ. The final scope and cost is subject to the competitive procurement process outcome, inclusive of Transgrid and AEMO engagement. | missing | CNSW to NNSW | 6000 | 6000 | 5914 | AEMO TCD | Class 5b(±50%) | 547 | Long: (8 years) | N2: 6000 |
| CNSW-NNSW | Near the existing CNSW-NNSW corridor | Increase thermal capacity and, voltage and transient stability limits of 330 kV lines between Liddell and Armidale. Provide access to Renewable generation in N1 and N2 REZ | CNSW-NNSW Option 4 | •\tA new 2,000 MW bi-pole HVDC transmission system between locality Bayswater and locality of Hub 5. •\tA new 330 kV double-circuit line from a new substation in locality of Hub 5 to Armidale. •\tCut into existing 330 kV lines between Tamworth and Armidale | missing | CNSW to NNSW | 1750 | 2000 | 3762.6103 | AEMO TCD | Class 5b(±50%) | 239 | Medium: (6 years) | N2: 2,000 |
| CNSW-NNSW | West of the existing CNSW-NNSW corridor | Increase trasnfer capabiltiy between NSW and QLD and access NWNSW REZ | CNSW-NNSW Option 5 | •\tA new 2,000 MW bi-pole HVDC transmission system between locality of Wollar and locality of Boggabri. •\tA new 330 kV AC line between locality of Boggabri and Tamworth. | NNSW-SQ Option 4. | CNSW to NNSW | 1750 | 2000 | 5146.6772 | AEMO TCD | Class 5b(±50%) | 307 | Medium: (6 years) | N1: 2,000 |
| CNSW-NNSW | Near the existing CNSW-NNSW corridor | Increase voltage and transient capability of CNSW-NNSW 500 kV options. | CNSW-NNSW Option 6 | • Expand Bayswater Hub to accommodate 1,900 MVAr capacitor banks and 1,300 MVAr dynamic reactive plant (static VAR compensator [SVC]/STATCOM) at 330 kV | CNSW-NNSW Option 1 | CNSW to NNSW | 1500 | 1360 | 442.9605 | AEMO TCD | Class 5b(±50%) | 0 | Long: (9 years) | missing |


Flow-path augmentation option 06: 10 rows × 15 columns [Flow path augmentation options!B54:Q65]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Additional REZ transmission capacity provided |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|:--|:--|:--|
| CNSW-SNW | Northern side of SNW | Retirement of coal-powered generation in SNW. | CNSW-SNW Option 1 | Sydney Ring Northern 500 kV loop or the Hunter Transmission Project (HTP): • A new 500 kV double-circuit line between Olney substation and Bayswater South substation. • New switching stations at Bayswater South (near Bayswater substation) and Olney (near Eraring substation). • 500 kV connections between Bayswater and Bayswater South substations, and between Eraring and Olney substations. • Two 500/330 kV 1,500 MVA transformers at Eraring substation. •Line reactors on 500 kV transmission lines between Olney and Bayswater South. (Note: When Central West Orana REZ exceeds 3 gigawatts (GW), this option should be considered to transfer this additional generation to SNW). | missing | CNSW to SNW | 5,000 (This capacity increase for accommodation of additional new generation from North of Bayswater and 2/3 generation from Central West NSW) | NA | 1363.5037 | AEMO TCD | Class 5b(±50%) | 110 | Short: (3 years) | N10: 2,000 |
| CNSW-SNW | Southern side of SNW | Retirement of coal-powered generation in SNW | CNSW-SNW Option 2 | • Establish a new South Creek Substation • Establish a 500/330 kV South Creek substation with separate 500 kV and 330 kV yards connected of underground cable  cutting into  330 kV lines Sydney West - Bayswater(#32), Sydney West - Reagentville (#38) and Banaby - Sydney West (#39) and 500 kV lines Erarring - Kemps creek ( #5A1, #5A2) with two 1,500 MVA 500/330 kV transformers. • Rebuild approx. 7 km of existing single circuit 330 kV  Banaby - Sydney West (#39) between South Creek and Sydney West as double circuit, including stringing with high temperature low sag (HTLS) conductor (twin olive equivalent). • One 330 kV transmission line switch bay at Sydney West. | CNSW-SNW Option 1 | CNSW to SNW | 0 (This option improves power flow sharing between the northern and southern segments of the CNSW-SNW flow paths. This allows more generation to be transferred to Sydney from SNSW.) | N/A | 513 | Transgrid | Class 5(±50%) | 0 | Short: (4 years) | missing |
| CNSW-SNW | Southern side of  SNW | Retirement of coal-powered generation in SNW | CNSW-SNW Option 2d | (ISP candidate option) Power flow control on the 330 kV network • Install power flow control devices in the 330 kV network supplying Sydney from the south, which may include the establishment of a new switching station in greater southwest Sydney. | CNSW-SNW Option 1 | CNSW to SNW | 0 (This option improves power flow sharing between the northern and southern segments of the CNSW-SNW flow paths. This allows more generation to be transferred to Sydney from SNSW.) | N/A | 261 | Transgrid | Class 5(±50%) | 0 | Short: (4 years) | missing |
| CNSW-SNW | Southern side of  SNW | Retirement of coal-powered generation in SNW | CNSW-SNW Option 3 - Stage 1 | Sydney Ring South initially operated at 330 kV Stage 1: •\tEstablish a new 330 kV South Creek switching station cutting into 330 kV  Syndey West - Bayswater(#32), Sydney West - Reagentville (#38) and Banaby - Sydney West (#39). •\tDouble circuit 500 kV transmission line built to a 500 kV design between Bannaby substation and the new South Creek switching station along a new 70 m wide greenfield easement. •\tTwo new 330 kV transmission line switch bays at Bannaby. •\tRebuild on centreline approx. 7 km of existing single circuit 330 kV  between South Creek and Sydney West as double circuit, including stringing with high temperature low sag (HTLS) conductor (twin Olive equivalent). •\tRe-conductor approx. 7 km of existing double circuit 330 kV lines 32 and 38 with high temperature low sag (HTLS) conductor (twin Olive equivalent) between South Creek and Sydney West. •\tOne new 330 kV transmission line switch bay at Sydney West. | missing | missing | 1300 | N/A | 1780 | Transgrid | Class 5(±50%) | 114 | Long: (7 years) | missing |
| CNSW-SNW | Southern side of  SNW | Retirement of coal-powered generation in SNW | CNSW-SNW Option 3 - Stage 2 | Sydney Ring South initially operated at 330 kV Stage 2: •\tUpgrade South Creek to a 330/500 kV substation with separate 500 kV and 330 kV yards connected by underground cable cutting into 500 kV Erarring - Kemps creek ( #5A1, #5A2)  with three 1,500 MVA 500/330 kV transformers. •\tTwo new 500 kV transmission line switch bays at Bannaby. •\tRe-termination of 500 kV designed transmission lines at Bannaby and South Creek. •\t4x 120 MVAr line shunt reactors on the 500kv lines between Bannaby and South Creek | CNSW-SNW Option 3 - Stage 1 | missing | 2300 | N/A | 580 | Transgrid | Class 5(±50%) | 0 | Long: (7 years) | N11 + N12: 2,000 SNW1: 3,600 |
| CNSW-SNW | Southern side of  SNW | Retirement of coal-powered generation in SNW | CNSW-SNW Option 4 | Staged 500 kV Sydney Ring South Stage 1: •Establish a 500/330 kV South Creek substation with separate 500 kV and 330 kV yards connected by underground cable cutting into 330 kV Syndey West - Bayswater(#32), Sydney West - Reagentville (#38) and Banaby - Sydney West (#39) and 500 kV Erarring - Kemps creek ( #5A1, #5A2) with two 1,500 MVA 500/330 kV transformers. •Rebuild on centreline approx. 7km of existing single circuit 330 kV between South Creek and Sydney West as double circuit, including stringing with high temperature low sag (HTLS) conductor (twin olive equivalent). •One new 330 kV transmission line switch bay at Sydney West. Stage 2: •Upgrade the South Creek 330/500 kV substation with a third 500/330 kV transformer. •Two new 500 kV transmission line switch bays at South Creek. •Two new 500 kV transmission line switch bays at Bannaby. •Double circuit 500 kV transmission line (approx. 114km) between Bannaby substation and the new South Creek switching station along a new 70 m wide greenfield easement. •Re-conductor approx. 7km of existing double circuit 330 kV lines 32 and 38 with high temperature low sag (HTLS) conductor (twin Olive equivalent) between South Creek and Sydney West. • 4x 120 MVAr line shunt reactors on the 500 kV lines between Bannaby and South Creek | missing | missing | 3600 | N/A | 2490 | Transgrid | Class 5(±50%) | 114 | Long: (7 years) | N11 + N12: 2,000 SNW1: 3,600 |
| CNSW-SNW | Bayswater to Newcastle | Hydrogen scenario - To provide access to port near Newcastle. | H-Newcastle | To provide access to port near Newcastle: •\tThree new 500 kV lines from Bayswater to Newcastle. •\tFour new 500/330 kV transformers at Newcastle. •\tLine shunt reactors at each of the new 500 kV lines. | missing | CNSW to SNW | 5000 | 5000 | 1685.6301 | AEMO TCD | Class 5b(±50%) | 180 | Medium: (6 years) | N10: 5,000 |
| CNSW-SNW | Bannaby to Dapto | Hydrogen scenario - To provide access to port near Dapto. | H-Dapto | To provide access to port near Dapto: •\tThree new 500 kV lines from Bannaby to Dapto. •\tFour new 500/330 kV transformers at Dapto. •\tLine shunt reactors at each of the new 500 kV lines. | missing | CNSW to SNW | 5000 | 5000 | 1479.6185 | AEMO TCD | Class 5b(±50%) | 154 | Medium: (6 years) | N11 + N12: 5,000 SNW1: 5,000 |
| CNSW-SNW | Northern side of Sydney | Retirement of coal-powered generation in New South Wales. | CNSW-SNW Option 6a | • A new 500 kV double-circuit line between substation near Eraring and Bayswater substation. • Two 500/330 kV 1,500 MVA transformers either at Eraring substation or new substation near Eraring • Two 500/330 kV 1,500 MVA transformers at Kemps Creek • 1 x 330 kV SCST line between Vales Pt and Eraring • 1 x 330 kV SCST line between Vales Pt and Munmorah • Thermal upgrade for Vales Pt – Eraring (#24) and Newcastle – Vales Point (#92) 330 kV lines • 1 x 330 kV SCST line between Liddell – Newcastle • 1 x 330 kV SCST line between Eraring – Newcastle | CNSW-SNW Option 1 | CNSW to SNW | 4,400 (This capacity increase is for accommodation of additional new generation from NNSW and CNSW) | N/A | 2180.1917 | AEMO TCD | Class 5b(±50%) | 354 | Medium: (6 years) | missing |
| CNSW-SNW | Northern side of Sydney | Retirement of coal-powered generation in New South Wales. | CNSW-SNW Option 6b | • A new 500 kV double-circuit line between Eraring and Bayswater substation. • A new 500/330 kV substation in locality of Richmond Vale with two 500/330 kV 1,500 MVA transformers, cut in Newcastle-Liddell (#81) and Tomago-Liddell (#82) 330 kV lines, and a new 5 km DCST cutting-in between Tomago-Newcastle 330 kV line (#95). • Two 500/330 kV 1,500 MVA transformers (bringing the total to four transformers) near Eraring. • 1 x 330 kV single-circuit line between Vales Pt and new Eraring. • 1 x 330 kV single-circuit line between Vales Pt and Munmorah. • Thermal upgrade for 330 kV lines Vales Pt – Eraring (#24) and Newcastle – Vales Point (#92). • 1 x 330 kV single-circuit line between locality of Richmond Vale – Newcastle. • Line reactors on 500 kV transmission lines. | CNSW-SNW Option 1 | CNSW to SNW | 4,400 (This capacity increase is for accommodation of additional new generation from NNSW and CNSW) | N/A | 1707.7509 | AEMO TCD | Class 5b(±50%) | 238 | Medium: (6 years) | missing |


Flow-path augmentation option 07: 5 rows × 15 columns [Flow path augmentation options!B68:Q74]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Additional REZ transmission capacity provided |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|:--|:--|:--|
| SNSW-CNSW | Wagga Wagga to Bannaby | To provide access to Snowy 2.0 generation to load centres in SNW. | SNSW-CNSW Option 1 (HumeLink) | • New Gugaa 500/330 kV substation. •  A new 500 kV double circuit line between Gugaa and Wagga Wagga initially operated at 330 kV. • Three new 500 kV transmission circuits between: -  Maragle and Bannaby 500 kV substations. -  Maragle and Gugaa 500 kV substations. -  Gugaa and Bannaby 500 kV substations. • Three 500/330 kV 1,500 MVA transformers at Maragle substation. • Two 500/330 kV 1,500 MVA transformers at new Gugaa substation. • 500 kV Line shunt reactors at the ends of Maragle – Bannaby, Maragle – Gugaa and Gugaa – Bannaby 500 kV lines. •              Augmenting the substations at Maragle, Wagga Wagga and Bannaby to accommodate the additional transmission lines and transformers. | missing | SNSW to CNSW | 2200 | 2200 | missing | This project is considered to be commited and so is not included as an option here. The scope of the project is listed here for context so that the subsequent options can be understood. | missing | missing | missing | N6 + N7: 2,200 N5: 400 |
| SNSW-CNSW | Wagga Wagga to Bannaby | Increased import from Victoria and South Australia with high existing and Snowy 2.0 hydro generation | SNSW-CNSW Option 2 | •\tA 2000 MW bi-pole overhead transmission line from locality of Bannaby to locality of Gugaa. •\tA new 2,000 MW bipole converter station in locality of Bannaby. •\tA new 2,000 MW bipole converter station in locality of Gugga. •\tAC network connection between new HVDC converter station in the locality of Bannaby and the existing Bannaby 500 kV substation. •\tAC network connection between HVDC converter station in the locality of Gugga and a future Gugaa 500 kV substation. | HumeLink | SNSW to CNSW | 2000 | 2000 | 5274.7975 | AEMO TCD | Class 5b(±50%) | 283 | Long: (9 years) | N6: 2,000 |
| SNSW-CNSW | Dinnawan-Wagga Wagga-Bannaby | Increased import from Victoria and South Australia and increased SWNSW REZ generation with high existing and Snowy 2.0 hydro generation | SNSW-CNSW Option 3 | •\tAn additional new 500 kV double-circuit line from Dinawan to Gugaa •\tAn additional new 500 kV double-circuit line from Gugaa  to Bannaby. •\tFour additional new 500/330/33 kV 1500 MVA transformers at Dinawan. | HumeLink, WNV-SNSW Option 1 - VNI West, CNSW-SNW Option 3 or CNSW-SNW Option 4 | SNSW to CNSW | 6000 | 6000 | 4030.7719 | AEMO TCD | Class 5b(±50%) | 450 | Long: (9 years) | N5+N6: 6,000 SWNSW2: 6,000 |
| SNSW-CNSW | Dinnawan-Wagga Wagga-Bannaby | Increased import from Victoria and South Australia and increased SWNSW REZ generation with high existing and Snowy 2.0 hydro generation | SNSW-CNSW Option 4 | •\tAn additional new 500 kV single-circuit line from Dinawan to Gugaa •\tAn additional new 500 kV single-circuit line from Gugaa to Bannaby. •\tTwo additional new 500/330/33 kV 1500 MVA transformers at Dinawan. | HumeLink, WNV-SNSW Option 1 - VNI West, CNSW-SNW Option 3 or CNSW-SNW Option 4 | SNSW to CNSW | 3000 | 3000 | 3173.0554 | AEMO TCD | Class 5b(±50%) | 450 | Long: (9 years) | N5+N6: 3,000 SWNSW2: 3,000 |
| SNSW-CNSW | HumeLink | Increased import from Victoria and South Australia and increased SWNSW REZ generation with high existing and Snowy 2.0 hydro generation | SNSW-CNSW Option 5 | • A new Switching Station near Wondalga at the Y point connecting the 3 x 500 kV HumeLink lines: - Bannaby - Gugaa 500 kV line - Bannaby - Maragle 500 kV line - Gugaa - Maragle 500 kV line • 4x150 MVAr line reactors | HumeLink | SNSW to CNSW | 450 | 450 | 219.8028 | AEMO TCD | Class 5b(±50%) | 0 | Short: (4 years) | missing |


Flow-path augmentation option 08: 1 rows × 15 columns [Flow path augmentation options!B77:Q79]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Additional REZ transmission capacity provided |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|:--|:--|:--|--:|:--|:--|
| WNV-SNSW | West of VNI 330 kV path | Increase thermal capacity and, voltage and stability limit of VIC-NSW interconnector. Provide route diversity of existing VNI 330 kV corridor | WNV-SNSW Option 1 - VNI West | South West NSW REZ (N5 Option 1) Stage 1: • Upgrade Dinawan – Wagga Wagga – Gugaa double-circuit line from 330 kV to 500 kV operation and bypass at Wagga Wagga (lines built at 500 kV as part of Project EnergyConnect and HumeLink). • Establish Dinawan 500 kV switchyard with two 500/330 kV 1,500 MVA transformers. • 500 kV line shunt reactors at both ends of the 500 kV double circuits Dinawan – Gugaa. • Bring forward the line shunt reactors for the Dinawan – Tragowel 500 kV double circuit for voltage support at Dinawan. • Cut-in Gugga substation between Lower Tumut - Wagga 330 kV single-circuit overhead line (line TL51). • Rebuild 330 kV line between Gugga and Wagga (section of TL51) as a new double circuit overhead line, using the Line TL51 easement. Victoria – New South Wales (Bulgana – Kerang – Dinawan) Stage 2: • A new 500 kV double-circuit overhead line from near Bulgana to Tragowel (near Kerang) to locality of Dinawan, including series compensation on the line near Tragowel. • Establish new Tragowel Terminal Station with two 500/220 kV 1,000 MVA transformers. • 220 kV connections from the new Tragowel Terminal Station to the existing 220 kV lines near Kerang. • Eildon – Thomastown and Rowville - Thomastown 220 kV lines are to be cut into at South Morang creating normally operating direct connection between Eildon 220 kV and Rowville 220 kV, in place of previously proposed modular power flow controllers, to prevent overloading on the 220 kV lines between Dederang and Thomastown. South Morang - Thomastown sections of lines are to be bridged together with existing South Morang-Thomastown lines increasing the capacity of those lines. • 500 kV line shunt reactors at both ends of the two following 500 kV circuits: (i) near Bulgana – Tragowel (ii) Tragowel – Dinawan at Tragowel • Two new 500 kV bays and line exits with a total of two 500 kV line shunt reactors at the Terminal Station near Bulgana. • Up to +/- 400 MVAr dynamic reactive compensation at the new 220 kV Tragowel Terminal Station. • Reconfigure 2 x 120 MVAr reactors at Wagga 330 kV substation for voltage support. • Series compensation capacitors on both of the 500 kV circuits between Tragowel and near Bulgana, to reduce impedance on the new 500 kV network and thereby improve network load sharing with, and manage network loading on, the existing 330 kV Victoria – New South Wales Interconnector and the existing 220 kV western Victoria network between Bendigo and Kerang. | Western Renewables Link, HumeLink, Project EnergyConnect | WNV to SNSW | 1890 | 1670 | 7035 (Transgrid has advised \$565 million of this amount relates to approved early works and other incurred costs that should be excluded from the total cost estimate of \$7,600 million for the 2026 ISP in accordance with the AER’s CBA Guidelines.) | Transgrid and AEMO (Victorian Planning) | Class 4(-30% to +50%) | 491 | Short: (5 years) | WV2:200 N5: 600 NW1: 1580 |


Flow-path augmentation option 09: 3 rows × 14 columns [Flow path augmentation options!B82:Q86]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|:--|:--|:--|:--|
| TAS-SEV | Proposed Marinus Link path (path between Burnie area and Latrobe Valley area) | Access to high quality wind resources in Tasmania and deep storage capability of Tasmanian hydro generation. | TAS-SEV Option 1 (Project Marinus Stage 1) | •A 750 MW monopole HVDC link between Burnie area in Tasmania  and Hazelwood area in Victoria. • A new 750 MW HVDC monopole converter station in Burnie area. • A new 750 MW HVDC monopole converter station in Hazelwood area. • Some enabling design, survey and civil works for Stage 2 HVDC are assumed to be included in Stage 1 • A new 220 kV switching station at Heybridge adjacent to the converter station. • A new double-circuit 220 kV transmission line between Sheffield, Heybridge and Burnie • A new 220 kV double-circuit line from Palmerston to Sheffield with decommissioning of existing the single-circuit line. • A new 500 kV connection from converter station in Hazelwood area. • Decommission existing Sheffield – Burnie 220 kV line. Note: HVDC interconnector components are referred to as Marinus Link 1 | missing | TAS to SEV | 750 | 750[footnote14] | 4758 (Marinus Link Pty Ltd and TasNetworks have advised that \$534 million, in \$2023, of this amount relates to approved early works and other incurred costs that should be excluded from the cost estimate for the 2026 ISP in accordance with the AER’s CBA Guidelines. AEMO has removed this from the estimate of \$5,035 million in \$2023, and has then adjusted to \$2025. This cost reflects the cost to deliver the project at the proponents' expected timing.) | Marinus Link Pty Ltd & TasNetworks | Class 2(-15% to +20%) | (90 underground cable) 0 (HVAC new easement) | Short: (4 years) |
| TAS-SEV | Proposed Marinus Link path (path between Burnie area and Latrobe Valley area) | Access to high quality wind resources in Tasmania and deep storage capability of Tasmanian hydro generation. | TAS-SEV Option 2 (Project Marinus Stage 2) | • An additional 750 MW monopole HVDC link between Burnie area in Tasmania and Hazelwood area in Victoria. • An additional new 750 MW HVDC monopole converter station in Burnie area. • An additional new 750 MW HVDC monopole converter station in Hazelwood area. • A new 220 kV switching station at Staverton. • A new double-circuit 220 kV transmission line from Staverton to Burnie via Hampshire • Cut-in both Sheffield-Mersey Forth double-circuit 220 kV lines at Staverton. • Capacity increase of the four Sheffield–Staverton 220 kV transmission circuits. • A new 500 kV connection from converter station in Hazelwood area. | TAS-SEV Option 1 | TAS to SEV | 750 | 750[footnote15] | 2626 (Marinus Link Pty Ltd has advised that \$51 million, in \$2023, of this amount relates to approved early works and other incurred costs that should be excluded from the cost estimate for the 2026 ISP in accordance with the AER’s CBA Guidelines. AEMO has removed this from the estimate of \$2,535 million in \$2023, and has then adjusted to \$2025. This cost reflects the cost to deliver the project at the proponents' expected timing.) | Marinus Link Pty Ltd & TasNetworks | Class 4(±30%) | (0 underground cable) 94 (HVAC new easement) | Long: (8 years) |
| TAS-SEV | Proposed Marinus Link path (path between Burnie area and Latrobe Valley area) | Access to high quality wind resources in Tasmania and deep storage capability of Tasmanian hydro generation. | TAS-SEV Option 2A (Project Marinus Stage 2A) | • An additional 750 MW monopole HVDC link between Burnie area in Tasmania and Hazelwood area in Victoria. • An additional new 750 MW HVDC monopole converter station in Burnie area. • An additional new 750 MW HVDC monopole converter station in Hazelwood area. • A new 220 kV switching station at Staverton. • A new double-circuit 220 kV transmission line from Staverton to Hampshire • Cut-in both Sheffield-Mersey Forth double-circuit 220 kV lines at Staverton. • Capacity increase of the four Sheffield–Staverton 220 kV transmission circuits. • A new 500 kV connection from converter station in Hazelwood area. | TAS-SEV Option 1, T2 Option 1 | TAS to SEV | 750 | 750[footnote15] | 2431 (This figure reflects the estimate from Option 2 with a portion costed at Class 5b removed.) | Marinus Link Pty Ltd & TasNetworks & AEMO | Class 4(±30%) | (0 underground cable) 69 (HVAC new easement) | Long: (8 years) |


Flow-path augmentation option 10: 3 rows × 13 columns [Flow path augmentation options!B89:Q93]

| Flow path | Development path | Development driver | Option name | Augmentation description | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|
| WNV-SESA | Near existing VIC-SESA corridor | Increase transfer capability between WNV and SESA to access increased renewable generation. | WNV-SESA Option 1 | • A new 275 kV double-circuit line from a VRE collection node in South East SA (near Krongart) to Heywood terminal station. • 2x1,000 MVA 500/275 kV transformers at Heywood terminal station. • New VRE collection substation in SESA (near Krongart). | WNV to SESA | 890 | 890 | 801.246 | AEMO TCD | Class 5b(±50%) | 108 | Short: (5 years) |
| WNV-SESA | Near existing VIC-SESA corridor | Increase transfer capability between WNV and SESA to access increased renewable generation. | WNV-SESA Option 2 | • A new 500 kV double-circuit line from a VRE collection node in South East SA (near Krongart) to Heywood terminal station. • New VRE collection substation in SESA (near Krongart). • 2x 1500 MVA 500/275 kV transformers at VRE collection terminal station. | WNV to SESA | 1900 | 1900 | 1168.2261 | AEMO TCD | Class 5b(±50%) | 108 | Medium: (6 years) |
| WNV-SESA | Near existing VIC-SESA corridor | Increase transfer capability between WNV and SESA to access increased renewable generation. | WNV-SESA Option 3 | • A 1,500 MW HVDC bi-pole overhead transmission line from Heywood to South East SA (near Krongart). • A new 1,500 MW HVDC bipole converter station in locality of Krongart. • A new 1,500 MW HVDC bipole converter station in locality of Heywood. • AC network connection between HVDC converter station and 275 kV substation in the locality of Krogart. • AC network connection between HVDC converter station and 500 kV AC network in Heywood. | WNV to SESA | 1500 | 1500 | 3207.2609 | AEMO TCD | Class 5b(±50%) | 110 | Medium: (6 years) |


Flow-path augmentation option 11: 4 rows × 14 columns [Flow path augmentation options!B96:Q101]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|:--|:--|--:|:--|
| SESA-CSA | Near existing SESA-CSA corridor | Increased power transfer capability with Victoria | SESA-CSA Option 1 | (part of preparatory activities provided by ElectraNet): • String vacant circuit on the 275 kV Tungkillo – Tailem Bend line. | missing | SESA to CSA | 120 | 120 | 80.5 | ElectraNet | Class 5b(±50%) | 0 | Short: (3 years) |
| SESA-CSA | East of existing SESA-CSA corridor | Increased power transfer capability with Victoria | SESA-CSA Option 2 | •\t A new 500 kV double-circuit line from Bundey terminal station to a VRE collection node in South East SA (near Krongart). •\t 2x 1,500 MVA 500/275 kV transformers at Bundey terminal station. •\t New VRE collection substation in SESA (near Krongart) that connects to the existing network. •\t 2x 1,500 MVA 500/275 kV transformers at VRE collection substation. | SESA-CSA Option 1 | SESA to CSA | 1470 | 1470 | 3593.7937 | AEMO TCD | Class 5b(±50%) | 421 | Medium: (6 years) |
| SESA-CSA | East of existing SESA-CSA corridor | Increased power transfer capability with Victoria | SESA-CSA Option 3 | • Build a 275 kV double-circuit line from Bundey terminal station to a VRE collection node in South East SA. • New VRE collection terminal station (near Krongart) that connects to the existing network | SESA-CSA Option 1 | SESA to CSA | 840 | 840 | 2269.021 | AEMO TCD | Class 5b(±50%) | 421 | Long: (8 years) |
| SESA-CSA | East of existing SESA-CSA corridor | Increased power transfer capability with Victoria | SESA-CSA Option 4 | • A 1,500 MW HVDC bi-pole overhead transmission line from Bundey to near Krongart. • A new 1,500 MW HVDC bipole converter station in locality of Krongart. • A new 1,500 MW HVDC bipole converter station in locality of Bundey. • AC network connection between HVDC converter station and 275 kV substation in locality of Krongart • AC network connection between HVDC converter station and 275 kV AC network in Bundey. | missing | SESA to CSA | 1500 | 1500 | 4348.2818 | AEMO TCD | Class 5b(±50%) | 420 | Long: (8 years) |


Flow-path augmentation option 12: 5 rows × 14 columns [Flow path augmentation options!B104:Q110]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|:--|--:|:--|
| CSA-NSA | North of existing CSA-NSA corridor | To increase transfer capability between CSA and NSA to accommodate increased renewable generation and/or increased load in NSA. | CSA-NSA Option 1 | • A new 275 kV double-circuit line from Bundey to Yunta to Narcoona • A new 275 kV substation in locality of Yunta • 4x275 kV 50 MVAr line-connected reactors at each end of Bundey - Yunta 275 kV lines. • 4x275 kV 50 MVAr line-connected reactors at each end of Yunta - Narcoona 275 kV lines. • Two +/-100 MVAr SVCs at Yunta and two +/-100 MVAr SVCs at Narcoona | missing | CSA to NSA | 1100 | 1100 | 1,749.5 (ElectraNet has advised that approximately \$23 million of this amount relates to approved early works costs and other incurred costs. These already incurred costs have been excluded from the 2026 ISP CBA in accordance with the AER’s CBA Guidelines.) | ElectraNet | Class 5b(±50%) | 434 | Medium: (6 years) |
| CSA-NSA | North of existing CSA-NSA corridor | To increase transfer capability between CSA and NSA to accommodate increased renewable generation and/or increased load in NSA. | CSA-NSA Option 2 | • A new 330 kV double-circuit line from Bundey to Yunta to Narcoona East • A new 330 kV substation in locality of Yunta • A new 330 kV substation at Narcoona (Narcoona East) with 3x700 MVA 330/275 kV transformers • A new 275 kV connection between the new substation Narcoona East and Narcoona • 4x330 kV 50 MVAr line-connected reactors at each end of Bundey - Yunta 330 kV lines. • 4x330 kV 50 MVAr line-connected reactors at each end of Yunta - Narcoona East 330 kV lines. • Two +/-100 MVAr SVCs at Yunta and two +/-100 MVAr SVCs at Narcoona East | missing | CSA to NSA | 1200 | 1200 | 2,068 (ElectraNet has advised that approximately \$23 million of this amount relates to approved early works costs and other incurred costs. These already incurred costs have been excluded from the 2026 ISP CBA in accordance with the AER’s CBA Guidelines.) | ElectraNet | Class 5b(±50%) | 434 | Medium: (6 years) |
| CSA-NSA | North of existing CSA-NSA corridor | To increase transfer capability between CSA and NSA to accommodate increased renewable generation and/or increased load in NSA. | CSA-NSA Option 3 | • A new 275/500 kV substation in the vicinity of Bundey (Bundey North) with three x 1500 MVA 500/330 kV transformers • A new 275 kV connection between Bundey and the new site Bundey North • A new 500 kV double-circuit line from Bundey North to Yunta to Narcoona East. • A new 500 kV substation in locality of Yunta. • A new 500/275 kV substation at Narcoona East (in the vicinity of Narcoona) with three 1500 MVA 500/275 kV transformers • A new 275 kV transmission line connecting Narcoona East to Narcoona • 4 x new 500 kV 50 MVAr line-connected reactors at each end of Bundey North - Yunta 500 kV lines. • 4 x new 500 kV 50 MVAr line-connected reactors at each end of Yunta - Narcoona East 500 kV lines. • Two +/-100 MVAr dynamic reactive plants at Yunta and two +/-100 MVAr dynamic reactive plants at Narcoona East | missing | CSA to NSA | 2000 | 2000 | 3,879 (ElectraNet has advised that approximately \$23 million of this amount relates to approved early works costs and other incurred costs. These already incurred costs have been excluded from the 2026 ISP CBA in accordance with the AER’s CBA Guidelines.) | ElectraNet | Class 5b(±50%) | 434 | Long: (8 years) |
| CSA-NSA | North of existing CSA-NSA corridor | To increase transfer capability between CSA and NSA to accommodate increased renewable generation and/or increased load in NSA. | CSA-NSA Option 4 Stage 1 | •Bundey to Narcoona, the project will be carried out in a two-stage plan: in stage 1 conductor designed for 500 kV, but operated at 275kV; then in stage 2 the lines will be re-connected to enable 500kV operation. Stage 1 (Line energised at 275 kV): •A new 500 kV designed double-circuit line from Bundey to Yunta to Narcoona (to be operated at 275 kV in stage 1) •A new 500 kV substation (operated initially at 275 kV) in the locality of Yunta •4 x new 250 kV 50 MVAr line-connected reactors at each end of Bundey - Yunta 500 kV lines. •4 x new 250 kV 50 MVAr line-connected reactors at each end of Yunta - Narcoona 500 kV lines. •Two +/-100 MVAr dynamic reactive plants at Yunta and two +/-100 MVAr dynamic reactive plants at Narcoona | missing | CSA to NSA | 1,100 | 1100 | 2,880 (ElectraNet has advised that approximately \$23 million of this amount relates to approved early works costs and other incurred costs. These already incurred costs have been excluded from the 2026 ISP CBA in accordance with the AER’s CBA Guidelines.) | ElectraNet | Class 5b(±50%) | 434 | Long: (8 years) |
| CSA-NSA | North of existing CSA-NSA corridor | To increase transfer capability between CSA and NSA to accommodate increased renewable generation and/or increased load in NSA. | CSA-NSA Option 4 Stage 2 | Stage 2 (line upgrade – energised to 500 kV): •A new 275/500 kV substation in the vicinity of Bundey (Bundey North) with three 1500 MVA 500/275 kV transformers •A new 275 kV connection between Bundey and Bundey North •A new 500/275 kV substation at Narcoona North (in the vicinity of Narcoona) with three 1500 MVA 500/275 kV transformers •4 x new 500 kV 50 MVAr line-connected reactors at each end of Bundey North - Yunta 500 kV lines. •4 x new 500 kV 50 MVAr line-connected reactors at each end of Yunta - Narcoona North 500 kV lines. •Upgrade transformers for dynamic reactive plants at Yunta and Narcoona •Upgrade other switchgear as required at Yunta | CSA-NSA Option 4 Stage 1 | CSA to NSA | 900 | 900 | 1,459 (ElectraNet has advised that approximately \$23 million of this amount relates to approved early works costs and other incurred costs. These already incurred costs have been excluded from the 2026 ISP CBA in accordance with the AER’s CBA Guidelines.) | ElectraNet | Class 5b(±50%) | 0 | Long: (8 years) |


Flow-path augmentation option 13: 4 rows × 15 columns [Flow path augmentation options!B113:Q118]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date | Notes |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|--:|:--|:--|:--|:--|:--|
| MEL-WNV | Existing 220 kV lines between Geelong and Keilor | To increase WNV to MEL transfer capability | MEL-WNV Option 1 | • Cut both existing Geelong to Keilor 220 kV lines into Deer Park. • Replace existing Keilor 500/220kV transformers with 1000 MVA units (expected to be completed as part of asset replacement project). • Operate the three Deer Park to Keilor 220kV circuits as normally-open, with supply to Deer Park provided from Geelong. • Install minor interplant replacements to increase rating on both existing Geelong to Moorabool 220kV lines. | missing | MEL-WNV | NA | 800 | 128 | AEMO Victorian Planning | Class 5b(±50%) | 0 | Short: (3 years) | missing |
| MEL-WNV | Existing 220 kV lines between Geelong and Keilor | To increase WNV to MEL transfer capability | MEL-WNV Option 2 | • Cut both existing Geelong to Keilor 220 kV lines into Deer Park. • Replace existing Keilor 500/220kV transformers with 1000 MVA units (expected to be completed as part of asset replacement project). • Operate the three Deer Park to Keilor 220kV circuits as normally-open, with supply to Deer Park provided from Geelong. • Construct 3rd Geelong to Moorabool 220kV line. | missing | MEL-WNV | NA | 800 | 174 | AEMO Victorian Planning | Class 5b(±50%) | 7 | Short: (5 years) | missing |
| MEL-WNV | Existing 220 kV lines between Geelong and Keilor | To increase WNV to MEL transfer capability | MEL-WNV Option 3 | • A new 500 kV double circuit line from Moorabool to locality of Truganina. • A new 500 kV single circuit line from locality of Truganina to Sydenham. • A new 500 kV substation in locality of Truganina with two 500/220kV transformers, cut-in between Moorabool and Sydenham. • Two new 220 kV double circuit lines from locality of Truganina to Deer Park. • Operate the three Deer Park to Keilor 220 kV circuits as normally closed, and operate the three Geelong to Deer Park circuits as normally open. • Rebuild the three existing Deer Park to Keilor 220 kV lines as high capacity lines. | MEL-WNV Option 1 or 2 | MEL-WNV | NA | 2000 | 1330 | VicGrid | Class 5(-50% to +100%) | 90 | Long: (7 years) | Note that further assessment of this option, considering a range of future load forecasts, load distribution and generation build is being undertaken by VicGrid for replacing the existing Deer Park to Keilor three 220kV lines (Post Deer Park Cut in) with higher capacity circuits which can help facilitate generation from South West & Western Victoria and provide an alternative flow path to supply Western Melbourne Metropolitan load in the future, which could alleviate emerging future constraints at Keilor Terminal Station. |
| MEL-WNV | Existing 220 kV lines between Geelong and Keilor | To increase WNV to MEL transfer capability | MEL-WNV Option 4 | • Replacement of the existing 330/220 kV transformers at South Morang (H1 and H2) with higher rated units. • One transformer is to be in service and other is to be a hot spare to manage fault levels. • This project is to bring forward asset renewal of 330/220 kV transformers at South Morang. | missing | MEL-WNV | NA | 250 (This assumes additional generation from the north) | 70 | VicGrid | Class 5(-50% to +100%) | 0 | Short: (4 years) | There are three 330/220 kV transformers at South Morang and two transformers are in service during system normal operation. The replacement of the transformers at South Morang is also part of an active asset replacement Regulatory Investment Test for Transmission (RIT-T) being undertaken by AusNet Services. There will be further investigation to assess the differential cost and benefit of either replacing with higher capacity units or operation of 330kV/220kV transformers in parallel |


Flow-path augmentation option 14: 5 rows × 14 columns [Flow path augmentation options!B121:Q127]

| Flow path | Development path | Development driver | Option name | Augmentation description | Pre-requisite options | Forward direction power flow | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Forward direction | Notional transfer level increase (MW) Note: Same increase applies to all transfer limit conditions (Peak demand, Summer typical and Winter reference) — Reverse direction | Indicative cost estimate  (\$2025, \$ million) | Cost estimate source | Cost estimate class | Easement length (km) | Lead time or earliest in service date |
|:--|:--|:--|:--|:--|:--|:--|--:|:--|--:|:--|:--|--:|:--|
| SEV-MEL | Existing SEV-MEL path | To increase transfer capability from SEV to MEL | SEV-MEL Option 1 | • Install a third 1000 MVA 500/220kV transformer at Rowville on bus 3-4 group. | Post Yallourn power station closure. Latrobe Valley modified parallel mode switching configuration and inter-trip protection scheme to prevent overloads on Hazelwood-Yallourn 220 kV lines or Hazelwood 500/220 kV transformers. | SEV-MEL | 1000 | NA | 70 | VicGrid | Class 5(-50% to +100%) | 0 | Short: (5 years) |
| SEV-MEL | Existing SEV-MEL path | To increase transfer capability from SEV to MEL | SEV-MEL Option 2 | • Install a third 1000 MVA 500/220kV transformer at Rowville on bus 3-4 group. • Install series impedance on the Hazelwood 500/220 kV transformers. | Post Yallourn power station closure. Latrobe Valley modified parallel mode switching configuration and inter-trip protection scheme to prevent overloads on Hazelwood-Yallourn 220 kV lines or Hazelwood 500/220 kV transformers. | SEV-MEL | 2700 | NA | 350 | VicGrid | Class 5(-50% to +100%) | 0 | Short: (5 years) |
| SEV-MEL | Existing SEV-MEL path | To increase transfer capability from SEV to MEL | SEV-MEL Option 3 | • Install 2nd 1000 MVA 500/220kV transformer at Cranbourne. • Transfer existing Rowville 500/220kV A2 transformer from bus group 1-2 to bus 3-4 group. • Tie in the existing Hazelwood to Rowville 500 kV (No.3) circuit at Cranbourne. | Post Yallourn power station closure. Latrobe Valley modified parallel mode switching configuration and inter-trip protection scheme to prevent overloads on Hazelwood-Yallourn 220 kV lines or Hazelwood 500/220 kV transformers. | SEV-MEL | 650 | NA | 90 | VicGrid | Class 5(-50% to +100%) | 0 | Short: (4 years) |
| SEV-MEL | Existing SEV-MEL path | To increase transfer capability from SEV to MEL | SEV-MEL Option 4 | • Install 2nd 1000 MVA 500/220kV transformer at Cranbourne. • Transfer existing Rowville 500/220kV A2 transformer from bus group 1-2 to bus 3-4 group. • Series impedance on the Hazelwood 500/220 kV transformers. | Post Yallourn power station closure. Latrobe Valley modified parallel mode switching configuration and inter-trip protection scheme to prevent overloads on Hazelwood-Yallourn 220 kV lines or Hazelwood 500/220 kV transformers. | SEV-MEL | 2500 | NA | 350 | VicGrid | Class 5(-50% to +100%) | 0 | Short: (5 years) |
| SEV-MEL | Existing SEV-MEL path | To increase transfer capability from SEV to MEL | SEV-MEL Option 5 | Install a second Hazelwood to Yallourn 220 kV double circuit line | Post Yallourn power station closure. Latrobe Valley modified parallel mode switching configuration. | SEV-MEL | 400 | NA | 100 | VicGrid | Class 5(-50% to +100%) | 10 | Short: (2 years) |


### Reader selection

The option blocks above are read as one window rather than block by block.
The selection and the option-row total come from the registered `SourceSpec`
and the parsed blocks themselves.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_augmentation_options_selection = let
    spec = ParseISP.source_spec(:flow_path_augmentation_options, 2026)
    blocks = flow_path_augmentation_options_flow_path_augmentation_options
    (
        frame -> rename(
            frame,
            Pair.(names(frame), ["Reader selection", "Option blocks", "Option rows"]),
        )
    )(
        DataFrame(
            selection = ["$(spec.worksheet)!$(spec.cell_range)"],
            blocks = [length(blocks)],
            option_rows = [sum(size(block)[1] for block in blocks)],
        ),
    )
end
````

```@raw html
</details>
```

| Reader selection | Option blocks | Option rows |
|:--|--:|--:|
| Flow path augmentation options!B11:Q127 | 14 | 62 |


## How ParseISP uses it

`static+schedule`. Read by `read_isp2026_flow_path_augmentation_options`.

Each option with a nonzero direct transfer contribution becomes its own Line, separate
from every baseline Line. HumeLink, whose increase the [uplift table](network-capability.md#Committed-project-transfer-capability-uplift) already applies to
the baseline Line, and options with no direct transfer contribution are not represented
as separate Lines. An option [stays at zero capacity until it is built](../../../tutorials/reading-schedules.md#A-step-from-a-network-upgrade), then takes its
increase on the build date. Committed and anticipated options in the project timing
table (Project Marinus Stage 1 and the New England REZ Network Infrastructure Project)
are built on their service date in every scenario; other options are built when the
selected Core CDP commissions them. An option the CDP never selects stays zero for the
whole horizon. SQ-CQ Option 7 adds 685 MW in peak and summer but 250 MW in winter,
following the 2026 ISP PLEXOS models rather than the same increase in every season.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
