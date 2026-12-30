```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/emissions_intensity.jl"
```

# 2024 ISP: Emissions intensity

## What this is

The `Emissions intensity` worksheet gives the Scope 1 emissions of each generator, in kg CO₂-e for each MWh generated.
The values of gas generators do not include the biomethane that AEMO expects in the gas network (`Emissions intensity!B78`).
AEMO's ISP model multiplies them by the factor of each scenario and year in [`GPG emissions reduction - BioM`](gpg-emissions-reduction-biom.md).
`Kogan Gas` and `SA Hydrogen Turbine` have their own factors for hydrogen in [`H2 GPG_emissions reduction`](h2-gpg-emissions-reduction.md) (`Emissions intensity!B79`).


## How it is read

### Existing emissions intensity

The table is in `Emissions intensity!B7:D73`, its title is in `B4:D4`, and its notes are in `B5:D5` and `B74:D79`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
emissions_intensity_existing_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "existing emissions intensity";
    title_range = "B4:D4",
    note_ranges = ["B5:D5", "B74:D79"],
    table_range = "B7:D73",
)
show_table(emissions_intensity_existing_emissions_intensity)
````

```@raw html
</details>
```

existing emissions intensity: 66 rows × 3 columns [Emissions intensity!B7:D73] (showing first 10 of 66 rows)

| Generator | Technology | Scope 1 emissions intensity (kg/MWh as-gen) |
|:--|:--|--:|
| Bayswater | Steam Sub Critical | 889.202 |
| Eraring | Steam Sub Critical | 878.938 |
| Mt Piper | Steam Sub Critical | 801.1644 |
| Vales Point B | Steam Sub Critical | 944.7033 |
| Callide B | Steam Sub Critical | 942.8409 |
| Callide C | Steam Super Critical | 873.9527 |
| Gladstone | Steam Sub Critical | 985.8045 |
| Kogan Creek | Steam Super Critical | 861.9335 |
| Millmerran | Steam Super Critical | 825.2499 |
| Stanwell | Steam Sub Critical | 863.4613 |


### New entrant emissions intensity

The table is in `Emissions intensity!F7:G26`, its title is in `F4:I4`, and its notes are in `F5:I5` and `F27:I27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "new entrant emissions intensity";
    title_range = "F4:I4",
    note_ranges = ["F5:I5", "F27:I27"],
    table_range = "F7:G26",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)
````

```@raw html
</details>
```

new entrant emissions intensity: 19 rows × 2 columns [Emissions intensity!F7:G26] (showing first 10 of 19 rows)

| Generator | Scope 1 emissions intensity (kg/MWh as-gen) |
|:--|--:|
| OCGT (small GT) | 541.6007 |
| OCGT (large GT) | 580.9847 |
| CCGT | 377.6704 |
| CCGT with CCS | 57.447 |
| Biomass | 20.844 |
| Large scale Solar PV | 0 |
| Solar Thermal (15hrs storage) | 0 |
| Battery Storage (1hr storage) | 0 |
| Battery storage (2hrs storage) | 0 |
| Battery storage (4hrs storage) | 0 |


## How ParseISP uses it

ParseISP writes the values to `Generator.co2`.
For new gas generators, `Generator.co2` also includes AEMO's biomethane factor for Green Energy Exports in FY2051–52.
[Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) lists the generators whose `co2` needs a correction, and shows how to get the emissions of another scenario or year.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
