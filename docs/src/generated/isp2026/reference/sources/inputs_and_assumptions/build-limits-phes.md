```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/build_limits_phes.jl"
```

# 2026 ISP: Build limits - PHES

## What this is

The `Build limits - PHES` worksheet gives the maximum capacity of new pumped hydro in each subregion.
The limits do not include Snowy 2.0 and Borumba, which AEMO models as specific projects (`Build limits - PHES!B26:B27`).
`BOTN - Cethana - 20h` is one project in Tasmania, with 750 MW and 20 hours of storage (`Storage properties!H24:I24`), so it is separate from the three storage durations.

AEMO first simulates a few selected years, and can then leave out the options that are not built in them ([2025 ISP Methodology, p. 48](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=48)).
Of the options in this worksheet, AEMO's published PLEXOS models can build only 24-hour pumped hydro in NNSW, CNSW, CQ, WNV, and TAS, the Cethana project, and in Accelerated Transition also 48-hour pumped hydro in TAS.


## How it is read

### Pumped-hydro build limits (MW)

The table is in `Build limits - PHES!B8:H24`, its title is in `B2:H2`, and its notes are in `B3:H6` and `B25:H27`.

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
show_table(build_limits_phes_pumped_hydro_build_limits; max_rows = 15)
````

```@raw html
</details>
```

Pumped-hydro build limits (MW): 15 rows × 7 columns [Build limits - PHES!B8:H24]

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
| South East South Australia | SESA | SA | 0 | 0 | 0 | 0 |
| Tasmania | TAS | TAS | 1100 | 500 | 3900 | 750 |
| West and North Victoria | WNV | VIC | 1600 | 4700 | 9400 | 0 |
| Greater Melbourne and Geelong | MEL | VIC | 0 | 0 | 0 | 0 |
| South East Victoria | SEV | VIC | 0 | 0 | 0 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
