```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/lead_time_and_project_life.jl"
```

# 2024 ISP: Lead time and project life

## What this is

The `Lead time and project life` worksheet gives the shortest time before a new project of each technology can operate (`Lead time and project life!B3`), and the length of its life.
The total lead time is the sum of the development, lead, and construction times, rounded to whole years (`Lead time and project life!B32`).
Onshore wind, batteries, and large-scale solar PV have a development time of 0 because of the existing development activity in these technologies (`Lead time and project life!B29`).
The economic life is the time in which a project pays off its build cost, and the technical life is the time before it needs a refurbishment or retires (`Lead time and project life!B33:B34`).


## How it is read

### Development, construction and total lead times, and economic and technical lives by technology (years)

The table is in `Lead time and project life!B7:H26`, its title is in `B2`, and its notes are in `B3:B5` and `B27:B34`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
lead_time_and_project_life = parse_table_set(
    "Lead time and project life",
    "development, construction and total lead times, and economic and technical lives by technology (years)";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B27:B34"],
    table_range = "B7:H26",
)
show_table(lead_time_and_project_life)
````

```@raw html
</details>
```

development, construction and total lead times, and economic and technical lives by technology (years): 19 rows × 7 columns [Lead time and project life!B7:H26] (showing first 10 of 19 rows)

| Technology | Lead time for development (years)1, 2 | Lead time (years)3 | Construction time (years) | Total lead time (years)4 | Economic life (years) 5 | Technical life (years) 6 |
|:--|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | 2 | 0.75 | 1.25 | 4 | 25 | 40 |
| OCGT (large GT) | 2 | 1 | 1.1154 | 4 | 25 | 40 |
| CCGT | 2 | 1 | 1.5 | 5 | 25 | 40 |
| CCGT with CCS | 3 | 1 | 1.5 | 6 | 25 | 40 |
| Biomass | 3 | 1.75 | 1.25 | 6 | 30 | 50 |
| Large scale Solar PV | 0 | 1 | 0.5 | 2 | 30 | 30 |
| Solar Thermal (15hrs Storage) | 2 | 1.75 | 1.75 | 6 | 25 | 40 |
| Battery storage (1hr storage) | 0 | 1 | 0.8462 | 2 | 20 | 20 |
| Battery storage (2hrs storage) | 0 | 1.2 | 1 | 2 | 20 | 20 |
| Battery storage (4hrs storage) | 0 | 1.4 | 1.1538 | 3 | 20 | 20 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
