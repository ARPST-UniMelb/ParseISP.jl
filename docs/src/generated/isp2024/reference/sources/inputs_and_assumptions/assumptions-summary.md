```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/assumptions_summary.jl"
```

# 2024 ISP: Assumptions Summary

## What this is

`Assumptions Summary`. Provides workbook metadata, worksheet descriptions, and supporting materials.


## How it is read

### Overview

Text source ranges: title `Assumptions Summary!B2:B2`; notes `Assumptions Summary!B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_overview_title = read_source_range("Assumptions Summary", "B2:B2");
assumptions_summary_overview_notes =
    [read_source_range("Assumptions Summary", cell_range) for cell_range in ["B3:B4"]];
````

```@raw html
</details>
```

### Version history

Table set ranges: title `Assumptions Summary!B6:B6`; notes none; table `Assumptions Summary!B7:D28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_version_history = parse_table_set(
    "Assumptions Summary",
    "version history";
    title_range = "B6:B6",
    note_ranges = String[],
    table_range = "B7:D28",
)
show_table(assumptions_summary_version_history)
````

```@raw html
</details>
```

version history: 21 rows × 3 columns [Assumptions Summary!B7:D28] (showing first 10 of 21 rows)

| Version Number | Date | Description |
|:--|:--|:--|
| 1 | 2019-02-05 | First industry release of draft 2019 market modelling assumptions for consultation. |
| 1.1 | 2019-09-03 | Updates based on 2019 Consultation feedback, updated information from stakeholders and 2019 forecasting components. |
| 1.2 | 2019-09-13 | Revisions based on feedback from publication of 1.1 |
| 1.3 | 2019-12-12 | Issued to accompany Draft ISP publication |
| 1.4 | 2020-04-17 | Updates following Draft ISP publication feedback |
| 1.5 | 2020-07-30 | Issued to accompany 2020 ISP publication |
| 2 | 2020-09-01 | Issued to accompany 2020 ESOO |
| 2.1 | 2020-11-27 | Revisions to 2020 ESOO assumptions - error corrections and clarifications |
| 2.2 | 2020-12-11 | Revisions to 2020 ESOO assumptions - error corrections and clarifications |
| 3 | 2020-12-11 | Issued to accompany Draft 2021 IASR |


### Worksheet descriptions

Table set ranges: title `Assumptions Summary!B33:B33`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B34:E107`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_worksheet_descriptions = parse_table_set(
    "Assumptions Summary",
    "worksheet descriptions";
    title_range = "B33:B33",
    note_ranges = ["B3:B3"],
    table_range = "B34:E107",
)
show_table(assumptions_summary_worksheet_descriptions)
````

```@raw html
</details>
```

worksheet descriptions: 73 rows × 4 columns [Assumptions Summary!B34:E107] (showing first 10 of 73 rows)

| Worksheet | Assumptions Grouping | Description | Source |
|:--|:--|:--|:--|
| Scenarios | Scenario and REZ settings | Summary of scenario dimensions and parameters | AEMO |
| Renewable Energy Zones | missing | Renewable Energy Zones | AEMO |
| Existing Gen Data Summary | Summaries | Summary (calculated) of the generator technical data | Calculated data |
| New Entrant Data Summary | missing | Summary (calculated) of the new entrant's technical data | missing |
| Fuel Price Summary | missing | Summary (calculated) of generator fuel costs | missing |
| Regional Build Costs Summary | missing | Summary (calculated) of regional build costs for a selectable scenario / technology. | missing |
| Summary Mapping | missing | Master Look up table for generator and storage assets | missing |
| Energy Policy Targets | Policy settings | Target renewable settings for the Queensland, Victorian,Tasmanian and New South Wales Renewable Energy Targets | Queensland public policy documents, Victorian, Tasmanian and New South Wales legislation |
| Carbon Budgets | missing | Global mean temperature increases by 2100 aligned with each scenario, and cumulative carbon budgets over the period to 2050. | CSIRO/CWA Multi-sector energy modelling (2022) |
| Demand and Energy Forecasts | Demand | Electricity consumption forecasts | AEMO forecasts (ESOO 2022), BIS Oxford Economics, 2022 Macroeconomic projections report, CSIRO DER and EV and GEM DER forecasts (2022), CSIRO/CWA Multi-sector energy modelling (2022), CSIRO, 2022 Electric Vehicles Forecasts Report |


### Supporting materials

Table set ranges: title `Assumptions Summary!B109:E109`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B110:E133`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_supporting_materials = parse_table_set(
    "Assumptions Summary",
    "supporting materials";
    title_range = "B109:E109",
    note_ranges = ["B3:B3"],
    table_range = "B110:E133",
)
show_table(assumptions_summary_supporting_materials)
````

```@raw html
</details>
```

supporting materials: 23 rows × 2 columns [Assumptions Summary!B110:E133] (showing first 10 of 23 rows)

| Source | Materials |
|:--|:--|
| Aurecon, 2022 AEMO Costs and Technical Parameter Review | <https://aemo.com.au/consultations/current-and-closed-consultations/2023-inputs-assumptions-and-scenarios> |
| BIS Oxford Economics, 2022 Macroeconomic Projections Report | missing |
| BIS Oxford Economics, 2022 Commodities Scenario Forecast Report | missing |
| CSIRO, Draft GenCost 2022-23 Report | missing |
| CSIRO, 2022 Electric Vehicle Projections Report | missing |
| CSIRO/CWA, Multi-sector energy modelling (2022) | missing |
| CSIRO, 2022 Solar PV and Battery Projections Report | missing |
| Entura, 2018 Pumped hydro cost modelling | missing |
| GEM, 2022 Solar PV and Battery Projections Report | missing |
| Lewis Grey Advisory, 2023 gas price projections | missing |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
