```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/change_log.jl"
```

# 2024 ISP: Change Log

## What this is

The `Change Log` worksheet lists what AEMO changed in each version of the workbook since February 2019.
The version number is only in the first row of its changes, and version 6, for the final 2024 ISP, starts in `Change Log!B424`.
An entry can be out of date, because a later version can change the same values again.


## How it is read

### Version history

The table is in `Change Log!B3:D442`, and its title is in `B2:D2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
change_log_version_history = parse_table_set(
    "Change Log",
    "version history";
    title_range = "B2:D2",
    note_ranges = String[],
    table_range = "B3:D442",
)
show_table(change_log_version_history)
````

```@raw html
</details>
```

version history: 438 rows × 3 columns [Change Log!B3:D442] (showing first 10 of 438 rows)

| Version Number | Date | Description |
|--:|:--|:--|
| 1 | 2019-02-05 | First industry release of draft 2019 market modelling assumptions for consultation. |
| 1.1 | 2019-08-16 | Scenarios tab updated with final 2019-20 modelling scenarios settings |
| missing | missing | Existing and committed generator lists reflect the 8th August release of Generation Information. |
| missing | missing | Minimum stable levels and capacity constraints have been updated in the "Generation limits" sheet |
| missing | missing | Forced outage rates have been updated consistent with the ESOO 2019. |
| missing | missing | Coal prices have been updated to reflect Wood Mackenzie's final 2019 forecast for AEMO. |
| missing | missing | Updated closure dates to those submitted by generators in the 8th August release of Generation Information |
| missing | missing | Fixed O&M cost for existing OCGT's has been changed to correct an error in previous version. |
| missing | missing | Offshore Wind has been included as a build candidate in the Gippsland REZ. |
| missing | missing | Included Snowy 2.0 and Battery of the Nation in the "Storage properties" sheet. |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
