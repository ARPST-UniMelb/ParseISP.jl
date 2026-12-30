```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/new_entrant_data_summary.jl"
```

# 2026 ISP: New Entrant Data Summary

## What this is

The `New Entrant Data Summary` worksheet summarises the location, technical data, and costs of each new generation and storage option, calculated from other worksheets.
The build cost, the fuel price, and the emissions are for Step Change, but each for a different year, which the header gives, and the WACC is for Accelerated Transition.
The operating costs, the build cost, the connection cost, and the system strength cost already include the factor in the column `Locational Cost Factors`, so multiplying them by it again counts it twice.
Only the build cost of `BOTN - Cethana - 20h` does not include it.
The build cost is also reduced by the auxiliary load, so it is lower than the cost in [Build costs](build-costs.md) multiplied by the factor.
The emissions of gas generators already include the biomethane factor.
The outage rates and the WACC are fractions although their headers say `%`, so 0.08 is 8%.
The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).
[Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md) explains the subject and how ParseISP uses it.


## How it is read

### New entrant data summary

The table is in `New Entrant Data Summary!B9:BB535`, its title is in `B3:BB3`, and its notes are in `B4:BB5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
new_entrant_data_summary_new_entrant_data_summary = parse_table_set(
    "New Entrant Data Summary",
    "New entrant data summary";
    title_range = "B3:BB3",
    note_ranges = ["B4:BB5"],
    table_range = "B9:BB535",
    header_rows = 3,
)
show_table(new_entrant_data_summary_new_entrant_data_summary)
````

```@raw html
</details>
```

New entrant data summary: 524 rows × 53 columns [New Entrant Data Summary!B9:BB535] (showing first 10 of 524 rows)

| IASR ID | Power Station | Technology Type | Fuel Type | Region | Sub-region | REZ location | REZ ID | Status | Regional build cost zone | Maximum capacity (MW) | Storage capacity (hours) | Seasonal rating — Summer peak rating (% of nameplate) | Seasonal rating — Summer typical rating (% of nameplate) | Seasonal rating — Winter rating (% of nameplate) | Min Stable Level (% of nameplate) | No-Load  Heat Rate | Marginal Heat Rate | Pumping efficiency (%) | Charge efficiency (%) | Discharge efficiency (%) | Allowable max state of charge (%) | Allowable min state of charge (%) | Round trip efficiency (%) | Annual degradation (%) | Max Ramp Up (MW/min) | Max Ramp Down (MW/min) | Maintenance - Proportion of time out (%) | Maintenance - Equivalent average days per year on planned outage | Forced Outage Rate (%) — Full outage (% of time) — 2025-26 | Forced Outage Rate (%) — Partial outage (% of time) — 2025-26 | Mean time to repair (hrs) — Full outage MTTR (hrs) — 2025-26 | Mean time to repair (hrs) — Partial outage MTTR (hrs) — 2025-26 | Derating Factor (%) — Partial Outage Derating Factor (%) — 2025-26 | Locational Cost Factors | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ)1 — Step Change — 2025-26 | Scope 1 Emissions (kg/MWh) — Step Change — 2033-34 | MLF | Auxiliary load (% of nameplate capacity) | SRMC (\$/MWh) | Expected Closure Year (Calendar year) | Retirement / Rehabilitation cost (\$/MW) | Build cost (\$/kW) — Step Change — 2027-28 | Connection cost (\$/kW) — Step Change — 2027-28 | Efficient Level of System Strength Cost (\$/kW) — 2025-26 | Balance of Plant consumption (%) — Step Change | WACC (%) — Accelerated Transition | Total lead time (years) | Economic life (years) | Technical life (years) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|:--|:--|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|--:|--:|--:|--:|:--|--:|--:|--:|--:|
| NQ SAT - Distributed Resources | NQ SAT - Distributed Resources | Distributed Resources Solar | Solar | QLD | NQ | Not Applicable | Not Applicable | New Entrant | NQ | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.0862 | 13.273 | 0 | 0 | 0 | 0 | 0.9121 | 2.9 | 0 | At the end of technical life | 208000 | 1637.8574 | 214.9335 | 177.309 | Not Applicable | 0.08 | 1 | 30 | 30 |
| CQ SAT - Distributed Resources | CQ SAT - Distributed Resources | Distributed Resources Solar | Solar | QLD | CQ | Not Applicable | Not Applicable | New Entrant | CQ | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.1319 | 13.8317 | 0 | 0 | 0 | 0 | 0.9222 | 2.9 | 0 | At the end of technical life | 208000 | 1706.8029 | 223.9812 | 184.7728 | Not Applicable | 0.08 | 1 | 30 | 30 |
| GG SAT - Distributed Resources | GG SAT - Distributed Resources | Distributed Resources Solar | Solar | QLD | GG | Not Applicable | Not Applicable | New Entrant | GG | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.0968 | 13.4024 | 0 | 0 | 0 | 0 | 0.9461 | 2.9 | 0 | At the end of technical life | 208000 | 1653.8304 | 217.0297 | 179.0382 | Not Applicable | 0.08 | 1 | 30 | 30 |
| SQ SAT - Distributed Resources | SQ SAT - Distributed Resources | Distributed Resources Solar | Solar | QLD | SQ | Not Applicable | Not Applicable | New Entrant | SQ | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 12.2196 | 0 | 0 | 0 | 0 | 0.9994 | 2.9 | 0 | At the end of technical life | 208000 | 1507.8756 | 197.8762 | 163.2376 | Not Applicable | 0.08 | 1 | 30 | 30 |
| NNSW SAT - Distributed Resources | NNSW SAT - Distributed Resources | Distributed Resources Solar | Solar | NSW | NNSW | Not Applicable | Not Applicable | New Entrant | NNSW | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.0768 | 13.1585 | 0 | 0 | 0 | 0 | 0.9637 | 2.9 | 0 | At the end of technical life | 208000 | 1623.74 | 213.0809 | 175.7807 | Not Applicable | 0.08 | 1 | 30 | 30 |
| CNSW SAT - Distributed Resources | CNSW SAT - Distributed Resources | Distributed Resources Solar | Solar | NSW | CNSW | Not Applicable | Not Applicable | New Entrant | CNSW | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.0529 | 12.8658 | 0 | 0 | 0 | 0 | 0.9637 | 2.9 | 0 | At the end of technical life | 208000 | 1587.6202 | 208.341 | 171.8705 | Not Applicable | 0.08 | 1 | 30 | 30 |
| SNW SAT - Distributed Resources | SNW SAT - Distributed Resources | Distributed Resources Solar | Solar | NSW | SNW | Not Applicable | Not Applicable | New Entrant | SNW | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 12.2196 | 0 | 0 | 0 | 0 | 0.9849 | 2.9 | 0 | At the end of technical life | 208000 | 1507.8756 | 197.8762 | 163.2376 | Not Applicable | 0.08 | 1 | 30 | 30 |
| SNSW SAT - Distributed Resources | SNSW SAT - Distributed Resources | Distributed Resources Solar | Solar | NSW | SNSW | Not Applicable | Not Applicable | New Entrant | SNSW | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.0072 | 12.3076 | 0 | 0 | 0 | 0 | 0.8729 | 2.9 | 0 | At the end of technical life | 208000 | 1518.7374 | 199.3016 | 164.4135 | Not Applicable | 0.08 | 1 | 30 | 30 |
| MEL SAT - Distributed Resources | MEL SAT - Distributed Resources | Distributed Resources Solar | Solar | VIC | MEL | Not Applicable | Not Applicable | New Entrant | MEL | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 12.2196 | 0 | 0 | 0 | 0 | 0.9943 | 2.9 | 0 | At the end of technical life | 208000 | 1507.8756 | 197.8762 | 163.2376 | Not Applicable | 0.08 | 1 | 30 | 30 |
| SEV SAT - Distributed Resources | SEV SAT - Distributed Resources | Distributed Resources Solar | Solar | VIC | SEV | Not Applicable | Not Applicable | New Entrant | SEV | 1 | 0 | 100 | 100 | 100 | 0 | 0 | 0 | not found | not found | not found | not found | not found | not found | not found | Assumed sufficiently high | Assumed sufficiently high | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.0013 | 12.236 | 0 | 0 | 0 | 0 | 0.9873 | 2.9 | 0 | At the end of technical life | 208000 | 1509.8986 | 198.1417 | 163.4566 | Not Applicable | 0.08 | 1 | 30 | 30 |


## How ParseISP uses it

For new thermal generators, `Generator` contains the operating costs and three technical values of this summary.
The costs are the fuel price in `cfuel`, the `SRMC` in `cvar`, the `VOM` in `cvom`, and the `FOM` in `cfom` (in \$/MW per year).
The technical values are the emissions in `co2`, the heat rate in `hrate`, and the auxiliary load in `aux`.
In every scenario and year, `cfuel` is therefore the Step Change price of FY2025–26, and the `co2` of gas generators includes the biomethane factor of that scenario for FY2033–34 ([Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
