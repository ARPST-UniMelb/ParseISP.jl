```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/maintenance.jl"
```

# 2024 ISP: Maintenance

## What this is

The `Maintenance` worksheet gives the share of the year in which each type of generator is expected to be out of service for maintenance.
Solar PV and wind have 0 because AEMO includes their maintenance in the generation profiles (`Maintenance!B22`), and new batteries have 0 because their outage rate includes it (`Maintenance!G31`).

> "As for maintenance events, it is assumed that they are able to be distributed throughout the year such that they do not limit generating capacity at times when it is most required." ([2023 ISP Methodology, p. 32](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=32))

AEMO's capacity outlook models therefore do not lower the capacity of generators for maintenance, but its time-sequential modelling includes maintenance outages.


## How it is read

### Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators

The table is in `Maintenance!B7:D19`, its title is in `B6:D6`, and its notes are in `B3` and `B20:D25`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maintenance_existing_generator_maintenance = parse_table_set(
    "Maintenance",
    "Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators";
    title_range = "B6:D6",
    note_ranges = ["B3:B3", "B20:D25"],
    table_range = "B7:D19",
)
show_table(maintenance_existing_generator_maintenance)
````

```@raw html
</details>
```

Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators: 12 rows × 3 columns [Maintenance!B7:D19] (showing first 10 of 12 rows)

| Generator type | Proportion of time out (%) | Equivalent average days per year on planned outage |
|:--|--:|--:|
| Black Coal | 5.4795 | 20 |
| Brown Coal | 5.4795 | 20 |
| Hydro | 0.274 | 1 |
| CCGT | 5.4795 | 20 |
| OCGT | 1.3699 | 5 |
| Gas-powered steam turbine | 0.6849 | 2.5 |
| Reciprocating Engine | 1.6438 | 6 |
| Large scale Solar PV | 0 | 0 |
| Solar Thermal | 0 | 0 |
| Battery storage | 0 | 0 |


### Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies

The table is in `Maintenance!G7:I26`, its title is in `G6:I6`, and its notes are in `B3` and `G27:I31`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maintenance_new_entrant_maintenance = parse_table_set(
    "Maintenance",
    "Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies";
    title_range = "G6:I6",
    note_ranges = ["B3:B3", "G27:I31"],
    table_range = "G7:I26",
)
show_table(maintenance_new_entrant_maintenance)
````

```@raw html
</details>
```

Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies: 19 rows × 3 columns [Maintenance!G7:I26] (showing first 10 of 19 rows)

| Generator type | Proportion of time out (%) | Equivalent average days per year on planned outage |
|:--|--:|--:|
| OCGT (small GT) | 0.8219 | 3 |
| OCGT (large GT) | 1.3699 | 5 |
| CCGT | 3.5068 | 12.8 |
| CCGT with CCS | 3.5068 | 12.8 |
| Biomass | 6.2466 | 22.8 |
| Large scale Solar PV | 0 | 0 |
| Solar Thermal (15hrs storage) | 1.9178 | 7 |
| Battery storage (1hr storage) | 0 | 0 |
| Battery storage (2hrs storage) | 0 | 0 |
| Battery storage (4hrs storage) | 0 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
