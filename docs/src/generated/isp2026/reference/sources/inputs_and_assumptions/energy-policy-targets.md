```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/energy_policy_targets.jl"
```

# 2026 ISP: Energy Policy Targets

## What this is

`Energy Policy Targets`. Target renewable settings for NEM-wide, Queensland, New South Wales, Victoria, South Australia and Tasmania energy policy targets.


## How it is read

### Powering Australia Plan renewable generation share target (82%) for FY2029-30

Table set ranges: title `Energy Policy Targets!C15:E15`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D16:E17`, `Energy Policy Targets!D22:E30`; table `Energy Policy Targets!D19:E20`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_powering_australia_plan_2030_target = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan renewable generation share target (82%) for FY2029-30";
    title_range = "C15:E15",
    note_ranges = ["B4:B5", "D16:E17", "D22:E30"],
    table_range = "D19:E20",
)
show_table(energy_policy_targets_powering_australia_plan_2030_target)
````

```@raw html
</details>
```

Powering Australia Plan renewable generation share target (82%) for FY2029-30: 1 rows × 2 columns [Energy Policy Targets!D19:E20]

| Financial year | All scenarios |
|:--|--:|
| 2029-30 | 0.82 |


### Capacity Investment Scheme minimum generation capacity targets (MW) by jurisdiction for 2030

Table set ranges: title `Energy Policy Targets!D55:F55`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!C32:F32`, `Energy Policy Targets!D33:F54`; table `Energy Policy Targets!D56:F62`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_capacity_investment_scheme_generation_target = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme minimum generation capacity targets (MW) by jurisdiction for 2030";
    title_range = "D55:F55",
    note_ranges = ["B4:B5", "C32:F32", "D33:F54"],
    table_range = "D56:F62",
)
show_table(energy_policy_targets_capacity_investment_scheme_generation_target)
````

```@raw html
</details>
```

Capacity Investment Scheme minimum generation capacity targets (MW) by jurisdiction for 2030: 6 rows × 3 columns [Energy Policy Targets!D56:F62]

| Financial year | 2029-30 | Notes |
|:--|--:|:--|
| New South Wales | 7100 | Represents state-level cumulative generation allocation |
| Queensland | 628 | Although QLD is not allocated a cumulative generation allocation, 628 MW of capacity has been awarded under Tender 1 |
| South Australia | 1200 | Represents state-level cumulative generation allocation |
| Tasmania | 1200 | Represents state-level cumulative generation allocation |
| Victoria - Solar | 1500 | Represents 1044 MW awarded in Tender 1, and the maximum cap of 750 MW allowed under Tender 4. |
| Victoria - Wind | 3500 | Represents 600 MW of capacity awarded in Tender 1, 650 MW under Tender 4, and the remainder of capacity to reach the cumulative generation allocation for Victoria of 5 GW (both wind and solar) |


### Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction

Table set ranges: title `Energy Policy Targets!D88:G88`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!C65:G65`, `Energy Policy Targets!D66:G87`; table `Energy Policy Targets!D89:G93`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_capacity_investment_scheme_clean_dispatchable_capacity_target =
    parse_table_set(
        "Energy Policy Targets",
        "Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction";
        title_range = "D88:G88",
        note_ranges = ["B4:B5", "C65:G65", "D66:G87"],
        table_range = "D89:G93",
    )
show_table(
    energy_policy_targets_capacity_investment_scheme_clean_dispatchable_capacity_target,
)
````

```@raw html
</details>
```

Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction: 4 rows × 4 columns [Energy Policy Targets!D89:G93]

| Financial year | Power Capacity (MW) | Energy Capacity (MWh) | Notes |
|:--|--:|--:|:--|
| NEM-wide (MW) | 6745 | 27105 | Represents remaining NEM-wide capacity not covered by the minimum state-level storage capacity targets to reach 11.23 GW (the allocated NEM share of the target). |
| New South Wales (MW) | 1850 | 7400 | Represents the NSW CIS Pilot (550 MW) and 1.3 GW of capacity under the cumulative state-level dispatchable allocation |
| South Australia (MW) | 930 | 3720 | Cumulative state-level dispatchable allocation |
| Victoria (MW) | 1700 | 6800 | Cumulative state-level dispatchable allocation |


### Large-scale Renewable Energy Target annual generation target (GWh)

Table set ranges: title `Energy Policy Targets!D108:E108`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!C96:E96`, `Energy Policy Targets!D97:E107`; table `Energy Policy Targets!D109:E110`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_large_scale_renewable_energy_target = parse_table_set(
    "Energy Policy Targets",
    "Large-scale Renewable Energy Target annual generation target (GWh)";
    title_range = "D108:E108",
    note_ranges = ["B4:B5", "C96:E96", "D97:E107"],
    table_range = "D109:E110",
)
show_table(energy_policy_targets_large_scale_renewable_energy_target)
````

```@raw html
</details>
```

Large-scale Renewable Energy Target annual generation target (GWh): 1 rows × 2 columns [Energy Policy Targets!D109:E110]

| Financial year | 2029-30 |
|:--|--:|
| All scenarios | 33000 |


### NSW Electricity Infrastructure Roadmap

Three physical tables share the Roadmap policy context; each is read as its own table set.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_nsw_electricity_infrastructure_roadmap = [
    parse_table_set(
        "Energy Policy Targets",
        "New South Wales Electricity Infrastructure Roadmap minimum VRE generation target (GWh) by financial year";
        title_range = "D130:N130",
        note_ranges = ["B4:B5", "D115:N128"],
        table_range = "D131:N133",
    ),
    parse_table_set(
        "Energy Policy Targets",
        "New South Wales Electricity Infrastructure Roadmap minimum storage capacity target (MW) by financial year";
        title_range = "D145:E145",
        note_ranges = ["B4:B5", "D116:J117", "D135:E142"],
        table_range = "D146:E147",
    ),
    parse_table_set(
        "Energy Policy Targets",
        "New South Wales Electricity Infrastructure Roadmap minimum storage capacity target (GWh) by financial year";
        title_range = "D151:J151",
        note_ranges = ["B4:B5", "D116:J117", "D135:J142"],
        table_range = "D152:J154",
    ),
]
show_table(energy_policy_targets_nsw_electricity_infrastructure_roadmap)
````

```@raw html
</details>
```

New South Wales Electricity Infrastructure Roadmap minimum VRE generation target (GWh) by financial year: 2 rows × 11 columns [Energy Policy Targets!D131:N133]

| Financial year | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW EIR Generation Target (GWh) | missing | missing | 33600 | missing | missing | missing | missing | missing | missing | missing |
| NSW IIO Modelled Generation Target (GWh) | 19042 | 29199 | 43291 | 55984 | 58671 | 67951 | 69772 | 81685 | 83342 | 88168 |


New South Wales Electricity Infrastructure Roadmap minimum storage capacity target (MW) by financial year: 1 rows × 2 columns [Energy Policy Targets!D146:E147]

| Financial year | 2029-30 |
|:--|--:|
| NSW EIR Storage Target (MW) | 2000 |


New South Wales Electricity Infrastructure Roadmap minimum storage capacity target (GWh) by financial year: 2 rows × 7 columns [Energy Policy Targets!D152:J154]

| Financial year | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 |
|:--|--:|--:|--:|--:|--:|--:|
| NSW EIR Storage Target (GWh) | missing | 16 | missing | missing | missing | 28 |
| NSW IIO Modelled Storage Target (GWh) | 10 | 16 | 23 | 29 | 36 | 42 |


### Long-term energy services agreements

Text-only source: title `C157:E157`; notes `D158:E159`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_long_term_energy_services_agreements_title =
    read_source_range("Energy Policy Targets", "C157:E157")
energy_policy_targets_long_term_energy_services_agreements_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D158:E159"]]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(158, 4, Any["Projects announced under LTESAs will be incorporated as policy-supported projects in the model. " missing; "Source:" "Tenders"])
````

### NSW Renewable Fuels Scheme

Text-only source: title `C195:E195`; notes `D196:E197`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_nsw_renewable_fuels_scheme_title =
    read_source_range("Energy Policy Targets", "C195:E195")
energy_policy_targets_nsw_renewable_fuels_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D196:E197"]]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(196, 4, Any["This is legislated to produce 8 PJ per annum of renewable energy by 2030. Its impact is included in hydrogen production trajectories for each scenario." missing; "Source:" "Renewable Fuel Scheme | NSW Climate and Energy Action"])
````

### NSW electricity landholder payment scheme

Text-only source: title `C200:E200`; notes `D201:E202`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_nsw_electricity_landholder_payment_scheme_title =
    read_source_range("Energy Policy Targets", "C200:E200")
energy_policy_targets_nsw_electricity_landholder_payment_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D201:E202"]]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(201, 4, Any["Under the Strategic Benefit Payments Scheme, private landowners hosting new high voltage transmission projects critical to the energy transformation and future of the electricity grid will be paid a set rate of \$200,000 (in real 2022 dollars) per kilometre of transmission hosted, paid out in annual instalments over 20 years. AEMO will incorporate these payments as a category in the CBA." missing; "Source:" "https://www.energyco.nsw.gov.au/sites/default/files/2023-01/overview-strategic-benefit-payments-scheme.pdf"])
````

### Queensland landholder payment scheme

Text-only source: title `C206:E206`; notes `D207:E209`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_queensland_landholder_payment_scheme_title =
    read_source_range("Energy Policy Targets", "C206:E206")
energy_policy_targets_queensland_landholder_payment_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D207:E209"]]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(207, 4, Any["Powerlink’s SuperGrid Landholder Payment Framework  offers payments to landowners that host new transmission infrastructure. To represent this framework, AEMO will apply a cost of \$230,000 (in 2023 dollars) per km of new transmission, paid out in a lump sum – noting that landholders can decide between a lump sum or annualised payments." missing; missing missing; "Source:" "https://www.powerlink.com.au/sites/default/files/2023-05/SuperGrid-Landholder-Payment-Framework.pdf"])
````

### Tasmanian landholder payment scheme

Text-only source: title `C262:E262`; notes `D263:E267`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_tasmanian_landholder_payment_scheme_title =
    read_source_range("Energy Policy Targets", "C262:E262")
energy_policy_targets_tasmanian_landholder_payment_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D263:E267"]]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(263, 4, Any[missing missing; "TasNetworks is establishing a Strategic Benefit Payments Scheme  to compensate landholders impacted by major transmission developments for the North West Transmission Developments. These payments will be in addition to those afforded under the Land Acquisition Act 1993 (Tas). Once the specific details of the Strategic Benefit Payments Scheme are finalised, AEMO will include the costs in the ISP if appropriate." missing; missing missing; missing missing; "Source:" "https://www.tasnetworks.com.au/poles-and-wires/planning-and-developments/north-west-transmission-developments/information-for-landholders"])
````

### VRET auctions

Text-only source: title `D291:E291`; notes `D292:E295`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_vret_auctions_title =
    read_source_range("Energy Policy Targets", "D291:E291")
energy_policy_targets_vret_auctions_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D292:E295"]]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(292, 4, Any["VRET1 and VRET2 announced a number of successful projects contributing to VRET." missing; "Announced projects under VRET1 and VRET2 will be incorporated  to ensure the outcomes of the auctions are delivered." missing; "Source:" "https://www.energy.vic.gov.au/renewable-energy/victorian-renewable-energy-and-storage-targets/victorian-renewable-energy-target-auction-vret2"; missing "Victorian Renewable Energy Target auction (VRET1)"])
````

### New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)

Table set ranges: title `Energy Policy Targets!D176:I176`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D162:I174`, `Energy Policy Targets!D180:I185`; table `Energy Policy Targets!D177:I179`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_rez_access_scheme = parse_table_set(
    "Energy Policy Targets",
    "New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)";
    title_range = "D176:I176",
    note_ranges = ["B4:B5", "D162:I174", "D180:I185"],
    table_range = "D177:I179",
)
show_table(energy_policy_targets_rez_access_scheme)
````

```@raw html
</details>
```

New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years): 2 rows × 6 columns [Energy Policy Targets!D177:I179]

| REZ | Utility-scale BESS maximum connection limit (GW) | Utility-scale solar PV maximum connection limit (GW) | Wind maximum connection limit (GW) | Duration of the Access Rights (years) | Limiting project |
|:--|--:|--:|--:|--:|:--|
| Central West Orana | 2.2 | 2.5 | 2.951 | 33 | Central West Orana REZ Network Infrastructure Project, Central-West Orana REZ Expansion |
| South West New South Wales | 0.705 | 0.3 | 3.26 | 15 | Project EnergyConnect, HumeLink and VNI West |


### New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year

Table set ranges: title `Energy Policy Targets!C187:F187`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D188:F190`; table `Energy Policy Targets!D192:E193`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_nsw_roadmap_tender_7_firming = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year";
    title_range = "C187:F187",
    note_ranges = ["B4:B5", "D188:F190"],
    table_range = "D192:E193",
)
show_table(energy_policy_targets_nsw_roadmap_tender_7_firming)
````

```@raw html
</details>
```

New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year: 1 rows × 2 columns [Energy Policy Targets!D192:E193]

| Financial year | Firm Capacity Target (MW) |
|:--|--:|
| 2027-28 | 500 |


### South Australia net renewable energy generation target (100%) by financial year

Table set ranges: title `Energy Policy Targets!C213:E213`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D214:E215`, `Energy Policy Targets!D220:E220`; table `Energy Policy Targets!D217:E218`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_south_australia_net_renewable_energy_generation_target =
    parse_table_set(
        "Energy Policy Targets",
        "South Australia net renewable energy generation target (100%) by financial year";
        title_range = "C213:E213",
        note_ranges = ["B4:B5", "D214:E215", "D220:E220"],
        table_range = "D217:E218",
    )
show_table(energy_policy_targets_south_australia_net_renewable_energy_generation_target)
````

```@raw html
</details>
```

South Australia net renewable energy generation target (100%) by financial year: 1 rows × 2 columns [Energy Policy Targets!D217:E218]

| Financial year | All scenarios |
|:--|--:|
| 2026-27 | 1 |


### South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year

Table set ranges: title `Energy Policy Targets!C223:E223`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D224:E226`, `Energy Policy Targets!D235:E235`; table `Energy Policy Targets!D228:E233`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_firm_energy_reliability_mechanism = parse_table_set(
    "Energy Policy Targets",
    "South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year";
    title_range = "C223:E223",
    note_ranges = ["B4:B5", "D224:E226", "D235:E235"],
    table_range = "D228:E233",
)
show_table(energy_policy_targets_firm_energy_reliability_mechanism)
````

```@raw html
</details>
```

South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year: 5 rows × 2 columns [Energy Policy Targets!D228:E233]

| Financial year | Firm Energy Target (MW) |
|:--|--:|
| 2026-27 | 2300 |
| 2027-28 | 2300 |
| 2028-29 | 2300 |
| 2029-30 | 2300 |
| 2030-31 | 2300 |


### Tasmania Renewable Energy Target

Two physical target tables are read separately.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_tasmania_renewable_energy_target = [
    parse_table_set(
        "Energy Policy Targets",
        "Tasmania Renewable Energy Target (TRET) renewable generation target (GWh) by calendar year";
        title_range = "E244:F244",
        note_ranges = ["B3:B3", "B4:B5", "D240:F242"],
        table_range = "D245:E247",
    ),
    parse_table_set(
        "Energy Policy Targets",
        "Tasmania Renewable Energy Target (TRET) — Financial-year generation targets (GWh) (notes table: labels in D258:F258 align by column with the financial years in D256:F256)";
        title_range = "D249:F249",
        note_ranges = ["B4:B5", "D252:F254", "D256:F256", "D258:F258"],
        table_range = "D256:F257",
    ),
]
show_table(energy_policy_targets_tasmania_renewable_energy_target)
````

```@raw html
</details>
```

Tasmania Renewable Energy Target (TRET) renewable generation target (GWh) by calendar year: 2 rows × 2 columns [Energy Policy Targets!D245:E247]

| Calendar year | All scenarios |
|--:|--:|
| 2030 | 15750 |
| 2040 | 21000 |


Tasmania Renewable Energy Target (TRET) — Financial-year generation targets (GWh) (notes table: labels in D258:F258 align by column with the financial years in D256:F256): 1 rows × 3 columns [Energy Policy Targets!D256:F257]

| Financial year | 2029-30 | 2039-40 |
|:--|--:|--:|
| Generation target (GWh) | 15750 | 21000 |


### Victorian Renewable Energy Target (VRET) minimum VRE share of generation (%) by calendar year

Table set ranges: title `Energy Policy Targets!D276:E276`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D272:E274`, `Energy Policy Targets!D282:E289`, `Energy Policy Targets!D291:E295`; table `Energy Policy Targets!D277:E280`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_renewable_energy_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Renewable Energy Target (VRET) minimum VRE share of generation (%) by calendar year";
    title_range = "D276:E276",
    note_ranges = ["B3:B3", "B4:B5", "D272:E274", "D282:E289", "D291:E295"],
    table_range = "D277:E280",
)
show_table(energy_policy_targets_victorian_renewable_energy_target)
````

```@raw html
</details>
```

Victorian Renewable Energy Target (VRET) minimum VRE share of generation (%) by calendar year: 3 rows × 2 columns [Energy Policy Targets!D277:E280]

| Calendar year | All scenarios |
|--:|--:|
| 2025 | 0.4 |
| 2030 | 0.65 |
| 2035 | 0.95 |


### Victorian Energy Storage Target storage capacity (GW) by calendar year

Table set ranges: title `Energy Policy Targets!C297:E297`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D298:E300`, `Energy Policy Targets!D306:E310`; table `Energy Policy Targets!D302:E304`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_energy_storage_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target storage capacity (GW) by calendar year";
    title_range = "C297:E297",
    note_ranges = ["B3:B3", "B4:B5", "D298:E300", "D306:E310"],
    table_range = "D302:E304",
)
show_table(energy_policy_targets_victorian_energy_storage_target)
````

```@raw html
</details>
```

Victorian Energy Storage Target storage capacity (GW) by calendar year: 2 rows × 2 columns [Energy Policy Targets!D302:E304]

| Calendar year | All scenarios |
|--:|:--|
| 2030 | 2.6 GW |
| 2035 | 6.3 GW |


### Victorian Offshore Wind Target generation capacity (GW) by calendar year

Table set ranges: title `Energy Policy Targets!C313:E313`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D314:E316`, `Energy Policy Targets!D323:E327`; table `Energy Policy Targets!D318:E321`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_offshore_wind_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target generation capacity (GW) by calendar year";
    title_range = "C313:E313",
    note_ranges = ["B3:B3", "B4:B5", "D314:E316", "D323:E327"],
    table_range = "D318:E321",
)
show_table(energy_policy_targets_victorian_offshore_wind_target)
````

```@raw html
</details>
```

Victorian Offshore Wind Target generation capacity (GW) by calendar year: 3 rows × 2 columns [Energy Policy Targets!D318:E321]

| Calendar year | All scenarios |
|--:|:--|
| 2032 | 2.0 GW |
| 2035 | 4.0 GW |
| 2040 | 9.0 GW |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
