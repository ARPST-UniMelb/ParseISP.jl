```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/summary_mapping.jl"
```

# 2026 ISP: Summary Mapping

## What this is

The `Summary Mapping` worksheet lists the identifiers, technology, location, status, and worksheet lookup keys of generators, storage, consumer energy resources, and new entrant electrolysers.
AEMO's capacity outlook model gave several committed and anticipated batteries the fixed operating cost of another duration, and this worksheet has the corrected durations (`Summary Mapping!C733`).


## How it is read

### Existing, committed, and anticipated asset mapping

The table is in `Summary Mapping!B4:AF732`, its title is in `B2:AF2`, and its notes are in `B733:AF733`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_existing_committed_and_anticipated_asset_mapping = parse_table_set(
    "Summary Mapping",
    "Existing, committed, and anticipated asset mapping";
    title_range = "B2:AF2",
    note_ranges = ["B733:AF733"],
    table_range = "B4:AF732",
    header_rows = 3,
    require_first_column = true,
)
show_table(summary_mapping_existing_committed_and_anticipated_asset_mapping)
````

```@raw html
</details>
```

Existing, committed, and anticipated asset mapping: 726 rows × 31 columns [Summary Mapping!B4:AF732] (showing first 10 of 726 rows)

| RowID | IASR ID / DLT names | Power Station | Technology Type | Region | Sub-region | REZ Location | REZ ID | Status | Regional build cost zone | Uptake | Fuel type | Fuel cost mapping | Maintenance duration (%) | Forced outage rate — Full outage (% of time) | Forced outage rate — Partial outage (% of time) | Mean time to repair — Full outage | Mean time to repair — Partial outage | Minimum load (MW) | Maximum capacity factor (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | Pumping efficiency (%) | MLF | Auxiliary load (%) | Connection cost — Technology | Connection cost — Region | Build limit — Technology | Build limit — Region | Total lead time |
|--:|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| 7 | BW01 | Bayswater | Steam Sub Critical | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | BW01 | Black Coal | Bayswater | Black Coal | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | BW01 | Not Applicable | Bayswater | Bayswater | Bayswater | Not Applicable | Bayswater | Black Coal NSW | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 8 | BW02 | Bayswater | Steam Sub Critical | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | BW02 | Black Coal | Bayswater | Black Coal | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | BW02 | Not Applicable | Bayswater | Bayswater | Bayswater | Not Applicable | Bayswater | Black Coal NSW | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 9 | BW03 | Bayswater | Steam Sub Critical | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | BW03 | Black Coal | Bayswater | Black Coal | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | BW03 | Not Applicable | Bayswater | Bayswater | Bayswater | Not Applicable | Bayswater | Black Coal NSW | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 10 | BW04 | Bayswater | Steam Sub Critical | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | BW04 | Black Coal | Bayswater | Black Coal | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | BW04 | Not Applicable | Bayswater | Bayswater | Bayswater | Not Applicable | Bayswater | Black Coal NSW | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 11 | CALL_B_1 | Callide B | Steam Sub Critical | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | CALL_B_1 | Black Coal | Callide B | Black Coal | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | CALL_B_1 | Not Applicable | Callide B | Callide B | Callide B | Not Applicable | Callide B | Black Coal QLD | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 12 | CALL_B_2 | Callide B | Steam Sub Critical | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | CALL_B_2 | Black Coal | Callide B | Black Coal | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | CALL_B_2 | Not Applicable | Callide B | Callide B | Callide B | Not Applicable | Callide B | Black Coal QLD | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 13 | CPP_3 | Callide C | Steam Super Critical | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | CPP_3 | Black Coal | Callide C | Black Coal | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | CPP_3 | Not Applicable | Callide C | Callide C | Callide C | Not Applicable | Callide C | Black Coal QLD | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 14 | CPP_4 | Callide C | Steam Super Critical | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | CPP_4 | Black Coal | Callide C | Black Coal | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | CPP_4 | Not Applicable | Callide C | Callide C | Callide C | Not Applicable | Callide C | Black Coal QLD | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 15 | ER01 | Eraring | Steam Sub Critical | NSW | SNW | Not Applicable | Not Applicable | Existing | Not Applicable | ER01 | Black Coal | Eraring | Black Coal | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | ER01 | Not Applicable | Eraring | Eraring | Eraring | Not Applicable | Eraring | Black Coal NSW | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 16 | ER02 | Eraring | Steam Sub Critical | NSW | SNW | Not Applicable | Not Applicable | Existing | Not Applicable | ER02 | Black Coal | Eraring | Black Coal | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | ER02 | Not Applicable | Eraring | Eraring | Eraring | Not Applicable | Eraring | Black Coal NSW | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |


### Consumer energy resource mapping

The data is in `Summary Mapping!B737:AF786`, its header is in `B4:AF6`, and its title is in `B734:AF734`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_consumer_energy_resource_mapping = parse_table_set(
    "Summary Mapping",
    "Consumer energy resource mapping";
    title_range = "B734:AF734",
    note_ranges = String[],
    table_range = "B737:AF786",
    header_rows = 3,
    shared_header_range = "B4:AF6",
    require_first_column = true,
)
show_table(summary_mapping_consumer_energy_resource_mapping)
````

```@raw html
</details>
```

Consumer energy resource mapping: 50 rows × 31 columns [Summary Mapping!B737:AF786] (showing first 10 of 50 rows)

| RowID | IASR ID / DLT names | Power Station | Technology Type | Region | Sub-region | REZ Location | REZ ID | Status | Regional build cost zone | Uptake | Fuel type | Fuel cost mapping | Maintenance duration (%) | Forced outage rate — Full outage (% of time) | Forced outage rate — Partial outage (% of time) | Mean time to repair — Full outage | Mean time to repair — Partial outage | Minimum load (MW) | Maximum capacity factor (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | Pumping efficiency (%) | MLF | Auxiliary load (%) | Connection cost — Technology | Connection cost — Region | Build limit — Technology | Build limit — Region | Total lead time |
|--:|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| 737 | PV CNSW | Distributed PV CNSW | PVNSG and Rooftop PV | NSW | CNSW | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | CNSW | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV CNSW | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV CNSW | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 738 | PV NNSW | Distributed PV NNSW | PVNSG and Rooftop PV | NSW | NNSW | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | NNSW | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV NNSW | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV NNSW | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 739 | PV SNSW | Distributed PV SNSW | PVNSG and Rooftop PV | NSW | SNSW | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | SNSW | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV SNSW | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV SNSW | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 740 | PV SNW | Distributed PV SNW | PVNSG and Rooftop PV | NSW | SNW | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | SNW | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV SNW | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV SNW | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 741 | PV CQ | Distributed PV CQ | PVNSG and Rooftop PV | QLD | CQ | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | CQ | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV CQ | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV CQ | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 742 | PV GG | Distributed PV GG | PVNSG and Rooftop PV | QLD | GG | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | GG | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV GG | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV GG | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 743 | PV NQ | Distributed PV NQ | PVNSG and Rooftop PV | QLD | NQ | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | NQ | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV NQ | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV NQ | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 744 | PV SQ | Distributed PV SQ | PVNSG and Rooftop PV | QLD | SQ | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | SQ | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV SQ | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV SQ | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 745 | PV CSA | Distributed PV CSA | PVNSG and Rooftop PV | SA | CSA | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | CSA | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV CSA | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV CSA | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |
| 746 | PV NSA | Distributed PV NSA | PVNSG and Rooftop PV | SA | NSA | Not Applicable | Not Applicable | Consumer Energy Resources | Not Applicable | NSA | Solar | Solar | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable | PV NSA | Not Applicable | PVNSG and Rooftop PV | PVNSG and Rooftop PV | PVNSG and Rooftop PV | Not Applicable | Distributed PV NSA | PVNSG and Rooftop PV | Not Applicable | Not Applicable | Not Applicable | Not Applicable | Not Applicable |


### New entrant asset mapping

The data is in `Summary Mapping!B793:AF1316`, its header is in `B4:AF6`, and its title is in `B790:AF790`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_new_entrant_asset_mapping = parse_table_set(
    "Summary Mapping",
    "New entrant asset mapping";
    title_range = "B790:AF790",
    note_ranges = String[],
    table_range = "B793:AF1316",
    header_rows = 3,
    shared_header_range = "B4:AF6",
    require_first_column = true,
)
show_table(summary_mapping_new_entrant_asset_mapping)
````

```@raw html
</details>
```

New entrant asset mapping: 524 rows × 31 columns [Summary Mapping!B793:AF1316] (showing first 10 of 524 rows)

| RowID | IASR ID / DLT names | Power Station | Technology Type | Region | Sub-region | REZ Location | REZ ID | Status | Regional build cost zone | Uptake | Fuel type | Fuel cost mapping | Maintenance duration (%) | Forced outage rate — Full outage (% of time) | Forced outage rate — Partial outage (% of time) | Mean time to repair — Full outage | Mean time to repair — Partial outage | Minimum load (MW) | Maximum capacity factor (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | Pumping efficiency (%) | MLF | Auxiliary load (%) | Connection cost — Technology | Connection cost — Region | Build limit — Technology | Build limit — Region | Total lead time |
|--:|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| 793 | NQ SAT - Distributed Resources | NQ SAT - Distributed Resources | Distributed Resources Solar | QLD | NQ | Not Applicable | Not Applicable | New Entrant | NQ | NQ SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | NQ SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_NQ | Distributed Resources Solar | Distributed Resources Solar | NQ | Distributed Resources Solar | NQ | Distributed Resources Solar |
| 794 | CQ SAT - Distributed Resources | CQ SAT - Distributed Resources | Distributed Resources Solar | QLD | CQ | Not Applicable | Not Applicable | New Entrant | CQ | CQ SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | CQ SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_CQ | Distributed Resources Solar | Distributed Resources Solar | CQ | Distributed Resources Solar | CQ | Distributed Resources Solar |
| 795 | GG SAT - Distributed Resources | GG SAT - Distributed Resources | Distributed Resources Solar | QLD | GG | Not Applicable | Not Applicable | New Entrant | GG | GG SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | GG SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_GG | Distributed Resources Solar | Distributed Resources Solar | GG | Distributed Resources Solar | GG | Distributed Resources Solar |
| 796 | SQ SAT - Distributed Resources | SQ SAT - Distributed Resources | Distributed Resources Solar | QLD | SQ | Not Applicable | Not Applicable | New Entrant | SQ | SQ SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | SQ SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_SQ | Distributed Resources Solar | Distributed Resources Solar | SQ | Distributed Resources Solar | SQ | Distributed Resources Solar |
| 797 | NNSW SAT - Distributed Resources | NNSW SAT - Distributed Resources | Distributed Resources Solar | NSW | NNSW | Not Applicable | Not Applicable | New Entrant | NNSW | NNSW SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | NNSW SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_NNSW | Distributed Resources Solar | Distributed Resources Solar | NNSW | Distributed Resources Solar | NNSW | Distributed Resources Solar |
| 798 | CNSW SAT - Distributed Resources | CNSW SAT - Distributed Resources | Distributed Resources Solar | NSW | CNSW | Not Applicable | Not Applicable | New Entrant | CNSW | CNSW SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | CNSW SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_CNSW | Distributed Resources Solar | Distributed Resources Solar | CNSW | Distributed Resources Solar | CNSW | Distributed Resources Solar |
| 799 | SNW SAT - Distributed Resources | SNW SAT - Distributed Resources | Distributed Resources Solar | NSW | SNW | Not Applicable | Not Applicable | New Entrant | SNW | SNW SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | SNW SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_SNW | Distributed Resources Solar | Distributed Resources Solar | SNW | Distributed Resources Solar | SNW | Distributed Resources Solar |
| 800 | SNSW SAT - Distributed Resources | SNSW SAT - Distributed Resources | Distributed Resources Solar | NSW | SNSW | Not Applicable | Not Applicable | New Entrant | SNSW | SNSW SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | SNSW SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_SNSW | Distributed Resources Solar | Distributed Resources Solar | SNSW | Distributed Resources Solar | SNSW | Distributed Resources Solar |
| 801 | MEL SAT - Distributed Resources | MEL SAT - Distributed Resources | Distributed Resources Solar | VIC | MEL | Not Applicable | Not Applicable | New Entrant | MEL | MEL SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | MEL SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_VIC1 | Distributed Resources Solar | Distributed Resources Solar | MEL | Distributed Resources Solar | MEL | Distributed Resources Solar |
| 802 | SEV SAT - Distributed Resources | SEV SAT - Distributed Resources | Distributed Resources Solar | VIC | SEV | Not Applicable | Not Applicable | New Entrant | SEV | SEV SAT - Distributed Resources | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | SEV SAT - Distributed Resources | Not Applicable | Distributed Resources Solar | Distributed Resources Solar | Distributed Resources Solar | Not Applicable | NE_VIC1 | Distributed Resources Solar | Distributed Resources Solar | SEV | Distributed Resources Solar | SEV | Distributed Resources Solar |


### New entrant electrolyser mapping

The data is in `Summary Mapping!B1322:AF1381`, its header is in `B4:AF6`, and its title is in `B1319:AF1319`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_new_entrant_electrolyser_mapping = parse_table_set(
    "Summary Mapping",
    "New entrant electrolyser mapping";
    title_range = "B1319:AF1319",
    note_ranges = String[],
    table_range = "B1322:AF1381",
    header_rows = 3,
    shared_header_range = "B4:AF6",
    require_first_column = true,
)
show_table(summary_mapping_new_entrant_electrolyser_mapping)
````

```@raw html
</details>
```

New entrant electrolyser mapping: 60 rows × 31 columns [Summary Mapping!B1322:AF1381] (showing first 10 of 60 rows)

| RowID | IASR ID / DLT names | Power Station | Technology Type | Region | Sub-region | REZ Location | REZ ID | Status | Regional build cost zone | Uptake | Fuel type | Fuel cost mapping | Maintenance duration (%) | Forced outage rate — Full outage (% of time) | Forced outage rate — Partial outage (% of time) | Mean time to repair — Full outage | Mean time to repair — Partial outage | Minimum load (MW) | Maximum capacity factor (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | Pumping efficiency (%) | MLF | Auxiliary load (%) | Connection cost — Technology | Connection cost — Region | Build limit — Technology | Build limit — Region | Total lead time |
|--:|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| 1322 | N1 to NNSW Flexible Electrolyser Piped for Domestic | N1 to NNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | NNSW | North West NSW | N1 | New Entrant | N1 | N1 to NNSW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N1 | Alkaline Electrolyser | Alkaline Electrolyser | N1 | Alkaline Electrolyser | N1 | Alkaline Electrolyser |
| 1323 | N2 to NNSW Flexible Electrolyser Piped for Domestic | N2 to NNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | NNSW | New England | N2 | New Entrant | N2 | N2 to NNSW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N2 | Alkaline Electrolyser | Alkaline Electrolyser | N2 | Alkaline Electrolyser | N2 | Alkaline Electrolyser |
| 1324 | N3 to CNSW Flexible Electrolyser Piped for Domestic | N3 to CNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | CNSW | Central-West Orana | N3 | New Entrant | N3 | N3 to CNSW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N3 | Alkaline Electrolyser | Alkaline Electrolyser | N3 | Alkaline Electrolyser | N3 | Alkaline Electrolyser |
| 1325 | N3 to SNW Flexible Electrolyser Piped for Domestic | N3 to SNW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | CNSW | Central-West Orana | N3 | New Entrant | N3 | N3 to SNW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N3 | Alkaline Electrolyser | Alkaline Electrolyser | N3 | Alkaline Electrolyser | N3 | Alkaline Electrolyser |
| 1326 | N6 to SNSW Flexible Electrolyser Piped for Domestic | N6 to SNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | SNSW | Wagga Wagga | N6 | New Entrant | N6 | N6 to SNSW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N6 | Alkaline Electrolyser | Alkaline Electrolyser | N6 | Alkaline Electrolyser | N6 | Alkaline Electrolyser |
| 1327 | N8 to SNSW Flexible Electrolyser Piped for Domestic | N8 to SNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | SNSW | Cooma-Monaro | N8 | New Entrant | N8 | N8 to SNSW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N8 | Alkaline Electrolyser | Alkaline Electrolyser | N8 | Alkaline Electrolyser | N8 | Alkaline Electrolyser |
| 1328 | N9a to CNSW Flexible Electrolyser Piped for Domestic | N9a to CNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | CNSW | Hunter-Central Coast | N9a | New Entrant | N9a | N9a to CNSW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N9a | Alkaline Electrolyser | Alkaline Electrolyser | N9a | Alkaline Electrolyser | N9a | Alkaline Electrolyser |
| 1329 | N9b to SNW Flexible Electrolyser Piped for Domestic | N9b to SNW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | SNW | Hunter-Central Coast | N9b | New Entrant | N9b | N9b to SNW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N9b | Alkaline Electrolyser | Alkaline Electrolyser | N9b | Alkaline Electrolyser | N9b | Alkaline Electrolyser |
| 1330 | N12 to SNW Flexible Electrolyser Piped for Domestic | N12 to SNW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | NSW | SNW | Illawarra | N12 | New Entrant | N12 | N12 to SNW Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | N12 | Alkaline Electrolyser | Alkaline Electrolyser | N12 | Alkaline Electrolyser | N12 | Alkaline Electrolyser |
| 1331 | Q1 to NQ Flexible Electrolyser Piped for Domestic | Q1 to NQ Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | QLD | NQ | Far North QLD | Q1 | New Entrant | Q1 | Q1 to NQ Flexible Electrolyser Piped for Domestic | Electricity | Electricity | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Alkaline Electrolyser | Alkaline Electrolyser | Alkaline Electrolyser | Not Applicable | Q1 | Alkaline Electrolyser | Alkaline Electrolyser | Q1 | Alkaline Electrolyser | Q1 | Alkaline Electrolyser |


## How ParseISP uses it

The named-asset and new-entrant sections give the identities, locations, and classifications of the assets in `Generator` and `ESS`.
They also link each asset to its parameter rows in the other worksheets ([Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
