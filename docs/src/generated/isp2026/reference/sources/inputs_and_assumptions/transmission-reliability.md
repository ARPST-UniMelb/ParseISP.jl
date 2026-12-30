```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/transmission_reliability.jl"
```

# 2026 ISP: Transmission Reliability

## What this is

The `Transmission Reliability` worksheet gives how much of the time four interconnectors have unplanned outages, and how long a repair takes.
The rates are fractions although the header says `%`, so 0.0453 is 4.53%, and the repair times are in hours ([2025 IASR, p. 196](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=196)).
AEMO applies these rates only in its reliability forecasts (`Transmission Reliability!B4`).
[Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) gives an overview of flow paths, their limits, and upgrade options.


## How it is read

### Transmission unplanned outage rates

The table is in `Transmission Reliability!B7:E13`, and its title is in `B6:E6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
transmission_reliability_transmission_unplanned_outage_rates = parse_table_set(
    "Transmission Reliability",
    "Transmission unplanned outage rates";
    title_range = "B6:E6",
    note_ranges = String[],
    table_range = "B7:E13",
    expected_rows = 6,
    expected_cols = 4,
)
show_table(transmission_reliability_transmission_unplanned_outage_rates)
````

```@raw html
</details>
```

Transmission unplanned outage rates: 6 rows × 4 columns [Transmission Reliability!B7:E13]

| Line/Flowpath | Implementation | Unplanned Outage Rate (%) | Mean Time to Repair |
|:--|:--|--:|--:|
| Liddell – Bulli Creek (QNI) Credible Contingency | Static annual unplanned outage rate | 0.0029 | 21.1 |
| Liddell – Bulli Creek (QNI) Reclassification | Static annual unplanned outage rate | 0.0176 | 3.9 |
| Murraylink – Credible Contingency | Static annual unplanned outage rate | 0.0132 | 65.3 |
| Basslink – Credible Contingency | Static annual unplanned outage rate | 0.0453 | 189.5 |
| Mortlake – South East (VSA) Credible Contingency | Annual, set to 0% post PEC stage 2 | 0.0003 | 2.2 |
| Mortlake – South East (VSA) Reclassification | Annual, set to 0% post PEC stage 2 | 0.0001 | 4.7 |


## How ParseISP uses it

ParseISP writes the outage rate and the repair time of each credible contingency to `Line.fullout` and `Line.mttrfull`, without the reclassification events.
The QNI rate is on the `NNSW-SQ` line only, because AEMO models these outages for power transfer between regions, and `CNSW-NNSW` is within NSW ([2025 IASR, p. 196](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=196)).
Every other line has an outage rate of 0 and a repair time of 1 hour.
`Line.fullout` has one rate for all years, and AEMO sets the rate of Mortlake – South East (`WNV-SESA`) to 0% after Project EnergyConnect Stage 2.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
