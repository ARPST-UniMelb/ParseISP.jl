```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/transmission_reliability.jl"
```

# 2024 ISP: Transmission Reliability

## What this is

`Transmission Reliability`. Transmission outage rates (outage-rate and repair-time assumptions for four inter-regional lines in Reliability Forecast modelling).


## How it is read

### Transmission Reliability

Table set ranges: title `Transmission Reliability!B2:B2`; notes `Transmission Reliability!B3:B4`; table `Transmission Reliability!B6:G11`.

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

`static`. Read by `transmission_reliability`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
