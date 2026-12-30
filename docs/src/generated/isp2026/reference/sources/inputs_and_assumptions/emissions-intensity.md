```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/emissions_intensity.jl"
```

# 2026 ISP: Emissions intensity

## What this is

The `Emissions intensity` worksheet gives the Scope 1 emissions of each generator, in kg CO₂-e for each MWh generated.
The values of gas generators do not include the biomethane that AEMO expects in the gas network (`Emissions intensity!B743`).
AEMO's ISP model multiplies them by the factor of each scenario and year in [`GPG emissions reduction - BioM`](gpg-emissions-reduction-biom.md).


## How it is read

### Existing generator emissions intensity

The table is in `Emissions intensity!B8:E734`, its title is in `B4:E4`, and its notes are in `B5:E5` and `B735:E744`.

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

The table is in `Emissions intensity!G8:H29`, its title is in `G4:H4`, and its notes are in `G5:H5`.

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

ParseISP writes the values to `Generator.co2`.
For new gas generators, `Generator.co2` also includes AEMO's biomethane factor for Step Change in FY2033–34.
[Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the emissions of another scenario or year.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
