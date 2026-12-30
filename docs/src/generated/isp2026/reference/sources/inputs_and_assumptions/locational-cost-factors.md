```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/locational_cost_factors.jl"
```

# 2026 ISP: Locational Cost Factors

## What this is

The `Locational Cost Factors` worksheet gives the factors that convert the [build cost](build-costs.md) of a new technology in a low-cost zone to its cost in another place (`Locational Cost Factors!B6`).
The last table gives the factor of each technology, which is the sum of the factors of its cost components, each multiplied by the share of that component in the capital cost (`Locational Cost Factors!B5`).
In this sum, the factor under `Equipment and installation costs` applies to the equipment share only, because installation has its own column.
The `O&M costs` factor is for fixed and variable operating costs (`Locational Cost Factors!B79`).


## How it is read

### Non-pumped-hydro locational cost factors

The table is in `Locational Cost Factors!B10:H75`, its title is in `B9:H9`, and its notes are in `B3`, `K10`, `K52:K53`, and `B76:H80`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_non_pumped_hydro_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Non-pumped-hydro locational cost factors";
    title_range = "B9:H9",
    note_ranges = ["B3:B3", "K10:K10", "K52:K53", "B76:H80"],
    table_range = "B10:H75",
)
show_table(locational_cost_factors_non_pumped_hydro_locational_cost_factors)
````

```@raw html
</details>
```

Non-pumped-hydro locational cost factors: 65 rows × 7 columns [Locational Cost Factors!B10:H75] (showing first 10 of 65 rows)

| Cost zone / REZ ID | REZ name | Equipment and installation costs | Fuel connection costs | Cost of land and development 2 | Installation costs | O&M costs 3 |
|:--|:--|--:|--:|--:|--:|--:|
| NQ | Subregional Reference Node | 0.9916 | 1.0832 | 1.4598 | 1.1721 | 1.15 |
| CQ | Subregional Reference Node | 1.0181 | 1.1725 | 1 | 1.3225 | 1.2453 |
| GG | Subregional Reference Node | 0.9913 | 1.1325 | 1 | 1.2696 | 1.1991 |
| SQ | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 |
| NNSW | Subregional Reference Node | 1.0245 | 1.1015 | 0.9284 | 1.1776 | 1.1334 |
| CNSW | Subregional Reference Node | 1.0278 | 1.0839 | 0.7278 | 1.1393 | 1.1044 |
| SNSW | Subregional Reference Node | 1.0182 | 1.0103 | 0.9284 | 1.0025 | 1.0062 |
| SNW | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 |
| WNV | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 |
| MEL | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 |


### Pumped-hydro locational cost factors

The table is in `Locational Cost Factors!B84:I129`, its title is in `B83:I83`, and its notes are in `B3:B4` and `B130:I132`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_pumped_hydro_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Pumped-hydro locational cost factors";
    title_range = "B83:I83",
    note_ranges = ["B3:B4", "B130:I132"],
    table_range = "B84:I129",
)
show_table(locational_cost_factors_pumped_hydro_locational_cost_factors)
````

```@raw html
</details>
```

Pumped-hydro locational cost factors: 45 rows × 8 columns [Locational Cost Factors!B84:I129] (showing first 10 of 45 rows)

| Subregion | Duration | Equipment and installation costs | Fuel connection costs | Cost of land and development | Installation costs | Topographical cost | O&M costs 2 |
|:--|:--|--:|--:|--:|--:|--:|--:|
| NQ | Pumped Hydro (10hrs storage) | 1.08 | 1 | 0.894 | 1.1818 | 1.0703 | 1.15 |
| NQ | Pumped Hydro (24hrs storage) | 1.08 | 1 | 0.894 | 1.1818 | 0.9219 | 1.15 |
| NQ | Pumped Hydro (48hrs storage) | 1.08 | 1 | 0.894 | 1.1818 | 0.8512 | 1.15 |
| CQ | Pumped Hydro (10hrs storage) | 1.05 | 1 | 0.4442 | 1.103 | 1.026 | 1.2453 |
| CQ | Pumped Hydro (24hrs storage) | 1.05 | 1 | 0.4442 | 1.103 | 1.0359 | 1.2453 |
| CQ | Pumped Hydro (48hrs storage) | 1.05 | 1 | 0.4442 | 1.103 | 0.8147 | 1.2453 |
| GG | Pumped Hydro (10hrs storage) | 1 | 1 | 0.6299 | 1.1523 | 0.9832 | 1.1991 |
| GG | Pumped Hydro (24hrs storage) | 1 | 1 | 0.6299 | 1.1523 | 1.0195 | 1.1991 |
| GG | Pumped Hydro (48hrs storage) | 1 | 1 | 0.6299 | 1.1523 | 0.9923 | 1.1991 |
| SQ | Pumped Hydro (10hrs storage) | 1 | 1 | 0.6299 | 1.0538 | 0.8644 | 1 |


### Technology cost breakdown ratios

The table is in `Locational Cost Factors!B135:G156`, its title is in `B134:G134`, and its notes are in `B5` and `B157:G158`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_technology_cost_breakdown_ratios = parse_table_set(
    "Locational Cost Factors",
    "Technology cost breakdown ratios";
    title_range = "B134:G134",
    note_ranges = ["B5:B5", "B157:G158"],
    table_range = "B135:G156",
)
show_table(locational_cost_factors_technology_cost_breakdown_ratios)
````

```@raw html
</details>
```

Technology cost breakdown ratios: 21 rows × 6 columns [Locational Cost Factors!B135:G156] (showing first 10 of 21 rows)

| Technology | Equipment costs | Fuel connection costs | Cost of land and development | Installation costs | Topographical cost |
|:--|--:|--:|--:|--:|:--|
| OCGT (small GT) | 0.6125 | 0.0463 | 0.0787 | 0.2625 | Not Applicable |
| OCGT (large GT) | 0.5991 | 0.0672 | 0.077 | 0.2567 | Not Applicable |
| CCGT | 0.6265 | 0.0244 | 0.0806 | 0.2685 | Not Applicable |
| CCGT with CCS | 0.7732 | 0.0113 | 0.0816 | 0.1338 | Not Applicable |
| Biomass | 0.5505 | 0 | 0.0826 | 0.367 | Not Applicable |
| Large scale Solar PV | 0.566 | 0 | 0.0566 | 0.3774 | Not Applicable |
| Solar Thermal (16hrs Storage) | 0.7247 | 0 | 0.0338 | 0.2416 | Not Applicable |
| Battery storage (1hr storage) | 0.7828 | 0 | 0.0554 | 0.1618 | Not Applicable |
| Battery storage (2hrs storage) | 0.7944 | 0 | 0.0415 | 0.164 | Not Applicable |
| Battery storage (4hrs storage) | 0.804 | 0 | 0.0299 | 0.1661 | Not Applicable |


### Technology-specific locational cost factors

The table is in `Locational Cost Factors!B162:X227`, and its title is in `B161:X161`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
locational_cost_factors_technology_specific_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Technology-specific locational cost factors";
    title_range = "B161:X161",
    note_ranges = String[],
    table_range = "B162:X227",
)
show_table(locational_cost_factors_technology_specific_locational_cost_factors)
````

```@raw html
</details>
```

Technology-specific locational cost factors: 65 rows × 23 columns [Locational Cost Factors!B162:X227] (showing first 10 of 65 rows)

| Cost zone / REZ ID | REZ name / Description | OCGT (small GT) | OCGT (large GT) | CCGT | CCGT with CCS | Biomass | Large scale Solar PV | Solar Thermal (16hrs storage) | Battery storage (1hr storage) | Battery storage (2hrs storage) | Battery storage (4hrs storage) | Battery Storage (8hrs storage) | Wind | Wind - Offshore (fixed) | Wind - offshore (floating) | Pumped Hydro (10hrs storage) | Pumped Hydro (24hrs storage) | Pumped Hydro (48hrs storage) | Distributed Resources Solar | Distributed Resources Batteries | Alkaline Electrolyser | BOTN - Cethana |
|:--|:--|--:|--:|--:|--:|--:|:--|:--|--:|--:|--:|--:|:--|:--|:--|--:|--:|--:|--:|--:|:--|:--|
| NQ | Subregional Reference Node | 1.0801 | 1.0801 | 1.08 | 1.055 | 1.0965 | Not Applicable | Not Applicable | 1.0467 | 1.0406 | 1.0356 | 1.0306 | Not Applicable | Not Applicable | Not Applicable | 1.1057 | 1.0463 | 1.018 | 1.0862 | 1.0392 | Not Applicable | Not Applicable |
| CQ | Subregional Reference Node | 1.1037 | 1.1052 | 1.1021 | 1.0591 | 1.1283 | Not Applicable | Not Applicable | 1.0663 | 1.0673 | 1.0681 | 1.0689 | Not Applicable | Not Applicable | Not Applicable | 1.0253 | 1.0292 | 0.9407 | 1.1319 | 1.0661 | Not Applicable | Not Applicable |
| GG | Subregional Reference Node | 1.0716 | 1.0729 | 1.0702 | 1.0308 | 1.0941 | Not Applicable | Not Applicable | 1.0368 | 1.0373 | 1.0378 | 1.0382 | Not Applicable | Not Applicable | Not Applicable | 1.032 | 1.0465 | 1.0356 | 1.0968 | 1.0362 | Not Applicable | Not Applicable |
| SQ | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | Not Applicable | 0.9451 | 1.023 | 1.039 | 1 | 1 | Not Applicable | Not Applicable |
| NNSW | Subregional Reference Node | 1.0607 | 1.0616 | 1.0598 | 1.038 | 1.0728 | Not Applicable | Not Applicable | 1.044 | 1.0456 | 1.0471 | 1.0485 | Not Applicable | Not Applicable | Not Applicable | 1.0665 | 1.0601 | 0.9861 | 1.0768 | 1.0452 | Not Applicable | Not Applicable |
| CNSW | Subregional Reference Node | 1.036 | 1.0371 | 1.0349 | 1.0188 | 1.0439 | Not Applicable | Not Applicable | 1.0292 | 1.0336 | 1.0373 | 1.0409 | Not Applicable | Not Applicable | Not Applicable | 1.0664 | 1.0463 | 1.0564 | 1.0529 | 1.0336 | Not Applicable | Not Applicable |
| SNSW | Subregional Reference Node | 1.0067 | 1.0067 | 1.0066 | 1.0087 | 1.005 | Not Applicable | Not Applicable | 1.0107 | 1.0119 | 1.0129 | 1.0139 | Not Applicable | Not Applicable | Not Applicable | 1.1618 | 1.1222 | 1.2148 | 1.0072 | 1.0121 | Not Applicable | Not Applicable |
| SNW | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | Not Applicable | 1.0469 | 1.0614 | 1.0505 | 1 | 1 | Not Applicable | Not Applicable |
| WNV | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | Not Applicable | 0.9996 | 0.9689 | 1.0227 | 1 | 1 | Not Applicable | Not Applicable |
| MEL | Subregional Reference Node | 1 | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | 1 | 1 | 1 | 1 | Not Applicable | Not Applicable | Not Applicable | 1.0238 | 1.0383 | 1.0274 | 1 | 1 | Not Applicable | Not Applicable |


## How ParseISP uses it

For new thermal units, ParseISP multiplies the base values of [Fixed OPEX](fixed-opex.md) and [Variable OPEX](variable-opex.md) by the factor in the last table, as AEMO does in [New Entrant Data Summary](new-entrant-data-summary.md).
The results are in `Generator.cfom` and `Generator.cvom`.
AEMO's note in this worksheet names the `O&M costs` factor for these costs instead (`Locational Cost Factors!B79`).
For a new CCGT in CQ, the factor is 1.10 in the last table and 1.25 under `O&M costs`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
