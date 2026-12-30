```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/maintenance.jl"
```

# 2026 ISP: Maintenance

## What this is

The `Maintenance` worksheet gives the share of the year in which each type of generator is expected to be out of service for maintenance.
Solar PV and wind have 0 because AEMO includes their maintenance in the generation profiles (`Maintenance!B26`), and new batteries have 0 because their outage rate includes it (`Maintenance!G31`).
Existing hydro has 1 day per year, although a note says that it uses the rate of new pumped hydro, which is 11 days (`Maintenance!B27`).

> "As for maintenance events, it is assumed that they are able to be distributed throughout the year such that they do not limit generating capacity at times when it is most required." ([2025 ISP Methodology, p. 31](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31))

AEMO's capacity outlook models therefore do not lower the capacity of generators for maintenance, but its time-sequential modelling includes maintenance outages.


## How it is read

### Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage

The table is in `Maintenance!B6:D23`, its title is in `B5:D5`, and its notes are in `B2:B3` and `B24:D29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maintenance_existing_generator_maintenance_rates = parse_table_set(
    "Maintenance",
    "Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage";
    title_range = "B5:D5",
    note_ranges = ["B2:B3", "B24:D29"],
    table_range = "B6:D23",
)
show_table(maintenance_existing_generator_maintenance_rates)
````

```@raw html
</details>
```

Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage: 17 rows × 3 columns [Maintenance!B6:D23] (showing first 10 of 17 rows)

| Generator type | Proportion of time out (%) | Equivalent average days per year on planned outage |
|:--|--:|--:|
| Black Coal | 5.4795 | 20 |
| Brown Coal | 5.4795 | 20 |
| Hydro | 0.274 | 1 |
| CCGT | 5.4795 | 20 |
| OCGT | 1.4274 | 5 |
| Gas-powered steam turbine | 0.6849 | 2.5 |
| Reciprocating Engine | 1.6438 | 6 |
| Large scale Solar PV | 0 | 0 |
| Solar Thermal | 0 | 0 |
| Battery storage (1hr storage) | 0 | 0 |


### New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage

The table is in `Maintenance!G6:I27`, its title is in `G5:I5`, and its notes are in `B2:B3` and `G28:I32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maintenance_new_entrant_maintenance_rates = parse_table_set(
    "Maintenance",
    "New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage";
    title_range = "G5:I5",
    note_ranges = ["B2:B3", "G28:I32"],
    table_range = "G6:I27",
)
show_table(maintenance_new_entrant_maintenance_rates)
````

```@raw html
</details>
```

New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage: 21 rows × 3 columns [Maintenance!G6:I27] (showing first 10 of 21 rows)

| Technology Type | Proportion of time out (%) | Equivalent average days per year on planned outage |
|:--|--:|--:|
| OCGT (small GT) | 1.37 | 5 |
| OCGT (large GT) | 1.37 | 5 |
| CCGT | 3.51 | 13 |
| CCGT with CCS | 3.51 | 13 |
| Biomass | 6.25 | 23 |
| Large scale Solar PV | 0 | 0 |
| Solar Thermal (16hrs storage) | 1.92 | 7 |
| Battery storage (1hr storage) | 0 | 0 |
| Battery storage (2hrs storage) | 0 | 0 |
| Battery storage (4hrs storage) | 0 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
