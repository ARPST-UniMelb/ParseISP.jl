```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/fuel_price_summary.jl"
```

# 2024 ISP: Fuel Price Summary

## What this is

The `Fuel Price Summary` worksheet gives the fuel price of each generator in one scenario, calculated from AEMO's price forecasts, in real 2023 dollars per GJ.
The published workbook selects Green Energy Exports (`Fuel Price Summary!C7`), and [Coal and Biomass price](coal-and-biomass-price.md) and [Gas, Liquid fuel, H2 price](gas-liquid-fuel-h2-price.md) give the prices of all scenarios.
The prices of gas generators already include the biomethane that AEMO assumes in the gas network, so blending it again counts it twice.
In FY2041–42, for example, the price of Tallawarra is \$15.93/GJ with biomethane and \$8.99/GJ for natural gas alone.
The prices of `Kogan Gas` and `SA Hydrogen Turbine` include hydrogen instead of biomethane.
A price of 0 for hydrogen engines before FY2025–26 means that AEMO gives no hydrogen price for those years.


## How it is read

### Selected fuel-price scenarios

The table is in `Fuel Price Summary!B7:C10`, and its notes are in `B2:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_selected_scenarios = parse_table_set(
    "Fuel Price Summary",
    "selected fuel-price scenarios";
    title_range = nothing,
    note_ranges = ["B2:B3"],
    table_range = "B7:C10",
)
show_table(fuel_price_summary_selected_scenarios)
````

```@raw html
</details>
```

selected fuel-price scenarios: 3 rows × 2 columns [Fuel Price Summary!B7:C10]

| Scenario | Green Energy Exports |
|:--|:--|
| Gas price scenario | Green Energy Exports |
| Coal price scenario | Low price |
| Hydrogen price scenario | Hydrogen Export |


### Consultant scenario mapping

The table is in `Fuel Price Summary!I7:Q10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_consultant_mapping = parse_table_set(
    "Fuel Price Summary",
    "consultant scenario mapping";
    title_range = nothing,
    note_ranges = String[],
    table_range = "I7:Q10",
    header_rows = 2,
)
show_table(fuel_price_summary_consultant_mapping)
````

```@raw html
</details>
```

consultant scenario mapping: 2 rows × 4 columns [Fuel Price Summary!I7:Q10]

| Gas price scenario | Green Energy Exports | Step Change | Progressive Change |
|:--|:--|:--|:--|
| Coal and biomass price scenario | Low price | Central | High price |
| Hydrogen price scenario | Hydrogen Export | - | - |


### Fuel Price (\$/GJ) — Existing generators

The table is in `Fuel Price Summary!B13:AL265`, its title is in `B12`, and its notes are in `B2:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_existing_generators = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Existing generators";
    title_range = "B12:B12",
    note_ranges = ["B2:B3"],
    table_range = "B13:AL265",
)
show_table(fuel_price_summary_existing_generators)
````

```@raw html
</details>
```

Fuel Price (\$/GJ) — Existing generators: 252 rows × 37 columns [Fuel Price Summary!B13:AL265] (showing first 10 of 252 rows)

| Generator | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Bayswater | NSW | Black Coal | CNSW | Bayswater | 1.9824 | 2.0062 | 1.9561 | 1.9145 | 3.0484 | 3.0074 | 2.9855 | 2.9817 | 2.9628 | 2.9444 | 2.9237 | 2.8964 | 2.8703 | 2.8159 | 2.7335 | 2.6516 | 2.5702 | 2.5482 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 |
| Eraring | NSW | Black Coal | SNW | Eraring | 9.5273 | 4.4702 | 4.096 | 3.4804 | 3.3301 | 3.2853 | 3.2614 | 3.2415 | 3.2222 | 3.2035 | 3.1823 | 3.1525 | 3.1227 | 3.0608 | 2.967 | 2.8738 | 2.7811 | 2.6891 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 |
| Mt Piper | NSW | Black Coal | CNSW | Mt Piper | 3.7259 | 3.6285 | 4.096 | 3.4804 | 3.3301 | 3.2853 | 3.2614 | 3.2415 | 3.2222 | 3.2035 | 3.1823 | 3.1525 | 3.1227 | 3.0608 | 2.967 | 2.8738 | 2.7811 | 2.6891 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 |
| Vales Point B | NSW | Black Coal | SNW | Vales Point B | 8.8331 | 4.2021 | 3.911 | 3.3632 | 3.2491 | 3.2284 | 3.2186 | 3.2104 | 3.2025 | 3.1949 | 3.1848 | 3.166 | 3.1473 | 3.1082 | 3.0487 | 2.9893 | 2.9298 | 2.8703 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 |
| Callide B | QLD | Black Coal | CQ | Callide B | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Callide C | QLD | Black Coal | CQ | Callide C | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Gladstone | QLD | Black Coal | GG | Gladstone | 7.6869 | 3.8512 | 3.5675 | 3.1005 | 3.0973 | 3.1306 | 3.1668 | 3.2037 | 3.2119 | 3.1908 | 3.1698 | 3.1488 | 3.1278 | 3.0839 | 3.0172 | 2.9505 | 2.8837 | 2.817 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 |
| Kogan Creek | QLD | Black Coal | SQ | Kogan Creek | 1.566 | 1.5702 | 1.5775 | 1.5863 | 1.5951 | 1.6092 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 |
| Millmerran | QLD | Black Coal | SQ | Millmerran | 1.4327 | 1.4316 | 1.4408 | 1.4524 | 1.4643 | 1.4801 | 1.4794 | 1.4704 | 1.4717 | 1.4723 | 1.4727 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 |
| Stanwell | QLD | Black Coal | CQ | Stanwell | 6.4249 | 3.5099 | 3.2942 | 2.9394 | 2.753 | 2.6569 | 2.6093 | 2.5772 | 2.5541 | 2.5387 | 2.527 | 2.5155 | 2.5042 | 2.493 | 2.4819 | 2.471 | 2.4602 | 2.4495 | 2.4393 | 2.4296 | 2.4205 | 2.412 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 |


### Fuel Price (\$/GJ) — Committed generators

The table is in `Fuel Price Summary!B268:AL295`, its title is in `B267`, and its notes are in `B2:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_committed_generators = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Committed generators";
    title_range = "B267:B267",
    note_ranges = ["B2:B3"],
    table_range = "B268:AL295",
)
show_table(fuel_price_summary_committed_generators)
````

```@raw html
</details>
```

Fuel Price (\$/GJ) — Committed generators: 27 rows × 37 columns [Fuel Price Summary!B268:AL295] (showing first 10 of 27 rows)

| Generator | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Kurri Kurri OCGT | NSW | Gas | SNW | Kurri Kurri | 19.106 | 18.3755 | 17.7374 | 15.4965 | 14.3587 | 15.508 | 15.8313 | 16.1395 | 16.7145 | 17.2646 | 17.7103 | 17.7868 | 17.57 | 17.2844 | 17.4015 | 17.6294 | 17.6003 | 17.366 | 17.3186 | 17.3809 | 17.3899 | 17.4201 | 17.3987 | 17.3611 | 17.4718 | 17.5291 | 17.948 | 18.2779 | 18.4498 | 18.7548 | 19.3427 | 19.3991 |
| Tallawarra B\* | NSW | Gas | SNW | Tallawarra B | 17.0842 | 16.5318 | 15.9833 | 14.1123 | 13.4803 | 14.6825 | 15.0331 | 15.3559 | 15.9538 | 16.5392 | 17.0194 | 17.1161 | 16.9121 | 16.6404 | 16.7784 | 17.0333 | 17.0173 | 16.7972 | 16.7663 | 16.84 | 16.8569 | 16.8955 | 16.8799 | 16.8451 | 16.9662 | 17.038 | 17.4971 | 17.8604 | 18.0383 | 18.3651 | 18.9943 | 19.0554 |
| Kidston | QLD | Water | NQ | Hydro | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Snowy 2.0 | NSW | Water | Tumut | Hydro | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Girgarre Solar Farm | VIC | Solar | Central North Vic | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Glenrowan Solar Farm | VIC | Solar | Central North Vic | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Mannum Solar Farm 2\* | SA | Solar | Riverland | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Metz Solar Farm | NSW | Solar | New England | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Riverina Solar Farm | NSW | Solar | SNSW | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Sebastopol Solar Farm | NSW | Solar | Wagga Wagga | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Fuel Price (\$/GJ) — Anticipated projects

The table is in `Fuel Price Summary!B298:AL314`, its title is in `B297`, and its notes are in `B2:B3` and `B315`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_anticipated_projects = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Anticipated projects";
    title_range = "B297:B297",
    note_ranges = ["B2:B3", "B315:B315"],
    table_range = "B298:AL314",
)
show_table(fuel_price_summary_anticipated_projects)
````

```@raw html
</details>
```

Fuel Price (\$/GJ) — Anticipated projects: 16 rows × 37 columns [Fuel Price Summary!B298:AL314] (showing first 10 of 16 rows)

| Generator | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SA Hydrogen Turbine | SA | Hyblend | CSA | SA new OCGT | see footnote | missing | missing | 16.8049 | 18.4834 | 24.3537 | 28.8419 | 31.636 | 31.7228 | 32.879 | 31.6904 | 30.5432 | 29.4372 | 28.3725 | 27.3491 | 26.3669 | 25.426 | 24.5264 | 23.6681 | 22.8511 | 22.0753 | 21.3408 | 20.6476 | 19.9956 | 19.3849 | 18.8155 | 18.2874 | 17.8005 | 17.355 | 16.9507 | 16.5876 | 16.2659 |
| Borumba | QLD | Water | Banana | Hydro | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Aramara Solar Farm | QLD | Solar | Wide Bay | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Banksia Solar Farm | QLD | Solar | Wide Bay | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Culcairn Solar Farm | NSW | Solar | Wagga Wagga | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Cultana Solar Farm | SA | Solar | Northern SA | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Derby Solar Farm | VIC | Solar | Murray River | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Frasers Solar Farm | VIC | Solar | Gippsland | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Horsham Solar Farm | VIC | Solar | Western Victoria | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Lockhart Hybrid Facility - Solar | NSW | Solar | Wagga Wagga | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Fuel Price (\$/GJ) — Existing, Committed and Anticipated batteries

The table is in `Fuel Price Summary!B318:AL372`, its title is in `B317`, and its notes are in `B2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_existing_committed_and_anticipated_batteries = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Existing, Committed and Anticipated batteries";
    title_range = "B317:B317",
    note_ranges = ["B2:B2"],
    table_range = "B318:AL372",
)
show_table(fuel_price_summary_existing_committed_and_anticipated_batteries)
````

```@raw html
</details>
```

Fuel Price (\$/GJ) — Existing, Committed and Anticipated batteries: 54 rows × 37 columns [Fuel Price Summary!B318:AL372] (showing first 10 of 54 rows)

| Generator | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Adelaide Desalination Plant BESS | SA | Battery | CSA | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Aldoga BESS Stage 1 | QLD | Battery | GG | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Ballarat Energy Storage System | VIC | Battery | Western Victoria | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Blyth BESS | SA | Battery | Mid-North SA | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Bolivar Waste Water Treatment BESS | SA | Battery | CSA | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Bouldercombe Battery project | QLD | Battery | Fitzroy | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Broken Hill BESS | NSW | Battery | Broken Hill | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Bulgana Green Power Hub BESS | VIC | Battery | Western Victoria | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Bungama Solar BESS | SA | Battery | Mid-North SA | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Capital Battery | NSW | Battery | Tumut | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Fuel Price (\$/GJ) — Additional projects

The table is in `Fuel Price Summary!B375:AL388`, its title is in `B374`, and its notes are in `B2` and `B389`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_additional_projects = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Additional projects";
    title_range = "B374:B374",
    note_ranges = ["B2:B2", "B389:B389"],
    table_range = "B375:AL388",
)
show_table(fuel_price_summary_additional_projects)
````

```@raw html
</details>
```

Fuel Price (\$/GJ) — Additional projects: 13 rows × 37 columns [Fuel Price Summary!B375:AL388] (showing first 10 of 13 rows)

| Generator | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Coppabella Wind Farm | NSW | Wind | Tumut | Wind | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Derby Solar Project BESS | VIC | Battery | Murray River | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Fulham Solar Farm | VIC | Solar | Gippsland | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Fulham Solar Farm BESS | VIC | Battery | Gippsland | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Goulburn River BESS | NSW | Battery | CNSW | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Horsham Solar Farm BESS | VIC | Battery | Western Victoria | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Kiamal Solar Farm – Stage 2 | VIC | Solar | Murray River | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Kiamal Solar Farm – Stage 2 BESS | VIC | Battery | Murray River | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Kogan Gas | QLD | Hyblend | SQ | QLD new OCGT | see footnote | missing | missing | missing | 11.1309 | 10.3794 | 13.0103 | 17.877 | 22.2413 | 26.1242 | 29.5697 | 30.5432 | 29.4372 | 28.3725 | 27.3491 | 26.3669 | 25.426 | 24.5264 | 23.6681 | 22.8511 | 22.0753 | 21.3408 | 20.6476 | 19.9956 | 19.3849 | 18.8155 | 18.2874 | 17.8005 | 17.355 | 16.9507 | 16.5876 | 16.2659 |
| Limondale BESS | NSW | Battery | South West NSW | Battery | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Fuel Price (\$/GJ) — New Entrant

The table is in `Fuel Price Summary!B392:AL680`, its title is in `B391`, and its notes are in `B2:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_new_entrant = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — New Entrant";
    title_range = "B391:B391",
    note_ranges = ["B2:B3"],
    table_range = "B392:AL680",
)
show_table(fuel_price_summary_new_entrant)
````

```@raw html
</details>
```

Fuel Price (\$/GJ) — New Entrant: 288 rows × 37 columns [Fuel Price Summary!B392:AL680] (showing first 10 of 288 rows)

| Generator | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | QLD | Gas | NQ | QLD new OCGT | 16.202 | 15.348 | 14.0674 | 12.7633 | 13.1404 | 14.4596 | 14.934 | 15.3283 | 16.0285 | 16.8031 | 17.4853 | 17.6327 | 17.3602 | 17.0066 | 17.1063 | 17.3863 | 17.3695 | 17.0615 | 16.9948 | 17.0646 | 17.0163 | 17.0082 | 16.9636 | 16.875 | 16.9219 | 16.9304 | 17.3657 | 17.6986 | 17.8295 | 18.1194 | 18.7305 | 18.7501 |
| OCGT (small GT) | QLD | Gas | CQ | QLD new OCGT | 16.202 | 15.348 | 14.0674 | 12.7633 | 13.1404 | 14.4596 | 14.934 | 15.3283 | 16.0285 | 16.8031 | 17.4853 | 17.6327 | 17.3602 | 17.0066 | 17.1063 | 17.3863 | 17.3695 | 17.0615 | 16.9948 | 17.0646 | 17.0163 | 17.0082 | 16.9636 | 16.875 | 16.9219 | 16.9304 | 17.3657 | 17.6986 | 17.8295 | 18.1194 | 18.7305 | 18.7501 |
| OCGT (small GT) | QLD | Gas | GG | QLD new OCGT | 16.202 | 15.348 | 14.0674 | 12.7633 | 13.1404 | 14.4596 | 14.934 | 15.3283 | 16.0285 | 16.8031 | 17.4853 | 17.6327 | 17.3602 | 17.0066 | 17.1063 | 17.3863 | 17.3695 | 17.0615 | 16.9948 | 17.0646 | 17.0163 | 17.0082 | 16.9636 | 16.875 | 16.9219 | 16.9304 | 17.3657 | 17.6986 | 17.8295 | 18.1194 | 18.7305 | 18.7501 |
| OCGT (small GT) | QLD | Gas | SQ | QLD new OCGT | 16.202 | 15.348 | 14.0674 | 12.7633 | 13.1404 | 14.4596 | 14.934 | 15.3283 | 16.0285 | 16.8031 | 17.4853 | 17.6327 | 17.3602 | 17.0066 | 17.1063 | 17.3863 | 17.3695 | 17.0615 | 16.9948 | 17.0646 | 17.0163 | 17.0082 | 16.9636 | 16.875 | 16.9219 | 16.9304 | 17.3657 | 17.6986 | 17.8295 | 18.1194 | 18.7305 | 18.7501 |
| OCGT (small GT) | NSW | Gas | NNSW | NSW new OCGT | 18.962 | 18.2318 | 17.5944 | 15.3542 | 14.2242 | 15.3819 | 15.7098 | 16.0205 | 16.5993 | 17.155 | 17.6062 | 17.686 | 17.4714 | 17.1882 | 17.3086 | 17.5408 | 17.5139 | 17.2819 | 17.2372 | 17.3013 | 17.3118 | 17.3434 | 17.3231 | 17.286 | 17.3989 | 17.4592 | 17.8848 | 18.2201 | 18.3934 | 18.702 | 19.2959 | 19.3535 |
| OCGT (small GT) | NSW | Gas | CNSW | NSW new OCGT | 18.962 | 18.2318 | 17.5944 | 15.3542 | 14.2242 | 15.3819 | 15.7098 | 16.0205 | 16.5993 | 17.155 | 17.6062 | 17.686 | 17.4714 | 17.1882 | 17.3086 | 17.5408 | 17.5139 | 17.2819 | 17.2372 | 17.3013 | 17.3118 | 17.3434 | 17.3231 | 17.286 | 17.3989 | 17.4592 | 17.8848 | 18.2201 | 18.3934 | 18.702 | 19.2959 | 19.3535 |
| OCGT (small GT) | NSW | Gas | SNW | NSW new OCGT | 18.962 | 18.2318 | 17.5944 | 15.3542 | 14.2242 | 15.3819 | 15.7098 | 16.0205 | 16.5993 | 17.155 | 17.6062 | 17.686 | 17.4714 | 17.1882 | 17.3086 | 17.5408 | 17.5139 | 17.2819 | 17.2372 | 17.3013 | 17.3118 | 17.3434 | 17.3231 | 17.286 | 17.3989 | 17.4592 | 17.8848 | 18.2201 | 18.3934 | 18.702 | 19.2959 | 19.3535 |
| OCGT (small GT) | NSW | Gas | SNSW | NSW new OCGT | 18.962 | 18.2318 | 17.5944 | 15.3542 | 14.2242 | 15.3819 | 15.7098 | 16.0205 | 16.5993 | 17.155 | 17.6062 | 17.686 | 17.4714 | 17.1882 | 17.3086 | 17.5408 | 17.5139 | 17.2819 | 17.2372 | 17.3013 | 17.3118 | 17.3434 | 17.3231 | 17.286 | 17.3989 | 17.4592 | 17.8848 | 18.2201 | 18.3934 | 18.702 | 19.2959 | 19.3535 |
| OCGT (small GT) | VIC | Gas | VIC | VIC new OCGT | 17.608 | 16.9882 | 16.4504 | 14.246 | 13.0897 | 14.1811 | 14.5457 | 14.8824 | 15.476 | 16.0709 | 16.5588 | 16.6622 | 16.4558 | 16.1816 | 16.332 | 16.604 | 16.6025 | 16.399 | 16.3843 | 16.4731 | 16.5051 | 16.5917 | 16.6209 | 16.5941 | 16.6929 | 16.7312 | 17.2155 | 17.6071 | 17.7802 | 18.1123 | 18.7605 | 18.8166 |
| OCGT (small GT) | SA | Gas | CSA | SA new OCGT | 18.0576 | 17.3245 | 16.3175 | 14.1302 | 13.4803 | 14.7 | 15.0543 | 15.3649 | 15.9302 | 16.4655 | 16.9079 | 17.0017 | 16.7896 | 16.509 | 16.6495 | 16.9084 | 16.9009 | 16.6908 | 16.6682 | 16.7517 | 16.7784 | 16.8329 | 16.8336 | 16.8061 | 16.9218 | 16.983 | 17.4501 | 17.824 | 18.0033 | 18.3327 | 18.9659 | 19.028 |


## How ParseISP uses it

ParseISP writes the price of FY2041–42, or of FY2047–48 for new entrants, to `Generator.cfuel`.
These are the years that AEMO selects in [Existing Gen Data Summary](existing-gen-data-summary.md) and [New Entrant Data Summary](new-entrant-data-summary.md).
`Generator.cvar` is AEMO's short-run marginal cost, which uses the same price.
Both columns have one value for all scenarios and years, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the price of another scenario or year.
`Kogan Gas` has a `cfuel` of 0, so its `cvar` contains no fuel cost ([Fuel prices and outage rates](../../../../../editions/isp2024.md#Fuel-prices-and-outage-rates)).

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
