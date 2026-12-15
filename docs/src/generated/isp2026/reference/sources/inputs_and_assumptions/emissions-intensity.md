```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/emissions_intensity.jl"
```

# 2026 ISP: Emissions intensity

## What this is

`Emissions intensity`. Emissions production per MWh of output for each generator or generator class.


## How it is read

### Existing generator emissions intensity

Table set ranges: title `Emissions intensity!B4:E4`; notes `Emissions intensity!B5:E5`, `Emissions intensity!B735:E744`; table `Emissions intensity!B8:E734`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
emissions_intensity_existing_generator_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "Existing generator emissions intensity";
    title_range = "B4:E4",
    note_ranges = ["B5:E5", "B735:E744"],
    table_range = "B8:E734",
)
show_table(emissions_intensity_existing_generator_emissions_intensity)
````

```@raw html
</details>
```

Existing generator emissions intensity: 726 rows × 4 columns [Emissions intensity!B8:E734] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology | Scope 1 emissions intensity (kg/MWh as-gen) |
|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | 879.8822 |
| BW02 | Bayswater | Steam Sub Critical | 879.8822 |
| BW03 | Bayswater | Steam Sub Critical | 879.8822 |
| BW04 | Bayswater | Steam Sub Critical | 879.8822 |
| CALL_B_1 | Callide B | Steam Sub Critical | 937.0312 |
| CALL_B_2 | Callide B | Steam Sub Critical | 937.0312 |
| CPP_3 | Callide C | Steam Super Critical | 863.4432 |
| CPP_4 | Callide C | Steam Super Critical | 863.4432 |
| ER01 | Eraring | Steam Sub Critical | 866.6694 |
| ER02 | Eraring | Steam Sub Critical | 866.6694 |


### New entrant emissions intensity

Table set ranges: title `Emissions intensity!G4:H4`; notes `Emissions intensity!G5:H5`; table `Emissions intensity!G8:H29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "New entrant emissions intensity";
    title_range = "G4:H4",
    note_ranges = ["G5:H5"],
    table_range = "G8:H29",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)
````

```@raw html
</details>
```

New entrant emissions intensity: 21 rows × 2 columns [Emissions intensity!G8:H29] (showing first 10 of 21 rows)

| Technology | Scope 1 emissions intensity (kg/MWh as-gen) |
|:--|--:|
| OCGT (small GT) | 548.7291 |
| OCGT (large GT) | 563.287 |
| CCGT | 373.55 |
| CCGT with CCS | 46.58 |
| Biomass | 21.0421 |
| Large scale Solar PV | 0 |
| Solar Thermal (16hrs storage) | 0 |
| Battery Storage (1hr storage) | 0 |
| Battery storage (2hrs storage) | 0 |
| Battery storage (4hrs storage) | 0 |


## How ParseISP uses it

`static`. Read by `read_isp2026_generator_emissions_intensity`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
