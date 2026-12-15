```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/build_limits_phes.jl"
```

# 2024 ISP: Build limits - PHES

## What this is

`Build limits - PHES`. Modelled limitations for PHES impacting build constraints within the expansion modelling.


## How it is read

### Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)

Table set ranges: title `Build limits - PHES!B2:B2`; notes `Build limits - PHES!B3:B6`, `Build limits - PHES!B22:K30`; table `Build limits - PHES!B8:H21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_phes_initial = parse_table_set(
    "Build limits - PHES",
    "Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B6", "B22:K30"],
    table_range = "B8:H21",
    header_rows = 2,
)
show_table(build_limits_phes_initial)
````

```@raw html
</details>
```

Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW): 12 rows × 7 columns [Build limits - PHES!B8:H21] (showing first 10 of 12 rows)

| Name | ISP Sub-region | Region | Pumped Hydro Energy Storage (PHES) limits (MW) — 8hrs storage | 24hrs storage | 48hrs storage | BOTN - Cethana |
|:--|:--|:--|--:|--:|--:|--:|
| Northern New South Wales | NNSW | NSW | 1275 | 500 | 500 | 0 |
| Central New South Wales | CNSW | NSW | 1750 | 235 | 83 | 0 |
| South New South Wales | SNSW | NSW | 2500 | 583 | 167 | 0 |
| Sydney, Newcastle, Wollongong | SNW | NSW | 0 | 0 | 0 | 0 |
| Northern Queensland | NQ | QLD | 1250 | 5278 | 111 | 0 |
| Central Queensland | CQ | QLD | 1000 | 0 | 89 | 0 |
| Gladstone Grid | GG | QLD | 0 | 0 | 0 | 0 |
| South Queensland | SQ | QLD | 1750 | 0 | 300 | 0 |
| Central South Australia | CSA | SA | 698 | 200 | 0 | 0 |
| South East South Australia | SESA | SA | 0 | 0 | 0 | 0 |


### Source notes 1

Text source ranges: title `Build limits - PHES!B25:B25`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_phes_text_01_title = read_source_range("Build limits - PHES", "B25:B25");
````

```@raw html
</details>
```

### Source notes 2

Text source ranges: title `Build limits - PHES!B27:B27`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_phes_text_02_title = read_source_range("Build limits - PHES", "B27:B27");
````

```@raw html
</details>
```

### Source notes 3

Text source ranges: title `Build limits - PHES!B29:B29`; notes `Build limits - PHES!B30:B30`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_phes_text_03_title = read_source_range("Build limits - PHES", "B29:B29");
build_limits_phes_text_03_notes =
    [read_source_range("Build limits - PHES", cell_range) for cell_range in ["B30:B30"]];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
