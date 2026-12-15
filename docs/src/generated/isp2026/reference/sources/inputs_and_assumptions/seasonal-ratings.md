```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/seasonal_ratings.jl"
```

# 2026 ISP: Seasonal ratings

## What this is

`Seasonal ratings`. Winter and summer ratings for existing, committed, advanced and new entrant generators.


## How it is read

### New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)

Table set ranges: title `Seasonal ratings!B9:E9`; notes `Seasonal ratings!B6:B7`, `Seasonal ratings!C11:E11`, `Seasonal ratings!B33:E36`; table `Seasonal ratings!B11:E32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_new_generation_technology_seasonal_ratings = parse_table_set(
    "Seasonal ratings",
    "New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)";
    title_range = "B9:E9",
    note_ranges = ["B6:B7", "C11:E11", "B33:E36"],
    table_range = "B11:E32",
)
show_table(seasonal_ratings_new_generation_technology_seasonal_ratings)
````

```@raw html
</details>
```

New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C): 21 rows × 4 columns [Seasonal ratings!B11:E32] (showing first 10 of 21 rows)

| Technology Type | Summer Peak (% of nameplate) | Summer Typical (% of nameplate) | Winter (% of nameplate) |
|:--|--:|--:|--:|
| OCGT (small GT) | 94.44 | 97.2 | 99.92 |
| OCGT (large GT) | 86.38 | 92.22 | 98.52 |
| CCGT | 87.27 | 93.03 | 97.55 |
| CCGT with CCS | 81.19 | 85.98 | 90.07 |
| Biomass | 98.53 | 99.96 | 100 |
| Large scale Solar PV | 100 | 100 | 100 |
| Solar Thermal (16hrs storage) | 100 | 100 | 100 |
| Battery storage (1hr storage) | 100 | 100 | 99.9494 |
| Battery storage (2hrs storage) | 100 | 100 | 99.8476 |
| Battery storage (4hrs storage) | 100 | 100 | 99.8975 |


### Existing, committed, anticipated, and additional generator seasonal ratings

Table set ranges: title `Seasonal ratings!B42:AI42`; notes none; table `Seasonal ratings!B43:AI770`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
seasonal_ratings_existing_committed_anticipated_and_additional_generator_seasonal_ratings =
    parse_table_set(
        "Seasonal ratings",
        "Existing, committed, anticipated, and additional generator seasonal ratings";
        title_range = "B42:AI42",
        note_ranges = String[],
        table_range = "B43:AI770",
        header_rows = 2,
    )
show_table(
    seasonal_ratings_existing_committed_anticipated_and_additional_generator_seasonal_ratings,
)
````

```@raw html
</details>
```

Existing, committed, anticipated, and additional generator seasonal ratings: 726 rows × 34 columns [Seasonal ratings!B43:AI770] (showing first 10 of 726 rows)

| IASR ID | Power Station | Status | Region | Summer Peak — 2025-26 | Summer Peak — 2026-27 | Summer Peak — 2027-28 | Summer Peak — 2028-29 | Summer Peak — 2029-30 | Summer Peak — 2030-31 | Summer Peak — 2031-32 | Summer Peak — 2032-33 | Summer Peak — 2033-34 | Summer Peak — 2034-35 | Summer Typical — 2025-26 | Summer Typical — 2026-27 | Summer Typical — 2027-28 | Summer Typical — 2028-29 | Summer Typical — 2029-30 | Summer Typical — 2030-31 | Summer Typical — 2031-32 | Summer Typical — 2032-33 | Summer Typical — 2033-34 | Summer Typical — 2034-35 | Winter — 2025 | Winter — 2026 | Winter — 2027 | Winter — 2028 | Winter — 2029 | Winter — 2030 | Winter — 2031 | Winter — 2032 | Winter — 2033 | Winter — 2034 |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| BW01 | Bayswater | Existing | NSW | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 630 | 0 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 0 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 660 | 0 |
| BW02 | Bayswater | Existing | NSW | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 0 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 0 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 0 |
| BW03 | Bayswater | Existing | NSW | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 0 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 0 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 0 |
| BW04 | Bayswater | Existing | NSW | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 655 | 0 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 0 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 685 | 0 |
| CALL_B_1 | Callide B | Existing | QLD | 325 | 325 | 325 | 350 | 350 | 350 | 0 | 0 | 0 | 0 | 350 | 350 | 350 | 350 | 350 | 350 | 0 | 0 | 0 | 0 | 350 | 350 | 350 | 350 | 350 | 350 | 350 | 0 | 0 | 0 |
| CALL_B_2 | Callide B | Existing | QLD | 325 | 325 | 325 | 350 | 350 | 350 | 0 | 0 | 0 | 0 | 350 | 350 | 350 | 350 | 350 | 350 | 0 | 0 | 0 | 0 | 350 | 350 | 350 | 350 | 350 | 350 | 350 | 0 | 0 | 0 |
| CPP_3 | Callide C | Existing | QLD | 424 | 424 | 424 | 424 | 424 | 424 | 424 | 424 | 424 | 424 | 424 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 424 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 |
| CPP_4 | Callide C | Existing | QLD | 0 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 420 | 0 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 0 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 | 466 |
| ER01 | Eraring | Existing | NSW | 660 | 660 | 660 | 660 | 0 | 0 | 0 | 0 | 0 | 0 | 672 | 672 | 672 | 672 | 0 | 0 | 0 | 0 | 0 | 0 | 720 | 720 | 720 | 720 | 0 | 0 | 0 | 0 | 0 | 0 |
| ER02 | Eraring | Existing | NSW | 660 | 660 | 660 | 660 | 0 | 0 | 0 | 0 | 0 | 0 | 672 | 672 | 672 | 672 | 0 | 0 | 0 | 0 | 0 | 0 | 720 | 720 | 720 | 720 | 0 | 0 | 0 | 0 | 0 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
