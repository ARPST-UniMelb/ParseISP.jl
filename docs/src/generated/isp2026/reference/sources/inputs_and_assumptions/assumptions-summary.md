```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/assumptions_summary.jl"
```

# 2026 ISP: Assumptions Summary

## What this is

`Assumptions Summary`. Provides workbook metadata, worksheet descriptions, and supporting materials.


## How it is read

### Version history

Records workbook version numbers, dates, and descriptions.

Table set ranges: title `Assumptions Summary!B6:D6`; notes none; table `Assumptions Summary!B7:D35`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_version_history = parse_table_set(
    "Assumptions Summary",
    "Version history";
    title_range = "B6:D6",
    note_ranges = String[],
    table_range = "B7:D35",
)
show_table(assumptions_summary_version_history)
````

```@raw html
</details>
```

Version history: 28 rows × 3 columns [Assumptions Summary!B7:D35] (showing first 10 of 28 rows)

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

Maps worksheets to assumption groups, descriptions, and sources.

Table set ranges: title `Assumptions Summary!B37:E37`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B38:E119`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_worksheet_descriptions = parse_table_set(
    "Assumptions Summary",
    "Worksheet descriptions";
    title_range = "B37:E37",
    note_ranges = ["B3:B3"],
    table_range = "B38:E119",
)
show_table(assumptions_summary_worksheet_descriptions)
````

```@raw html
</details>
```

Worksheet descriptions: 81 rows × 4 columns [Assumptions Summary!B38:E119] (showing first 10 of 81 rows)

| Worksheet | Assumptions Grouping | Description | Source |
|:--|:--|:--|:--|
| Scenarios | Scenario | Summary of scenario dimensions and parameters | AEMO |
| Existing Gen Data Summary | Summaries | Summary (calculated) of the generator technical data | Calculated data |
| New Entrant Data Summary | missing | Summary (calculated) of the new entrant generation and storage technical data | missing |
| New Electrolyser Data Summary | missing | Summary (calculated) of the new entrant electrolyser technical data | missing |
| Fuel Price Summary | missing | Summary (calculated) of generator fuel costs | missing |
| Regional Build Costs Summary | missing | Summary (calculated) of regional build costs for a selectable scenario / technology. | missing |
| Summary Mapping | missing | Master look-up table for generator, storage, and electrolyser assets | missing |
| Energy Policy Targets | Policy settings | Target renewable settings for NEM-wide, Queensland, New South Wales, Victoria, South Australia and Tasmania energy policy targets | Federal and state government legislation and publications, AEMO Services. |
| Carbon Budgets | missing | Global mean temperature increases by 2100 aligned with each scenario, and cumulative carbon budgets over the period to 2050. | CSIRO, Multi-sectoral modelling (2024) |
| Demand And Energy Forecasts | Consumptions and demand-side factors | Electricity consumption forecasts | AEMO forecasts (2025 IASR) Deloitte Access Economics (DAE) (2024) CSIRO, 2024 Solar PV and Battery Projections Report GEM, 2024 Solar PV and Battery Projections Report CSIRO, Multi-sectoral modelling (2024) Demand Side Participation data enetered by participants through Markets Portal (2024) Department of Climate Change, Energy, the Environment and Water (DCCEEW) in New South Wales (2024) CSIRO, Electric vehicle projections 2024 SPR, 2025 Energy Efficiency Forecasts Final Report OEA, 2025 Data Centre Energy Consumption Final Report |


### Supporting materials

Lists supporting source materials referenced by the workbook.

Table set ranges: title `Assumptions Summary!B121:E121`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B122:E147`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
assumptions_summary_supporting_materials = parse_table_set(
    "Assumptions Summary",
    "Supporting materials";
    title_range = "B121:E121",
    note_ranges = ["B3:B3"],
    table_range = "B122:E147",
)
show_table(assumptions_summary_supporting_materials)
````

```@raw html
</details>
```

Supporting materials: 25 rows × 2 columns [Assumptions Summary!B122:E147] (showing first 10 of 25 rows)

| Source | Materials |
|:--|:--|
| Aurecon, 2024 Energy Technology Cost and Technical Parameter Review | <https://aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp/2025-26-inputs-assumptions-and-scenarios> |
| Aurecon, 2024 Energy Technology Cost and Technical Parameter Review – Mid Size Solar PV and BESS | missing |
| Deloitte Access Economics, 2024, Economic Forecasts 2024-25 | missing |
| CSIRO, GenCost 2024-25 Final Report | missing |
| CSIRO, 2024 Electric Vehicle Projections Report | missing |
| CSIRO, Multi-sectoral modelling (2024) | missing |
| CSIRO, 2024 Solar PV and Battery Projections Report | missing |
| GEM, 2024 Solar PV and Battery Projections Report | missing |
| Oxford Economics Australia, Discount Rates For Energy Infrastructure | missing |
| Oxford Economics Australia, 2025 IASR Planning And Installation Cost Escalation Factors | missing |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
