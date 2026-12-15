```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/costs_summary_pem.jl"
```

# 2024 ISP: Costs Summary - PEM

## What this is

`Costs Summary - PEM`.


## How it is read

### Locational Cost Factors - Hydrogen Technologies

Text source ranges: title `Costs Summary - PEM!B2:B2`; notes `Costs Summary - PEM!B3:B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_text_01_title = read_source_range("Costs Summary - PEM", "B2:B2");
costs_summary_pem_text_01_notes =
    [read_source_range("Costs Summary - PEM", cell_range) for cell_range in ["B3:B6"]];
````

```@raw html
</details>
```

### Locational cost factors

Table set ranges: title `Costs Summary - PEM!B8:B8`; notes `Costs Summary - PEM!B25:B27`; table `Costs Summary - PEM!B9:F24`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_locational_cost_factors = parse_table_set(
    "Costs Summary - PEM",
    "Locational cost factors";
    title_range = "B8:B8",
    note_ranges = ["B25:B27"],
    table_range = "B9:F24",
)
show_table(costs_summary_pem_locational_cost_factors)
````

```@raw html
</details>
```

Locational cost factors: 15 rows × 5 columns [Costs Summary - PEM!B9:F24] (showing first 10 of 15 rows)

| Region | Equipment costs | Fuel connection costs | Cost of land and development | Installation costs |
|:--|--:|--:|--:|--:|
| NSW Low | 1 | 1 | 1 | 1 |
| NSW Medium | 1.05 | 1.07 | 0.79 | 1.1 |
| NSW High | 1.1 | 1.16 | 0.21 | 1.2 |
| QLD Low | 1 | 1 | 1 | 1 |
| QLD Medium | 1.05 | 1.1 | 0.49 | 1.15 |
| QLD High | 1.1 | 1.21 | 0.21 | 1.31 |
| SA Low | 1 | 1 | 1 | 1 |
| SA Medium | 1.05 | 1.1 | 0.33 | 1.15 |
| SA High | 1.1 | 1.2 | 0.17 | 1.29 |
| TAS Low | 1 | 1 | 1 | 1 |


### Technology cost breakdown ratios

Table set ranges: title `Costs Summary - PEM!B35:B35`; notes `Costs Summary - PEM!B38:B39`; table `Costs Summary - PEM!B36:F37`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_technology_cost_breakdown_ratios = parse_table_set(
    "Costs Summary - PEM",
    "Technology cost breakdown ratios";
    title_range = "B35:B35",
    note_ranges = ["B38:B39"],
    table_range = "B36:F37",
)
show_table(costs_summary_pem_technology_cost_breakdown_ratios)
````

```@raw html
</details>
```

Technology cost breakdown ratios: 1 rows × 5 columns [Costs Summary - PEM!B36:F37]

| Technology | Equipment costs | Fuel connection costs | Cost of land and development | Installation costs |
|:--|--:|--:|--:|--:|
| Electrolysers - Proton Exchange Membrane | 0.6481 | 0 | 0.0741 | 0.2778 |


### Technology-specific locational cost factors

Table set ranges: title `Costs Summary - PEM!B42:B42`; notes `Costs Summary - PEM!B5:B5`, `Costs Summary - PEM!C43:C43`; table `Costs Summary - PEM!B44:C50`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_technology_specific_locational_cost_factors = parse_table_set(
    "Costs Summary - PEM",
    "Technology-specific locational cost factors";
    title_range = "B42:B42",
    note_ranges = ["B5:B5", "C43:C43"],
    table_range = "B44:C50",
)
show_table(costs_summary_pem_technology_specific_locational_cost_factors)
````

```@raw html
</details>
```

Technology-specific locational cost factors: 6 rows × 2 columns [Costs Summary - PEM!B44:C50]

| VIC Low | 1.0 |
|:--|--:|
| QLD Low | 1 |
| NSW Low | 1 |
| SA Low | 1 |
| TAS Low | 1 |
| NSW Medium | 1.0446 |
| SA Medium | 1.0244 |


### Hydrogen technology build costs, after application of locational cost factors (\$/kW) — technology and scenario drop-down selection

Table set ranges: title `Costs Summary - PEM!B52:B52`; notes `Costs Summary - PEM!B53:B55`; table `Costs Summary - PEM!B58:C59`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_build_cost_selection = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology build costs, after application of locational cost factors (\\\$/kW) — technology and scenario drop-down selection";
    title_range = "B52:B52",
    note_ranges = ["B53:B55"],
    table_range = "B58:C59",
)
show_table(costs_summary_pem_build_cost_selection)
````

```@raw html
</details>
```

Hydrogen technology build costs, after application of locational cost factors (\$/kW) — technology and scenario drop-down selection: 1 rows × 2 columns [Costs Summary - PEM!B58:C59]

| Technology: | Scenario: |
|:--|:--|
| Electrolysers - Proton Exchange Membrane | Green Energy Exports |


### Hydrogen technology build costs, after application of locational cost factors (\$/kW) — build costs by location for the saved drop-down selection (B59:C59)

Table set ranges: title none; notes none; table `Costs Summary - PEM!B61:AL73`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_build_costs_by_location = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology build costs, after application of locational cost factors (\\\$/kW) — build costs by location for the saved drop-down selection (B59:C59)";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B61:AL73",
)
show_table(costs_summary_pem_build_costs_by_location)
````

```@raw html
</details>
```

Hydrogen technology build costs, after application of locational cost factors (\$/kW) — build costs by location for the saved drop-down selection (B59:C59): 12 rows × 37 columns [Costs Summary - PEM!B61:AL73] (showing first 10 of 12 rows)

| Technology type | Cost scenario | Sub-region | Regional cost zone | Locational cost factor | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | NQ | QLD Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | CQ | QLD Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | GG | QLD Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SQ | QLD Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | NNSW | NSW Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | CNSW | NSW Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SNW | NSW Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SNSW | NSW Medium | 1.0446 | 3357.7695 | 2929.9499 | 2626.1198 | 2297.7152 | 2009.5234 | 1758.1934 | 1538.1399 | 1346.0121 | 1177.3417 | 1029.8947 | 901.4371 | 788.6179 | 690.3199 | 603.1921 | 528.3516 | 462.4473 | 404.3621 | 352.9791 | 309.4152 | 284.8407 | 264.7343 | 250.213 | 236.8088 | 225.6385 | 216.7024 | 205.5321 | 196.596 | 187.6598 | 174.2555 | 174.2555 | 168.6704 | 168.6704 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | CSA | SA Low | 1 | 3214.3158 | 2804.7739 | 2513.9243 | 2199.5501 | 1923.6707 | 1683.0782 | 1472.4261 | 1288.5065 | 1127.0422 | 985.8946 | 862.9251 | 754.9258 | 660.8274 | 577.422 | 505.7789 | 442.6902 | 387.0866 | 337.8988 | 296.1961 | 272.6715 | 253.4241 | 239.5232 | 226.6916 | 215.9986 | 207.4442 | 196.7512 | 188.1968 | 179.6424 | 166.8108 | 166.8108 | 161.4643 | 161.4643 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SESA | SA Medium | 1.0244 | 3292.888 | 2873.335 | 2575.3758 | 2253.3169 | 1970.6938 | 1724.2201 | 1508.4187 | 1320.0033 | 1154.5921 | 1009.9942 | 884.0188 | 773.3795 | 676.981 | 591.5368 | 518.1424 | 453.5115 | 396.5487 | 346.1585 | 303.4364 | 279.3368 | 259.6189 | 245.3782 | 232.233 | 221.2786 | 212.5151 | 201.5607 | 192.7972 | 184.0337 | 170.8884 | 170.8884 | 165.4112 | 165.4112 |


### Hydrogen technology Fixed OPEX, after application of locational cost factors (\$/kW/year) — for the saved drop-down selection (B59:C59)

Table set ranges: title `Costs Summary - PEM!B76:B76`; notes `Costs Summary - PEM!B77:B77`, `Costs Summary - PEM!B92:B93`; table `Costs Summary - PEM!B79:AL91`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_fixed_opex = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Fixed OPEX, after application of locational cost factors (\\\$/kW/year) — for the saved drop-down selection (B59:C59)";
    title_range = "B76:B76",
    note_ranges = ["B77:B77", "B92:B93"],
    table_range = "B79:AL91",
)
show_table(costs_summary_pem_fixed_opex)
````

```@raw html
</details>
```

Hydrogen technology Fixed OPEX, after application of locational cost factors (\$/kW/year) — for the saved drop-down selection (B59:C59): 12 rows × 37 columns [Costs Summary - PEM!B79:AL91] (showing first 10 of 12 rows)

| Technology type | Cost scenario | Sub-region | Regional cost zone | Locational cost factor | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | NQ | QLD Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | CQ | QLD Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | GG | QLD Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SQ | QLD Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | NNSW | NSW Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | CNSW | NSW Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SNW | NSW Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SNSW | NSW Medium | 1.0446 | 93.2714 | 81.3875 | 72.9478 | 63.8254 | 55.8201 | 48.8387 | 42.7261 | 37.3892 | 32.7039 | 28.6082 | 25.0399 | 21.9061 | 19.1756 | 16.7553 | 14.6764 | 12.8458 | 11.2323 | 9.805 | 8.5949 | 7.9122 | 7.3537 | 6.9504 | 6.578 | 6.2677 | 6.0195 | 5.7092 | 5.461 | 5.2128 | 4.8404 | 4.8404 | 4.6853 | 4.6853 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | CSA | SA Low | 1 | 89.2866 | 77.9104 | 69.8312 | 61.0986 | 53.4353 | 46.7522 | 40.9007 | 35.7918 | 31.3067 | 27.386 | 23.9701 | 20.9702 | 18.3563 | 16.0395 | 14.0494 | 12.2969 | 10.7524 | 9.3861 | 8.2277 | 7.5742 | 7.0396 | 6.6534 | 6.297 | 6 | 5.7623 | 5.4653 | 5.2277 | 4.9901 | 4.6336 | 4.6336 | 4.4851 | 4.4851 |
| Electrolysers - Proton Exchange Membrane | Green Energy Exports | SESA | SA Medium | 1.0244 | 91.4691 | 79.8149 | 71.5382 | 62.5921 | 54.7415 | 47.895 | 41.9005 | 36.6668 | 32.072 | 28.0554 | 24.5561 | 21.4828 | 18.805 | 16.4316 | 14.3928 | 12.5975 | 11.0152 | 9.6155 | 8.4288 | 7.7594 | 7.2116 | 6.8161 | 6.4509 | 6.1466 | 5.9032 | 5.5989 | 5.3555 | 5.112 | 4.7469 | 4.7469 | 4.5948 | 4.5948 |


### Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states \$/MWh sent out; column header C98 states \$/kW/year)

Table set ranges: title `Costs Summary - PEM!B96:B96`; notes `Costs Summary - PEM!B101:B103`; table `Costs Summary - PEM!B98:Q100`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
costs_summary_pem_variable_opex = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states \\\$/MWh sent out; column header C98 states \\\$/kW/year)";
    title_range = "B96:B96",
    note_ranges = ["B101:B103"],
    table_range = "B98:Q100",
    header_rows = 2,
)
show_table(costs_summary_pem_variable_opex)
````

```@raw html
</details>
```

Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states \$/MWh sent out; column header C98 states \$/kW/year): 1 rows × 16 columns [Costs Summary - PEM!B98:Q100]

| Technology Type | Variable OPEX (\$/kW/year) — VIC Low | Variable OPEX (\$/kW/year) — VIC Medium | Variable OPEX (\$/kW/year) — VIC High | Variable OPEX (\$/kW/year) — QLD Low | Variable OPEX (\$/kW/year) — QLD Medium | Variable OPEX (\$/kW/year) — QLD High | Variable OPEX (\$/kW/year) — NSW Low | Variable OPEX (\$/kW/year) — NSW Medium | Variable OPEX (\$/kW/year) — NSW High | Variable OPEX (\$/kW/year) — SA Low | Variable OPEX (\$/kW/year) — SA Medium | Variable OPEX (\$/kW/year) — SA High | Variable OPEX (\$/kW/year) — TAS Low | Variable OPEX (\$/kW/year) — TAS Medium | Variable OPEX (\$/kW/year) — TAS High |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Electrolysers - Proton Exchange Membrane | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
