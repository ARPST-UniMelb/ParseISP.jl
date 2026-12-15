```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/aggregated_energy_storages.jl"
```

# 2024 ISP: Aggregated energy storages

## What this is

`Aggregated energy storages`. The 'aggregated' share of embedded energy storages that is modelled like a Virtual Power Plant (VPP).


## How it is read

### Distributed Energy Resources: Aggregated embedded energy storage systems

Text source ranges: title `Aggregated energy storages!B2:Q2`; notes `Aggregated energy storages!B3:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_text_01_title =
    read_source_range("Aggregated energy storages", "B2:Q2");
aggregated_energy_storages_text_01_notes = [
    read_source_range("Aggregated energy storages", cell_range) for cell_range in ["B3:B3"]
];
````

```@raw html
</details>
```

### Aggregated embedded energy storages (small-scale batteries, MW)

Text source ranges: title `Aggregated energy storages!B5:B5`; notes `Aggregated energy storages!B6:B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_text_02_title =
    read_source_range("Aggregated energy storages", "B5:B5");
aggregated_energy_storages_text_02_notes = [
    read_source_range("Aggregated energy storages", cell_range) for cell_range in ["B6:B6"]
];
````

```@raw html
</details>
```

### Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change

Table set ranges: title `Aggregated energy storages!B9:B9`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B10:AF15`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_mw_progressive_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change";
    title_range = "B9:B9",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B10:AF15",
)
show_table(aggregated_energy_storages_mw_progressive_change)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change: 5 rows × 31 columns [Aggregated energy storages!B10:AF15]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 9.198 | 13.5479 | 18.1252 | 23.2472 | 29.3136 | 35.7461 | 43.5138 | 52.3932 | 59.152 | 66.6172 | 74.6674 | 83.5825 | 93.2806 | 103.7953 | 114.7849 | 126.6753 | 139.0975 | 151.629 | 164.144 | 176.8495 | 189.59 | 202.452 | 217.0649 | 232.6395 | 249.1756 | 266.7435 | 284.1013 | 301.2018 | 310.9966 | 319.7934 |
| QLD | 4.5996 | 6.0755 | 8.3972 | 11.0901 | 14.1766 | 17.783 | 22.0073 | 27.3224 | 31.6418 | 36.5221 | 41.8951 | 47.9711 | 54.7115 | 62.1578 | 70.0376 | 78.6804 | 87.7808 | 96.9675 | 106.0653 | 115.4071 | 125.0119 | 134.8999 | 146.2055 | 158.3481 | 171.3365 | 185.2337 | 199.0745 | 212.8144 | 220.7556 | 227.9252 |
| SA | 47.5522 | 57.9133 | 65.0237 | 72.4677 | 79.7178 | 87.7558 | 96.1051 | 106.3668 | 114.7688 | 123.7157 | 132.9728 | 142.888 | 153.2755 | 164.1274 | 174.9655 | 186.284 | 197.5994 | 208.4407 | 218.6999 | 228.8156 | 238.8399 | 248.8125 | 259.9459 | 271.5207 | 283.5102 | 295.9445 | 307.8776 | 319.324 | 326.3828 | 332.6308 |
| TAS | 0.3663 | 0.5807 | 0.8649 | 1.1936 | 1.5651 | 1.9931 | 2.4876 | 3.1112 | 3.5367 | 4.0083 | 4.5187 | 5.0891 | 5.7127 | 6.3916 | 7.0971 | 7.8617 | 8.6532 | 9.4347 | 10.195 | 10.9586 | 11.728 | 12.5055 | 13.3936 | 14.3356 | 15.3315 | 16.3871 | 17.4108 | 18.3994 | 18.9854 | 19.4924 |
| VIC | 6.2428 | 10.6563 | 15.1997 | 20.805 | 26.81 | 33.7465 | 42.2414 | 52.2314 | 59.7005 | 68.0404 | 77.1349 | 87.307 | 98.4751 | 110.6934 | 123.5468 | 137.5496 | 152.2342 | 167.0481 | 181.7985 | 196.9184 | 212.4173 | 228.3442 | 246.3354 | 265.5363 | 285.9784 | 307.7668 | 329.4568 | 350.998 | 363.6574 | 375.2084 |


### Aggregated embedded energy storages (small-scale batteries, MW) — Step Change

Table set ranges: title `Aggregated energy storages!B17:B17`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B18:AF23`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_mw_step_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Step Change";
    title_range = "B17:B17",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B18:AF23",
)
show_table(aggregated_energy_storages_mw_step_change)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, MW) — Step Change: 5 rows × 31 columns [Aggregated energy storages!B18:AF23]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 36.6327 | 63.9029 | 154.9386 | 300.3544 | 482.6633 | 712.1225 | 976.8226 | 1396.8087 | 1737.2329 | 2079.9289 | 2452.2793 | 2852.0663 | 3299.5765 | 3773.3866 | 4193.5355 | 4642.7098 | 5123.8947 | 5523.634 | 5918.1289 | 6305.3334 | 6705.9892 | 7106.9246 | 7532.974 | 7966.0728 | 8355.0044 | 8746.1317 | 9128.4208 | 9498.9618 | 9749.4507 | 9995.9376 |
| QLD | 22.1712 | 38.4553 | 86.4774 | 185.8998 | 294.3175 | 438.7656 | 614.2438 | 919.3758 | 1176.6012 | 1431.8433 | 1703.1988 | 1993.0237 | 2293.7744 | 2632.6734 | 2912.8231 | 3214.9545 | 3544.5216 | 3833.6187 | 4127.9361 | 4419.1522 | 4714.7009 | 5011.5494 | 5319.6086 | 5641.6879 | 5935.4712 | 6232.2302 | 6534.5715 | 6830.3094 | 7029.3777 | 7225.4424 |
| SA | 51.8845 | 65.5112 | 96.9892 | 140.5023 | 189.623 | 250.8409 | 319.7175 | 434.7248 | 533.5624 | 630.724 | 734.5779 | 844.6098 | 966.4629 | 1089.7168 | 1199.047 | 1320.2428 | 1454.7558 | 1571.6712 | 1684.0846 | 1791.4889 | 1901.3509 | 2009.6168 | 2124.2514 | 2238.6657 | 2340.5872 | 2442.3376 | 2544.2996 | 2643.4359 | 2706.2135 | 2767.6991 |
| TAS | 0.9088 | 1.5834 | 2.9955 | 6.3024 | 11.2404 | 18.1662 | 27.2134 | 41.7757 | 55.1218 | 70.0423 | 86.9863 | 106.0963 | 127.4478 | 151.1852 | 174.2747 | 200.1663 | 229.5419 | 257.1102 | 282.5331 | 308.5246 | 335.7091 | 363.7024 | 393.5399 | 424.3446 | 453.1212 | 482.6997 | 512.7009 | 542.716 | 560.1745 | 577.3073 |
| VIC | 26.3337 | 51.2821 | 121.2397 | 227.7632 | 356.4866 | 514.7882 | 682.6875 | 948.1919 | 1166.7138 | 1389.1777 | 1630.4403 | 1894.1295 | 2196.1545 | 2530.1205 | 2836.3627 | 3167.2 | 3510.4818 | 3814.9192 | 4124.3851 | 4435.2786 | 4756.4181 | 5085.8518 | 5443.9125 | 5819.9969 | 6164.9017 | 6516.1322 | 6869.9351 | 7225.7406 | 7476.9435 | 7723.9808 |


### Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports

Table set ranges: title `Aggregated energy storages!B25:B25`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B26:AF31`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_mw_green_energy_exports = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports";
    title_range = "B25:B25",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B26:AF31",
)
show_table(aggregated_energy_storages_mw_green_energy_exports)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports: 5 rows × 31 columns [Aggregated energy storages!B26:AF31]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 34.8006 | 59.2944 | 115.0548 | 254.1215 | 434.6323 | 679.9621 | 973.4315 | 1460.9195 | 1869.7131 | 2302.8287 | 2759.1481 | 3228.8996 | 3670.0496 | 4152.4544 | 4570.3847 | 5024.0137 | 5514.3914 | 5922.3923 | 6319.2327 | 6711.1361 | 7105.4621 | 7493.0912 | 7879.1902 | 8282.8556 | 8655.1236 | 9038.0751 | 9404.2225 | 9761.4511 | 9979.3106 | 10190.613 |
| QLD | 20.6537 | 35.1594 | 57.352 | 159.79 | 290.8398 | 472.5054 | 695.2024 | 1061.9893 | 1378.1344 | 1707.8786 | 2055.2889 | 2416.4143 | 2727.7754 | 3091.2926 | 3398.8125 | 3742.3488 | 4116.7565 | 4425.6614 | 4723.8896 | 5021.1439 | 5320.7306 | 5620.2459 | 5910.6155 | 6227.0777 | 6514.2107 | 6810.2772 | 7098.0542 | 7377.2063 | 7552.6235 | 7723.864 |
| SA | 51.3615 | 64.4365 | 97.4581 | 144.4493 | 197.5895 | 268.5136 | 351.4953 | 487.7334 | 606.9216 | 728.1797 | 849.1967 | 970.9595 | 1095.1451 | 1215.1739 | 1319.211 | 1439.2857 | 1574.564 | 1688.2334 | 1796.5481 | 1902.1943 | 2007.4506 | 2110.579 | 2217.8846 | 2324.5612 | 2425.6774 | 2530.0395 | 2630.7266 | 2728.5725 | 2788.6809 | 2847.1528 |
| TAS | 0.8746 | 1.5253 | 2.7416 | 5.9315 | 10.841 | 18.2781 | 28.6473 | 45.942 | 61.8513 | 79.3755 | 98.5202 | 119.4226 | 140.1524 | 163.4016 | 185.3644 | 210.2283 | 238.6872 | 264.9083 | 288.4855 | 312.7721 | 338.0314 | 363.9542 | 390.2383 | 417.8369 | 444.0527 | 471.3749 | 498.336 | 524.9718 | 539.9806 | 554.654 |
| VIC | 25.7265 | 46.552 | 101.6785 | 208.3623 | 340.1751 | 509.4887 | 715.6307 | 1056.8391 | 1341.3233 | 1625.4052 | 1918.2533 | 2221.9259 | 2526.0663 | 2860.1348 | 3161.2433 | 3487.0053 | 3840.2576 | 4149.8088 | 4455.5921 | 4764.385 | 5080.6296 | 5404.1205 | 5742.5724 | 6094.7117 | 6426.4028 | 6773.8283 | 7116.0724 | 7457.9941 | 7689.1518 | 7916.7089 |


### Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)

Table set ranges: title `Aggregated energy storages!B33:B33`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B34:AF37`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_mw_aggregation_trajectories = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)";
    title_range = "B33:B33",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B34:AF37",
)
show_table(aggregated_energy_storages_mw_aggregation_trajectories)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW): 3 rows × 31 columns [Aggregated energy storages!B34:AF37]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | 67.9589 | 88.7737 | 107.6107 | 128.8037 | 151.5831 | 177.0245 | 206.3552 | 241.425 | 268.7997 | 298.9037 | 331.1889 | 366.8377 | 405.4555 | 447.1655 | 490.4318 | 537.051 | 585.3651 | 633.5201 | 680.9026 | 728.9491 | 777.5872 | 827.014 | 882.9453 | 942.3802 | 1005.3322 | 1072.0755 | 1137.921 | 1202.7376 | 1240.7778 | 1275.0502 |
| Step Change | 137.931 | 220.735 | 462.6404 | 860.8221 | 1334.3309 | 1934.6833 | 2620.6848 | 3740.8769 | 4669.2321 | 5601.7161 | 6607.4825 | 7689.9257 | 8883.4162 | 10177.0824 | 11316.043 | 12545.2735 | 13863.1958 | 15000.9533 | 16137.0678 | 17259.7775 | 18414.1682 | 19577.6449 | 20814.2864 | 22090.7679 | 23249.0856 | 24419.5315 | 25589.9279 | 26741.1637 | 27522.16 | 28290.3672 |
| Green Energy Exports | 133.4168 | 206.9677 | 374.285 | 772.6546 | 1274.0777 | 1948.7479 | 2764.4073 | 4113.4232 | 5257.9436 | 6443.6677 | 7680.4072 | 8957.622 | 10159.1889 | 11482.4572 | 12635.0158 | 13902.8818 | 15284.6567 | 16451.0042 | 17583.748 | 18711.6314 | 19852.3042 | 20991.9908 | 22140.501 | 23347.0431 | 24465.4671 | 25623.595 | 26747.4117 | 27850.1958 | 28549.7474 | 29232.9926 |


### Aggregated embedded energy storages (small-scale batteries, degraded MWh)

Text source ranges: title `Aggregated energy storages!B40:B40`; notes `Aggregated energy storages!B41:B41`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_text_03_title =
    read_source_range("Aggregated energy storages", "B40:B40");
aggregated_energy_storages_text_03_notes = [
    read_source_range("Aggregated energy storages", cell_range) for
    cell_range in ["B41:B41"]
];
````

```@raw html
</details>
```

### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change

Table set ranges: title `Aggregated energy storages!B43:B43`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B44:AF49`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_degraded_mwh_progressive_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change";
    title_range = "B43:B43",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B44:AF49",
)
show_table(aggregated_energy_storages_degraded_mwh_progressive_change)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change: 5 rows × 31 columns [Aggregated energy storages!B44:AF49]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 19.5046 | 28.5116 | 37.7506 | 47.9324 | 59.8474 | 72.3138 | 87.2886 | 104.4038 | 116.9348 | 130.7228 | 145.4737 | 161.7786 | 179.4265 | 198.4614 | 218.1051 | 239.2754 | 261.1302 | 282.7283 | 303.7981 | 324.786 | 345.3464 | 365.6715 | 389.3387 | 414.559 | 441.2958 | 469.6729 | 496.9372 | 522.9958 | 536.0578 | 546.7236 |
| QLD | 9.5944 | 12.5516 | 17.2105 | 22.5515 | 28.604 | 35.6253 | 43.8038 | 54.129 | 62.2956 | 71.4928 | 81.546 | 92.8927 | 105.4189 | 119.1862 | 133.5799 | 149.297 | 165.6515 | 181.8269 | 197.4841 | 213.2949 | 229.2969 | 245.523 | 264.4489 | 284.7569 | 306.4348 | 329.5859 | 352.0871 | 373.8474 | 384.8552 | 394.0202 |
| SA | 100.1452 | 120.8679 | 134.1526 | 147.8536 | 160.8758 | 175.2745 | 190.0885 | 208.617 | 223.0136 | 238.2883 | 253.9048 | 270.6083 | 287.9711 | 305.9573 | 323.5228 | 341.7436 | 359.5642 | 375.9837 | 390.8142 | 404.9928 | 418.6394 | 431.8444 | 447.2636 | 463.2945 | 479.8613 | 497.0101 | 512.7036 | 526.9968 | 533.628 | 538.428 |
| TAS | 0.7705 | 1.212 | 1.7878 | 2.444 | 3.1747 | 4.0082 | 4.9639 | 6.1738 | 6.9648 | 7.838 | 8.7755 | 9.8219 | 10.9603 | 12.1928 | 13.4548 | 14.8169 | 16.2062 | 17.5426 | 18.8017 | 20.0376 | 21.2555 | 22.4604 | 23.8772 | 25.3773 | 26.9602 | 28.6347 | 30.2014 | 31.6536 | 32.4198 | 33.0016 |
| VIC | 13.1727 | 22.2938 | 31.498 | 42.7192 | 54.5578 | 68.109 | 84.6157 | 104.035 | 118.065 | 133.6745 | 150.572 | 169.4356 | 190.0429 | 212.4732 | 235.782 | 261.0698 | 287.276 | 313.1761 | 338.3704 | 363.7753 | 389.4047 | 415.3525 | 445.1947 | 476.9903 | 510.7636 | 546.6991 | 581.6073 | 615.3856 | 632.9996 | 647.9158 |


### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change

Table set ranges: title `Aggregated energy storages!B51:B51`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B52:AF57`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_degraded_mwh_step_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change";
    title_range = "B51:B51",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B52:AF57",
)
show_table(aggregated_energy_storages_degraded_mwh_step_change)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change: 5 rows × 31 columns [Aggregated energy storages!B52:AF57]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 78.8285 | 136.3157 | 341.732 | 674.0401 | 1083.3183 | 1590.0926 | 2154.1533 | 3067.2707 | 3767.8759 | 4443.3011 | 5159.5606 | 5911.2632 | 6823.9511 | 7820.208 | 8656.0867 | 9551.0597 | 10483.8028 | 11299.7652 | 12043.111 | 12732.45 | 13444.5382 | 14149.1708 | 15014.8093 | 15948.1362 | 16685.5865 | 17448.6197 | 18180.2728 | 18904.9596 | 19327.385 | 19701.2593 |
| QLD | 47.7727 | 81.8953 | 189.8288 | 419.7206 | 660.9846 | 978.6575 | 1354.5319 | 2027.4461 | 2567.915 | 3080.5516 | 3608.0949 | 4156.7249 | 4743.4948 | 5459.2904 | 5986.8926 | 6567.2427 | 7198.7733 | 7811.6105 | 8397.5378 | 8944.8163 | 9487.0095 | 10022.7229 | 10607.1657 | 11304.3351 | 11821.0842 | 12365.8352 | 12933.1364 | 13537.51 | 13910.1809 | 14242.5915 |
| SA | 111.9918 | 139.4263 | 208.2517 | 302.6715 | 406.727 | 535.8367 | 678.5795 | 927.8282 | 1132.5328 | 1324.0696 | 1523.5186 | 1729.8603 | 1974.0742 | 2219.5765 | 2421.802 | 2652.5078 | 2908.9712 | 3153.8152 | 3369.7058 | 3560.2554 | 3752.4239 | 3937.818 | 4161.191 | 4383.932 | 4551.6614 | 4732.1538 | 4920.0569 | 5123.4713 | 5233.9472 | 5324.7791 |
| TAS | 1.9709 | 3.3918 | 6.4878 | 13.8105 | 24.6323 | 39.7438 | 59.1394 | 90.8801 | 119.1512 | 149.9256 | 184.0208 | 221.6657 | 264.5118 | 313.1007 | 358.3361 | 409.4549 | 467.3269 | 523.5494 | 573.8381 | 623.9687 | 675.6542 | 728.307 | 786.5055 | 848.6283 | 901.1476 | 956.8348 | 1014.3846 | 1073.0377 | 1105.0596 | 1135.0965 |
| VIC | 56.9021 | 110.1292 | 267.181 | 507.9029 | 791.5721 | 1134.202 | 1481.796 | 2046.5201 | 2491.8745 | 2929.9139 | 3393.8263 | 3898.588 | 4522.1547 | 5232.8213 | 5848.6113 | 6509.8058 | 7158.1285 | 7756.5218 | 8338.1488 | 8900.4157 | 9473.5008 | 10068.0394 | 10791.1884 | 11594.3256 | 12255.1686 | 12936.277 | 13582.5757 | 14247.9546 | 14676.6638 | 15073.4949 |


### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports

Table set ranges: title `Aggregated energy storages!B59:B59`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B60:AF65`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_degraded_mwh_green_energy_exports = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports";
    title_range = "B59:B59",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B60:AF65",
)
show_table(aggregated_energy_storages_degraded_mwh_green_energy_exports)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports: 5 rows × 31 columns [Aggregated energy storages!B60:AF65]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 74.597 | 125.5409 | 246.8567 | 564.0317 | 970.8808 | 1518.2039 | 2153.6301 | 3228.1114 | 4087.4569 | 4968.0919 | 5866.1085 | 6755.5139 | 7562.5805 | 8535.1287 | 9328.4812 | 10214.1668 | 11159.1326 | 12014.0638 | 12783.1772 | 13521.3755 | 14250.3269 | 14934.5377 | 15582.1474 | 16395.6776 | 17050.4878 | 17780.8142 | 18481.0638 | 19215.4809 | 19601.1969 | 19956.2327 |
| QLD | 44.3851 | 74.4903 | 120.8828 | 358.0133 | 655.9063 | 1063.0887 | 1547.8498 | 2357.9129 | 3023.9099 | 3694.0582 | 4377.8958 | 5063.8072 | 5597.706 | 6337.5999 | 6918.6308 | 7593.1005 | 8323.8992 | 8972.6302 | 9553.7007 | 10114.1938 | 10669.9225 | 11208.3747 | 11647.9564 | 12298.5719 | 12800.2937 | 13366.8449 | 13927.78 | 14498.196 | 14809.6121 | 15096.46 |
| SA | 110.8324 | 137.0371 | 208.8256 | 310.7285 | 423.4945 | 574.3278 | 748.7059 | 1044.5619 | 1292.3249 | 1534.2924 | 1765.9813 | 1989.7795 | 2225.8148 | 2451.9626 | 2632.0999 | 2855.3616 | 3113.6224 | 3354.7355 | 3564.5901 | 3757.7848 | 3941.1838 | 4110.604 | 4303.8063 | 4494.6077 | 4649.0831 | 4832.4477 | 5021.9843 | 5227.4748 | 5336.2238 | 5429.6713 |
| TAS | 1.8966 | 3.2658 | 5.8205 | 12.8641 | 23.6104 | 39.9235 | 62.4011 | 100.4298 | 134.3426 | 170.6322 | 209.1942 | 250.1399 | 288.6713 | 334.6629 | 375.9151 | 423.9975 | 479.913 | 534.3031 | 581.2027 | 628.1582 | 676.2216 | 724.4992 | 769.9646 | 823.0574 | 868.3062 | 918.6227 | 970.4955 | 1023.8688 | 1051.9235 | 1078.0809 |
| VIC | 55.5843 | 99.3231 | 220.6433 | 461.1516 | 752.1133 | 1120.3746 | 1558.3657 | 2298.4401 | 2890.3065 | 3458.9811 | 4026.1449 | 4595.506 | 5172.5077 | 5850.8566 | 6426.8348 | 7053.2081 | 7727.6135 | 8362.8416 | 8951.652 | 9518.744 | 10086.2596 | 10651.8934 | 11263.3995 | 11969.3316 | 12566.4448 | 13210.341 | 13846.8908 | 14518.7632 | 14926.4762 | 15299.6851 |


### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh)

Table set ranges: title `Aggregated energy storages!B67:B67`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B68:AF71`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_degraded_mwh_aggregation_trajectories = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh)";
    title_range = "B67:B67",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B68:AF71",
)
show_table(aggregated_energy_storages_degraded_mwh_aggregation_trajectories)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh): 3 rows × 31 columns [Aggregated energy storages!B68:AF71]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | 143.1873 | 185.4369 | 222.3995 | 263.5007 | 307.0597 | 355.3308 | 410.7604 | 477.3586 | 527.2737 | 582.0165 | 640.2721 | 704.5371 | 773.8197 | 848.2709 | 924.4446 | 1006.2026 | 1089.8282 | 1171.2576 | 1249.2685 | 1326.8866 | 1403.9427 | 1480.8519 | 1570.1232 | 1664.9779 | 1765.3157 | 1871.6028 | 1973.5367 | 2070.8792 | 2119.9604 | 2160.0892 |
| Step Change | 297.466 | 471.1583 | 1013.4813 | 1918.1457 | 2967.2342 | 4278.5326 | 5728.2001 | 8159.9452 | 10079.3493 | 11927.7618 | 13869.0212 | 15918.1021 | 18328.1867 | 21044.9969 | 23271.7286 | 25690.071 | 28217.0028 | 30545.262 | 32722.3415 | 34761.9061 | 36833.1265 | 38906.0581 | 41360.8599 | 44079.3572 | 46214.6483 | 48439.7204 | 50630.4264 | 52886.9333 | 54253.2365 | 55477.2213 |
| Green Energy Exports | 287.2954 | 439.6571 | 803.0289 | 1706.7891 | 2826.0052 | 4315.9185 | 6070.9527 | 9029.4561 | 11428.3407 | 13826.0558 | 16245.3246 | 18654.7465 | 20847.2802 | 23510.2107 | 25681.9617 | 28139.8344 | 30804.1808 | 33238.5742 | 35434.3228 | 37540.2563 | 39623.9143 | 41629.909 | 43567.2742 | 45981.2462 | 47934.6155 | 50109.0706 | 52248.2144 | 54483.7837 | 55725.4326 | 56860.13 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
