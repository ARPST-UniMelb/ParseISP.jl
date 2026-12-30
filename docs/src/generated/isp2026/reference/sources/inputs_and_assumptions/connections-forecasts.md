```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/connections_forecasts.jl"
```

# 2026 ISP: Connections Forecasts

## What this is

The `Connections Forecasts` worksheet gives the total number of residential electricity connections, and not only the new connections of each year.
The FY2023–24 column is 0 in every row, so the forecast starts in FY2024–25.
AEMO uses the number of connections to forecast the growth of demand, so the demand schedules already include its effect ([Growth, heating, and cooling](../../demand-components.md#Growth,-heating,-and-cooling)).
The `WEM` rows are for Western Australia, which is not in the NEM, and in Accelerated Transition they are based on another scenario, Green Energy Exports (`Connections Forecasts!B11`).


## How it is read

### Consultant forecast mapping

The table is in `Connections Forecasts!B9:E10`, its title is in `B8:E8`, and its notes are in `E9` and `B11:E11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connections_forecasts_consultant_forecast_mapping = parse_table_set(
    "Connections Forecasts",
    "Consultant forecast mapping";
    title_range = "B8:E8",
    note_ranges = ["E9:E9", "B11:E11"],
    table_range = "B9:E10",
)
show_table(connections_forecasts_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 4 columns [Connections Forecasts!B9:E10]

| Mapping field | Slower Growth | Step Change | Accelerated Transition\* |
|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Step Change | Green Energy Industries |


### Residential connections — Slower Growth

The table is in `Connections Forecasts!B16:AH22`, its title is in `B15:AH15`, and its notes are in `B3:B4` and `B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connections_forecasts_residential_connections_slower_growth = parse_table_set(
    "Connections Forecasts",
    "Residential connections — Slower Growth";
    title_range = "B15:AH15",
    note_ranges = ["B3:B4", "B6:B6"],
    table_range = "B16:AH22",
)
show_table(connections_forecasts_residential_connections_slower_growth)
````

```@raw html
</details>
```

Residential connections — Slower Growth: 6 rows × 33 columns [Connections Forecasts!B16:AH22]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0 | 3645599 | 3678961 | 3714831 | 3756672 | 3805187 | 3856135 | 3906035 | 3955657 | 4007501 | 4060503 | 4113266 | 4166088 | 4218903 | 4271537 | 4323738 | 4375622 | 4427839 | 4479922 | 4531925 | 4583745 | 4635547 | 4687171 | 4738578 | 4789848 | 4840659 | 4891318 | 4941753 | 4991947 | 5041902 | 5091506 | 5140911 |
| QLD | 0 | 2134858 | 2160712 | 2190266 | 2225416 | 2266060 | 2308684 | 2351417 | 2393834 | 2437222 | 2481237 | 2525158 | 2569087 | 2613076 | 2656819 | 2700269 | 2743720 | 2787371 | 2831232 | 2875590 | 2920265 | 2965432 | 3010806 | 3056210 | 3101737 | 3147290 | 3192836 | 3238380 | 3283891 | 3329380 | 3374875 | 3420279 |
| SA | 0 | 830555 | 838682 | 847329 | 856865 | 866893 | 876231 | 884245 | 891228 | 897684 | 904191 | 910562 | 916811 | 922944 | 928934 | 934722 | 940345 | 945878 | 951352 | 956717 | 962048 | 967339 | 972556 | 977714 | 982756 | 987696 | 992574 | 997375 | 1002106 | 1006760 | 1011331 | 1015842 |
| TAS | 0 | 267659 | 270297 | 272608 | 274652 | 276518 | 278290 | 279851 | 281315 | 282777 | 284168 | 285497 | 286749 | 287944 | 289060 | 290130 | 291170 | 292182 | 293168 | 294117 | 295021 | 295931 | 296827 | 297695 | 298543 | 299361 | 300169 | 300972 | 301781 | 302569 | 303343 | 304101 |
| VIC | 0 | 2872300 | 2916606 | 2963872 | 3015943 | 3072059 | 3127407 | 3179467 | 3230451 | 3283252 | 3337424 | 3391763 | 3446643 | 3501860 | 3557239 | 3612677 | 3668200 | 3724370 | 3781072 | 3838177 | 3896156 | 3954455 | 4013011 | 4071722 | 4130335 | 4189073 | 4247740 | 4306305 | 4364808 | 4423252 | 4481676 | 4540077 |
| WEM | 0 | 1096353 | 1109758 | 1123124 | 1136339 | 1148678 | 1159582 | 1169644 | 1179606 | 1190149 | 1201354 | 1212851 | 1224704 | 1236888 | 1249111 | 1261382 | 1273699 | 1286111 | 1298605 | 1311073 | 1323564 | 1336079 | 1348565 | 1360996 | 1373241 | 1385370 | 1397502 | 1409628 | 1421763 | 1433897 | 1446057 | 1458234 |


### Residential connections — Step Change

The table is in `Connections Forecasts!B25:AH31`, its title is in `B24:AH24`, and its notes are in `B3:B4` and `B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connections_forecasts_residential_connections_step_change = parse_table_set(
    "Connections Forecasts",
    "Residential connections — Step Change";
    title_range = "B24:AH24",
    note_ranges = ["B3:B4", "B6:B6"],
    table_range = "B25:AH31",
)
show_table(connections_forecasts_residential_connections_step_change)
````

```@raw html
</details>
```

Residential connections — Step Change: 6 rows × 33 columns [Connections Forecasts!B25:AH31]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0 | 3646095 | 3681921 | 3723513 | 3775109 | 3836308 | 3900272 | 3963200 | 4025722 | 4090209 | 4155713 | 4220971 | 4286322 | 4351799 | 4417414 | 4483088 | 4549339 | 4616552 | 4684328 | 4752484 | 4820691 | 4888872 | 4957074 | 5025279 | 5093633 | 5161948 | 5230322 | 5298838 | 5367500 | 5436332 | 5505229 | 5574252 |
| QLD | 0 | 2135099 | 2162432 | 2195414 | 2236530 | 2285042 | 2335041 | 2384466 | 2433697 | 2484089 | 2535053 | 2585793 | 2636449 | 2687170 | 2737793 | 2788398 | 2839569 | 2891337 | 2943481 | 2996048 | 3048656 | 3101461 | 3154300 | 3207117 | 3260020 | 3312917 | 3365791 | 3418670 | 3471538 | 3524397 | 3577278 | 3630133 |
| SA | 0 | 830701 | 839402 | 849185 | 860486 | 872732 | 884314 | 894536 | 903606 | 912013 | 920476 | 928849 | 937151 | 945420 | 953657 | 961855 | 970098 | 978402 | 986744 | 995030 | 1003294 | 1011531 | 1019730 | 1027921 | 1036062 | 1044179 | 1052296 | 1060412 | 1068538 | 1076666 | 1084791 | 1092932 |
| TAS | 0 | 267688 | 270434 | 272932 | 275271 | 277497 | 279634 | 281546 | 283334 | 285110 | 286816 | 288461 | 290037 | 291572 | 293046 | 294476 | 295902 | 297302 | 298685 | 300028 | 301325 | 302610 | 303871 | 305112 | 306340 | 307559 | 308780 | 310011 | 311257 | 312497 | 313741 | 314984 |
| VIC | 0 | 2872756 | 2919353 | 2971412 | 3031596 | 3098576 | 3165630 | 3230108 | 3293966 | 3359664 | 3426553 | 3493449 | 3560804 | 3628556 | 3696731 | 3765488 | 3835254 | 3906327 | 3978272 | 4050656 | 4123657 | 4196829 | 4270213 | 4343793 | 4417381 | 4491228 | 4565165 | 4639194 | 4713339 | 4787617 | 4862065 | 4936652 |
| WEM | 0 | 1096527 | 1110945 | 1126793 | 1144552 | 1163224 | 1180858 | 1197396 | 1213498 | 1229996 | 1247043 | 1264285 | 1281822 | 1299701 | 1317727 | 1335939 | 1354477 | 1373364 | 1392514 | 1411717 | 1430936 | 1450184 | 1469447 | 1488730 | 1507952 | 1527109 | 1546262 | 1565412 | 1584571 | 1603732 | 1622909 | 1642104 |


### Residential connections — Accelerated Transition

The table is in `Connections Forecasts!B34:AH40`, its title is in `B33:AH33`, and its notes are in `B3:B4`, `B6`, and `B11:E11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connections_forecasts_residential_connections_accelerated_transition = parse_table_set(
    "Connections Forecasts",
    "Residential connections — Accelerated Transition";
    title_range = "B33:AH33",
    note_ranges = ["B3:B4", "B6:B6", "B11:E11"],
    table_range = "B34:AH40",
)
show_table(connections_forecasts_residential_connections_accelerated_transition)
````

```@raw html
</details>
```

Residential connections — Accelerated Transition: 6 rows × 33 columns [Connections Forecasts!B34:AH40]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0 | 3646432 | 3682850 | 3725403 | 3778481 | 3841766 | 3908090 | 3973512 | 4038778 | 4106561 | 4175954 | 4245660 | 4316063 | 4387143 | 4458673 | 4530307 | 4602124 | 4674703 | 4747958 | 4821980 | 4896725 | 4971987 | 5047739 | 5123911 | 5200604 | 5277620 | 5355029 | 5432872 | 5511154 | 5589906 | 5669052 | 5748656 |
| QLD | 0 | 2135232 | 2162736 | 2196101 | 2237875 | 2287305 | 2338297 | 2388706 | 2438917 | 2490475 | 2542970 | 2595609 | 2648566 | 2701942 | 2755394 | 2808800 | 2862411 | 2916426 | 2970868 | 3026017 | 3081670 | 3137993 | 3194733 | 3251751 | 3309146 | 3366815 | 3424720 | 3482878 | 3541259 | 3599876 | 3658752 | 3717795 |
| SA | 0 | 830812 | 839710 | 849776 | 861482 | 874279 | 886504 | 897452 | 907396 | 916876 | 926479 | 936034 | 945580 | 955140 | 964677 | 974145 | 983580 | 993029 | 1002514 | 1011973 | 1021466 | 1030983 | 1040495 | 1050027 | 1059529 | 1069023 | 1078541 | 1088075 | 1097632 | 1107204 | 1116785 | 1126399 |
| TAS | 0 | 267710 | 270488 | 273036 | 275459 | 277806 | 280083 | 282146 | 284105 | 286076 | 287994 | 289862 | 291673 | 293454 | 295180 | 296861 | 298527 | 300172 | 301801 | 303404 | 304972 | 306555 | 308119 | 309681 | 311240 | 312800 | 314378 | 315975 | 317601 | 319236 | 320882 | 322538 |
| VIC | 0 | 2873026 | 2920084 | 2973007 | 3034540 | 3103360 | 3172403 | 3238874 | 3304850 | 3373099 | 3443099 | 3513656 | 3585266 | 3657809 | 3731061 | 3804875 | 3879214 | 3954619 | 4030991 | 4108204 | 4186701 | 4265910 | 4345793 | 4426292 | 4507169 | 4588632 | 4670470 | 4752663 | 4835256 | 4918256 | 5001709 | 5085616 |
| WEM | 0 | 1096636 | 1111236 | 1127442 | 1145854 | 1165525 | 1184334 | 1202038 | 1219348 | 1237169 | 1255686 | 1274554 | 1293877 | 1313687 | 1333713 | 1353912 | 1374314 | 1395012 | 1416015 | 1437202 | 1458588 | 1480160 | 1501870 | 1523723 | 1545607 | 1567529 | 1589523 | 1611594 | 1633754 | 1655992 | 1678331 | 1700764 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
