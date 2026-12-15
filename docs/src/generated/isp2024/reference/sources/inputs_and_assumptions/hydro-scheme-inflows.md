```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/hydro_scheme_inflows.jl"
```

# 2024 ISP: Hydro Scheme Inflows

## What this is

`Hydro Scheme Inflows`. Hydroelectric Storage Inflows (GWh) — Blowering, Eucumbene and Guthega (monthly Snowy scheme storage inflows by reference year, used to construct the Snowy hydro schedule).


## How it is read

### Hydroelectric Storage Inflows (GWh)

Text source ranges: title `Hydro Scheme Inflows!B2:B2`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_text_01_title = read_source_range("Hydro Scheme Inflows", "B2:B2");
````

```@raw html
</details>
```

### Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes

Table set ranges: title `Hydro Scheme Inflows!B4:B4`; notes `Hydro Scheme Inflows!B2:B2`, `Hydro Scheme Inflows!B5:B5`; table `Hydro Scheme Inflows!B6:O11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_queensland_and_victoria_schemes = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes";
    title_range = "B4:B4",
    note_ranges = ["B2:B2", "B5:B5"],
    table_range = "B6:O11",
)
show_table(hydro_scheme_inflows_queensland_and_victoria_schemes)
````

```@raw html
</details>
```

Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes: 5 rows × 14 columns [Hydro Scheme Inflows!B6:O11]

| Value 1 | Jul | Aug | Sep | Oct | Nov | Dec | Jan | Feb | Mar | Apr | May | Jun | Annual Total |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Kuranda Weir | 14.3197 | 12.9075 | 8.8271 | 7.4834 | 5.2035 | 18.9282 | 68.2829 | 78.772 | 110.115 | 43.3021 | 20.1034 | 15.2884 | 403.5332 |
| Koombooloomba Dam | 36.3053 | 73.6406 | 63.5406 | 51.2394 | 36.3801 | 45.0598 | 15.7066 | 21.811 | 22.9161 | 16.9442 | 22.6586 | 40.3669 | 446.5693 |
| Hume | 30.2266 | 33.7233 | 33.7313 | 31.2467 | 21.0069 | 18.0081 | 13.9135 | 15.5105 | 16.0326 | 11.1193 | 15.2299 | 21.8133 | 261.5621 |
| Dartmouth | 55.6328 | 65.4323 | 66.3045 | 56.378 | 32.6493 | 26.3539 | 16.0168 | 15.8832 | 17.694 | 11.5733 | 22.3146 | 34.4065 | 420.6392 |
| Eildon | 42.7076 | 55.5742 | 40.1304 | 27.5012 | 12.1187 | 11.7573 | 3.6585 | 2.8218 | 4.0923 | 4.3094 | 11.1419 | 25.963 | 241.7762 |


### Queensland

Text source ranges: title `Hydro Scheme Inflows!B13:J13`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_text_02_title = read_source_range("Hydro Scheme Inflows", "B13:J13");
````

```@raw html
</details>
```

### Snowy scheme

Table set ranges: title `Hydro Scheme Inflows!B31:B31`; notes `Hydro Scheme Inflows!B32:B33`; table `Hydro Scheme Inflows!B34:O47`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_table_02 = parse_table_set(
    "Hydro Scheme Inflows",
    "Snowy scheme";
    title_range = "B31:B31",
    note_ranges = ["B32:B33"],
    table_range = "B34:O47",
)
show_table(hydro_scheme_inflows_table_02)
````

```@raw html
</details>
```

Snowy scheme: 13 rows × 14 columns [Hydro Scheme Inflows!B34:O47] (showing first 10 of 13 rows)

| Reference Year (FYE) | Jul | Aug | Sep | Oct | Nov | Dec | Jan | Feb | Mar | Apr | May | Jun | Annual Total |
|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| 2011 | 865.6913 | 527.6107 | 566.5134 | 663.1503 | 347.269 | 485.6217 | 380.4839 | 375.3992 | 113.0974 | 371.6624 | 498.06 | 861.1939 | 6055.753 |
| 2012 | 682.0511 | 421.4805 | 446.6444 | 504.7129 | 244.1462 | 340.1259 | 300.053 | 294.2977 | 88.4854 | 290.8707 | 391.582 | 677.1747 | 4681.6243 |
| 2013 | 549.7987 | 331.7523 | 348.0947 | 386.6747 | 181.5982 | 270.4208 | 241.4825 | 239.2594 | 72.1848 | 237.1639 | 316.7908 | 547.7091 | 3722.9299 |
| 2014 | 512.9528 | 324.3205 | 357.6385 | 439.9052 | 249.8547 | 317.6532 | 226.0187 | 219.4749 | 65.7618 | 216.2862 | 293.4551 | 507.5974 | 3730.9191 |
| 2015 | 475.341 | 282.5933 | 295.9449 | 328.7137 | 155.3044 | 238.8956 | 208.5735 | 207.9291 | 62.8622 | 206.47 | 274.4905 | 474.508 | 3211.6263 |
| 2016 | 665.0774 | 393.5352 | 408.6738 | 445.0444 | 201.0191 | 319.1451 | 291.737 | 291.3965 | 88.1532 | 289.5098 | 384.32 | 664.3393 | 4441.9507 |
| 2017 | 670.3907 | 413.2341 | 441.0653 | 507.4711 | 255.5108 | 353.3879 | 294.8726 | 289.53 | 87.0841 | 286.2484 | 385.0355 | 665.8372 | 4649.6679 |
| 2018 | 640.1975 | 383.8116 | 401.0828 | 441.9137 | 204.1451 | 310.8314 | 281.0664 | 279.2292 | 84.3201 | 276.9965 | 369.232 | 638.3369 | 4311.1631 |
| 2019 | 482.1982 | 289.0877 | 302.0964 | 332.8504 | 153.7625 | 234.1189 | 211.6999 | 210.3161 | 63.5101 | 208.6344 | 278.1063 | 480.7968 | 3247.1776 |
| 2020 | 555.0751 | 332.7789 | 347.7537 | 383.1557 | 177.0014 | 269.5024 | 243.6951 | 242.1022 | 73.1086 | 240.1663 | 320.1379 | 553.4619 | 3737.9392 |


### Snowy

Text source ranges: title `Hydro Scheme Inflows!B49:B49`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_text_03_title = read_source_range("Hydro Scheme Inflows", "B49:B49");
````

```@raw html
</details>
```

### Hydroelectric Storage Inflows (GWh) — Tasmania

Table set ranges: title `Hydro Scheme Inflows!B67:B67`; notes `Hydro Scheme Inflows!B2:B2`, `Hydro Scheme Inflows!B68:B68`; table `Hydro Scheme Inflows!B69:O82`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_tasmania = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Tasmania";
    title_range = "B67:B67",
    note_ranges = ["B2:B2", "B68:B68"],
    table_range = "B69:O82",
)
show_table(hydro_scheme_inflows_tasmania)
````

```@raw html
</details>
```

Hydroelectric Storage Inflows (GWh) — Tasmania: 13 rows × 14 columns [Hydro Scheme Inflows!B69:O82] (showing first 10 of 13 rows)

| Reference Year (FYE) | Jul | Aug | Sep | Oct | Nov | Dec | Jan | Feb | Mar | Apr | May | Jun | Annual Total |
|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| 2011 | 982.1065 | 1510.9521 | 1501.2597 | 882.6177 | 778.4281 | 829.4745 | 489.7261 | 308.0929 | 608.5587 | 549.7578 | 501.0767 | 1427.6891 | 10369.7396 |
| 2012 | 1450.6199 | 1683.9834 | 1036.807 | 657.0437 | 667.7885 | 287.2054 | 128.7897 | 116.9636 | 404.5966 | 573.5908 | 1122.7235 | 1121.3978 | 9251.5098 |
| 2013 | 971.4607 | 1433.5766 | 1373.6918 | 676.867 | 292.5323 | 241.8663 | 72.5811 | 24.5847 | 321.4089 | 425.5436 | 777.0809 | 505.2903 | 7116.4843 |
| 2014 | 1526.377 | 2534.7929 | 1316.2934 | 1673.4488 | 772.0572 | 460.1078 | 314.5188 | 112.8908 | 241.624 | 519.1388 | 927.4249 | 843.928 | 11242.6025 |
| 2015 | 1379.578 | 1103.0548 | 696.0691 | 732.2548 | 447.3389 | 269.2251 | 391.2982 | 61.0887 | 440.5098 | 230.7884 | 1405.987 | 1024.2403 | 8181.433 |
| 2016 | 1064.1069 | 1397.3511 | 668.5228 | 171.547 | 203.5751 | 203.9501 | 150.3885 | 141.8676 | 168.0803 | 335.762 | 2049.807 | 2052.6787 | 8607.637 |
| 2017 | 2200.9302 | 1443.3691 | 943.4581 | 1975.9386 | 996.381 | 404.0091 | 190.5817 | 199.9556 | 118.5768 | 271.8703 | 712.9215 | 577.7077 | 10035.6998 |
| 2018 | 1164.959 | 1395.2287 | 1636.4845 | 799.0718 | 283.3647 | 423.063 | 84.6822 | 206.7749 | 531.5248 | 607.4845 | 965.124 | 1075.2177 | 9172.9797 |
| 2019 | 2031.9243 | 1754.9172 | 981.7392 | 315.4639 | 506.8569 | 387.0934 | -11.4768 | 205.9508 | 241.2012 | 616.4933 | 944.1092 | 1106.9226 | 9081.1951 |
| 2020 | 2287.6441 | 1316.0493 | 853.3929 | 396.2097 | 854.4045 | 660.0899 | 180.6144 | 176.603 | 462.1835 | 1124.2055 | 1002.6674 | 910.0462 | 10224.1103 |


### Tasmania

Text source ranges: title `Hydro Scheme Inflows!B84:B84`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_inflows_text_04_title = read_source_range("Hydro Scheme Inflows", "B84:B84");
````

```@raw html
</details>
```

## How ParseISP uses it

`schedule`. Read by `hydro_scheme_inflows`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
