```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/lead_time_and_project_life.jl"
```

# 2024 ISP: Lead time and project life

## What this is

`Lead time and project life`. Modelled limitations impacting build timings within the expansion modelling.


## How it is read

### Development, construction and total lead times, and economic and technical lives by technology (years)

Table set ranges: title `Lead time and project life!B2:B2`; notes `Lead time and project life!B3:B5`, `Lead time and project life!B27:B34`; table `Lead time and project life!B7:H26`.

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


### Source notes 1

Text source ranges: title `Lead time and project life!B31:B31`; notes `Lead time and project life!B32:B34`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
lead_time_and_project_life_text_01_title =
    read_source_range("Lead time and project life", "B31:B31");
lead_time_and_project_life_text_01_notes = [
    read_source_range("Lead time and project life", cell_range) for
    cell_range in ["B32:B34"]
];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
