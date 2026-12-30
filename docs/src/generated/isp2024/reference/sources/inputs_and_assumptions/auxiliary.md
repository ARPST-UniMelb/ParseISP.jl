```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/auxiliary.jl"
```

# 2024 ISP: Auxiliary

## What this is

The `Auxiliary` worksheet gives the auxiliary load of each type of generator, which is the electricity that a power station uses on site.
The worksheet labels the rates as a percentage of nameplate capacity, but AEMO's PLEXOS models apply them to the electricity generated ([Generator auxiliary load](../../../../isp2026/reference/output-tables.md#Generator-auxiliary-load)).
Batteries have a rate of 0 because their round-trip efficiency already includes the auxiliary load (`Auxiliary!E31`).


## How it is read

### Existing, committed, anticipated, and additional generators auxiliary load

The table is in `Auxiliary!B8:C20`, its title is in `B7:C7`, and its notes are in `B3:B4` and `B21:C23`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "existing, committed, anticipated, and additional generators auxiliary load";
        title_range = "B7:C7",
        note_ranges = ["B3:B4", "B21:C23"],
        table_range = "B8:C20",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load;
    max_rows = 12,
)
````

```@raw html
</details>
```

existing, committed, anticipated, and additional generators auxiliary load: 12 rows × 2 columns [Auxiliary!B8:C20]

| Fuel/Technology type | Auxiliary load (% of nameplate capacity) |
|:--|--:|
| Black Coal QLD | 6.671 |
| Black Coal NSW | 5.4639 |
| Brown Coal VIC | 8.2146 |
| Hydro | 0.3427 |
| Gas-powered steam turbine | 5.0021 |
| CCGT | 1.7476 |
| OCGT | 0.6143 |
| Liquid Fuel | 0.6699 |
| Solar | 0.0175 |
| Wind | 0.0698 |
| Hydrogen-based gas turbines | 1.5 |
| Battery Storage | 0 |


### New entrant auxiliary load

The table is in `Auxiliary!E8:F27`, its title is in `E7:F7`, and its notes are in `B3:B4` and `E28:F32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "new entrant auxiliary load";
    title_range = "E7:F7",
    note_ranges = ["B3:B4", "E28:F32"],
    table_range = "E8:F27",
)
show_table(auxiliary_new_entrant_auxiliary_load; max_rows = 19)
````

```@raw html
</details>
```

new entrant auxiliary load: 19 rows × 2 columns [Auxiliary!E8:F27]

| Generator | Auxiliary load (% of nameplate capacity) |
|:--|--:|
| OCGT (small GT) | 1.7 |
| OCGT (large GT) | 1.1 |
| CCGT | 2.5 |
| CCGT with CCS | 9.2 |
| Biomass | 7.3 |
| Large scale Solar PV | 0.0175 |
| Solar Thermal (15hrs storage) | 10 |
| Battery storage (1hr storage) | 0 |
| Battery storage (2hrs storage) | 0 |
| Battery storage (4hrs storage) | 0 |
| Battery Storage (8hrs storage) | 0 |
| Wind | 0.0698 |
| Wind - offshore (fixed) | 0.0698 |
| Wind - offshore (floating) | 0.0698 |
| Pumped Hydro (8hrs storage) | 0.5 |
| Pumped Hydro (24hrs storage) | 0.5 |
| Pumped Hydro (48hrs storage) | 0.5 |
| BOTN - Cethana | 0.5 |
| Hydrogen reciprocating engines | 4 |


## How ParseISP uses it

ParseISP writes the rates to `Generator.aux`.
Existing and planned units have the rate of their fuel or technology type, and new thermal units have the new-entrant rate of their technology.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
