```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/new_electrolyser_data_summary.jl"
```

# 2026 ISP: New Electrolyser Data Summary

## What this is

The `New Electrolyser Data Summary` worksheet summarises the location, technical data, and costs of each new entrant electrolyser, calculated from other worksheets.
The build cost, the fixed operating cost (`FOM`), and the connection cost already include the factor in the column `Locational Cost Factors`, so multiplying them by it again counts it twice.
The build cost is also reduced by the 5% auxiliary load, so it is lower than the cost in [Build costs](build-costs.md) multiplied by the factor.
The build cost and the pipeline cost are for Step Change in FY2025–26, and the connection cost does not depend on the scenario or the year, although its header names both.
The balance of plant, the WACC, and the minimum utilisation factor are fractions although their headers say `%`, so 0.054 is 5.4%.


## How it is read

### Generator Summary - New Entrants Electrolyser

The table is in `New Electrolyser Data Summary!B5:AQ67`, its title is in `B2:AQ2`, and its notes are in `B5:AQ7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
new_electrolyser_data_summary_new_electrolyser_data_summary = parse_table_set(
    "New Electrolyser Data Summary",
    "Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers";
    title_range = "B2:AQ2",
    note_ranges = ["B5:AQ7"],
    table_range = "B5:AQ67",
    header_rows = 3,
)
show_table(new_electrolyser_data_summary_new_electrolyser_data_summary)
````

```@raw html
</details>
```

Generator Summary - New Entrants Electrolyser; scenario-dependent columns use row 6 scenario labels and row 7 financial-year headers: 60 rows × 41 columns [New Electrolyser Data Summary!B5:AQ67] (showing first 10 of 60 rows)

| IASR ID | Electrolyser | Technology Type | Fuel Type | Region | Sub-region | REZ location | REZ ID | Status | Regional build cost zone | Maximum capacity (MW) | Seasonal rating — Summer peak rating (% of nameplate) | Seasonal rating — Summer typical rating (% of nameplate) | Seasonal rating — Winter rating (% of nameplate) | Min Stable Level (% of nameplate) | Maintenance - Proportion of time out (%) | Maintenance - Equivalent average days per year on planned outage | Forced Outage Rate (%) — Full outage (% of time) — 2025-26 | Forced Outage Rate (%) — Partial outage (% of time) — 2025-26 | Mean time to repair (hrs) — Full outage MTTR (hrs) — 2025-26 | Mean time to repair (hrs) — Partial outage MTTR (hrs) — 2025-26 | Derating Factor (%) — Partial Outage Derating Factor (%) — 2025-26 | Locational Cost Factors | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Scope 1 Emissions (kg/MWh) — Step Change — 2025-26 | MLF | Auxiliary load (% of nameplate capacity) | Expected Closure Year (Calendar year) | Retirement / Rehabilitation cost (\$/MW) | Build cost (\$/kW) — Step Change — 2025-26 | Associated Pipeline Cost (\$/kW) — Step Change — 2025-26 | Connection cost (\$/kW) — Accelerated Transition — 2027-28 | Efficient Level of System Strength Cost (\$/kW) — 2027-28 | Balance of Plant consumption (%) — Step Change | WACC (%) — Step Change | Total lead time (years) | Economic life (years) | Technical life (years) | Minimum Capacity/Utilization Factor (%) — 2037-38 |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|--:|--:|--:|--:|:--|--:|--:|--:|--:|--:|--:|
| N1 to NNSW Flexible Electrolyser Piped for Domestic | N1 to NNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | NNSW | North West NSW | N1 | New Entrant | N1 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.1246 | 56.3432 | 0 | 0 | 0 | 0.8387 | 5 | At the end of technical life | 173500 | 2243.5908 | 457.55 | 114.1502 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N2 to NNSW Flexible Electrolyser Piped for Domestic | N2 to NNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | NNSW | New England | N2 | New Entrant | N2 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.1191 | 56.0664 | 0 | 0 | 0 | 0.8149 | 5 | At the end of technical life | 173500 | 2232.5667 | 32.68 | 113.5893 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N3 to CNSW Flexible Electrolyser Piped for Domestic | N3 to CNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | CNSW | Central-West Orana | N3 | New Entrant | N3 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.1395 | 57.0877 | 0 | 0 | 0 | 0.9793 | 5 | At the end of technical life | 173500 | 2273.2375 | 5260.17 | 115.6585 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N3 to SNW Flexible Electrolyser Piped for Domestic | N3 to SNW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | CNSW | Central-West Orana | N3 | New Entrant | N3 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.1395 | 57.0877 | 0 | 0 | 0 | 0.9793 | 5 | At the end of technical life | 173500 | 2273.2375 | 5429.82 | 115.6585 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N6 to SNSW Flexible Electrolyser Piped for Domestic | N6 to SNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | SNSW | Wagga Wagga | N6 | New Entrant | N6 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.0537 | 52.7892 | 0 | 0 | 0 | 0.9187 | 5 | At the end of technical life | 173500 | 2102.0694 | 2895.9 | 106.9498 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N8 to SNSW Flexible Electrolyser Piped for Domestic | N8 to SNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | SNSW | Cooma-Monaro | N8 | New Entrant | N8 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.1439 | 57.3099 | 0 | 0 | 0 | 0.9814 | 5 | At the end of technical life | 173500 | 2282.0848 | 1809.94 | 116.1087 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N9a to CNSW Flexible Electrolyser Piped for Domestic | N9a to CNSW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | CNSW | Hunter-Central Coast | N9a | New Entrant | N9a | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.0461 | 52.4107 | 0 | 0 | 0 | 0.923 | 5 | At the end of technical life | 173500 | 2086.9993 | 1990.93 | 106.1831 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N9b to SNW Flexible Electrolyser Piped for Domestic | N9b to SNW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | SNW | Hunter-Central Coast | N9b | New Entrant | N9b | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.0461 | 52.4107 | 0 | 0 | 0 | 0.923 | 5 | At the end of technical life | 173500 | 2086.9993 | 1990.93 | 106.1831 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| N12 to SNW Flexible Electrolyser Piped for Domestic | N12 to SNW Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | NSW | SNW | Illawarra | N12 | New Entrant | N12 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.0261 | 51.4086 | 0 | 0 | 0 | 0.9893 | 5 | At the end of technical life | 173500 | 2047.0932 | 1447.95 | 104.1527 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |
| Q1 to NQ Flexible Electrolyser Piped for Domestic | Q1 to NQ Flexible Electrolyser Piped for Domestic | Alkaline Electrolyser | Electricity | QLD | NQ | Far North QLD | Q1 | New Entrant | Q1 | 1 | 100 | 100 | 100 | 0.1 | 4.1096 | 15 | 0 | 0 | 0 | 0 | 0 | 1.0892 | 54.5694 | 0 | 0 | 0 | 0.9516 | 5 | At the end of technical life | 173500 | 2172.9556 | 13729.15 | 131.0489 | not found | 0.054 | 0.08 | 5 | 10 | 25 | 0.678 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
