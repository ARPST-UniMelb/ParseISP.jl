```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/transmission_reliability.jl"
```

# 2024 ISP: Transmission Reliability

## What this is

The `Transmission Reliability` worksheet gives how much of the time four interconnectors have unplanned outages, and how long a repair takes.
The rates are fractions although the header says `%`, so 0.0539 is 5.39%, and the repair times are in hours ([2023 IASR, p. 153](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=153)).
AEMO applies these rates only in its reliability forecasts (`Transmission Reliability!B4`).


## How it is read

### Transmission Reliability

The table is in `Transmission Reliability!B6:G11`, its title is in `B2`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
transmission_reliability_table_01 = parse_table_set(
    "Transmission Reliability",
    "Transmission Reliability";
    title_range = "B2:B2",
    note_ranges = ["B3:B4"],
    table_range = "B6:G11",
    header_rows = 2,
)
show_table(transmission_reliability_table_01)
````

```@raw html
</details>
```

Transmission Reliability: 4 rows × 6 columns [Transmission Reliability!B6:G11]

| Transmission outage rates — Line/Flowpath | Implementation | Unplanned Outage Rate (%) — single credible contingency | Unplanned Outage Rate (%) — reclassification events | Mean Time to Repair — single credible contingency | Mean Time to Repair — reclassification events |
|:--|:--|--:|:--|--:|:--|
| Mortlake – Heywood – South East (V-SA) | Static annual FOR | 0.0009 | 0.0001 | 7.8 | 4.7 |
| Murraylink | Static annual FOR | 0.0007 | NA | 12.4 | NA |
| Basslink | Static annual FOR | 0.0539 | NA | 213.9 | NA |
| Liddell – Muswellbrook – Tamworth – Armidale – Dumaresq – Bulli Creek (QNI) | Static annual FOR | 0.0019 | 0.014 | 14.5 | 4.3 |


## How ParseISP uses it

ParseISP writes the outage rate and the repair time of each single credible contingency to `Line.fullout` and `Line.mttrfull`, without the reclassification events.
The QNI rate is on the `QNI North` line (`NNSW->SQ`) only, because AEMO models these outages for power transfer between regions, and `QNI South` (`CNSW->NNSW`) is within NSW ([2023 IASR, p. 153](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=153)).
Every other line has an outage rate of 0 and a repair time of 1 hour.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
