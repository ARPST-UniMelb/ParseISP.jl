```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/seasonal_ratings.jl"
```

# 2024 ISP: Seasonal ratings

## What this is

`Seasonal ratings`. Winter and summer ratings for existing, committed, advanced and new entrant generators.


## How it is read

### Seasonal ratings (available for dispatch in each season)

Text source ranges: title `Seasonal ratings!B2:B2`; notes `Seasonal ratings!B3:B8`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_text_01_title = read_source_range("Seasonal ratings", "B2:B2");
seasonal_ratings_text_01_notes =
    [read_source_range("Seasonal ratings", cell_range) for cell_range in ["B3:B8"]];
````

```@raw html
</details>
```

### New generation technologies

Table set ranges: title `Seasonal ratings!B10:B10`; notes `Seasonal ratings!B2:B8`, `Seasonal ratings!B32:B35`; table `Seasonal ratings!B12:E31`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_new_generation_technologies = parse_table_set(
    "Seasonal ratings",
    "New generation technologies";
    title_range = "B10:B10",
    note_ranges = ["B2:B8", "B32:B35"],
    table_range = "B12:E31",
)
show_table(seasonal_ratings_new_generation_technologies)
````

```@raw html
</details>
```

New generation technologies: 19 rows × 4 columns [Seasonal ratings!B12:E31] (showing first 10 of 19 rows)

| Generator type | Summer Peak (% of nameplate) | Summer Typical (% of nameplate) | Winter (% of nameplate) |
|:--|--:|--:|--:|
| OCGT (small GT) | 97.7017 | 100 | 100 |
| OCGT (large GT) | 86.3842 | 92.1887 | 98.5177 |
| CCGT | 87.2673 | 92.9095 | 97.5487 |
| CCGT with CCS | 81.1854 | 85.9413 | 90.0714 |
| Biomass | 94.9299 | 100 | 100 |
| Large scale Solar PV | 100 | 100 | 100 |
| Solar Thermal (15hrs storage) | 100 | 100 | 100 |
| Battery storage (1hr storage) | 100 | 100 | 99.9494 |
| Battery storage (2hrs storage) | 100 | 100 | 99.8476 |
| Battery storage (4hrs storage) | 100 | 100 | 99.8975 |


### Existing generators

Table set ranges: title `Seasonal ratings!B40:B40`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B41:AH492`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_existing_generators = parse_table_set(
    "Seasonal ratings",
    "Existing generators";
    title_range = "B40:B40",
    note_ranges = ["B2:B8"],
    table_range = "B41:AH492",
    header_rows = 2,
)
show_table(seasonal_ratings_existing_generators)
````

```@raw html
</details>
```

Existing generators: 450 rows × 33 columns [Seasonal ratings!B41:AH492] (showing first 10 of 450 rows)

| Generator | DUID | Region | Summer Peak — 2023-24 | Summer Peak — 2024-25 | Summer Peak — 2025-26 | Summer Peak — 2026-27 | Summer Peak — 2027-28 | Summer Peak — 2028-29 | Summer Peak — 2029-30 | Summer Peak — 2030-31 | Summer Peak — 2031-32 | Summer Peak — 2032-33 | Summer Typical — 2023-24 | Summer Typical — 2024-25 | Summer Typical — 2025-26 | Summer Typical — 2026-27 | Summer Typical — 2027-28 | Summer Typical — 2028-29 | Summer Typical — 2029-30 | Summer Typical — 2030-31 | Summer Typical — 2031-32 | Summer Typical — 2032-33 | Winter — 2023 | Winter — 2024 | Winter — 2025 | Winter — 2026 | Winter — 2027 | Winter — 2028 | Winter — 2029 | Winter — 2030 | Winter — 2031 | Winter — 2032 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Bayswater | BW01 | NSW | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 |
| Bayswater | BW02 | NSW | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 |
| Bayswater | BW03 | NSW | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 |
| Bayswater | BW04 | NSW | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 |
| Callide B | CALL_B_1 | QLD | 325 | 325 | 325 | 325 | 325 | 325 | 0 | 0 | 0 | 0 | 325 | 325 | 325 | 325 | 325 | 325 | 0 | 0 | 0 | 0 | 350 | 350 | 350 | 350 | 350 | 350 | 0 | 0 | 0 | 0 |
| Callide B | CALL_B_2 | QLD | 325 | 325 | 325 | 325 | 325 | 325 | 0 | 0 | 0 | 0 | 325 | 325 | 325 | 325 | 325 | 325 | 0 | 0 | 0 | 0 | 350 | 350 | 350 | 350 | 350 | 350 | 0 | 0 | 0 | 0 |
| Callide C | CPP_3 | QLD | 0 | 434 | 434 | 434 | 434 | 434 | 434 | 434 | 434 | 434 | 0 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 0 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 |
| Callide C | CPP_4 | QLD | 0 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 0 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 0 | 0 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 |
| Eraring | ER01 | NSW | 680 | 680 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 680 | 672 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 720 | 720 | 720 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Eraring | ER02 | NSW | 680 | 680 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 680 | 680 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 720 | 720 | 720 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Committed generators 1

Table set ranges: title `Seasonal ratings!B494:B494`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B495:AH531`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_committed_generators = parse_table_set(
    "Seasonal ratings",
    "Committed generators 1";
    title_range = "B494:B494",
    note_ranges = ["B2:B8"],
    table_range = "B495:AH531",
    header_rows = 2,
)
show_table(seasonal_ratings_committed_generators)
````

```@raw html
</details>
```

Committed generators 1: 35 rows × 33 columns [Seasonal ratings!B495:AH531] (showing first 10 of 35 rows)

| Generator | DUID | Region | Summer Peak — 2023-24 | Summer Peak — 2024-25 | Summer Peak — 2025-26 | Summer Peak — 2026-27 | Summer Peak — 2027-28 | Summer Peak — 2028-29 | Summer Peak — 2029-30 | Summer Peak — 2030-31 | Summer Peak — 2031-32 | Summer Peak — 2032-33 | Summer Typical — 2023-24 | Summer Typical — 2024-25 | Summer Typical — 2025-26 | Summer Typical — 2026-27 | Summer Typical — 2027-28 | Summer Typical — 2028-29 | Summer Typical — 2029-30 | Summer Typical — 2030-31 | Summer Typical — 2031-32 | Summer Typical — 2032-33 | Winter — 2023 | Winter — 2024 | Winter — 2025 | Winter — 2026 | Winter — 2027 | Winter — 2028 | Winter — 2029 | Winter — 2030 | Winter — 2031 | Winter — 2032 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Kurri Kurri OCGT | Kurri Kurri 1 | NSW | 0 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 0 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 0 | 0 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 |
| Kurri Kurri OCGT | Kurri Kurri 2 | NSW | 0 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 0 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 0 | 0 | 330 | 330 | 330 | 330 | 330 | 330 | 330 | 330 |
| Tallawarra B\* | Tallawarra B | NSW | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 318 | 0 | 320 | 320 | 320 | 320 | 320 | 320 | 320 | 320 | 320 |
| Kidston | Kidston Pumped Storage Hydro 1 | QLD | 0 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 0 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 0 | 0 | 250 | 250 | 250 | 250 | 250 | 250 | 250 | 250 |
| Snowy 2.0 | SNO2PH01 | NSW | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 244.4 | 366.7 | 366.7 | 366.7 | 366.7 |
| Snowy 2.0 | SNO2PH02 | NSW | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 244.4 | 366.7 | 366.7 | 366.7 | 366.7 |
| Snowy 2.0 | SNO2PH03 | NSW | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 244.4 | 366.7 | 366.7 | 366.7 | 366.7 |
| Snowy 2.0 | SNO2PH04 | NSW | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 244.4 | 366.7 | 366.7 | 366.7 | 366.7 |
| Snowy 2.0 | SNO2PH05 | NSW | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 244.4 | 366.7 | 366.7 | 366.7 | 366.7 |
| Snowy 2.0 | SNO2PH06 | NSW | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 366.7 | 366.7 | 366.7 | 366.7 | 366.7 | 0 | 0 | 0 | 0 | 0 | 244.4 | 366.7 | 366.7 | 366.7 | 366.7 |


### Anticipated projects

Table set ranges: title `Seasonal ratings!B533:B533`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B534:AH551`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_anticipated_projects = parse_table_set(
    "Seasonal ratings",
    "Anticipated projects";
    title_range = "B533:B533",
    note_ranges = ["B2:B8"],
    table_range = "B534:AH551",
    header_rows = 2,
)
show_table(seasonal_ratings_anticipated_projects)
````

```@raw html
</details>
```

Anticipated projects: 16 rows × 33 columns [Seasonal ratings!B534:AH551] (showing first 10 of 16 rows)

| Generator | DUID | Region | Summer Peak — 2023-24 | Summer Peak — 2024-25 | Summer Peak — 2025-26 | Summer Peak — 2026-27 | Summer Peak — 2027-28 | Summer Peak — 2028-29 | Summer Peak — 2029-30 | Summer Peak — 2030-31 | Summer Peak — 2031-32 | Summer Peak — 2032-33 | Summer Typical — 2023-24 | Summer Typical — 2024-25 | Summer Typical — 2025-26 | Summer Typical — 2026-27 | Summer Typical — 2027-28 | Summer Typical — 2028-29 | Summer Typical — 2029-30 | Summer Typical — 2030-31 | Summer Typical — 2031-32 | Summer Typical — 2032-33 | Winter — 2023 | Winter — 2024 | Winter — 2025 | Winter — 2026 | Winter — 2027 | Winter — 2028 | Winter — 2029 | Winter — 2030 | Winter — 2031 | Winter — 2032 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SA Hydrogen Turbine | SA Hydrogen Turbine | SA | 0 | 0 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 0 | 0 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 0 | 0 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 200 |
| Borumba | QEJP - Borumba | QLD | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1998 | 1998 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1998 | 1998 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1998 | 1998 |
| Aramara Solar Farm | Aramara Solar Farm | QLD | 0 | 0 | 0 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 0 | 0 | 0 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 0 | 0 | 0 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 | 101.4 |
| Banksia Solar Farm | Banksia Solar Farm | QLD | 0 | 0 | 58.8 | 58.8 | 58.8 | 58.8 | 58.8 | 58.8 | 58.8 | 58.8 | 0 | 0 | 60 | 60 | 60 | 60 | 60 | 60 | 60 | 60 | 0 | 0 | 60 | 60 | 60 | 60 | 60 | 60 | 60 | 60 |
| Culcairn Solar Farm | Culcairn Solar Farm | NSW | 0 | 0 | 332.44 | 332.44 | 332.44 | 332.44 | 332.44 | 332.44 | 332.44 | 332.44 | 0 | 0 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 | 0 | 0 | 19.98 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 | 349.98 |
| Cultana Solar Farm | Cultana Solar Farm | SA | 0 | 0 | 0 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 0 | 0 | 0 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 0 | 0 | 0 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 | 279.76 |
| Derby Solar Farm | Derby Solar Farm | VIC | 0 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 0 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 0 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 | 95.1 |
| Frasers Solar Farm | Frasers Solar Farm | VIC | 0 | 0 | 77 | 77 | 77 | 77 | 77 | 77 | 77 | 77 | 0 | 0 | 77 | 77 | 77 | 77 | 77 | 77 | 77 | 77 | 0 | 0 | 0 | 77 | 77 | 77 | 77 | 77 | 77 | 77 |
| Horsham Solar Farm | Horsham Solar Farm | VIC | 0 | 0 | 0 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 0 | 0 | 0 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 0 | 0 | 0 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 | 118.8 |
| Lockhart Hybrid Facility - Solar | Lockhart Hybrid Facility - Solar | NSW | 0 | 0 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 0 | 0 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 0 | 0 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 | 9.9 |


### Existing, Committed and Anticipated batteries

Table set ranges: title `Seasonal ratings!B553:B553`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B554:AH609`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_existing_committed_and_anticipated_batteries = parse_table_set(
    "Seasonal ratings",
    "Existing, Committed and Anticipated batteries";
    title_range = "B553:B553",
    note_ranges = ["B2:B8"],
    table_range = "B554:AH609",
    header_rows = 2,
)
show_table(seasonal_ratings_existing_committed_and_anticipated_batteries)
````

```@raw html
</details>
```

Existing, Committed and Anticipated batteries: 54 rows × 33 columns [Seasonal ratings!B554:AH609] (showing first 10 of 54 rows)

| Generator | DUID | Region | Summer Peak — 2023-24 | Summer Peak — 2024-25 | Summer Peak — 2025-26 | Summer Peak — 2026-27 | Summer Peak — 2027-28 | Summer Peak — 2028-29 | Summer Peak — 2029-30 | Summer Peak — 2030-31 | Summer Peak — 2031-32 | Summer Peak — 2032-33 | Summer Typical — 2023-24 | Summer Typical — 2024-25 | Summer Typical — 2025-26 | Summer Typical — 2026-27 | Summer Typical — 2027-28 | Summer Typical — 2028-29 | Summer Typical — 2029-30 | Summer Typical — 2030-31 | Summer Typical — 2031-32 | Summer Typical — 2032-33 | Winter — 2023 | Winter — 2024 | Winter — 2025 | Winter — 2026 | Winter — 2027 | Winter — 2028 | Winter — 2029 | Winter — 2030 | Winter — 2031 | Winter — 2032 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Adelaide Desalination Plant BESS | ADPBA1G | SA | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 |
| Aldoga BESS Stage 1 | Aldoga BESS Stage 1 | QLD | 0 | 0 | 400 | 400 | 400 | 400 | 400 | 400 | 400 | 400 | 0 | 0 | 400 | 400 | 400 | 400 | 400 | 400 | 400 | 400 | 0 | 0 | 400 | 400 | 400 | 400 | 400 | 400 | 400 | 400 |
| Ballarat Energy Storage System | BALBG1 | VIC | 28.8 | 28.8 | 28.8 | 28.8 | 28.8 | 28.8 | 19.2 | 19.2 | 19.2 | 19.2 | 29.9 | 29.9 | 29.9 | 29.9 | 29.9 | 29.9 | 19.9 | 19.9 | 19.9 | 19.9 | 29.9 | 29.9 | 29.9 | 29.9 | 29.9 | 29.9 | 19.9 | 19.9 | 19.9 | 19.9 |
| Blyth BESS | Blyth BESS | SA | 0 | 160 | 193.98 | 193.98 | 193.98 | 193.98 | 193.98 | 193.98 | 193.98 | 193.98 | 0 | 160 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 0 | 0 | 200 | 200 | 200 | 200 | 200 | 200 | 200 | 200 |
| Bolivar Waste Water Treatment BESS | BOWWBA1G | SA | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 |
| Bouldercombe Battery project | BBATTERY | QLD | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 0 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 |
| Broken Hill BESS | Broken Hill BESS | NSW | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 0 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 |
| Bulgana Green Power Hub BESS | BULBESG1 | VIC | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 | 20 |
| Bungama Solar BESS | Bungama Solar BESS | SA | 0 | 0 | 150 | 150 | 150 | 150 | 150 | 150 | 150 | 150 | 0 | 0 | 150 | 150 | 150 | 150 | 150 | 150 | 150 | 150 | 0 | 0 | 0 | 150 | 150 | 150 | 150 | 150 | 150 | 150 |
| Capital Battery | CAPBES1G | NSW | 4.95 | 99 | 99 | 99 | 99 | 99 | 99 | 99 | 99 | 99 | 4.95 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 0 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 | 99.99 |


### Additional projects

Table set ranges: title `Seasonal ratings!B611:B611`; notes `Seasonal ratings!B2:B8`, `Seasonal ratings!B627:B627`; table `Seasonal ratings!B612:AH626`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_additional_projects = parse_table_set(
    "Seasonal ratings",
    "Additional projects";
    title_range = "B611:B611",
    note_ranges = ["B2:B8", "B627:B627"],
    table_range = "B612:AH626",
    header_rows = 2,
)
show_table(seasonal_ratings_additional_projects)
````

```@raw html
</details>
```

Additional projects: 13 rows × 33 columns [Seasonal ratings!B612:AH626] (showing first 10 of 13 rows)

| Generator | DUID | Region | Summer Peak — 2023-24 | Summer Peak — 2024-25 | Summer Peak — 2025-26 | Summer Peak — 2026-27 | Summer Peak — 2027-28 | Summer Peak — 2028-29 | Summer Peak — 2029-30 | Summer Peak — 2030-31 | Summer Peak — 2031-32 | Summer Peak — 2032-33 | Summer Typical — 2023-24 | Summer Typical — 2024-25 | Summer Typical — 2025-26 | Summer Typical — 2026-27 | Summer Typical — 2027-28 | Summer Typical — 2028-29 | Summer Typical — 2029-30 | Summer Typical — 2030-31 | Summer Typical — 2031-32 | Summer Typical — 2032-33 | Winter — 2023 | Winter — 2024 | Winter — 2025 | Winter — 2026 | Winter — 2027 | Winter — 2028 | Winter — 2029 | Winter — 2030 | Winter — 2031 | Winter — 2032 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Coppabella Wind Farm | Coppabella Wind Farm | NSW | 0 | 0 | 40.02 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 0 | 0 | 40.02 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 0 | 0 | 0 | 200.1 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 | 270.48 |
| Derby Solar Project BESS | Derby Solar Project BESS | VIC | 0 | 0 | 85 | 85 | 85 | 85 | 85 | 85 | 85 | 85 | 0 | 0 | 85 | 85 | 85 | 85 | 85 | 85 | 85 | 85 | 0 | 0 | 85 | 85 | 85 | 85 | 85 | 85 | 85 | 85 |
| Fulham Solar Farm | Fulham Solar Farm | VIC | 0 | 0 | 0 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 0 | 0 | 0 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 0 | 0 | 0 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 | 83.28 |
| Fulham Solar Farm BESS | Fulham Solar Farm BESS | VIC | 0 | 0 | 0 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 0 | 0 | 0 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 0 | 0 | 0 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 | 64.8 |
| Goulburn River BESS | Goulburn River BESS | NSW | 0 | 0 | 49 | 49 | 49 | 49 | 49 | 49 | 49 | 49 | 0 | 0 | 49 | 49 | 49 | 49 | 49 | 49 | 49 | 49 | 0 | 0 | 49 | 49 | 49 | 49 | 49 | 49 | 49 | 49 |
| Horsham Solar Farm BESS | Horsham Solar Farm BESS | VIC | 0 | 0 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 0 | 0 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 0 | 0 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 | 50.01 |
| Kiamal Solar Farm – Stage 2 | Kiamal Solar Farm - Stage 2 | VIC | 0 | 0 | 0 | 0 | 141.9 | 141.9 | 141.9 | 141.9 | 141.9 | 141.9 | 0 | 0 | 0 | 0 | 148.5 | 148.5 | 148.5 | 148.5 | 148.5 | 148.5 | 0 | 0 | 0 | 150.04 | 150.04 | 150.04 | 150.04 | 150.04 | 150.04 | 150.04 |
| Kiamal Solar Farm – Stage 2 BESS | Kiamal Solar Farm Stage 2 BESS | VIC | 0 | 0 | 0 | 0 | 141.9 | 141.9 | 141.9 | 141.9 | 141.9 | 141.9 | 0 | 0 | 0 | 0 | 148.5 | 148.5 | 148.5 | 148.5 | 148.5 | 148.5 | 0 | 0 | 0 | 150.04 | 150.04 | 150.04 | 150.04 | 150.04 | 150.04 | 150.04 |
| Kogan Gas | Kogan Gas | QLD | 0 | 0 | 0 | 168 | 168 | 168 | 168 | 168 | 168 | 168 | 0 | 0 | 0 | 184 | 184 | 184 | 184 | 184 | 184 | 184 | 0 | 0 | 0 | 200 | 200 | 200 | 200 | 200 | 200 | 200 |
| Limondale BESS | Limondale BESS | NSW | 0 | 0 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 0 | 0 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 0 | 0 | 50 | 50 | 50 | 50 | 50 | 50 | 50 | 50 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
