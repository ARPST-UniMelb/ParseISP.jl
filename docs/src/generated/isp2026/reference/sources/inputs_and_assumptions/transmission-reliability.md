```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/transmission_reliability.jl"
```

# 2026 ISP: Transmission Reliability

## What this is

`Transmission Reliability`. Defines the outage rates modelled to key flowpaths in the ESOO.
[Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.


## How it is read

### Transmission unplanned outage rates

Contains the verified header row 7 and data rows 8–13.

Table set ranges: title `Transmission Reliability!B6:E6`; notes none; table `Transmission Reliability!B7:E13`.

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

`static`. Read by `read_isp2026_transmission_reliability`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
