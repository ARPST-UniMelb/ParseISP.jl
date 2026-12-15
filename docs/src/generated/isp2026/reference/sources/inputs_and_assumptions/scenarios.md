```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/scenarios.jl"
```

# 2026 ISP: Scenarios

## What this is

The `Scenarios` sheet summarises the settings of each 2026 ISP scenario.
ParseISP's scenario IDs are 1 for Slower Growth, 2 for Step Change, and 3 for Accelerated Transition.
AEMO describes Step Change as a refinement of the 2023 IASR scenario of the same name ([2025 IASR, p. 18](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=18)), Slower Growth as the successor to Progressive Change ([p. 19](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=19)), and Accelerated Transition as a refinement of Green Energy Exports ([p. 20](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=20)).
[Scenarios and sensitivities](../../../../shared/source-material/scenarios-and-sensitivities.md) explains the subject and how ParseISP uses it.


## How it is read

### Scenario parameters

Compares the main parameter settings across the three ISP scenarios.

Table set ranges: title `Scenarios!B2:E2`; notes `Scenarios!B3:E3`, `Scenarios!B29:E29`; table `Scenarios!B5:E28`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
scenarios_scenario_parameters = parse_table_set(
    "Scenarios",
    "Scenario parameters";
    title_range = "B2:E2",
    note_ranges = ["B3:E3", "B29:E29"],
    table_range = "B5:E28",
)
show_table(scenarios_scenario_parameters)
````

```@raw html
</details>
```

Scenario parameters: 23 rows × 4 columns [Scenarios!B5:E28] (showing first 10 of 23 rows)

| Parameter | Slower Growth | Step Change | Accelerated Transition |
|:--|:--|:--|:--|
| National decarbonisation targets | missing | missing | missing |
| National Decarbonisation target | 43% emissions reduction by 2030.\u200b  Net zero by 2050. | At least 43% emissions reduction by 2030.\u200b Net zero by 2050. | At least 43% emissions reduction by 2030.\u200b Net zero by 2050. |
| Demand drivers | missing | missing | missing |
| Global economic growth and policy coordination\u200b | Slower economic growth, lesser coordination | Moderate economic growth, stronger coordination | High economic growth, stronger coordination |
| Australian economic and demographic drivers\u200b | Lower, with near-term economic growth calibrated with current economic conditions | Moderate economic growth, with near-term economic growth calibrated with current economic conditions | Higher, with near-term economic growth calibrated with current economic conditions |
| Energy Efficiency | Moderate | High | Higher\u200b |
| Coordination of CER (VPP and V2G) | Low long-term coordination, with gradual acceptance of coordination | Moderate long-term coordination, with gradual acceptance of coordination | High long-term coordination, with faster acceptance of coordination |
| CER uptake | missing | missing | missing |
| Consumer energy resource investments (batteries, PV and EVs) | Lower\u200b | High | Higher\u200b |
| Hydrogen and Biomethane | missing | missing | missing |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
