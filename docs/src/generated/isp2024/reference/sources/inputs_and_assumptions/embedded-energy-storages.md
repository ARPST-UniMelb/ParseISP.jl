```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/embedded_energy_storages.jl"
```

# 2024 ISP: Embedded energy storages

## What this is

`Embedded energy storages`. Embedded consumer energy storage (battery) forecast.


## How it is read

### Source notes 1

Text source ranges: title `Embedded energy storages!B2:T2`; notes `Embedded energy storages!B3:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_text_01_title =
    read_source_range("Embedded energy storages", "B2:T2");
embedded_energy_storages_text_01_notes =
    [read_source_range("Embedded energy storages", cell_range) for cell_range in ["B3:B3"]];
````

```@raw html
</details>
```

### Consultant forecast mapping

Table set ranges: title `Embedded energy storages!B5:B5`; notes `Embedded energy storages!B2:B3`; table `Embedded energy storages!B6:E7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_consultant_forecast_mapping = parse_table_set(
    "Embedded energy storages",
    "Consultant forecast mapping";
    title_range = "B5:B5",
    note_ranges = ["B2:B3"],
    table_range = "B6:E7",
)
show_table(embedded_energy_storages_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 4 columns [Embedded energy storages!B6:E7]

| Value 1 | Progressive Change | Step Change | Green Energy Exports |
|:--|:--|:--|:--|
| Consultant's scenario name | CSIRO Progressive Change | Average CSIRO/GEM Step Change | Average CSIRO/GEM Hydrogen Export |


### Embedded energy storages (small-scale batteries, MW)

Text source ranges: title `Embedded energy storages!B9:B9`; notes `Embedded energy storages!B10:B10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_text_02_title =
    read_source_range("Embedded energy storages", "B9:B9");
embedded_energy_storages_text_02_notes = [
    read_source_range("Embedded energy storages", cell_range) for cell_range in ["B10:B10"]
];
````

```@raw html
</details>
```

### Source notes 3

Text source ranges: title `Embedded energy storages!B12:B12`; notes `Embedded energy storages!B13:B13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_text_03_title =
    read_source_range("Embedded energy storages", "B12:B12");
embedded_energy_storages_text_03_notes = [
    read_source_range("Embedded energy storages", cell_range) for cell_range in ["B13:B13"]
];
````

```@raw html
</details>
```

### Battery power (MW) of Embedded battery installations by NEM region — Progressive Change

Table set ranges: title `Embedded energy storages!B15:B15`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B9:B13`; table `Embedded energy storages!B16:AH21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_battery_power_progressive_change = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Progressive Change";
    title_range = "B15:B15",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B16:AH21",
)
show_table(embedded_energy_storages_battery_power_progressive_change)
````

```@raw html
</details>
```

Battery power (MW) of Embedded battery installations by NEM region — Progressive Change: 5 rows × 33 columns [Embedded energy storages!B16:AH21]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 270.529 | 307.906 | 341.985 | 374.955 | 407.134 | 441.31 | 478.174 | 523.932 | 563.352 | 605.611 | 649.282 | 696.521 | 746.245 | 798.425 | 850.258 | 904.824 | 959.293 | 1010.86 | 1058.994 | 1105.309 | 1149.03 | 1190.8939 | 1240.371 | 1292.442 | 1346.895 | 1403.9131 | 1456.9299 | 1506.0089 | 1554.983 | 1598.967 | 1635.313 | 1672.338 |
| QLD | 121.043 | 132.077 | 152.677 | 173.283 | 194.2 | 216.866 | 241.838 | 273.224 | 301.35 | 332.019 | 364.305 | 399.759 | 437.692 | 478.137 | 518.797 | 562.003 | 605.385 | 646.45 | 684.2921 | 721.2939 | 757.648 | 793.529 | 835.46 | 879.712 | 926.143 | 974.914 | 1020.895 | 1064.072 | 1103.778 | 1139.626 | 1169.38 | 1199.654 |
| SA | 192.519 | 227.111 | 248.182 | 268.399 | 287.79 | 307.915 | 329.127 | 354.556 | 376.291 | 399.083 | 422.136 | 446.525 | 471.617 | 497.356 | 522.285 | 547.894 | 572.752 | 595.545 | 616.056 | 635.599 | 654.356 | 672.466 | 693.189 | 714.528 | 736.39 | 758.832 | 779.437 | 798.31 | 815.957 | 831.577 | 844.2939 | 857.074 |
| TAS | 15.925 | 17.079 | 19.22 | 21.315 | 23.359 | 25.553 | 27.951 | 31.112 | 33.683 | 36.439 | 39.293 | 42.409 | 45.702 | 49.166 | 52.571 | 56.155 | 59.677 | 62.898 | 65.774 | 68.491 | 71.079 | 73.562 | 76.535 | 79.642 | 82.873 | 86.248 | 89.286 | 91.997 | 94.927 | 97.462 | 99.409 | 101.375 |
| VIC | 231.216 | 280.428 | 316.66 | 352.627 | 388.55 | 427.171 | 469.349 | 522.314 | 568.576 | 618.5489 | 670.738 | 727.558 | 787.801 | 851.488 | 915.161 | 982.497 | 1049.891 | 1113.654 | 1172.893 | 1230.7401 | 1287.3779 | 1343.2009 | 1407.631 | 1475.2019 | 1545.829 | 1619.825 | 1689.522 | 1754.9901 | 1818.287 | 1876.042 | 1925.057 | 1975.15 |


### Battery power (MW) of Embedded battery installations by NEM region — Step Change

Table set ranges: title `Embedded energy storages!B23:B23`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B9:B13`; table `Embedded energy storages!B24:AH29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_battery_power_step_change = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Step Change";
    title_range = "B23:B23",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B24:AH29",
)
show_table(embedded_energy_storages_battery_power_step_change)
````

```@raw html
</details>
```

Battery power (MW) of Embedded battery installations by NEM region — Step Change: 5 rows × 33 columns [Embedded energy storages!B24:AH29]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 261.652 | 313.9765 | 507.034 | 794.6675 | 1107.3995 | 1457.168 | 1817.457 | 2359.4146 | 2850.386 | 3332.8884 | 3843.5469 | 4378.4448 | 4962.1787 | 5568.2974 | 6087.8608 | 6633.3013 | 7204.2832 | 7661.0713 | 8095.1831 | 8512.1123 | 8932.4141 | 9343.0693 | 9778.2666 | 10219.1895 | 10597.792 | 10977.7529 | 11334.3047 | 11667.5283 | 11990.2031 | 12304.875 | 12598.166 | 12890.7471 |
| QLD | 138.099 | 164.284 | 265.1535 | 464.773 | 653.0545 | 878.694 | 1126.397 | 1533.2886 | 1909.3921 | 2273.8379 | 2651.0015 | 3044.1665 | 3442.9539 | 3884.2944 | 4237.6382 | 4611.9404 | 5011.0601 | 5351.2803 | 5685.5195 | 6009.7646 | 6329.5581 | 6643.5435 | 6966.8901 | 7304.8555 | 7601.4766 | 7900.3887 | 8195.1543 | 8474.583 | 8731.8623 | 8983.1377 | 9218.8984 | 9454.2539 |
| SA | 165.3635 | 199.899 | 271.558 | 358.737 | 449.3785 | 553.743 | 662.754 | 831.2 | 978.8075 | 1119.9425 | 1265.5126 | 1415.4105 | 1576.8099 | 1736.6475 | 1873.1536 | 2021.793 | 2182.4695 | 2317.5625 | 2441.29 | 2556.5835 | 2670.667 | 2780.2275 | 2895.4641 | 3009.9302 | 3106.3464 | 3202.3955 | 3294.5469 | 3381.0696 | 3463.4036 | 3543.1526 | 3617.2046 | 3690.886 |
| TAS | 17.17 | 20.004 | 28.5005 | 41.4245 | 55.8125 | 72.305 | 90.4755 | 118.1715 | 144.516 | 171.3825 | 199.4575 | 228.961 | 259.72 | 292.023 | 320.3725 | 350.968 | 384.284 | 412.6545 | 440.3395 | 467.606 | 494.9425 | 522.0595 | 550.5185 | 579.414 | 604.549 | 630.101 | 654.774 | 678.3285 | 700.4195 | 721.859 | 741.783 | 761.6515 |
| VIC | 203.4595 | 263.112 | 417.1795 | 635.899 | 867.0375 | 1121.3785 | 1363.5815 | 1724.3915 | 2059.323 | 2392.2795 | 2742.344 | 3114.8464 | 3530.0759 | 3980.2595 | 4382.0107 | 4807.5586 | 5237.1924 | 5609.9424 | 5974.3428 | 6334.4595 | 6695.4932 | 7058.2935 | 7450.814 | 7863.4023 | 8229.0215 | 8601.6816 | 8963.5527 | 9317.666 | 9650.5371 | 9975.0762 | 10278.6328 | 10583.0996 |


### Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports

Table set ranges: title `Embedded energy storages!B31:B31`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B9:B13`; table `Embedded energy storages!B32:AH37`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_battery_power_green_energy_exports = parse_table_set(
    "Embedded energy storages",
    "Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports";
    title_range = "B31:B31",
    note_ranges = ["B2:B3", "B9:B13"],
    table_range = "B32:AH37",
)
show_table(embedded_energy_storages_battery_power_green_energy_exports)
````

```@raw html
</details>
```

Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports: 5 rows × 33 columns [Embedded energy storages!B32:AH37]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 260.9465 | 311.0095 | 455.6215 | 764.8255 | 1113.458 | 1536.412 | 1985.043 | 2668.2715 | 3294.9126 | 3934.8088 | 4582.3125 | 5229.2456 | 5819.6885 | 6445.8462 | 6973.5835 | 7524.3003 | 8107.7583 | 8568.9053 | 9009.5684 | 9431.5957 | 9850.3418 | 10246.9395 | 10647.9756 | 11065.5713 | 11444.5371 | 11833.8516 | 12195.6631 | 12533.6885 | 12846.751 | 13145.2441 | 13407.8896 | 13671.2295 |
| QLD | 134.4635 | 158.319 | 218.157 | 439.094 | 686.123 | 995.143 | 1340.666 | 1865.0099 | 2365.042 | 2864.7473 | 3365.5295 | 3866.897 | 4284.8115 | 4754.5488 | 5141.8628 | 5566.2046 | 6019.5747 | 6376.6328 | 6714.7822 | 7042.5703 | 7368.5981 | 7684.0854 | 7993.2539 | 8330.0068 | 8630.8691 | 8940.2637 | 9234.0195 | 9507.9082 | 9763.2168 | 10009.248 | 10228.9453 | 10449.4766 |
| SA | 166.237 | 200.977 | 286.7375 | 393.233 | 504.8725 | 642.0845 | 789.4145 | 1005.6609 | 1194.6289 | 1378.3885 | 1552.572 | 1720.8115 | 1885.4775 | 2036.915 | 2164.4604 | 2309.1748 | 2469.3035 | 2596.4189 | 2714.9343 | 2826.606 | 2936.0032 | 3038.603 | 3147.8979 | 3255.0195 | 3354.7205 | 3456.6677 | 3552.3369 | 3641.1165 | 3726.772 | 3808.79 | 3881.5879 | 3954.6301 |
| TAS | 17.322 | 20.2115 | 27.272 | 41.293 | 57.4375 | 77.9595 | 102.229 | 139.0675 | 173.775 | 208.0745 | 241.7735 | 275.143 | 304.758 | 335.6055 | 361.9135 | 390.668 | 422.602 | 448.6075 | 474.031 | 499.0575 | 524.4415 | 549.215 | 574.3235 | 600.2935 | 623.9895 | 648.4805 | 671.617 | 693.1201 | 713.9885 | 733.894 | 751.246 | 768.601 |
| VIC | 205.577 | 256.0635 | 405.0475 | 649.444 | 917.4495 | 1230.61 | 1576.4945 | 2095.498 | 2575.1799 | 3036.5146 | 3487.886 | 3936.7344 | 4368.9819 | 4821.1909 | 5222.7827 | 5645.8242 | 6094.1606 | 6472.3208 | 6841.9497 | 7205.1304 | 7573.6001 | 7938.1509 | 8328.5566 | 8732.0977 | 9111.0225 | 9506.8604 | 9889.3076 | 10257.7324 | 10607.5186 | 10946.8691 | 11249.9766 | 11555.4609 |


### Embedded energy storages (small-scale batteries, degraded MWh)

Text source ranges: title `Embedded energy storages!B39:B39`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_text_04_title =
    read_source_range("Embedded energy storages", "B39:B39");
````

```@raw html
</details>
```

### Source notes 5

Text source ranges: title `Embedded energy storages!B41:B41`; notes `Embedded energy storages!B42:B42`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_text_05_title =
    read_source_range("Embedded energy storages", "B41:B41");
embedded_energy_storages_text_05_notes = [
    read_source_range("Embedded energy storages", cell_range) for cell_range in ["B42:B42"]
];
````

```@raw html
</details>
```

### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change

Table set ranges: title `Embedded energy storages!B44:B44`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B39:B42`; table `Embedded energy storages!B45:AH50`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_storage_capacity_progressive_change = parse_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change";
    title_range = "B44:B44",
    note_ranges = ["B2:B3", "B39:B42"],
    table_range = "B45:AH50",
)
show_table(embedded_energy_storages_storage_capacity_progressive_change)
````

```@raw html
</details>
```

Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change: 5 rows × 33 columns [Embedded energy storages!B45:AH50]

| Progressive Change | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 573.665 | 647.99 | 712.275 | 773.103 | 831.214 | 892.763 | 959.215 | 1044.038 | 1113.665 | 1188.389 | 1264.988 | 1348.155 | 1435.412 | 1526.626 | 1615.5929 | 1709.11 | 1800.8981 | 1884.855 | 1959.988 | 2029.9131 | 2093.0081 | 2151.009 | 2224.793 | 2303.1052 | 2385.3828 | 2471.9629 | 2548.396 | 2614.979 | 2680.2888 | 2733.6179 | 2769.374 | 2806.0491 |
| QLD | 252.483 | 272.861 | 312.919 | 352.367 | 391.836 | 434.455 | 481.36 | 541.29 | 593.291 | 649.935 | 709.096 | 774.106 | 843.352 | 916.817 | 989.481 | 1066.407 | 1142.4241 | 1212.1791 | 1274.0911 | 1333.093 | 1389.678 | 1444.2529 | 1511.137 | 1581.9829 | 1656.4041 | 1734.6631 | 1805.5751 | 1869.2371 | 1924.276 | 1970.101 | 2002.08 | 2034.746 |
| SA | 405.446 | 473.992 | 512.033 | 547.606 | 580.779 | 614.998 | 650.988 | 695.39 | 731.192 | 768.6721 | 806.047 | 845.651 | 886.065 | 927.143 | 965.7401 | 1005.128 | 1042.215 | 1074.239 | 1100.885 | 1124.9801 | 1146.957 | 1167.147 | 1192.703 | 1219.196 | 1246.3929 | 1274.385 | 1297.984 | 1317.4921 | 1334.0699 | 1346.0699 | 1351.718 | 1357.437 |
| TAS | 33.502 | 35.647 | 39.728 | 43.642 | 47.383 | 51.387 | 55.774 | 61.738 | 66.331 | 71.255 | 76.309 | 81.849 | 87.682 | 93.791 | 99.665 | 105.835 | 111.767 | 116.951 | 121.301 | 125.235 | 128.821 | 132.12 | 136.441 | 140.985 | 145.731 | 150.709 | 154.879 | 158.268 | 162.099 | 165.008 | 166.599 | 168.205 |
| VIC | 487.876 | 586.679 | 656.208 | 724.054 | 790.693 | 862.139 | 940.174 | 1040.35 | 1124.429 | 1215.223 | 1309.322 | 1411.963 | 1520.343 | 1634.4091 | 1746.5331 | 1864.7839 | 1981.214 | 2087.8401 | 2183.0349 | 2273.5959 | 2360.0281 | 2443.25 | 2543.97 | 2649.946 | 2760.884 | 2877.364 | 2982.6021 | 3076.928 | 3164.9978 | 3239.5789 | 3293.9512 | 3349.8152 |


### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change

Table set ranges: title `Embedded energy storages!B52:B52`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B39:B42`; table `Embedded energy storages!B53:AH58`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_storage_capacity_step_change = parse_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change";
    title_range = "B52:B52",
    note_ranges = ["B2:B3", "B39:B42"],
    table_range = "B53:AH58",
)
show_table(embedded_energy_storages_storage_capacity_step_change)
````

```@raw html
</details>
```

Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change: 5 rows × 33 columns [Embedded energy storages!B53:AH58]

| Step Change | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 562.6285 | 668.144 | 1116.9399 | 1782.2565 | 2484.7915 | 3253.396 | 4007.9973 | 5181.394 | 6182.5947 | 7120.0811 | 8086.481 | 9073.7803 | 10261.3193 | 11538.917 | 12565.1855 | 13645.4121 | 14739.7998 | 15672.0439 | 16472.9043 | 17187.5703 | 17906.3203 | 18597.9023 | 19486.6582 | 20455.084 | 21160.5352 | 21896.9727 | 22569.9668 | 23217.6133 | 23766.127 | 24247.791 | 24692.1211 | 25134.9258 |
| QLD | 297.689 | 350.0015 | 582.357 | 1049.662 | 1467.052 | 1960.4449 | 2484.6001 | 3381.9595 | 4167.9595 | 4892.8008 | 5616.6641 | 6349.6792 | 7120.7065 | 8055.665 | 8710.8486 | 9422.0293 | 10178.5088 | 10905.7432 | 11568.0215 | 12166.2109 | 12738.1865 | 13288.0967 | 13893.3809 | 14638.7764 | 15140.9863 | 15677.9053 | 16222.1445 | 16799.4395 | 17282.5254 | 17710.5723 | 18092.1855 | 18467.5273 |
| SA | 356.769 | 425.4785 | 583.2685 | 773.088 | 964.292 | 1183.4469 | 1407.4285 | 1775.0089 | 2078.6851 | 2352.2334 | 2625.8606 | 2900.0542 | 3221.9236 | 3538.4634 | 3784.5034 | 4063.1528 | 4365.2524 | 4651.8745 | 4886.1509 | 5082.0532 | 5271.9521 | 5448.9614 | 5673.1826 | 5895.6895 | 6042.1685 | 6206.2124 | 6372.292 | 6554.7915 | 6700.0596 | 6818.2495 | 6923.7231 | 7026.3701 |
| TAS | 37.242 | 42.8545 | 61.728 | 90.775 | 122.3135 | 158.2 | 196.6395 | 257.103 | 312.4215 | 366.8885 | 422.0075 | 478.4235 | 539.1015 | 604.8435 | 658.812 | 718.0135 | 782.453 | 840.375 | 894.447 | 945.8 | 996.2325 | 1045.5225 | 1100.354 | 1158.8829 | 1202.4399 | 1249.168 | 1295.6261 | 1341.3169 | 1381.8684 | 1419.4535 | 1453.299 | 1486.9945 |
| VIC | 439.217 | 565.1825 | 919.717 | 1418.401 | 1925.6949 | 2471.2915 | 2960.489 | 3722.8086 | 4399.3652 | 5046.7231 | 5709.5508 | 6412.4414 | 7270.6387 | 8234.2656 | 9038.3096 | 9884.2158 | 10681.5146 | 11408.6699 | 12080.3408 | 12713.3701 | 13337.0078 | 13973.8086 | 14770.9199 | 15667.4209 | 16361.0635 | 17079.6875 | 17724.2891 | 18374.9844 | 18944.957 | 19467.5859 | 19937.9746 | 20427.1152 |


### Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports

Table set ranges: title `Embedded energy storages!B60:B60`; notes `Embedded energy storages!B2:B3`, `Embedded energy storages!B39:B42`; table `Embedded energy storages!B61:AH66`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
embedded_energy_storages_storage_capacity_green_energy_exports = parse_table_set(
    "Embedded energy storages",
    "Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports";
    title_range = "B60:B60",
    note_ranges = ["B2:B3", "B39:B42"],
    table_range = "B61:AH66",
)
show_table(embedded_energy_storages_storage_capacity_green_energy_exports)
````

```@raw html
</details>
```

Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports: 5 rows × 33 columns [Embedded energy storages!B61:AH66]

| Green Energy Exports | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 559.47 | 658.5925 | 976.85 | 1696.168 | 2485.7036 | 3429.0815 | 4390.4546 | 5894.8486 | 7202.0957 | 8487.917 | 9741.4121 | 10939.959 | 11990.9814 | 13247.873 | 14232.3594 | 15296.3975 | 16405.7461 | 17381.1934 | 18223.3105 | 18999.5293 | 19751.6875 | 20418.9961 | 21052.2227 | 21897.9648 | 22538.9844 | 23274.4414 | 23959.5117 | 24665.0957 | 25225.1035 | 25732.8418 | 26151.3672 | 26535.3594 |
| QLD | 288.2675 | 334.8075 | 459.4465 | 983.498 | 1547.2939 | 2239.1069 | 2985.3835 | 4141.4927 | 5190.3555 | 6197.5078 | 7170.1279 | 8104.8374 | 8794.3906 | 9749.2021 | 10468.5947 | 11295.5762 | 12173.2451 | 12930.0791 | 13582.2197 | 14188.1328 | 14778.8477 | 15326.5596 | 15754.5 | 16454.6914 | 16962.582 | 17551.0742 | 18122.957 | 18689.9863 | 19148.8535 | 19567.9727 | 19923.4434 | 20264.1152 |
| SA | 358.3815 | 427.1665 | 614.4675 | 846.2555 | 1082.7305 | 1374.3154 | 1682.8325 | 2155.467 | 2545.5898 | 2906.2825 | 3230.7896 | 3528.5549 | 3834.2542 | 4112.1636 | 4320.5659 | 4583.0737 | 4884.7876 | 5161.396 | 5388.7676 | 5585.854 | 5766.0024 | 5919.8066 | 6110.313 | 6295.5371 | 6431.5376 | 6604.2642 | 6783.3228 | 6977.999 | 7133.582 | 7265.7783 | 7367.5303 | 7457.5127 |
| TAS | 37.564 | 43.2735 | 57.8995 | 89.559 | 125.1055 | 170.31 | 222.7305 | 304.0765 | 377.5385 | 447.411 | 513.51 | 576.4665 | 627.8765 | 687.5265 | 734.1295 | 788.0965 | 849.88 | 905.005 | 955.206 | 1002.4705 | 1049.308 | 1093.4775 | 1133.3715 | 1182.6765 | 1220.375 | 1264.002 | 1308.2054 | 1352.0864 | 1391.1765 | 1426.7305 | 1456.03 | 1484.3566 |
| VIC | 443.711 | 546.0665 | 879.2465 | 1438.0349 | 2029.3364 | 2707.3713 | 3434.6189 | 4559.4004 | 5551.4351 | 6464.7578 | 7323.7998 | 8145.9956 | 8950.8877 | 9867.8037 | 10623.6768 | 11425.707 | 12268.3105 | 13048.3867 | 13750.6582 | 14399.084 | 15038.7998 | 15650.0586 | 16339.7236 | 17154.2227 | 17822.1719 | 18546.9785 | 19249.5508 | 19975.3828 | 20597.6465 | 21160.9805 | 21628.3984 | 22086.125 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
