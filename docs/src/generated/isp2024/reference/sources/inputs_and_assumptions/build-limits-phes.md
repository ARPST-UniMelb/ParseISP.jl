```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/build_limits_phes.jl"
```

# 2024 ISP: Build limits - PHES

## What this is

The `Build limits - PHES` worksheet gives the maximum capacity of new pumped hydro in each subregion.
The limits do not include Snowy 2.0 and Borumba, which AEMO models as specific projects (`Build limits - PHES!B23` and `B29`).
AEMO combines the 6-hour and 12-hour options of the Entura report into one 8-hour option (`Build limits - PHES!B6`).
`BOTN - Cethana` is one project in Tasmania, with 750 MW and 20 hours of storage (`Storage properties!H24:H25`), so it is separate from the three storage durations.
Some limits are higher than the estimates in the Entura report, because AEMO raised them so that proposed projects fit (`Build limits - PHES!B25` and `B30`).

AEMO first simulates a few selected years, and can then leave out the options that are not built in them ([2023 ISP Methodology, p. 47](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=47)).
Of the options in this worksheet, AEMO's published PLEXOS models can build no 8-hour pumped hydro, except in NNSW and CQ in Progressive Change.
For 24-hour pumped hydro, they allow more than this worksheet in two subregions: 1,500 MW instead of 700 MW in VIC, and up to 400 MW instead of 0 in CQ.


## How it is read

### Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)

The table is in `Build limits - PHES!B8:H21`, its title is in `B2`, and its notes are in `B3:B6` and `B22:K30`.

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
show_table(build_limits_phes_initial; max_rows = 12)
````

```@raw html
</details>
```

Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW): 12 rows × 7 columns [Build limits - PHES!B8:H21]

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
| Tasmania | TAS | TAS | 1625 | 1200 | 371 | 750 |
| Victoria | VIC | VIC | 2700 | 700 | 400 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
