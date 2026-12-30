```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/energy_policy_targets.jl"
```

# 2026 ISP: Energy Policy Targets

## What this is

The `Energy Policy Targets` worksheet gives the federal and state targets for renewable generation, generation capacity, and storage in the 2026 ISP.
A target for a calendar year is for the financial year that ends in that year, so a 2030 target is for FY2029–30 (`Energy Policy Targets!B3`).
The shares are fractions, so 0.82 is 82%.
The shares of the Powering Australia Plan and the VRET count all renewable generation, including hydro, biomass, and distributed PV, although the VRET heading says VRE (`D29`, `D30`, `D288`, and `D289`).
Between the years in the tables, AEMO interpolates the targets of TAS and VIC (`D241`, `D273`, `D299`, and `D315`).

Some policies have no table:

- **Awarded projects:** AEMO's model includes the projects with a NSW long-term energy services agreement (`D158`) and the projects of the VRET auctions (`D293`).
- **Landholder payments:** AEMO adds a cost for each km of new transmission, \$200,000 in NSW, paid over 20 years in real 2022 dollars (`D201`), and \$230,000 in QLD, paid once in 2023 dollars (`D207`).


## How it is read

### Powering Australia Plan renewable generation share target (82%) for FY2029-30

The table is in `Energy Policy Targets!D19:E20`, its title is in `C15:E15`, and its notes are in `B4:B5`, `D16:E17`, and `D22:E30`.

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

The table is in `Energy Policy Targets!D56:F62`, its title is in `D55:F55`, and its notes are in `B4:B5`, `C32:F32`, and `D33:F54`.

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


Only new solar and wind farms count toward these targets (`Energy Policy Targets!D51`), and in NSW only 1.1 GW of this capacity can also count toward the Electricity Infrastructure Roadmap (`D37`).

### Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction

The table is in `Energy Policy Targets!D89:G93`, its title is in `D88:G88`, and its notes are in `B4:B5`, `C65:G65`, and `D66:G87`.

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


Only new pumped hydro, solar thermal, and batteries of at least 2 hours count toward these targets (`Energy Policy Targets!D84`).

### Large-scale Renewable Energy Target annual generation target (GWh)

The table is in `Energy Policy Targets!D109:E110`, its title is in `D108:E108`, and its notes are in `B4:B5`, `C96:E96`, and `D97:E107`.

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


The target is the same in every year until 2030 (`Energy Policy Targets!D97`).

### NSW Electricity Infrastructure Roadmap

For the two targets in GWh, AEMO uses the legislated values (`NSW EIR`) in Slower Growth, and the trajectories of the NSW Consumer Trustee (`NSW IIO`) in the other two scenarios (`Energy Policy Targets!D117`).
The storage target of 2,000 MW applies in every scenario.
AEMO applies the generation target to installed capacity multiplied by average capacity factors, so curtailed energy also counts (`D128`).
Projects that were already existing, committed, or anticipated in November 2019 do not count (`D118` and `D127`).
Batteries of 8 hours and pumped hydro of 10 hours or more count toward the storage targets, and Snowy 2.0 does not (`D116` and `D142`).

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


### New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)

The table is in `Energy Policy Targets!D177:I179`, its title is in `D176:I176`, and its notes are in `B4:B5`, `D162:I174`, and `D180:I185`.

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


The limits apply only to new projects, and only until the access rights end (`Energy Policy Targets!D173` and `D174`).
Network expansion beyond the projects in the last column raises the limits ([2025 IASR, p. 36](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=36)).

### New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year

The table is in `Energy Policy Targets!D192:E193`, its title is in `C187:F187`, and its notes are in `B4:B5` and `D188:F190`.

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


Only new batteries of any duration, gas generators, and biomass count toward this target (`Energy Policy Targets!D188` and `D189`).

### South Australia net renewable energy generation target (100%) by financial year

The table is in `Energy Policy Targets!D217:E218`, its title is in `C213:E213`, and its notes are in `B4:B5`, `D214:E215`, and `D220:E220`.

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


AEMO models this target as net exports from SA that are greater than its fossil-fuel generation (`Energy Policy Targets!D215`).

### South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year

The table is in `Energy Policy Targets!D228:E233`, its title is in `C223:E223`, and its notes are in `B4:B5`, `D224:E226`, and `D235:E235`.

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


This target is for capacity that can run for at least 8 hours at its rated output (`Energy Policy Targets!D225`).
ElectraNet advises that at most 1 GW of additional utility-scale batteries can be connected in the CSA subregion (`D235`).

### Tasmania Renewable Energy Target

The target counts all renewable generation in TAS that is connected to the NEM, including customer PV and non-scheduled generation (`Energy Policy Targets!D240`).
The two tables give the same targets by calendar year and by financial year.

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

The table is in `Energy Policy Targets!D277:E280`, its title is in `D276:E276`, and its notes are in `B3`, `B4:B5`, `D272:E274`, `D282:E289`, and `D291:E295`.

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

The table is in `Energy Policy Targets!D302:E304`, its title is in `C297:E297`, and its notes are in `B3`, `B4:B5`, `D298:E300`, and `D306:E310`.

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


Existing storage and coordinated customer batteries count toward this target, and other customer batteries do not (`Energy Policy Targets!D298` and `D310`).

### Victorian Offshore Wind Target generation capacity (GW) by calendar year

The table is in `Energy Policy Targets!D318:E321`, its title is in `C313:E313`, and its notes are in `B3`, `B4:B5`, `D314:E316`, and `D323:E327`.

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
