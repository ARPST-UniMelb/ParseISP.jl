```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/existing_gen_data_summary.jl"
```

# 2026 ISP: Existing Gen Data Summary

## What this is

The `Existing Gen Data Summary` worksheet summarises the location, technical data, and operating costs of each existing and planned generation and storage unit, calculated from other worksheets.
The fuel price and the short-run marginal cost (`SRMC`) are for Step Change in FY2025–26, but the emissions are for Accelerated Transition in FY2025–26.
The summer peak rating is for FY2025–26, the summer typical rating for FY2032–33, and the winter rating for 2033.
The units of Eraring, for example, have 660 MW in the first and 0 MW in the other two, because they close in 2029.
The outage rates and the derating factor are fractions although the headers say `%`.
For `Dubbo GT` and 58 batteries, `not found` in the repair times and the derating factor is an error of the worksheet.
[`Generator Reliability Settings`](generator-reliability-settings.md) gives these values for `Dubbo GT` in its rows for gas and liquid fuel, and the full-outage repair time for the batteries.
The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).
[Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md) explains the subject and how ParseISP uses it.


## How it is read

### Existing generation data summary

The table is in `Existing Gen Data Summary!B10:AT738`, its title is in `B3:AT3`, and its notes are in `B4:AT7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
existing_gen_data_summary_existing_generation_data_summary = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generation data summary";
    title_range = "B3:AT3",
    note_ranges = ["B4:AT7"],
    table_range = "B10:AT738",
    header_rows = 3,
)
show_table(existing_gen_data_summary_existing_generation_data_summary)
````

```@raw html
</details>
```

Existing generation data summary: 726 rows × 45 columns [Existing Gen Data Summary!B10:AT738] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology Type | Fuel Type | Region | Sub-region | REZ Location | REZ ID | Status | Regional build cost zone | Maximum capacity (MW) | Storage capacity (MWh) | Summer peak rating (MW) — 2025-26 | Summer typical rating (MW) — 2032-33 | Winter rating (MW) — 2033 | Minimum Stable Limit | No-Load  Heat Rate | Marginal Heat Rate | Pumping efficiency (%) | Charge efficiency (%) | Discharge efficiency (%) | Allowable max state of charge (%) | Allowable min state of charge (%) | Round trip efficiency (%) | Annual degradation (%) | Max Ramp Up (MW/min) | Max Ramp Down (MW/min) | Maintenance - Proportion of time out (%) | Maintenance - Equivalent average days per year on planned outage | Forced Outage Rate (%) — Full outage (% of time) — 2025-26 | Forced Outage Rate (%) — Partial outage (% of time) — 2025-26 | Mean time to repair (hrs) — Full outage MTTR (hrs) — 2025-26 | Mean time to repair (hrs) — Partial outage MTTR (hrs) — 2025-26 | Derating Factor (%) — Partial Outage Derating Factor (%) — 2025-26 | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ) — Step Change — 2025-26 | Scope 1 Emissions (kg/MWh) — Accelerated Transition — 2025-26 | MLF | Auxiliary load (% of nameplate capacity) | SRMC (\$/MWh) | Expected Closure Year (Calendar year) | Retirement / Rehabilitation cost (\$/MW) | Fault Level Replacement Cost (\$M) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| BW01 | Bayswater | Steam Sub Critical | Black Coal | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | 660 | 0 | 630 | 660 | 660 | 170 | 540 | 9.2338 | not found | not found | not found | not found | not found | not found | not found | 5 | 5 | 5.4795 | 20 | 0.0533 | 0.3052 | 148.7062 | 27.5323 | 0.1865 | 28 | 8 | 10.0519 | 4.1241 | 879.8822 | 0.9637 | 5.7918 | 49.4553 | 2033 | 254000 | 112.7014 |
| BW02 | Bayswater | Steam Sub Critical | Black Coal | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | 685 | 0 | 655 | 685 | 685 | 170 | 540 | 9.2636 | not found | not found | not found | not found | not found | not found | not found | 5 | 5 | 5.4795 | 20 | 0.0533 | 0.3052 | 148.7062 | 27.5323 | 0.1865 | 28 | 8 | 10.0519 | 4.1241 | 879.8822 | 0.9637 | 5.7918 | 49.4553 | 2033 | 254000 | 116.9704 |
| BW03 | Bayswater | Steam Sub Critical | Black Coal | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | 685 | 0 | 655 | 685 | 685 | 170 | 540 | 9.2636 | not found | not found | not found | not found | not found | not found | not found | 5 | 5 | 5.4795 | 20 | 0.0533 | 0.3052 | 148.7062 | 27.5323 | 0.1865 | 28 | 8 | 10.0519 | 4.1241 | 879.8822 | 0.9637 | 5.7918 | 49.4553 | 2033 | 254000 | 116.9704 |
| BW04 | Bayswater | Steam Sub Critical | Black Coal | NSW | CNSW | Not Applicable | Not Applicable | Existing | Not Applicable | 685 | 0 | 655 | 685 | 685 | 170 | 540 | 9.2636 | not found | not found | not found | not found | not found | not found | not found | 5 | 5 | 5.4795 | 20 | 0.0533 | 0.3052 | 148.7062 | 27.5323 | 0.1865 | 28 | 8 | 10.0519 | 4.1241 | 879.8822 | 0.9637 | 5.7918 | 49.4553 | 2033 | 254000 | 116.9704 |
| CALL_B_1 | Callide B | Steam Sub Critical | Black Coal | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | 350 | 0 | 325 | 0 | 0 | 140 | 504 | 8.6263 | not found | not found | not found | not found | not found | not found | not found | 4 | 4 | 5.4795 | 20 | 0.0927 | 0.2044 | 153.2103 | 49.0924 | 0.2686 | 38 | 7 | 10.0663 | 3.3197 | 937.0312 | 0.9252 | 6.671 | 40.4166 | 2031 | 254000 | 59.7659 |
| CALL_B_2 | Callide B | Steam Sub Critical | Black Coal | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | 350 | 0 | 325 | 0 | 0 | 140 | 504 | 8.6263 | not found | not found | not found | not found | not found | not found | not found | 4 | 4 | 5.4795 | 20 | 0.0927 | 0.2044 | 153.2103 | 49.0924 | 0.2686 | 38 | 7 | 10.0663 | 3.3197 | 937.0312 | 0.9252 | 6.671 | 40.4166 | 2031 | 254000 | 59.7659 |
| CPP_3 | Callide C | Steam Super Critical | Black Coal | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | 424 | 0 | 424 | 466 | 466 | 170 | 612 | 8.4527 | not found | not found | not found | not found | not found | not found | not found | 4 | 4 | 5.4795 | 20 | 0.0927 | 0.2044 | 153.2103 | 49.0924 | 0.2686 | 52 | 8 | 9.8961 | 3.3197 | 863.4432 | 0.9222 | 6.671 | 40.8516 | 2051 | 247000 | 72.4021 |
| CPP_4 | Callide C | Steam Super Critical | Black Coal | QLD | CQ | Not Applicable | Not Applicable | Existing | Not Applicable | 420 | 0 | 0 | 466 | 466 | 126 | 453.6 | 8.8161 | not found | not found | not found | not found | not found | not found | not found | 4 | 4 | 5.4795 | 20 | 0.0927 | 0.2044 | 153.2103 | 49.0924 | 0.2686 | 52 | 8 | 9.8961 | 3.3197 | 863.4432 | 0.9222 | 6.671 | 40.8516 | 2051 | 247000 | 71.719 |
| ER01 | Eraring | Steam Sub Critical | Black Coal | NSW | SNW | Not Applicable | Not Applicable | Existing | Not Applicable | 720 | 0 | 660 | 0 | 0 | 180 | 648 | 9.2586 | not found | not found | not found | not found | not found | not found | not found | 5 | 5 | 5.4795 | 20 | 0.0533 | 0.3052 | 148.7062 | 27.5323 | 0.1865 | 28 | 8 | 10.1586 | 7.0161 | 866.6694 | 0.9846 | 5.7918 | 79.2735 | 2029 | 254000 | 122.9469 |
| ER02 | Eraring | Steam Sub Critical | Black Coal | NSW | SNW | Not Applicable | Not Applicable | Existing | Not Applicable | 720 | 0 | 660 | 0 | 0 | 180 | 648 | 9.2586 | not found | not found | not found | not found | not found | not found | not found | 5 | 5 | 5.4795 | 20 | 0.0533 | 0.3052 | 148.7062 | 27.5323 | 0.1865 | 28 | 8 | 10.1586 | 7.0161 | 866.6694 | 0.9846 | 5.7918 | 79.2735 | 2029 | 254000 | 122.9469 |


## How ParseISP uses it

ParseISP takes the values of existing and planned units from the original worksheets, such as `Generator.hrate` from [`Heat rates`](heat-rates.md), `Generator.cfuel` from [`Fuel Price Summary`](fuel-price-summary.md), and `Generator.fullout` from [`Generator Reliability Settings`](generator-reliability-settings.md).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
