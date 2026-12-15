```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/hydrogen_demand_domestic.jl"
```

# 2024 ISP: Hydrogen demand - Domestic

## What this is

`Hydrogen demand - Domestic`. Projections of domestic hydrogen demand.


## How it is read

### Source notes 1

Text source ranges: title `Hydrogen demand - Domestic!B2:B2`; notes `Hydrogen demand - Domestic!B3:B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_text_01_title =
    read_source_range("Hydrogen demand - Domestic", "B2:B2");
hydrogen_demand_domestic_text_01_notes = [
    read_source_range("Hydrogen demand - Domestic", cell_range) for cell_range in ["B3:B6"]
];
````

```@raw html
</details>
```

### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping

Table set ranges: title `Hydrogen demand - Domestic!B8:B8`; notes `Hydrogen demand - Domestic!B2:B4`; table `Hydrogen demand - Domestic!B9:E10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_consultant_forecast_mapping = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping";
    title_range = "B8:B8",
    note_ranges = ["B2:B4"],
    table_range = "B9:E10",
)
show_table(hydrogen_demand_domestic_consultant_forecast_mapping)
````

```@raw html
</details>
```

Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping: 1 rows × 4 columns [Hydrogen demand - Domestic!B9:E10]

| Value 1 | Progressive Change | Step Change | Green Energy Exports |
|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Orchestrated Step Change | Hydrogen Export |


### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change

Table set ranges: title `Hydrogen demand - Domestic!B12:B12`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B13:AI22`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_progressive_change = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change";
    title_range = "B12:B12",
    note_ranges = ["B2:B6"],
    table_range = "B13:AI22",
)
show_table(hydrogen_demand_domestic_progressive_change)
````

```@raw html
</details>
```

Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change: 9 rows × 34 columns [Hydrogen demand - Domestic!B13:AI22]

| Region | ISP Subregion | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | SNSW | 0 | 0.0001 | 0.0004 | 0.001 | 0.0021 | 0.0037 | 0.0063 | 0.0098 | 0.0092 | 0.0091 | 0.0094 | 0.0111 | 0.0112 | 0.0112 | 0.0112 | 0.0113 | 0.0114 | 0.0114 | 0.0114 | 0.0115 | 0.0116 | 0.0116 | 0.0117 | 0.0117 | 0.0117 | 0.0195 | 0.0271 | 0.0348 | 0.0348 | 0.0348 | 0.0347 | 0.0347 |
| NSW | SNW | 0 | 0.0005 | 0.0021 | 0.0053 | 0.0105 | 0.0189 | 0.0313 | 0.0467 | 0.0472 | 0.0473 | 0.049 | 0.058 | 0.0585 | 0.0585 | 0.0585 | 0.0585 | 0.0589 | 0.0592 | 0.0592 | 0.0596 | 0.0596 | 0.0599 | 0.06 | 0.0602 | 0.0603 | 0.1001 | 0.1397 | 0.1792 | 0.1792 | 0.1792 | 0.1792 | 0.1792 |
| QLD | CQ | 0 | 0.0001 | 0.0002 | 0.0002 | 0.0002 | 0.0002 | 0.0059 | 0.0208 | 0.0169 | 0.0208 | 0.0271 | 0.0306 | 0.033 | 0.0334 | 0.0337 | 0.034 | 0.0344 | 0.0349 | 0.0352 | 0.0356 | 0.0361 | 0.0365 | 0.037 | 0.0374 | 0.0377 | 0.0382 | 0.0388 | 0.0388 | 0.0388 | 0.0539 | 0.0551 | 0.0567 |
| QLD | SQ | 0 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0024 | 0.0051 | 0.01 | 0.0213 | 0.0337 | 0.0419 | 0.0477 | 0.0484 | 0.049 | 0.0497 | 0.0505 | 0.0514 | 0.052 | 0.0527 | 0.0535 | 0.0543 | 0.0552 | 0.0559 | 0.0566 | 0.0575 | 0.0583 | 0.0583 | 0.0583 | 0.0696 | 0.0708 | 0.0729 |
| SA | CSA | 0.0001 | 0.0001 | 0.0001 | 0.0055 | 0.0162 | 0.0215 | 0.0218 | 0.0221 | 0.0221 | 0.0216 | 0.0209 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0255 | 0.0256 | 0.0256 | 0.0272 | 0.0272 | 0.0272 | 0.0298 | 0.0362 | 0.0362 | 0.0362 | 0.0363 | 0.0363 |
| SA | SESA | 0 | 0 | 0 | 0.0009 | 0.0025 | 0.0033 | 0.003 | 0.0027 | 0.0027 | 0.0032 | 0.0039 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0042 | 0.0042 | 0.0042 | 0.0042 | 0.0042 | 0.0052 | 0.0052 | 0.0052 | 0.0055 | 0.0055 | 0.0055 | 0.0061 | 0.0075 | 0.0075 | 0.0075 | 0.0075 | 0.0075 |
| TAS | TAS | 0 | 0 | 0 | 0 | 0 | 0 | 0.0001 | 0.0004 | 0.0009 | 0.0013 | 0.0019 | 0.0019 | 0.002 | 0.0021 | 0.0021 | 0.0038 | 0.0038 | 0.0038 | 0.0038 | 0.0039 | 0.004 | 0.004 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0041 | 0.0041 |
| VIC | VIC | 0 | 0.0002 | 0.0008 | 0.0013 | 0.0013 | 0.0013 | 0.0122 | 0.0339 | 0.0511 | 0.0774 | 0.1379 | 0.1386 | 0.1419 | 0.1427 | 0.1427 | 0.1456 | 0.1465 | 0.1473 | 0.1473 | 0.1476 | 0.149 | 0.1501 | 0.1509 | 0.1518 | 0.1518 | 0.1538 | 0.1538 | 0.1701 | 0.1701 | 0.1701 | 0.1715 | 0.1716 |
| NEM domestic | missing | 0.0001 | 0.0011 | 0.0038 | 0.0142 | 0.0328 | 0.049 | 0.083 | 0.1415 | 0.1603 | 0.202 | 0.2839 | 0.3069 | 0.3192 | 0.3211 | 0.3221 | 0.3278 | 0.3304 | 0.3329 | 0.3337 | 0.3358 | 0.3445 | 0.3473 | 0.3496 | 0.3538 | 0.355 | 0.4059 | 0.4576 | 0.5289 | 0.529 | 0.5554 | 0.5593 | 0.5631 |


### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change

Table set ranges: title `Hydrogen demand - Domestic!B25:B25`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B26:AI35`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_step_change = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change";
    title_range = "B25:B25",
    note_ranges = ["B2:B6"],
    table_range = "B26:AI35",
)
show_table(hydrogen_demand_domestic_step_change)
````

```@raw html
</details>
```

Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change: 9 rows × 34 columns [Hydrogen demand - Domestic!B26:AI35]

| Region | ISP Subregion | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | SNSW | 0 | 0.0001 | 0.0006 | 0.0015 | 0.0028 | 0.005 | 0.0083 | 0.0131 | 0.0132 | 0.0132 | 0.0133 | 0.0181 | 0.0214 | 0.0239 | 0.0264 | 0.029 | 0.0319 | 0.0345 | 0.0371 | 0.0419 | 0.0447 | 0.0474 | 0.0524 | 0.0533 | 0.0557 | 0.0588 | 0.0666 | 0.0666 | 0.0666 | 0.0667 | 0.0818 | 0.0935 |
| NSW | SNW | 0 | 0.0005 | 0.0019 | 0.0048 | 0.0097 | 0.0176 | 0.0293 | 0.0433 | 0.0432 | 0.0432 | 0.0431 | 0.0587 | 0.0693 | 0.077 | 0.0848 | 0.0932 | 0.1024 | 0.1105 | 0.1186 | 0.1336 | 0.1416 | 0.1498 | 0.1656 | 0.1682 | 0.1754 | 0.1851 | 0.2096 | 0.2096 | 0.2096 | 0.2096 | 0.2573 | 0.294 |
| QLD | CQ | 0 | 0.0001 | 0.0002 | 0.0002 | 0.0002 | 0.0002 | 0.0052 | 0.0225 | 0.0402 | 0.0571 | 0.0827 | 0.0825 | 0.1007 | 0.1107 | 0.121 | 0.131 | 0.1377 | 0.1607 | 0.1696 | 0.1823 | 0.1926 | 0.2034 | 0.2117 | 0.2214 | 0.2312 | 0.238 | 0.25 | 0.2591 | 0.2649 | 0.2762 | 0.3183 | 0.3802 |
| QLD | SQ | 0 | 0 | 0 | 0 | 0 | 0 | 0.001 | 0.0042 | 0.0077 | 0.0119 | 0.0187 | 0.0364 | 0.0533 | 0.0587 | 0.0642 | 0.0695 | 0.0731 | 0.0854 | 0.0903 | 0.0971 | 0.1025 | 0.1084 | 0.1129 | 0.1182 | 0.1235 | 0.1273 | 0.1338 | 0.1388 | 0.142 | 0.1481 | 0.137 | 0.1637 |
| SA | CSA | 0.0001 | 0.0001 | 0.0001 | 0.0058 | 0.0172 | 0.023 | 0.0232 | 0.0232 | 0.0231 | 0.0219 | 0.0217 | 0.0217 | 0.0217 | 0.0217 | 0.0218 | 0.0261 | 0.028 | 0.03 | 0.0315 | 0.0341 | 0.0368 | 0.0386 | 0.0417 | 0.0417 | 0.0417 | 0.0424 | 0.0511 | 0.0511 | 0.0511 | 0.0512 | 0.0684 | 0.0717 |
| SA | SESA | 0 | 0 | 0 | 0.0005 | 0.0014 | 0.0019 | 0.0017 | 0.0017 | 0.0017 | 0.003 | 0.0031 | 0.0031 | 0.0031 | 0.0031 | 0.0031 | 0.0037 | 0.004 | 0.0043 | 0.0045 | 0.0048 | 0.0052 | 0.0055 | 0.0059 | 0.0059 | 0.0058 | 0.0059 | 0.0071 | 0.0071 | 0.007 | 0.007 | 0.0093 | 0.0098 |
| TAS | TAS | 0 | 0 | 0 | 0 | 0 | 0 | 0.0027 | 0.0063 | 0.0108 | 0.0161 | 0.0245 | 0.0257 | 0.0275 | 0.028 | 0.0283 | 0.0294 | 0.0304 | 0.0309 | 0.0315 | 0.0326 | 0.0331 | 0.0336 | 0.0346 | 0.0346 | 0.0348 | 0.0356 | 0.0363 | 0.0365 | 0.0365 | 0.0365 | 0.0369 | 0.0379 |
| VIC | VIC | 0 | 0.0002 | 0.0008 | 0.0013 | 0.0013 | 0.0013 | 0.0024 | 0.0062 | 0.0137 | 0.0424 | 0.1009 | 0.1097 | 0.1239 | 0.13 | 0.1366 | 0.1457 | 0.1557 | 0.1636 | 0.1694 | 0.1821 | 0.1889 | 0.1959 | 0.2173 | 0.2215 | 0.2215 | 0.2274 | 0.2366 | 0.2436 | 0.2437 | 0.2459 | 0.2533 | 0.2714 |
| NEM domestic | missing | 0.0001 | 0.0011 | 0.0038 | 0.0142 | 0.0328 | 0.049 | 0.0738 | 0.1206 | 0.1537 | 0.2088 | 0.3081 | 0.3559 | 0.421 | 0.4531 | 0.4862 | 0.5276 | 0.5633 | 0.6199 | 0.6525 | 0.7084 | 0.7454 | 0.7825 | 0.842 | 0.8648 | 0.8897 | 0.9205 | 0.9911 | 1.0124 | 1.0214 | 1.0411 | 1.1624 | 1.3222 |


### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports

Table set ranges: title `Hydrogen demand - Domestic!B38:B38`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B39:AI48`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_green_energy_exports = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports";
    title_range = "B38:B38",
    note_ranges = ["B2:B6"],
    table_range = "B39:AI48",
)
show_table(hydrogen_demand_domestic_green_energy_exports)
````

```@raw html
</details>
```

Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports: 9 rows × 34 columns [Hydrogen demand - Domestic!B39:AI48]

| Region | ISP Subregion | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | SNSW | 0 | 0.0002 | 0.0006 | 0.0013 | 0.0024 | 0.0041 | 0.0066 | 0.0098 | 0.0135 | 0.0219 | 0.0327 | 0.038 | 0.0429 | 0.0482 | 0.0546 | 0.0604 | 0.0663 | 0.0682 | 0.0733 | 0.0778 | 0.0866 | 0.0891 | 0.0934 | 0.0982 | 0.1023 | 0.1044 | 0.1056 | 0.1059 | 0.1077 | 0.1077 | 0.1109 | 0.1125 |
| NSW | SNW | 0 | 0.0005 | 0.002 | 0.005 | 0.0102 | 0.0185 | 0.031 | 0.0466 | 0.0625 | 0.0997 | 0.1471 | 0.1691 | 0.1879 | 0.2096 | 0.2363 | 0.2606 | 0.2823 | 0.2861 | 0.3066 | 0.3281 | 0.3633 | 0.3689 | 0.3907 | 0.416 | 0.4339 | 0.4413 | 0.446 | 0.4466 | 0.4523 | 0.4597 | 0.4791 | 0.486 |
| QLD | CQ | 0 | 0.0001 | 0.0002 | 0.0002 | 0.0002 | 0.0002 | 0.0133 | 0.0251 | 0.0461 | 0.0727 | 0.1037 | 0.118 | 0.1213 | 0.1377 | 0.1559 | 0.1737 | 0.1875 | 0.2032 | 0.22 | 0.2381 | 0.2574 | 0.2758 | 0.2895 | 0.3067 | 0.3257 | 0.338 | 0.4298 | 0.4491 | 0.4535 | 0.4609 | 0.4908 | 0.5176 |
| QLD | SQ | 0 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0111 | 0.0241 | 0.0437 | 0.0644 | 0.0877 | 0.0921 | 0.0918 | 0.0969 | 0.0985 | 0.105 | 0.1102 | 0.1162 | 0.1222 | 0.1283 | 0.1341 | 0.1426 | 0.1472 | 0.1499 | 0.1536 | 0.1594 | 0.2027 | 0.2118 | 0.2139 | 0.2174 | 0.2172 | 0.2291 |
| SA | CSA | 0.0001 | 0.0001 | 0.0001 | 0.0054 | 0.0161 | 0.0214 | 0.0215 | 0.0217 | 0.0219 | 0.022 | 0.0322 | 0.0383 | 0.0423 | 0.0466 | 0.0539 | 0.0621 | 0.0639 | 0.0687 | 0.0733 | 0.0778 | 0.0824 | 0.0869 | 0.0916 | 0.0916 | 0.0917 | 0.0918 | 0.0912 | 0.0952 | 0.0969 | 0.0957 | 0.0968 | 0.0995 |
| SA | SESA | 0 | 0 | 0 | 0.0009 | 0.0026 | 0.0034 | 0.0034 | 0.0032 | 0.0029 | 0.0028 | 0.0039 | 0.0043 | 0.0043 | 0.0046 | 0.0052 | 0.0057 | 0.0055 | 0.0058 | 0.0062 | 0.0065 | 0.0068 | 0.0071 | 0.0073 | 0.0072 | 0.0072 | 0.0071 | 0.0085 | 0.0091 | 0.0083 | 0.0095 | 0.0105 | 0.0108 |
| TAS | TAS | 0 | 0 | 0 | 0 | 0 | 0 | 0.0004 | 0.0009 | 0.002 | 0.0038 | 0.006 | 0.0072 | 0.0083 | 0.0096 | 0.0112 | 0.0129 | 0.0141 | 0.015 | 0.0162 | 0.0173 | 0.0182 | 0.019 | 0.0202 | 0.0205 | 0.0205 | 0.0205 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 | 0.0207 |
| VIC | VIC | 0 | 0.0002 | 0.0008 | 0.0013 | 0.0013 | 0.0013 | 0.0283 | 0.0604 | 0.1029 | 0.1537 | 0.2167 | 0.2385 | 0.2539 | 0.276 | 0.2974 | 0.3193 | 0.3193 | 0.3347 | 0.3537 | 0.3726 | 0.3917 | 0.4116 | 0.431 | 0.4382 | 0.4456 | 0.453 | 0.4608 | 0.5006 | 0.5006 | 0.5006 | 0.5743 | 0.5802 |
| NEM domestic | missing | 0.0001 | 0.0011 | 0.0038 | 0.0142 | 0.0328 | 0.049 | 0.1156 | 0.1918 | 0.2956 | 0.4409 | 0.63 | 0.7053 | 0.7528 | 0.8292 | 0.913 | 0.9998 | 1.0492 | 1.0979 | 1.1715 | 1.2464 | 1.3405 | 1.401 | 1.4708 | 1.5284 | 1.5804 | 1.6155 | 1.7653 | 1.839 | 1.8539 | 1.8722 | 2.0004 | 2.0563 |


### Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity

Table set ranges: title `Hydrogen demand - Domestic!B51:B51`; notes `Hydrogen demand - Domestic!B2:B6`; table `Hydrogen demand - Domestic!B52:AI61`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_electrification_alternatives_sensitivity = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity";
    title_range = "B51:B51",
    note_ranges = ["B2:B6"],
    table_range = "B52:AI61",
)
show_table(hydrogen_demand_domestic_electrification_alternatives_sensitivity)
````

```@raw html
</details>
```

Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity: 9 rows × 34 columns [Hydrogen demand - Domestic!B52:AI61]

| Region | ISP Subregion | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | SNSW | 0 | 0.0001 | 0.0006 | 0.0015 | 0.0028 | 0.005 | 0.0083 | 0.0131 | 0.0132 | 0.0132 | 0.0133 | 0.0181 | 0.0214 | 0.0239 | 0.0264 | 0.029 | 0.0319 | 0.0345 | 0.0371 | 0.0419 | 0.0447 | 0.0474 | 0.0524 | 0.0533 | 0.0557 | 0.0588 | 0.0666 | 0.0666 | 0.0666 | 0.0667 | 0.0818 | 0.0935 |
| NSW | SNW | 0 | 0.0005 | 0.0019 | 0.0048 | 0.0097 | 0.0176 | 0.0293 | 0.0433 | 0.0432 | 0.0432 | 0.0431 | 0.0587 | 0.0693 | 0.077 | 0.0848 | 0.0932 | 0.1024 | 0.1105 | 0.1186 | 0.1336 | 0.1416 | 0.1498 | 0.1656 | 0.1682 | 0.1754 | 0.1851 | 0.2096 | 0.2096 | 0.2096 | 0.2096 | 0.2573 | 0.294 |
| QLD | CQ | 0 | 0.0001 | 0.0002 | 0.0002 | 0.0002 | 0.0002 | 0.0052 | 0.0225 | 0.0402 | 0.0571 | 0.0827 | 0.0825 | 0.1007 | 0.1107 | 0.121 | 0.131 | 0.1377 | 0.1607 | 0.1696 | 0.1823 | 0.1926 | 0.2034 | 0.2117 | 0.2214 | 0.2312 | 0.238 | 0.25 | 0.2591 | 0.2649 | 0.2762 | 0.3183 | 0.3802 |
| QLD | SQ | 0 | 0 | 0 | 0 | 0 | 0 | 0.001 | 0.0042 | 0.0077 | 0.0119 | 0.0187 | 0.0364 | 0.0533 | 0.0587 | 0.0642 | 0.0695 | 0.0731 | 0.0854 | 0.0903 | 0.0971 | 0.1025 | 0.1084 | 0.1129 | 0.1182 | 0.1235 | 0.1273 | 0.1338 | 0.1388 | 0.142 | 0.1481 | 0.137 | 0.1637 |
| SA | CSA | 0.0001 | 0.0001 | 0.0001 | 0.0058 | 0.0172 | 0.023 | 0.0232 | 0.0232 | 0.0231 | 0.0219 | 0.0217 | 0.0217 | 0.0217 | 0.0217 | 0.0218 | 0.0261 | 0.028 | 0.03 | 0.0315 | 0.0341 | 0.0368 | 0.0386 | 0.0417 | 0.0417 | 0.0417 | 0.0424 | 0.0511 | 0.0511 | 0.0511 | 0.0512 | 0.0684 | 0.0717 |
| SA | SESA | 0 | 0 | 0 | 0.0005 | 0.0014 | 0.0019 | 0.0017 | 0.0017 | 0.0017 | 0.003 | 0.0031 | 0.0031 | 0.0031 | 0.0031 | 0.0031 | 0.0037 | 0.004 | 0.0043 | 0.0045 | 0.0048 | 0.0052 | 0.0055 | 0.0059 | 0.0059 | 0.0058 | 0.0059 | 0.0071 | 0.0071 | 0.007 | 0.007 | 0.0093 | 0.0098 |
| TAS | TAS | 0 | 0 | 0 | 0 | 0 | 0 | 0.0027 | 0.0063 | 0.0108 | 0.0161 | 0.0245 | 0.0257 | 0.0275 | 0.028 | 0.0283 | 0.0294 | 0.0304 | 0.0309 | 0.0315 | 0.0326 | 0.0331 | 0.0336 | 0.0346 | 0.0346 | 0.0348 | 0.0356 | 0.0363 | 0.0365 | 0.0365 | 0.0365 | 0.0369 | 0.0379 |
| VIC | VIC | 0 | 0.0002 | 0.0008 | 0.0013 | 0.0013 | 0.0013 | 0.0024 | 0.0062 | 0.0137 | 0.0424 | 0.1009 | 0.1097 | 0.1239 | 0.13 | 0.1366 | 0.1457 | 0.1557 | 0.1636 | 0.1694 | 0.1821 | 0.1889 | 0.1959 | 0.2173 | 0.2215 | 0.2215 | 0.2274 | 0.2366 | 0.2436 | 0.2437 | 0.2459 | 0.2533 | 0.2714 |
| NEM domestic | missing | 0.0001 | 0.0011 | 0.0038 | 0.0142 | 0.0328 | 0.049 | 0.0738 | 0.1206 | 0.1537 | 0.2088 | 0.3081 | 0.3559 | 0.421 | 0.4531 | 0.4862 | 0.5276 | 0.5633 | 0.6199 | 0.6525 | 0.7084 | 0.7454 | 0.7825 | 0.842 | 0.8648 | 0.8897 | 0.9205 | 0.9911 | 1.0124 | 1.0214 | 1.0411 | 1.1624 | 1.3222 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
