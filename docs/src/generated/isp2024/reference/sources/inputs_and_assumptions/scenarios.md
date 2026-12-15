```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/scenarios.jl"
```

# 2024 ISP: Scenarios

## What this is

The `Scenarios` sheet summarises the settings of each 2024 ISP scenario.
ParseISP's scenario IDs are 1 for Progressive Change, 2 for Step Change, and 3 for Green Energy Exports.
[Scenarios and sensitivities](../../../../shared/source-material/scenarios-and-sensitivities.md) explains the subject and how ParseISP uses it.


## How it is read

### Scenario definitions

Table set ranges: title `Scenarios!B2:B2`; notes `Scenarios!B3:B3`, `Scenarios!B30:B31`; table `Scenarios!B5:E29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
scenarios_scenario_definitions = parse_table_set(
    "Scenarios",
    "scenario definitions";
    title_range = "B2:B2",
    note_ranges = ["B3:B3", "B30:B31"],
    table_range = "B5:E29",
)
show_table(scenarios_scenario_definitions)
````

```@raw html
</details>
```

scenario definitions: 24 rows × 4 columns [Scenarios!B5:E29] (showing first 10 of 24 rows)

| Parameter | Green Energy Exports | Step Change | Progressive Change |
|:--|:--|:--|:--|
| National decarbonisation targets | missing | missing | missing |
| National Decarbonisation target | At least 43% emissions reduction by 2030.\u200b Net zero by 2050. | At least 43% emissions reduction by 2030.\u200b Net zero by 2050. | 43% emissions reduction by 2030.\u200b  Net zero by 2050. |
| Demand drivers | missing | missing | missing |
| Global economic growth and policy coordination\u200b | High economic growth, stronger coordination\u200b | Moderate economic growth, stronger coordination\u200b | Slower economic growth, lesser coordination\u200b |
| Australian economic and demographic drivers\u200b | Higher (partly driven by green energy)\u200b | Moderate\u200b | Lower\u200b |
| Energy Efficiency | Higher\u200b | Moderate | Lower\u200b |
| Consumer engagement\u200b e.g. VPP and DSP uptake | Higher\u200b | High (VPP) and Moderate (DSP) | Lower\u200b |
| CER uptake | missing | missing | missing |
| CER uptake (i.e. batteries, PV and EVs)\u200b | Higher\u200b | High | Lower\u200b |
| Hydrogen and Biomethane | missing | missing | missing |


### Calculation helper

Source block: role `calculation`; range `Scenarios!D203:D206`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
scenarios_calculation_helper = read_source_range("Scenarios", "D203:D206");
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
