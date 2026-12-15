```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/lead_time_and_project_life.jl"
```

# 2026 ISP: Lead time and project life

## What this is

`Lead time and project life`. Modelled limitations impacting build timings within the expansion modelling.


## How it is read

### Lead times and project lives

Table set ranges: title `Lead time and project life!B2:H2`; notes `Lead time and project life!B3:H4`, `Lead time and project life!B28:H35`; table `Lead time and project life!B6:H27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
lead_time_and_project_life_lead_times_and_project_lives = parse_table_set(
    "Lead time and project life",
    "Lead times and project lives";
    title_range = "B2:H2",
    note_ranges = ["B3:H4", "B28:H35"],
    table_range = "B6:H27",
)
show_table(lead_time_and_project_life_lead_times_and_project_lives)
````

```@raw html
</details>
```

Lead times and project lives: 21 rows × 7 columns [Lead time and project life!B6:H27] (showing first 10 of 21 rows)

| Technology | Lead time for development (years)1, 2 | Lead time (years)3 | Construction time (years) | Total lead time (years)4,7 | Economic life (years)5 | Technical life (years)6 |
|:--|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | 2 | 2 | 1.5 | 6 | 25 | 40 |
| OCGT (large GT) | 2 | 2 | 1.1154 | 5 | 25 | 40 |
| CCGT | 2.5 | 1.75 | 1.5 | 6 | 25 | 40 |
| CCGT with CCS | 3 | 1.75 | 2 | 7 | 25 | 40 |
| Biomass | 3 | 1.75 | 1.25 | 6 | 30 | 50 |
| Large scale Solar PV | 0 | 1 | 0.5 | 2 | 30 | 30 |
| Solar Thermal (16hrs storage) | 2.5 | 1.75 | 1.75 | 6 | 30 | 40 |
| Battery storage (1hr storage) | 0 | 1 | 0.8462 | 2 | 20 | 20 |
| Battery storage (2hrs storage) | 0 | 1.2 | 1 | 2 | 20 | 20 |
| Battery storage (4hrs storage) | 0 | 1.4 | 1.1538 | 3 | 20 | 20 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
