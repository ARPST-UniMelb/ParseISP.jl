```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/build_limits_phes.jl"
```

# 2026 ISP: Build limits - PHES

## What this is

`Build limits - PHES`. Modelled limitations for PHES impacting build constraints within the expansion modelling.


## How it is read

### Pumped-hydro build limits (MW)

Table set ranges: title `Build limits - PHES!B2:H2`; notes `Build limits - PHES!B3:H6`, `Build limits - PHES!B25:H27`; table `Build limits - PHES!B8:H24`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_limits_phes_pumped_hydro_build_limits = parse_table_set(
    "Build limits - PHES",
    "Pumped-hydro build limits (MW)";
    title_range = "B2:H2",
    note_ranges = ["B3:H6", "B25:H27"],
    table_range = "B8:H24",
    header_rows = 2,
)
show_table(build_limits_phes_pumped_hydro_build_limits)
````

```@raw html
</details>
```

Pumped-hydro build limits (MW): 15 rows × 7 columns [Build limits - PHES!B8:H24] (showing first 10 of 15 rows)

| Name | ISP Sub-region | Region | Pumped Hydro Energy Storage (PHES) limits (MW) — Pumped Hydro (10hrs storage) | Pumped Hydro (24hrs storage) | Pumped Hydro (48hrs storage) | BOTN - Cethana - 20h |
|:--|:--|:--|--:|--:|--:|--:|
| Northern New South Wales | NNSW | NSW | 2500 | 9400 | 19500 | 0 |
| Central New South Wales | CNSW | NSW | 1000 | 5200 | 3900 | 0 |
| South New South Wales | SNSW | NSW | 1500 | 2100 | 2300 | 0 |
| Sydney, Newcastle, Wollongong | SNW | NSW | 300 | 0 | 0 | 0 |
| Northern Queensland | NQ | QLD | 1000 | 6500 | 10200 | 0 |
| Central Queensland | CQ | QLD | 1400 | 1200 | 6300 | 0 |
| Gladstone Grid | GG | QLD | 0 | 0 | 0 | 0 |
| South Queensland | SQ | QLD | 1000 | 1000 | 1600 | 0 |
| Northern South Australia | NSA | SA | 100 | 1000 | 800 | 0 |
| Central South Australia | CSA | SA | 100 | 0 | 0 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
