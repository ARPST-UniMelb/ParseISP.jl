```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/flow_path_costs_forecast.jl"
```

# 2024 ISP: Flow Path costs forecast

## What this is

`Flow Path costs forecast`.


## How it is read

### Flow path augmentation cost forecasts (real 2023 dollars)

Text source ranges: title `Flow Path costs forecast!B2:J2`; notes `Flow Path costs forecast!B3:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_text_01_title =
    read_source_range("Flow Path costs forecast", "B2:J2");
flow_path_costs_forecast_text_01_notes =
    [read_source_range("Flow Path costs forecast", cell_range) for cell_range in ["B3:B5"]];
````

```@raw html
</details>
```

### Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B8:B8`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B9:AJ11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_cq_nq = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)";
    title_range = "B8:B8",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B9:AJ11",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cq_nq)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars): 2 rows × 35 columns [Flow Path costs forecast!B9:AJ11]

| Flow Path | Option | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CQ-NQ | CQ-NQ Option 1 | 1239107366.22 | 1241358548.8432 | 1259875321.5268 | 1278619518.4222 | 1293512905.8743 | 1302016527.415 | 1311918501.2629 | 1320664833.7496 | 1328492601.0592 | 1333127398.4964 | 1335091179.4665 | 1337090993.1149 | 1339126839.4417 | 1341198718.4468 | 1343297621.9607 | 1345441566.3226 | 1347621543.3628 | 1349837553.0813 | 1352089595.4782 | 1354314613.3664 | 1356548639.4241 | 1358782665.4818 | 1361007683.3699 | 1363241709.4277 | 1365475735.4854 | 1367709761.5431 | 1369943787.6008 | 1372177813.6586 | 1374411839.7163 | 1376645865.774 | 1378879891.8317 | 1381113917.8894 | 1383347943.9472 |
| missing | CQ-NQ Option 2 | 4184372728.92 | 4201489765.021 | 4257901259.9109 | 4319984498.1611 | 4366305081.8534 | 4393905482.4737 | 4425457728.0795 | 4453743255.4845 | 4479494147.6505 | 4490919735.3323 | 4495826795.0246 | 4500823892.5094 | 4505911027.7868 | 4511088200.8567 | 4516332902.2709 | 4521690150.9258 | 4527137437.3732 | 4532674761.6132 | 4538302123.6457 | 4543861957.3337 | 4549444300.4699 | 4555026643.6061 | 4560586477.2942 | 4566168820.4304 | 4571751163.5666 | 4577333506.7028 | 4582915849.839 | 4588498192.9752 | 4594080536.1114 | 4599662879.2476 | 4605245222.3838 | 4610827565.52 | 4616409908.6562 |


### Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B13:B13`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B14:AJ15`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_cq_gg = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)";
    title_range = "B13:B13",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B14:AJ15",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cq_gg)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars): 1 rows × 3 columns [Flow Path costs forecast!B14:AJ15]

| Flow path | Option Name | 2021-22 |
|:--|:--|:--|
| CQ-GG | CQ-GG Option 1 | Preparatory Activites- See note |


### Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B17:B17`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B18:AJ23`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_sq_cq = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)";
    title_range = "B17:B17",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B18:AJ23",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_sq_cq)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars): 5 rows × 35 columns [Flow Path costs forecast!B18:AJ23]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SQ-CQ | SQ-CQ Option 1 | 819110031.49 | 821517020.16 | 833816930.59 | 846920987.02 | 857326971.33 | 862999265.06 | 869542788.87 | 875425592.05 | 880798646.93 | 882285636.64 | 883800134.01 | 885342420.33 | 886912495.59 | 888510359.79 | 890129065.7 | 891782507.79 | 893463738.82 | 895172758.79 | 896909567.71 | 898625534.91 | 900348449.36 | 902071363.8 | 903787331.01 | 905510245.46 | 907233159.9 | 908956074.34 | 910678988.79 | 912401903.23 | 914124817.68 | 915847732.12 | 917570646.56 | 919293561.01 | 921016475.45 |
| missing | SQ-CQ Option 2 | 77274371.17 | 77448985.4071 | 79266602.937 | 80714734.148 | 81339595.6975 | 81576812.1356 | 81977875.1499 | 82407922.9401 | 82855819.6677 | 82872130.9011 | 82878726.5254 | 82885443.1703 | 82892280.8358 | 82899239.5219 | 82906288.9736 | 82913489.701 | 82920811.449 | 82928254.2177 | 82935818.0069 | 82943291.0308 | 82950794.3097 | 82958297.5887 | 82965770.6125 | 82973273.8915 | 82980777.1705 | 82988280.4495 | 82995783.7284 | 83003287.0074 | 83010790.2864 | 83018293.5653 | 83025796.8443 | 83033300.1233 | 83040803.4023 |
| missing | SQ-CQ Option 3 | Non-Network Augmentation | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | CQ-SQ Option 4 | 1852638866.62 | 1873845311.2944 | 1912297233.7646 | 1946888065.3554 | 1969375333.3089 | 1979785874.0988 | 1990223700.5165 | 2001181986.6978 | 2013009565.5867 | 2017298095.2522 | 2019792290.1995 | 2022332250.1917 | 2024917975.2288 | 2027549465.3108 | 2030215279.1765 | 2032938299.3483 | 2035707084.565 | 2038521634.8266 | 2041381950.1331 | 2044207941.6559 | 2047045374.44 | 2049882807.2241 | 2052708798.7469 | 2055546231.531 | 2058383664.315 | 2061221097.0991 | 2064058529.8831 | 2066895962.6672 | 2069733395.4513 | 2072570828.2353 | 2075408261.0194 | 2078245693.8035 | 2081083126.5875 |
| missing | CQ-SQ Option 5 | 3286871982.09 | 3300251876.3053 | 3349692819.27 | 3402908138.015 | 3440069815.0958 | 3459850106.6176 | 3483286517.563 | 3505094499.0013 | 3525713286.6638 | 3534393696.7699 | 3538724966.718 | 3543135709.5093 | 3547625925.1436 | 3552195613.621 | 3556824906.7307 | 3561553540.8943 | 3566361647.9009 | 3571249227.7507 | 3576216280.4435 | 3581123728.504 | 3586051044.7753 | 3590978361.0466 | 3595885809.1071 | 3600813125.3784 | 3605740441.6497 | 3610667757.921 | 3615595074.1922 | 3620522390.4635 | 3625449706.7348 | 3630377023.0061 | 3635304339.2774 | 3640231655.5487 | 3645158971.82 |


### Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B25:B25`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B26:AJ31`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_nnsw_sq = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)";
    title_range = "B25:B25",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B26:AJ31",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_nnsw_sq)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars): 5 rows × 35 columns [Flow Path costs forecast!B26:AJ31]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NNSW-SQ | NNSW–SQ Option 1 | Preparatory Activites- See note | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | NNSW–SQ Option 2 | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | NNSW–SQ Option 3 | Non-Network Augmentation | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | NNSW–SQ Option 4 | 4278938560.29 | 4332575636.9924 | 4418406436.2934 | 4503298550.6955 | 4559966617.3236 | 4587424546.6062 | 4614341908.6381 | 4641754630.0655 | 4670887344.8373 | 4692600124.7925 | 4699052074.8835 | 4705622409.3798 | 4712311128.2815 | 4719118231.5885 | 4726014123.1995 | 4733057995.3172 | 4740220251.8402 | 4747500892.7686 | 4754899918.1023 | 4762210155.132 | 4769549988.2631 | 4776889821.3941 | 4784200058.4238 | 4791539891.5549 | 4798879724.6859 | 4806219557.817 | 4813559390.948 | 4820899224.079 | 4828239057.2101 | 4835578890.3411 | 4842918723.4722 | 4850258556.6032 | 4857598389.7342 |
| missing | NNSW–SQ Option 5 | Preparatory Activites- See note | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |


### Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B33:B33`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B34:AJ39`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_cnsw_nnsw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars)";
    title_range = "B33:B33",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B34:AJ39",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cnsw_nnsw)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars): 5 rows × 35 columns [Flow Path costs forecast!B34:AJ39]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW-NNSW | CNSW-NNSW Option 1 | 1834410577.13 | 1839984585.4914 | 1870490675.9238 | 1901016121.539 | 1920883577.9873 | 1930908055.5878 | 1943401003.8002 | 1955223742.3465 | 1966540533.8133 | 1977435998.7638 | 1979577429.9072 | 1981758153.3652 | 1983978169.1378 | 1986237477.2249 | 1988526254.5479 | 1990864147.2641 | 1993241332.2949 | 1995657809.6402 | 1998113579.3001 | 2000539879.724 | 2002976003.2266 | 2005412126.7292 | 2007838427.1532 | 2010274550.6558 | 2012710674.1584 | 2015146797.661 | 2017582921.1636 | 2020019044.6662 | 2022455168.1688 | 2024891291.6715 | 2027327415.1741 | 2029763538.6767 | 2032199662.1793 |
| missing | CNSW-NNSW Option 2 | 1492549482.75 | 1498368669.1638 | 1522299684.6068 | 1547240613.4524 | 1564450054.237 | 1573439757.1332 | 1584194116.2321 | 1594242888.5867 | 1603759294.4082 | 1614609348.3586 | 1616684033.8506 | 1618796786.9663 | 1620947607.7058 | 1623136496.0689 | 1625353935.1498 | 1627618958.7604 | 1629922049.9947 | 1632263208.8526 | 1634642435.3343 | 1636993111.0982 | 1639353303.7681 | 1641713496.4379 | 1644064172.2018 | 1646424364.8716 | 1648784557.5415 | 1651144750.2113 | 1653504942.8811 | 1655865135.5509 | 1658225328.2208 | 1660585520.8906 | 1662945713.5604 | 1665305906.2303 | 1667666098.9001 |
| missing | CNSW-NNSW Option 3 | 2451577025.7 | 2463020830.0123 | 2502997770.0901 | 2545275893.4835 | 2575674869.1369 | 2591488625.8034 | 2609967764.2152 | 2627209212.8181 | 2643522207.6387 | 2666347675.2928 | 2670535825.2448 | 2674800821.9849 | 2679142665.5131 | 2683561355.8295 | 2688037681.2369 | 2692610065.1294 | 2697259295.81 | 2701985373.2788 | 2706788297.5357 | 2711533586.7015 | 2716298087.5643 | 2721062588.4271 | 2725807877.5929 | 2730572378.4557 | 2735336879.3185 | 2740101380.1813 | 2744865881.0441 | 2749630381.9069 | 2754394882.7697 | 2759159383.6326 | 2763923884.4954 | 2768688385.3582 | 2773452886.221 |
| missing | CNSW-NNSW Option 4 | 2544205834.44 | 2570694957.3285 | 2622183967.2558 | 2666780915.3469 | 2694522775.777 | 2707824210.6601 | 2721435908.9473 | 2735654907.3803 | 2750909197.5317 | 2762078944.5797 | 2764401889.2217 | 2766767456.7011 | 2769175647.018 | 2771626460.1723 | 2774109240.4548 | 2776645299.2841 | 2779223980.9509 | 2781845285.4551 | 2784509212.7968 | 2787141173.0104 | 2789783788.9333 | 2792426404.8563 | 2795058365.0699 | 2797700980.9928 | 2800343596.9158 | 2802986212.8388 | 2805628828.7617 | 2808271444.6847 | 2810914060.6076 | 2813556676.5306 | 2816199292.4536 | 2818841908.3765 | 2821484524.2995 |
| missing | CNSW-NNSW Option 5 | 2795731374.64 | 2824605711.5108 | 2880109217.9138 | 2929211740.0852 | 2960356667.7182 | 2975470163.7746 | 2990930764.3006 | 3006892333.8964 | 3023860923.2896 | 3038206140.8204 | 3040979041.9005 | 3043802821.8996 | 3046677480.8175 | 3049603018.6544 | 3052566715.6804 | 3055594011.3551 | 3058672185.9486 | 3061801239.4611 | 3064981171.8925 | 3068122945.1347 | 3071277438.1066 | 3074431931.0785 | 3077573704.3207 | 3080728197.2926 | 3083882690.2645 | 3087037183.2364 | 3090191676.2083 | 3093346169.1802 | 3096500662.1521 | 3099655155.1241 | 3102809648.096 | 3105964141.0679 | 3109118634.0398 |


### Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B41:B41`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B42:AJ51`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_cnsw_snw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)";
    title_range = "B41:B41",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B42:AJ51",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cnsw_snw)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars): 9 rows × 35 columns [Flow Path costs forecast!B42:AJ51]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW-SNW | CNSW-SNW Option 1 | 925706435.11 | 931364540.8645 | 946768924.2116 | 964526435.3988 | 978038377.6503 | 984436008.773 | 991788027.5855 | 998814424.6394 | 1005617747.3757 | 1012866032.604 | 1015283256.071 | 1017744832.2621 | 1020250761.1775 | 1022801042.8169 | 1025384588.9995 | 1028023576.0874 | 1030706915.8993 | 1033434608.4355 | 1036206653.6958 | 1038945434.413 | 1041695303.3112 | 1044445172.2094 | 1047183952.9266 | 1049933821.8248 | 1052683690.723 | 1055433559.6213 | 1058183428.5195 | 1060933297.4177 | 1063683166.3159 | 1066433035.2141 | 1069182904.1124 | 1071932773.0106 | 1074682641.9088 |
| missing | CNSW-SNW Option 2 | Preparatory Activites- See note | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | CNSW-SNW Option 2b | 552915990.13 | 556927706.0784 | 567020401.1455 | 579412380.434 | 590485651.2496 | 595473724.5624 | 600937923.5443 | 606097290.2313 | 611033885.9796 | 620074971.9348 | 622701354.5053 | 625375927.5816 | 628098691.1639 | 630869645.252 | 633676742.2195 | 636544077.3194 | 639459602.9251 | 642423319.0368 | 645435225.6543 | 648410989.3924 | 651398800.757 | 654386612.1216 | 657362375.8597 | 660350187.2242 | 663337998.5888 | 666325809.9534 | 669313621.318 | 672301432.6825 | 675289244.0471 | 678277055.4117 | 681264866.7763 | 684252678.1409 | 687240489.5054 |
| missing | CNSW-SNW Option 3 | 2039055401.68 | 2052316307.6177 | 2087946579.4269 | 2128174216.8465 | 2158400720.6009 | 2172546637.8205 | 2188864792.4954 | 2204571191.1475 | 2219843574.1106 | 2236795963.578 | 2242343540.2399 | 2247992907.2993 | 2253744064.7561 | 2259597012.6103 | 2265526303.2627 | 2271582831.9119 | 2277741150.9586 | 2284001260.4027 | 2290363160.2443 | 2296648717.2878 | 2302959721.9307 | 2309270726.5736 | 2315556283.6171 | 2321867288.2599 | 2328178292.9028 | 2334489297.5457 | 2340800302.1885 | 2347111306.8314 | 2353422311.4743 | 2359733316.1171 | 2366044320.76 | 2372355325.4029 | 2378666330.0457 |
| missing | CNSW-SNW Option 4 | 2470340313.03 | 2488985096.58 | 2532322682.6794 | 2583182159.4332 | 2623553883.4714 | 2642408283.4201 | 2663473008.258 | 2683650412.1815 | 2703237930.3154 | 2729012480.9162 | 2737101240.288 | 2745338417.263 | 2753724011.8411 | 2762258024.0223 | 2770903349.4059 | 2779734196.7935 | 2788713461.7842 | 2797841144.378 | 2807117244.575 | 2816282031.5696 | 2825483922.9651 | 2834685814.3605 | 2843850601.3551 | 2853052492.7506 | 2862254384.146 | 2871456275.5414 | 2880658166.9368 | 2889860058.3323 | 2899061949.7277 | 2908263841.1231 | 2917465732.5186 | 2926667623.914 | 2935869515.3094 |
| missing | H-Newcastle (This is not an alternative option to supply SNW) | 1663298988.73 | 1672479189.447 | 1700991413.6333 | 1733805466.6957 | 1759029917.3541 | 1770493012.9608 | 1783822438.1464 | 1796628323.8668 | 1809085148.5782 | 1823821583.9245 | 1828687162.982 | 1833642018.7195 | 1838686151.1369 | 1843819560.2342 | 1849019926.8416 | 1854331889.2988 | 1859733128.436 | 1865223644.2532 | 1870803436.7503 | 1876316271.7375 | 1881851425.8947 | 1887386580.0518 | 1892899415.039 | 1898434569.1961 | 1903969723.3533 | 1909504877.5105 | 1915040031.6676 | 1920575185.8248 | 1926110339.9819 | 1931645494.1391 | 1937180648.2962 | 1942715802.4534 | 1948250956.6105 |
| missing | H-Dapto (This is not an alternative option to supply SNW) | 1419595460.39 | 1423876905.0336 | 1444318279.0159 | 1464859345.2531 | 1477106893.3942 | 1484146952.0608 | 1492892748.9035 | 1501032167.6417 | 1508748636.9055 | 1515734518.842 | 1516095719.3288 | 1516463547.3474 | 1516838002.8979 | 1517219085.9803 | 1517605139.7116 | 1517999477.8577 | 1518400443.5357 | 1518808036.7455 | 1519222257.4872 | 1519631507.58 | 1520042414.5558 | 1520453321.5316 | 1520862571.6244 | 1521273478.6002 | 1521684385.576 | 1522095292.5517 | 1522506199.5275 | 1522917106.5033 | 1523328013.4791 | 1523738920.4548 | 1524149827.4306 | 1524560734.4064 | 1524971641.3822 |
| missing | CNSW-SNW Option 6a | 1832882856.49 | 1844970117.5375 | 1877018040.5512 | 1914424933.6747 | 1944076914.3214 | 1957619320.1127 | 1972959607.9342 | 1987674133.8199 | 2001990966.6739 | 2020790690.7918 | 2026777644.7177 | 2032874451.0092 | 2039081109.6664 | 2045397620.6891 | 2051796520.9861 | 2058332736.7401 | 2064978804.8597 | 2071734725.3449 | 2078600498.1957 | 2085383881.7724 | 2092194728.4404 | 2099005575.1084 | 2105788958.685 | 2112599805.353 | 2119410652.021 | 2126221498.6891 | 2133032345.3571 | 2139843192.0251 | 2146654038.6931 | 2153464885.3611 | 2160275732.0292 | 2167086578.6972 | 2173897425.3652 |
| missing | CNSW-SNW Option 6b | 1410776271.14 | 1420984546.1967 | 1446514378.5297 | 1474659658.8976 | 1495226896.2343 | 1504895682.2741 | 1515983605.1787 | 1526731809.8295 | 1537266021.1016 | 1548271515.5895 | 1551846403.3194 | 1555486885.3196 | 1559192961.59 | 1562964632.1307 | 1566785498.3742 | 1570688357.4554 | 1574656810.807 | 1578690858.4288 | 1582790500.3208 | 1586840946.5102 | 1590907791.2672 | 1594974636.0241 | 1599025082.2135 | 1603091926.9704 | 1607158771.7274 | 1611225616.4843 | 1615292461.2413 | 1619359305.9982 | 1623426150.7551 | 1627492995.5121 | 1631559840.269 | 1635626685.026 | 1639693529.7829 |


### Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B53:B53`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B54:AJ58`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_snsw_cnsw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars)";
    title_range = "B53:B53",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B54:AJ58",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_snsw_cnsw)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars): 4 rows × 35 columns [Flow Path costs forecast!B54:AJ58]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SNSW-CNSW | SNSW-CNSW Option 1 (HumeLink) | Actionable ISP Project - See note below | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | SNSW-CNSW Option 2 | 2450117931.33 | 2477575046.4418 | 2527144244.2174 | 2570707259.5764 | 2597701736.7797 | 2610597739.7471 | 2623583232.8268 | 2637273972.8359 | 2652098010.0266 | 2662080621.9756 | 2664345337.2924 | 2666651607.0187 | 2668999431.1545 | 2671388809.6997 | 2673809354.0521 | 2676281841.4163 | 2678795883.19 | 2681351479.3731 | 2683948629.9658 | 2686514614.7513 | 2689090988.1392 | 2691667361.5271 | 2694233346.3127 | 2696809719.7006 | 2699386093.0885 | 2701962466.4764 | 2704538839.8643 | 2707115213.2522 | 2709691586.6402 | 2712267960.0281 | 2714844333.416 | 2717420706.8039 | 2719997080.1918 |
| missing | SNSW-CNSW Option 3 | 3013855444.3 | 3031187074.9681 | 3076025895.4739 | 3127932407.9652 | 3167568719.3084 | 3188427140.8853 | 3212037650.4618 | 3233959094.9216 | 3254634288.8398 | 3281763297.2156 | 3287864167.1664 | 3294076979.6852 | 3300401734.7719 | 3306838432.4265 | 3313359087.007 | 3320019669.7974 | 3326792195.1557 | 3333676663.0819 | 3340673073.576 | 3347585527.1442 | 3354525966.3543 | 3361466405.5645 | 3368378859.1327 | 3375319298.3428 | 3382259737.553 | 3389200176.7631 | 3396140615.9733 | 3403081055.1834 | 3410021494.3936 | 3416961933.6038 | 3423902372.8139 | 3430842812.0241 | 3437783251.2342 |
| missing | SNSW-CNSW Option 4 | 2369893492.41 | 2383644371.4131 | 2420652091.3886 | 2463812802.3332 | 2498556401.1515 | 2516141760.966 | 2535860969.1251 | 2554168019.1921 | 2571433728.286 | 2600611810.1156 | 2606859423.4121 | 2613221671.8149 | 2619698555.3241 | 2626290073.9396 | 2632967568.8849 | 2639788357.7132 | 2646723781.6478 | 2653773840.6888 | 2660938534.8361 | 2668017252.6537 | 2675124629.2478 | 2682232005.842 | 2689310723.6596 | 2696418100.2537 | 2703525476.8479 | 2710632853.442 | 2717740230.0362 | 2724847606.6303 | 2731954983.2245 | 2739062359.8186 | 2746169736.4128 | 2753277113.0069 | 2760384489.6011 |


### Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B60:B60`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B61:AJ62`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_vic_snsw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars)";
    title_range = "B60:B60",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B61:AJ62",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_vic_snsw)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars): 1 rows × 3 columns [Flow Path costs forecast!B61:AJ62]

| Flow path | Option Name | 2021-22 |
|:--|:--|:--|
| VIC-SNSW | VIC-SNSW Option 1 - VNI West (Kerang) | Actionable ISP Project - See note below |


### Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B64:B64`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B65:AJ67`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_tas_vic = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars)";
    title_range = "B64:B64",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B65:AJ67",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_tas_vic)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars): 2 rows × 3 columns [Flow Path costs forecast!B65:AJ67]

| Flow path | Option Name | 2021-22 |
|:--|:--|:--|
| TAS-VIC | TAS-VIC Option 1 (Marinus Link stage 1) | Actionable ISP Project - See note below |
| missing | TAS-VIC Option 2 (Marinus Link stage 2) | missing |


### Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B69:B69`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B70:AJ72`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_vic_sesa = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars)";
    title_range = "B69:B69",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B70:AJ72",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_vic_sesa)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars): 2 rows × 35 columns [Flow Path costs forecast!B70:AJ72]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| VIC-SESA | VIC-SESA Option 1 | 892159575.75 | 894733267.0364 | 909733866.6606 | 925500161.3645 | 937884944.8111 | 944039376.8543 | 951275839.7923 | 957935143.9975 | 964148755.0813 | 968582019.5867 | 970681645.2005 | 972819796.055 | 974996472.1501 | 977211673.4858 | 979455768.752 | 981748020.569 | 984078797.6266 | 986448099.9248 | 988855927.4636 | 991234861.0719 | 993623425.9905 | 996011990.909 | 998390924.5173 | 1000779489.4359 | 1003168054.3544 | 1005556619.2729 | 1007945184.1914 | 1010333749.1099 | 1012722314.0285 | 1015110878.947 | 1017499443.8655 | 1019888008.784 | 1022276573.7025 |
| missing | VIC-SESA Option 2 | 1362860559.09 | 1369071037.5159 | 1389832987.0404 | 1412766264.9812 | 1429903851.4189 | 1438957919.4954 | 1449421670.4925 | 1459089726.1023 | 1468161213.3407 | 1473212390.6682 | 1475661210.3667 | 1478154962.5367 | 1480693647.1783 | 1483277264.2913 | 1485894580.7581 | 1488568062.8142 | 1491286477.3419 | 1494049824.3411 | 1496858103.8118 | 1499632683.9289 | 1502418497.1639 | 1505204310.3988 | 1507978890.5159 | 1510764703.7509 | 1513550516.9859 | 1516336330.2208 | 1519122143.4558 | 1521907956.6908 | 1524693769.9258 | 1527479583.1607 | 1530265396.3957 | 1533051209.6307 | 1535837022.8656 |


### Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B74:B74`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B75:AJ76`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_sesa_csa = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars)";
    title_range = "B74:B74",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B75:AJ76",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_sesa_csa)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars): 1 rows × 35 columns [Flow Path costs forecast!B75:AJ76]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SESA-CSA | SESA-CSA Option 1 | 1807467832.2 | 1816592456.7582 | 1846020762.1435 | 1880268010.9392 | 1907632793.8116 | 1920694119.99 | 1935675718.6422 | 1949754733.2189 | 1963175580.3898 | 1971438341.6289 | 1976681080.2737 | 1982020015.9579 | 1987455148.6815 | 1992986478.4444 | 1998589955.9868 | 2004313679.8285 | 2010133600.7094 | 2016049718.6298 | 2022062033.5894 | 2028002200.7696 | 2033966417.2096 | 2039930633.6496 | 2045870800.8298 | 2051835017.2698 | 2057799233.7098 | 2063763450.1498 | 2069727666.5898 | 2075691883.0298 | 2081656099.4698 | 2087620315.9098 | 2093584532.3499 | 2099548748.7899 | 2105512965.2299 |


### Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B79:B79`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B80:AJ88`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_preparatory_activities =
    parse_table_set(
        "Flow Path costs forecast",
        "Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars)";
        title_range = "B79:B79",
        note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
        table_range = "B80:AJ88",
    )
show_table(flow_path_costs_forecast_step_change_green_energy_exports_preparatory_activities)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars): 8 rows × 34 columns [Flow Path costs forecast!B80:AJ88]

| Flow path | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| 500kV QNI Connect (NSW works) | 2658844000 | 2668887131.1932 | 2706890589.3579 | 2749766531.5973 | 2781079636.8686 | 2797443191.4624 | 2816684803.1559 | 2834515734.6106 | 2851342532.5933 | 2870734568.8696 | 2874908580.5643 | 2879159179.6295 | 2883486366.0652 | 2887890139.8715 | 2892351354.2057 | 2896908302.753 | 2901541838.6709 | 2906251961.9594 | 2911038672.6184 | 2915767942.7495 | 2920516359.7232 | 2925264776.6969 | 2929994046.828 | 2934742463.8018 | 2939490880.7755 | 2944239297.7492 | 2948987714.7229 | 2953736131.6967 | 2958484548.6704 | 2963232965.6441 | 2967981382.6178 | 2972729799.5916 | 2977478216.5653 |
| 330kV QNI single circuit (NSW works) | 963705000 | 968980305.2394 | 985160067.7897 | 1004040506.9748 | 1020214441.7978 | 1027996246.3497 | 1036631503.7094 | 1044634763.6567 | 1052185509.9742 | 1069676299.9497 | 1072999736.9272 | 1076384154.3996 | 1079829552.3671 | 1083335930.8296 | 1086888044.6633 | 1090516384.1158 | 1094205704.0632 | 1097956004.5057 | 1101767285.4431 | 1105532831.0094 | 1109313621.6993 | 1113094412.3893 | 1116859957.9555 | 1120640748.6455 | 1124421539.3354 | 1128202330.0254 | 1131983120.7154 | 1135763911.4053 | 1139544702.0953 | 1143325492.7853 | 1147106283.4752 | 1150887074.1652 | 1154667864.8552 |
| 330kV QNI double circuit (NSW works) | 1308904000 | 1315802850.7246 | 1337170207.1799 | 1361484767.1993 | 1366942815.3519 | 1376691555.039 | 1387655683.0308 | 1397820655.1281 | 1407402454.5425 | 1423851325.7405 | 1427514099.6771 | 1431244080.4749 | 1435041268.134 | 1438905662.6542 | 1442820462.3204 | 1446819270.5631 | 1450885285.6671 | 1455018507.6322 | 1459218936.4586 | 1463368960.139 | 1467535785.5348 | 1471702610.9305 | 1475852634.611 | 1480019460.0068 | 1484186285.4025 | 1488353110.7983 | 1492519936.194 | 1496686761.5898 | 1500853586.9855 | 1505020412.3813 | 1509187237.7771 | 1513354063.1728 | 1517520888.5686 |
| Sydney Southern Ring | 1550000000 | 1559715790.4465 | 1587469415.5611 | 1617901903.695 | 1640300802.9138 | 1650861409.0546 | 1663127888.1238 | 1674928379.2746 | 1686391732.5409 | 1698580592.0665 | 1702500160.6869 | 1706491647.9977 | 1710555053.9987 | 1714690378.69 | 1718879642.399 | 1723158804.4709 | 1727509885.2331 | 1731932884.6855 | 1736427802.8283 | 1740868781.9533 | 1745327740.7509 | 1749786699.5485 | 1754227678.6735 | 1758686637.4711 | 1763145596.2687 | 1767604555.0663 | 1772063513.8638 | 1776522472.6614 | 1780981431.459 | 1785440390.2566 | 1789899349.0542 | 1794358307.8518 | 1798817266.6494 |
| 500kV QNI Connect (QLD works) | 2600000000 | 2616423540.6527 | 2655090312.8631 | 2702373413.2722 | 2740823554.5893 | 2760450415.6403 | 2782250719.8973 | 2802480552.7665 | 2821564787.6321 | 2833089115.7319 | 2840063647.5608 | 2847166152.4508 | 2854396630.4019 | 2861755081.4141 | 2869209512.2221 | 2876823909.3564 | 2884566279.5518 | 2892436622.8083 | 2900434939.1259 | 2908337275.6477 | 2916271605.4347 | 2924205935.2217 | 2932108271.7435 | 2940042601.5305 | 2947976931.3176 | 2955911261.1046 | 2963845590.8916 | 2971779920.6787 | 2979714250.4657 | 2987648580.2528 | 2995582910.0398 | 3003517239.8268 | 3011451569.6139 |
| 330kV QNI single circuit (QLD works) | 930000000 | 934101741.0348 | 950717237.2284 | 969902118.1873 | 986627189.3598 | 994252779.0329 | 1002889109.0432 | 1010941145.3449 | 1018558694.6621 | 1025680417.6232 | 1029402722.8764 | 1033193327.3087 | 1037052230.9198 | 1040979433.71 | 1044957860.8843 | 1049021662.0324 | 1053153762.3594 | 1057354161.8654 | 1061622860.5503 | 1065840334.851 | 1070074883.9465 | 1074309433.0419 | 1078526907.3426 | 1082761456.4381 | 1086996005.5335 | 1091230554.629 | 1095465103.7244 | 1099699652.8199 | 1103934201.9153 | 1108168751.0108 | 1112403300.1062 | 1116637849.2017 | 1120872398.2971 |
| 330kV QNI double circuit (QLD works) | 1210000000 | 1214094171.4861 | 1234734221.4502 | 1257823613.2808 | 1264845826.5548 | 1273745869.8798 | 1284068258.7451 | 1293657578.7665 | 1302693444.901 | 1309383135.0057 | 1313247449.7608 | 1317182669.3738 | 1321188793.8446 | 1325265823.1734 | 1329396031.1456 | 1333614870.1901 | 1337904614.0926 | 1342265262.8529 | 1346696816.4711 | 1351075191.4459 | 1355471292.6352 | 1359867393.8244 | 1364245768.7992 | 1368641869.9885 | 1373037971.1778 | 1377434072.367 | 1381830173.5563 | 1386226274.7456 | 1390622375.9348 | 1395018477.1241 | 1399414578.3134 | 1403810679.5026 | 1408206780.6919 |
| CQ-GG | 1300000000 | 1304437596.7393 | 1325457018.0761 | 1346619963.7206 | 1362156413.8865 | 1370710386.5611 | 1380692439.767 | 1389764638.5506 | 1398136950.289 | 1402468129.0587 | 1404369992.5143 | 1406306752.5471 | 1408278409.1571 | 1410284962.3442 | 1412317687.9641 | 1414394034.3056 | 1416505277.2242 | 1418651416.7199 | 1420832452.7929 | 1422987316.4329 | 1425150904.2173 | 1427314492.0016 | 1429469355.6417 | 1431632943.4261 | 1433796531.2104 | 1435960118.9948 | 1438123706.7791 | 1440287294.5635 | 1442450882.3478 | 1444614470.1322 | 1446778057.9165 | 1448941645.7009 | 1451105233.4852 |


### Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B90:B90`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B91:AJ95`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_step_change_green_energy_exports_actionable_isp_projects =
    parse_table_set(
        "Flow Path costs forecast",
        "Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars)";
        title_range = "B90:B90",
        note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
        table_range = "B91:AJ95",
    )
show_table(
    flow_path_costs_forecast_step_change_green_energy_exports_actionable_isp_projects,
)
````

```@raw html
</details>
```

Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars): 4 rows × 34 columns [Flow Path costs forecast!B91:AJ95]

| Flow path | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| Humelink | N/A | N/A | N/A | N/A | N/A | 4892000000 | 4925609941.9223 | 4957023670.2499 | 4987004896.9631 | 4995100133.7877 | 5003342363.6601 | 5011735827.1082 | 5020280524.1319 | 5028976454.7313 | 5037785810.5124 | 5046784208.263 | 5055933839.5893 | 5065234704.4912 | 5074686802.9688 | 5084025476.2646 | 5093401957.9543 | 5102778439.6441 | 5112117112.9399 | 5121493594.6296 | 5130870076.3194 | 5140246558.0091 | 5149623039.6989 | 5158999521.3886 | 5168376003.0783 | 5177752484.7681 | 5187128966.4578 | 5196505448.1476 | 5205881929.8373 |
| VNI West | 3614000000 | 3628160087.8308 | 3684619600.6937 | 3742616230.3809 | 3781193300.4727 | 3800977348.9401 | 3824987697.1569 | 3847789418.8726 | 3869710203.024 | 3886019316.6773 | 3890207223.7319 | 3894471973.1177 | 3898813564.8348 | 3903231998.8832 | 3907708064.6801 | 3912280183.391 | 3916929144.4332 | 3921654947.8067 | 3926457593.5115 | 3931202607.4678 | 3935966832.007 | 3940731056.5461 | 3945476070.5024 | 3950240295.0415 | 3955004519.5807 | 3959768744.1198 | 3964532968.6589 | 3969297193.1981 | 3974061417.7372 | 3978825642.2763 | 3983589866.8155 | 3988354091.3546 | 3993118315.8937 |
| Project Marinus Stage 1 | N/A | N/A | N/A | N/A | N/A | N/A | N/A | N/A | N/A | \$ 3840 M | \$ 3875 M | \$ 3887 M | \$ 3899 M | \$ 3912 M | \$ 3924 M | \$ 3937 M | \$ 3950 M | \$ 3963 M | \$ 3977 M | \$ 3990 M | \$ 4004 M | \$ 4017 M | \$ 4031 M | \$ 4044 M | \$ 4058 M | \$ 4071 M | \$ 4084 M | \$ 4098 M | \$ 4111 M | \$ 4125 M | \$ 4138 M | \$ 4152 M | \$ 4165 M |
| Project Marinus Stage 2 | N/A | N/A | N/A | N/A | N/A | N/A | N/A | N/A | N/A | N/A | \$ 2735 M | \$ 2753 M | \$ 2758 M | \$ 2763 M | \$ 2768 M | \$ 2773 M | \$ 2778 M | \$ 2783 M | \$ 2789 M | \$ 2794 M | \$ 2799 M | \$ 2804 M | \$ 2810 M | \$ 2815 M | \$ 2820 M | \$ 2825 M | \$ 2831 M | \$ 2836 M | \$ 2841 M | \$ 2846 M | \$ 2847 M | \$ 2849 M | \$ 2849 M |


### Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B98:B98`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B99:AJ101`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_cq_nq = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)";
    title_range = "B98:B98",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B99:AJ101",
)
show_table(flow_path_costs_forecast_progressive_change_cq_nq)
````

```@raw html
</details>
```

Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars): 2 rows × 35 columns [Flow Path costs forecast!B99:AJ101]

| Flow Path | Option | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CQ-NQ | CQ-NQ Option 1 | 1239107366.22 | 1241358548.8432 | 1259875321.5268 | 1278619518.4222 | 1293512905.8743 | 1296904941.2371 | 1298705742.2225 | 1300554037.0581 | 1302443986.9435 | 1304372099.951 | 1306335880.9211 | 1308335694.5696 | 1310371540.8964 | 1312443419.9015 | 1314542323.4154 | 1316686267.7773 | 1318866244.8175 | 1321082254.536 | 1323334296.9329 | 1325559314.821 | 1327793340.8788 | 1330027366.9365 | 1332252384.8246 | 1334486410.8823 | 1336720436.9401 | 1338954462.9978 | 1341188489.0555 | 1343422515.1132 | 1345656541.171 | 1347890567.2287 | 1350124593.2864 | 1352358619.3441 | 1354592645.4018 |
| missing | CQ-NQ Option 2 | 4184372728.92 | 4201489765.021 | 4257901259.9109 | 4319984498.1611 | 4366305081.8534 | 4374737788.9829 | 4379237597.167 | 4383856082.262 | 4388578654.2586 | 4393396587.4645 | 4398303647.1568 | 4403300744.6416 | 4408387879.919 | 4413565052.9888 | 4418809754.4031 | 4424167003.058 | 4429614289.5054 | 4435151613.7454 | 4440778975.7778 | 4446338809.4659 | 4451921152.6021 | 4457503495.7383 | 4463063329.4264 | 4468645672.5626 | 4474228015.6988 | 4479810358.835 | 4485392701.9712 | 4490975045.1074 | 4496557388.2436 | 4502139731.3798 | 4507722074.516 | 4513304417.6522 | 4518886760.7884 |


### Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B103:B103`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B104:AJ105`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_cq_gg = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)";
    title_range = "B103:B103",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B104:AJ105",
)
show_table(flow_path_costs_forecast_progressive_change_cq_gg)
````

```@raw html
</details>
```

Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars): 1 rows × 3 columns [Flow Path costs forecast!B104:AJ105]

| Flow path | Option Name | 2021-22 |
|:--|:--|:--|
| CQ-GG | CQ-GG Option 1 | Preparatory Activites- See note |


### Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B107:B107`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B108:AJ113`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_sq_cq = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)";
    title_range = "B107:B107",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B108:AJ113",
)
show_table(flow_path_costs_forecast_progressive_change_sq_cq)
````

```@raw html
</details>
```

Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars): 5 rows × 35 columns [Flow Path costs forecast!B108:AJ113]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SQ-CQ | SQ-CQ Option 1 | 819110031.49 | 821517020.16 | 833816930.59 | 846920987.02 | 857326971.33 | 858672413.8 | 860061218.56 | 861486651.3 | 862944209.03 | 864431198.74 | 865945696.11 | 867487982.43 | 869058057.69 | 870655921.89 | 872274627.8 | 873928069.89 | 875609300.92 | 877318320.89 | 879055129.8 | 880771097.01 | 882494011.46 | 884216925.9 | 885932893.11 | 887655807.55 | 889378722 | 891101636.44 | 892824550.89 | 894547465.33 | 896270379.77 | 897993294.22 | 899716208.66 | 901439123.11 | 903162037.55 |
| missing | SQ-CQ Option 2 | 77274371.17 | 77448985.4071 | 79266602.937 | 80714734.148 | 81339595.6975 | 81352618.6698 | 81358666.903 | 81364874.6565 | 81371222.3055 | 81377698.1301 | 81384293.7544 | 81391010.3992 | 81397848.0648 | 81404806.7509 | 81411856.2025 | 81419056.9299 | 81426378.678 | 81433821.4466 | 81441385.2359 | 81448858.2597 | 81456361.5387 | 81463864.8177 | 81471337.8415 | 81478841.1205 | 81486344.3994 | 81493847.6784 | 81501350.9574 | 81508854.2364 | 81516357.5153 | 81523860.7943 | 81531364.0733 | 81538867.3523 | 81546370.6312 |
| missing | SQ-CQ Option 3 | Non-Network Augmentation | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | CQ-SQ Option 4 | 1852638866.62 | 1873845311.2944 | 1912297233.7646 | 1946888065.3554 | 1969375333.3089 | 1972930216.9022 | 1975217411.2026 | 1977564927.423 | 1979965349.6611 | 1982414242.7682 | 1984908437.7154 | 1987448397.7076 | 1990034122.7447 | 1992665612.8267 | 1995331426.6924 | 1998054446.8642 | 2000823232.0809 | 2003637782.3425 | 2006498097.649 | 2009324089.1718 | 2012161521.9559 | 2014998954.74 | 2017824946.2628 | 2020662379.0469 | 2023499811.8309 | 2026337244.615 | 2029174677.3991 | 2032012110.1831 | 2034849542.9672 | 2037686975.7512 | 2040524408.5353 | 2043361841.3194 | 2046199274.1034 |
| missing | CQ-SQ Option 5 | 3286871982.09 | 3300251876.3053 | 3349692819.27 | 3402908138.015 | 3440069815.0958 | 3446757699.0851 | 3450729504.0424 | 3454806060.4951 | 3458974490.3292 | 3463227091.8391 | 3467558361.7873 | 3471969104.5785 | 3476459320.2128 | 3481029008.6902 | 3485658301.8 | 3490386935.9635 | 3495195042.9702 | 3500082622.8199 | 3505049675.5128 | 3509957123.5733 | 3514884439.8446 | 3519811756.1158 | 3524719204.1764 | 3529646520.4476 | 3534573836.7189 | 3539501152.9902 | 3544428469.2615 | 3549355785.5328 | 3554283101.8041 | 3559210418.0753 | 3564137734.3466 | 3569065050.6179 | 3573992366.8892 |


### Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B115:B115`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B116:AJ121`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_nnsw_sq = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)";
    title_range = "B115:B115",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B116:AJ121",
)
show_table(flow_path_costs_forecast_progressive_change_nnsw_sq)
````

```@raw html
</details>
```

Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars): 5 rows × 35 columns [Flow Path costs forecast!B116:AJ121]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NNSW-SQ | NNSW–SQ Option 1 | Preparatory Activites- See note below | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | NNSW–SQ Option 2 | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | NNSW–SQ Option 3 | Non-Network Augmentation | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | NNSW–SQ Option 4 | 4278938560.29 | 4332575636.9924 | 4418406436.2934 | 4503298550.6955 | 4559966617.3236 | 4576724440.3123 | 4582640923.9121 | 4588713447.4457 | 4594922827.5423 | 4601257591.431 | 4607709541.522 | 4614279876.0184 | 4620968594.9201 | 4627775698.2271 | 4634671589.8381 | 4641715461.9558 | 4648877718.4788 | 4656158359.4072 | 4663557384.7409 | 4670867621.7706 | 4678207454.9016 | 4685547288.0327 | 4692857525.0624 | 4700197358.1934 | 4707537191.3245 | 4714877024.4555 | 4722216857.5866 | 4729556690.7176 | 4736896523.8486 | 4744236356.9797 | 4751576190.1107 | 4758916023.2418 | 4766255856.3728 |
| missing | NNSW–SQ Option 5 | Preparatory Activites- See note | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |


### Progressive Change — Central NSW to Northern NSW (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B123:B123`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B124:AJ129`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_cnsw_nnsw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central NSW to Northern NSW (real 2023 dollars)";
    title_range = "B123:B123",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B124:AJ129",
)
show_table(flow_path_costs_forecast_progressive_change_cnsw_nnsw)
````

```@raw html
</details>
```

Progressive Change — Central NSW to Northern NSW (real 2023 dollars): 5 rows × 35 columns [Flow Path costs forecast!B124:AJ129]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW-NNSW | CNSW-NNSW Option 1 | 1834410577.13 | 1839984585.4914 | 1870490675.9238 | 1901016121.539 | 1920883577.9873 | 1928540541.7841 | 1930504249.2044 | 1932519746.9395 | 1934580668.0351 | 1936683204.5769 | 1938824635.7203 | 1941005359.1783 | 1943225374.9509 | 1945484683.038 | 1947773460.361 | 1950111353.0772 | 1952488538.1079 | 1954905015.4533 | 1957360785.1132 | 1959787085.5371 | 1962223209.0397 | 1964659332.5423 | 1967085632.9663 | 1969521756.4689 | 1971957879.9715 | 1974394003.4741 | 1976830126.9767 | 1979266250.4793 | 1981702373.9819 | 1984138497.4845 | 1986574620.9872 | 1989010744.4898 | 1991446867.9924 |
| missing | CNSW-NNSW Option 2 | 1492549482.75 | 1498368669.1638 | 1522299684.6068 | 1547240613.4524 | 1564450054.237 | 1571991063.1989 | 1573893564.3584 | 1575846241.6481 | 1577842926.4764 | 1579879929.6413 | 1581954615.1334 | 1584067368.2491 | 1586218188.9885 | 1588407077.3517 | 1590624516.4326 | 1592889540.0432 | 1595192631.2774 | 1597533790.1354 | 1599913016.6171 | 1602263692.381 | 1604623885.0508 | 1606984077.7207 | 1609334753.4846 | 1611694946.1544 | 1614055138.8242 | 1616415331.4941 | 1618775524.1639 | 1621135716.8337 | 1623495909.5035 | 1625856102.1734 | 1628216294.8432 | 1630576487.513 | 1632936680.1829 |
| missing | CNSW-NNSW Option 3 | 2451577025.7 | 2463020830.0123 | 2502997770.0901 | 2545275893.4835 | 2575674869.1369 | 2591494238.8847 | 2595334801.84 | 2599276654.8232 | 2603307345.5048 | 2607419426.4837 | 2611607576.4357 | 2615872573.1758 | 2620214416.704 | 2624633107.0204 | 2629109432.4278 | 2633681816.3203 | 2638331047.0009 | 2643057124.4697 | 2647860048.7266 | 2652605337.8924 | 2657369838.7552 | 2662134339.618 | 2666879628.7838 | 2671644129.6466 | 2676408630.5094 | 2681173131.3722 | 2685937632.235 | 2690702133.0978 | 2695466633.9606 | 2700231134.8235 | 2704995635.6863 | 2709760136.5491 | 2714524637.4119 |
| missing | CNSW-NNSW Option 4 | 2544205834.44 | 2570694957.3285 | 2622183967.2558 | 2666780915.3469 | 2694522775.777 | 2703050596.3897 | 2705180753.0017 | 2707367089.7981 | 2709602700.1078 | 2711883453.321 | 2714206397.963 | 2716571965.4424 | 2718980155.7593 | 2721430968.9136 | 2723913749.1961 | 2726449808.0254 | 2729028489.6921 | 2731649794.1964 | 2734313721.5381 | 2736945681.7517 | 2739588297.6746 | 2742230913.5976 | 2744862873.8112 | 2747505489.7341 | 2750148105.6571 | 2752790721.58 | 2755433337.503 | 2758075953.426 | 2760718569.3489 | 2763361185.2719 | 2766003801.1948 | 2768646417.1178 | 2771289033.0408 |
| missing | CNSW-NNSW Option 5 | 2795731374.64 | 2824605711.5108 | 2880109217.9138 | 2929211740.0852 | 2960356667.7182 | 2971207328.6974 | 2973750098.4803 | 2976359930.683 | 2979028580.6809 | 2981751117.8174 | 2984524018.8975 | 2987347798.8966 | 2990222457.8146 | 2993147995.6514 | 2996111692.6774 | 2999138988.3521 | 3002217162.9457 | 3005346216.4581 | 3008526148.8895 | 3011667922.1317 | 3014822415.1036 | 3017976908.0755 | 3021118681.3177 | 3024273174.2896 | 3027427667.2615 | 3030582160.2334 | 3033736653.2053 | 3036891146.1772 | 3040045639.1492 | 3043200132.1211 | 3046354625.093 | 3049509118.0649 | 3052663611.0368 |


### Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B131:B131`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B132:AJ142`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_cnsw_snw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)";
    title_range = "B131:B131",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B132:AJ142",
)
show_table(flow_path_costs_forecast_progressive_change_cnsw_snw)
````

```@raw html
</details>
```

Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars): 10 rows × 35 columns [Flow Path costs forecast!B132:AJ142]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| CNSW-SNW | CNSW-SNW Option 1 | \$ 1091 M | \$ 1099 M | \$ 1118 M | \$ 1139 M | \$ 1154 M | \$ 1160 M | \$ 1162 M | \$ 1164 M | \$ 1166 M | \$ 1169 M | \$ 1171 M | \$ 1174 M | \$ 1176 M | \$ 1179 M | \$ 1181 M | \$ 1184 M | \$ 1187 M | \$ 1189 M | \$ 1192 M | \$ 1195 M | \$ 1198 M | \$ 1200 M | \$ 1203 M | \$ 1206 M | \$ 1208 M | \$ 1211 M | \$ 1214 M | \$ 1217 M | \$ 1219 M | \$ 1222 M | \$ 1225 M | \$ 1228 M | \$ 1230 M |
| missing | CNSW-SNW Option 2 | Preparatory Activites- See note | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | CNSW-SNW Option 2b | \$ 891 M | \$ 893 M | \$ 893 M | \$ 900 M | \$ 912 M | \$ 915 M | \$ 917 M | \$ 919 M | \$ 921 M | \$ 954 M | \$ 959 M | \$ 964 M | \$ 969 M | \$ 974 M | \$ 979 M | \$ 984 M | \$ 990 M | \$ 995 M | \$ 1001 M | \$ 1006 M | \$ 1012 M | \$ 1017 M | \$ 1022 M | \$ 1028 M | \$ 1033 M | \$ 1039 M | \$ 1044 M | \$ 1050 M | \$ 1055 M | \$ 1060 M | \$ 1066 M | \$ 1071 M | \$ 1077 M |
| missing | CNSW-SNW Option 2d | n/a | \$ 221 M | \$ 226 M | \$ 230 M | \$ 232 M | \$ 232 M | \$ 232 M | \$ 232 M | \$ 232 M | \$ 242 M | \$ 243 M | \$ 244 M | \$ 245 M | \$ 246 M | \$ 247 M | \$ 248 M | \$ 249 M | \$ 250 M | \$ 251 M | \$ 252 M | \$ 253 M | \$ 254 M | \$ 255 M | \$ 256 M | \$ 257 M | \$ 258 M | \$ 259 M | \$ 260 M | \$ 261 M | \$ 262 M | \$ 263 M | \$ 264 M | \$ 265 M |
| missing | CNSW-SNW Option 3 | 2038231925.88 | 2051462544.5935 | 2087056111.3183 | 2127222399.7032 | 2157383502.2575 | 2169876774.1494 | 2174941989.7328 | 2180140794.2915 | 2185456764.2837 | 2190880077.8913 | 2196403716.8181 | 2202028706.9179 | 2207755048.1906 | 2213582740.6364 | 2219486446.4618 | 2225516841.2535 | 2231648587.2181 | 2237881684.3557 | 2244216132.6662 | 2250474567.5971 | 2256758340.3212 | 2263042113.0452 | 2269300547.9761 | 2275584320.7002 | 2281868093.4242 | 2288151866.1483 | 2294435638.8724 | 2300719411.5965 | 2307003184.3206 | 2313286957.0446 | 2319570729.7687 | 2325854502.4928 | 2332138275.2169 |
| missing | CNSW-SNW Option 4 | 2470340313.03 | 2488985096.58 | 2532322682.6794 | 2583182159.4332 | 2623553883.4714 | 2642471129.232 | 2649888578.4375 | 2657501653.6368 | 2665286304.941 | 2673228148.8646 | 2681316908.2364 | 2689554085.2114 | 2697939679.7895 | 2706473691.9707 | 2715119017.3543 | 2723949864.7419 | 2732929129.7326 | 2742056812.3264 | 2751332912.5234 | 2760497699.518 | 2769699590.9135 | 2778901482.3089 | 2788066269.3035 | 2797268160.699 | 2806470052.0944 | 2815671943.4898 | 2824873834.8852 | 2834075726.2807 | 2843277617.6761 | 2852479509.0715 | 2861681400.467 | 2870883291.8624 | 2880085183.2578 |
| missing | H-Newcastle (This is not an alternative option to supply SNW) | 1419595460.39 | 1423876905.0336 | 1444318279.0159 | 1464859345.2531 | 1477106893.3942 | 1481705493.97 | 1482036717.3215 | 1482376676.3226 | 1482724296.9628 | 1483078937.0126 | 1483440137.4994 | 1483807965.518 | 1484182421.0685 | 1484563504.1509 | 1484949557.8822 | 1485343896.0283 | 1485744861.7063 | 1486152454.9161 | 1486566675.6578 | 1486975925.7506 | 1487386832.7264 | 1487797739.7022 | 1488206989.795 | 1488617896.7708 | 1489028803.7466 | 1489439710.7223 | 1489850617.6981 | 1490261524.6739 | 1490672431.6497 | 1491083338.6254 | 1491494245.6012 | 1491905152.577 | 1492316059.5528 |
| missing | H-Dapto (This is not an alternative option to supply SNW) | 1663298988.73 | 1672479189.447 | 1700991413.6333 | 1733805466.6957 | 1759029917.3541 | 1769892137.5597 | 1774353907.6959 | 1778933351.5619 | 1783616002.4415 | 1788393208.4125 | 1793258787.47 | 1798213643.2075 | 1803257775.6249 | 1808391184.7222 | 1813591551.3296 | 1818903513.7868 | 1824304752.9241 | 1829795268.7412 | 1835375061.2384 | 1840887896.2255 | 1846423050.3827 | 1851958204.5398 | 1857471039.527 | 1863006193.6842 | 1868541347.8413 | 1874076501.9985 | 1879611656.1556 | 1885146810.3128 | 1890681964.4699 | 1896217118.6271 | 1901752272.7842 | 1907287426.9414 | 1912822581.0986 |
| missing | CNSW-SNW Option 6a | 1832882856.49 | 1844970117.5375 | 1877018040.5512 | 1914424933.6747 | 1944076914.3214 | 1957891889.6633 | 1963381968.4839 | 1969016841.3391 | 1974778707.4567 | 1980656920.8035 | 1986643874.7294 | 1992740681.021 | 1998947339.6781 | 2005263850.7009 | 2011662750.9978 | 2018198966.7518 | 2024845034.8714 | 2031600955.3566 | 2038466728.2075 | 2045250111.7841 | 2052060958.4521 | 2058871805.1201 | 2065655188.6967 | 2072466035.3648 | 2079276882.0328 | 2086087728.7008 | 2092898575.3688 | 2099709422.0368 | 2106520268.7049 | 2113331115.3729 | 2120141962.0409 | 2126952808.7089 | 2133763655.3769 |
| missing | CNSW-SNW Option 6b | 1410776271.14 | 1420984546.1967 | 1446514378.5297 | 1474659658.8976 | 1495226896.2343 | 1503407119.3213 | 1506685316.5082 | 1510049972.0736 | 1513490456.998 | 1517000414.3387 | 1520575302.0686 | 1524215784.0688 | 1527921860.3392 | 1531693530.88 | 1535514397.1234 | 1539417256.2046 | 1543385709.5562 | 1547419757.178 | 1551519399.0701 | 1555569845.2594 | 1559636690.0164 | 1563703534.7733 | 1567753980.9627 | 1571820825.7196 | 1575887670.4766 | 1579954515.2335 | 1584021359.9905 | 1588088204.7474 | 1592155049.5044 | 1596221894.2613 | 1600288739.0182 | 1604355583.7752 | 1608422428.5321 |


### Progressive Change — Southern NSW to Central NSW (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B144:B144`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B145:AJ149`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_snsw_cnsw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Southern NSW to Central NSW (real 2023 dollars)";
    title_range = "B144:B144",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B145:AJ149",
)
show_table(flow_path_costs_forecast_progressive_change_snsw_cnsw)
````

```@raw html
</details>
```

Progressive Change — Southern NSW to Central NSW (real 2023 dollars): 4 rows × 35 columns [Flow Path costs forecast!B145:AJ149]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SNSW-CNSW | SNSW-CNSW Option 1 (HumeLink) | Actionable ISP Project - See note below | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| missing | SNSW-CNSW Option 2 | 2450117931.33 | 2477575046.4418 | 2527144244.2174 | 2570707259.5764 | 2597701736.7797 | 2605383061.3987 | 2607459821.2587 | 2609591353.1108 | 2611770923.3031 | 2613994504.8153 | 2616259220.1321 | 2618565489.8584 | 2620913313.9941 | 2623302692.5394 | 2625723236.8917 | 2628195724.2559 | 2630709766.0296 | 2633265362.2128 | 2635862512.8055 | 2638428497.591 | 2641004870.9789 | 2643581244.3668 | 2646147229.1524 | 2648723602.5403 | 2651299975.9282 | 2653876349.3161 | 2656452722.704 | 2659029096.0919 | 2661605469.4798 | 2664181842.8678 | 2666758216.2557 | 2669334589.6436 | 2671910963.0315 |
| missing | SNSW-CNSW Option 3 | 3013855444.3 | 3031187074.9681 | 3076025895.4739 | 3127932407.9652 | 3167568719.3084 | 3186483692.9918 | 3192078233.5515 | 3197820323.2579 | 3203691822.5451 | 3209681882.9794 | 3215782752.9303 | 3221995565.449 | 3228320320.5357 | 3234757018.1903 | 3241277672.7708 | 3247938255.5612 | 3254710780.9195 | 3261595248.8457 | 3268591659.3398 | 3275504112.908 | 3282444552.1182 | 3289384991.3283 | 3296297444.8965 | 3303237884.1067 | 3310178323.3168 | 3317118762.527 | 3324059201.7371 | 3330999640.9473 | 3337940080.1575 | 3344880519.3676 | 3351820958.5778 | 3358761397.7879 | 3365701836.9981 |
| missing | SNSW-CNSW Option 4 | 2369893492.41 | 2383644371.4131 | 2420652091.3886 | 2463812802.3332 | 2498556401.1515 | 2518817838.6187 | 2524546943.8429 | 2530427147.224 | 2536439872.8163 | 2542574011.2853 | 2548821624.5818 | 2555183872.9846 | 2561660756.4938 | 2568252275.1094 | 2574929770.0547 | 2581750558.8829 | 2588685982.8176 | 2595736041.8585 | 2602900736.0059 | 2609979453.8234 | 2617086830.4176 | 2624194207.0117 | 2631272924.8293 | 2638380301.4235 | 2645487678.0176 | 2652595054.6118 | 2659702431.2059 | 2666809807.8001 | 2673917184.3942 | 2681024560.9884 | 2688131937.5825 | 2695239314.1767 | 2702346690.7708 |


### Progressive Change — Victoria to Southern NSW (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B151:B151`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B152:AJ153`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_vic_snsw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Victoria to Southern NSW (real 2023 dollars)";
    title_range = "B151:B151",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B152:AJ153",
)
show_table(flow_path_costs_forecast_progressive_change_vic_snsw)
````

```@raw html
</details>
```

Progressive Change — Victoria to Southern NSW (real 2023 dollars): 1 rows × 3 columns [Flow Path costs forecast!B152:AJ153]

| Flow path | Option Name | 2021-22 |
|:--|:--|:--|
| VIC-SNSW | VIC-SNSW Option 1 - VNI West (Kerang) | Actionable ISP Project - See note below |


### Progressive Change — Tasmania to Victoria (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B155:B155`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B156:AJ158`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_tas_vic = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Tasmania to Victoria (real 2023 dollars)";
    title_range = "B155:B155",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B156:AJ158",
)
show_table(flow_path_costs_forecast_progressive_change_tas_vic)
````

```@raw html
</details>
```

Progressive Change — Tasmania to Victoria (real 2023 dollars): 2 rows × 3 columns [Flow Path costs forecast!B156:AJ158]

| Flow path | Option Name | 2021-22 |
|:--|:--|:--|
| TAS-VIC | TAS-VIC Option 1 (Marinus Link stage 1) | Actionable ISP Project - See note below |
| missing | TAS-VIC Option 2 (Marinus Link stage 2) | missing |


### Progressive Change — Victoria to South East South Australia (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B160:B160`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B161:AJ163`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_vic_sesa = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Victoria to South East South Australia (real 2023 dollars)";
    title_range = "B160:B160",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B161:AJ163",
)
show_table(flow_path_costs_forecast_progressive_change_vic_sesa)
````

```@raw html
</details>
```

Progressive Change — Victoria to South East South Australia (real 2023 dollars): 2 rows × 35 columns [Flow Path costs forecast!B161:AJ163]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| VIC-SESA | VIC-SESA Option 1 | 892159575.75 | 894733267.0364 | 909733866.6606 | 925500161.3645 | 937884944.8111 | 941256680.7923 | 943182052.2708 | 945158202.9843 | 947178890.2605 | 949240380.5799 | 951340006.1937 | 953478157.0482 | 955654833.1433 | 957870034.479 | 960114129.7452 | 962406381.5622 | 964737158.6198 | 967106460.918 | 969514288.4568 | 971893222.0652 | 974281786.9837 | 976670351.9022 | 979049285.5106 | 981437850.4291 | 983826415.3476 | 986214980.2661 | 988603545.1846 | 990992110.1031 | 993380675.0217 | 995769239.9402 | 998157804.8587 | 1000546369.7772 | 1002934934.6957 |
| missing | VIC-SESA Option 2 | 1362860559.09 | 1369071037.5159 | 1389832987.0404 | 1412766264.9812 | 1429903851.4189 | 1433764522.032 | 1436010106.9142 | 1438314916.2879 | 1440671669.2425 | 1443076011.237 | 1445524830.9355 | 1448018583.1055 | 1450557267.7471 | 1453140884.8602 | 1455758201.3269 | 1458431683.383 | 1461150097.9107 | 1463913444.9099 | 1466721724.3806 | 1469496304.4977 | 1472282117.7327 | 1475067930.9677 | 1477842511.0848 | 1480628324.3197 | 1483414137.5547 | 1486199950.7897 | 1488985764.0246 | 1491771577.2596 | 1494557390.4946 | 1497343203.7295 | 1500129016.9645 | 1502914830.1995 | 1505700643.4345 |


### Progressive Change — South East South Australia to Central South Australia (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B165:B165`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B166:AJ167`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_sesa_csa = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — South East South Australia to Central South Australia (real 2023 dollars)";
    title_range = "B165:B165",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B166:AJ167",
)
show_table(flow_path_costs_forecast_progressive_change_sesa_csa)
````

```@raw html
</details>
```

Progressive Change — South East South Australia to Central South Australia (real 2023 dollars): 1 rows × 35 columns [Flow Path costs forecast!B166:AJ167]

| Flow path | Option Name | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SESA-CSA | SESA-CSA Option 1 | 1807467832.2 | 1816592456.7582 | 1846020762.1435 | 1880268010.9392 | 1907632793.8116 | 1914294315.927 | 1919101944.0859 | 1924036367.5101 | 1929081998.1474 | 1934229513.4123 | 1939472252.0571 | 1944811187.7413 | 1950246320.4649 | 1955777650.2278 | 1961381127.7702 | 1967104851.6118 | 1972924772.4928 | 1978840890.4131 | 1984853205.3728 | 1990793372.553 | 1996757588.993 | 2002721805.433 | 2008661972.6132 | 2014626189.0532 | 2020590405.4932 | 2026554621.9332 | 2032518838.3732 | 2038483054.8132 | 2044447271.2532 | 2050411487.6932 | 2056375704.1332 | 2062339920.5732 | 2068304137.0132 |


### Progressive Change — Preparatory activities (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B170:B170`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B171:AJ179`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_preparatory_activities = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Preparatory activities (real 2023 dollars)";
    title_range = "B170:B170",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B171:AJ179",
)
show_table(flow_path_costs_forecast_progressive_change_preparatory_activities)
````

```@raw html
</details>
```

Progressive Change — Preparatory activities (real 2023 dollars): 8 rows × 34 columns [Flow Path costs forecast!B171:AJ179]

| Flow path | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| 500kV QNI Connect (NSW works) | 2658844000 | 2668887131.1932 | 2706890589.3579 | 2749766531.5973 | 2781079636.8686 | 2794499239.3594 | 2798326837.3793 | 2802255383.5959 | 2806272467.5699 | 2810370667.0665 | 2814544678.7612 | 2818795277.8264 | 2823122464.2621 | 2827526238.0684 | 2831987452.4026 | 2836544400.9499 | 2841177936.8678 | 2845888060.1563 | 2850674770.8153 | 2855404040.9464 | 2860152457.9201 | 2864900874.8938 | 2869630145.0249 | 2874378561.9987 | 2879126978.9724 | 2883875395.9461 | 2888623812.9198 | 2893372229.8936 | 2898120646.8673 | 2902869063.841 | 2907617480.8147 | 2912365897.7885 | 2917114314.7622 |
| 330kV QNI single circuit (NSW works) | 963705000 | 968980305.2394 | 985160067.7897 | 1004040506.9748 | 1020214441.7978 | 1032253652.4228 | 1035301267.497 | 1038429259.6139 | 1041627747.3572 | 1044890821.0352 | 1048214258.0126 | 1051598675.4851 | 1055044073.4526 | 1058550451.9151 | 1062102565.7488 | 1065730905.2012 | 1069420225.1487 | 1073170525.5912 | 1076981806.5286 | 1080747352.0948 | 1084528142.7848 | 1088308933.4748 | 1092074479.041 | 1095855269.731 | 1099636060.4209 | 1103416851.1109 | 1107197641.8008 | 1110978432.4908 | 1114759223.1808 | 1118540013.8707 | 1122320804.5607 | 1126101595.2507 | 1129882385.9406 |
| 330kV QNI double circuit (NSW works) | 1308904000 | 1315802850.7246 | 1337170207.1799 | 1361484767.1993 | 1366942815.3519 | 1377769960.3686 | 1381128749.8185 | 1384576123.155 | 1388101190.0141 | 1391697437.2964 | 1395360211.233 | 1399090192.0309 | 1402887379.6899 | 1406751774.2102 | 1410666573.8763 | 1414665382.119 | 1418731397.223 | 1422864619.1881 | 1427065048.0145 | 1431215071.6949 | 1435381897.0907 | 1439548722.4864 | 1443698746.1669 | 1447865571.5627 | 1452032396.9584 | 1456199222.3542 | 1460366047.7499 | 1464532873.1457 | 1468699698.5415 | 1472866523.9372 | 1477033349.333 | 1481200174.7287 | 1485367000.1245 |
| Sydney Southern Ring | 1550000000 | 1556043175.8181 | 1580895332.725 | 1606796276.1493 | 1624668134.6869 | 1632499408.642 | 1634475139.9871 | 1636502978.8186 | 1638576519.1063 | 1640691929.6452 | 1642846472.9617 | 1645040549.1832 | 1647274158.3095 | 1649547300.3407 | 1651850092.0505 | 1654202299.8915 | 1656594040.6374 | 1659025314.2881 | 1661496120.8438 | 1663937277.7208 | 1666388317.824 | 1668839357.9272 | 1671280514.8041 | 1673731554.9073 | 1676182595.0106 | 1678633635.1138 | 1681084675.217 | 1683535715.3202 | 1685986755.4234 | 1688437795.5266 | 1690888835.6298 | 1693339875.733 | 1695790915.8362 |
| 500kV QNI Connect (QLD works) | 2600000000 | 2616423540.6527 | 2655090312.8631 | 2702373413.2722 | 2740823554.5893 | 2749991861.5653 | 2756387556.2077 | 2762951929.4414 | 2769664244.1106 | 2776512098.1315 | 2783486629.9605 | 2790589134.8505 | 2797819612.8016 | 2805178063.8137 | 2812632494.6217 | 2820246891.7561 | 2827989261.9515 | 2835859605.208 | 2843857921.5255 | 2851760258.0473 | 2859694587.8343 | 2867628917.6214 | 2875531254.1432 | 2883465583.9302 | 2891399913.7172 | 2899334243.5043 | 2907268573.2913 | 2915202903.0783 | 2923137232.8654 | 2931071562.6524 | 2939005892.4394 | 2946940222.2265 | 2954874552.0135 |
| 330kV QNI single circuit (QLD works) | 930000000 | 934101741.0348 | 950717237.2284 | 969902118.1873 | 986627189.3598 | 992150918.6586 | 995564298.7557 | 999067702.4837 | 1002650062.5012 | 1006304759.8524 | 1010027065.1056 | 1013817669.5379 | 1017676573.149 | 1021603775.9392 | 1025582203.1135 | 1029646004.2616 | 1033778104.5886 | 1037978504.0946 | 1042247202.7795 | 1046464677.0802 | 1050699226.1757 | 1054933775.2711 | 1059151249.5718 | 1063385798.6673 | 1067620347.7627 | 1071854896.8582 | 1076089445.9536 | 1080323995.0491 | 1084558544.1445 | 1088793093.24 | 1093027642.3354 | 1097262191.4309 | 1101496740.5263 |
| 330kV QNI double circuit (QLD works) | 1210000000 | 1214094171.4861 | 1234734221.4502 | 1257823613.2808 | 1264845826.5548 | 1269992066.1256 | 1273535669.9346 | 1277172731.8621 | 1280891762.337 | 1284685889.8839 | 1288550204.639 | 1292485424.252 | 1296491548.7229 | 1300568578.0516 | 1304698786.0238 | 1308917625.0683 | 1313207368.9708 | 1317568017.7311 | 1321999571.3493 | 1326377946.3241 | 1330774047.5134 | 1335170148.7026 | 1339548523.6774 | 1343944624.8667 | 1348340726.056 | 1352736827.2452 | 1357132928.4345 | 1361529029.6238 | 1365925130.8131 | 1370321232.0023 | 1374717333.1916 | 1379113434.3809 | 1383509535.5701 |
| CQ-GG | 1300000000 | 1304437596.7393 | 1325457018.0761 | 1346619963.7206 | 1362156413.8865 | 1365406502.3708 | 1367150524.5532 | 1368940543.134 | 1370770903.3769 | 1372638223.4583 | 1374540086.9139 | 1376476846.9466 | 1378448503.5566 | 1380455056.7437 | 1382487782.3637 | 1384564128.7051 | 1386675371.6237 | 1388821511.1195 | 1391002547.1924 | 1393157410.8325 | 1395320998.6168 | 1397484586.4012 | 1399639450.0412 | 1401803037.8256 | 1403966625.6099 | 1406130213.3943 | 1408293801.1786 | 1410457388.963 | 1412620976.7474 | 1414784564.5317 | 1416948152.3161 | 1419111740.1004 | 1421275327.8848 |


### Progressive Change — Actionable ISP projects (real 2023 dollars)

Table set ranges: title `Flow Path costs forecast!B182:B182`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B183:AJ187`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_progressive_change_actionable_isp_projects = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Actionable ISP projects (real 2023 dollars)";
    title_range = "B182:B182",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B183:AJ187",
)
show_table(flow_path_costs_forecast_progressive_change_actionable_isp_projects)
````

```@raw html
</details>
```

Progressive Change — Actionable ISP projects (real 2023 dollars): 4 rows × 34 columns [Flow Path costs forecast!B183:AJ187]

| Flow path | 2021-22 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| VNI West | 3614000000 | 3628160087.8308 | 3684619600.6937 | 3742616230.3809 | 3781193300.4727 | 3792888786.2887 | 3796729126.4046 | 3800670750.9283 | 3804701207.6858 | 3808813050.3204 | 3813000957.3749 | 3817265706.7608 | 3821607298.4779 | 3826025732.5263 | 3830501798.3231 | 3835073917.0341 | 3839722878.0763 | 3844448681.4498 | 3849251327.1546 | 3853996341.1109 | 3858760565.65 | 3863524790.1891 | 3868269804.1455 | 3873034028.6846 | 3877798253.2237 | 3882562477.7629 | 3887326702.302 | 3892090926.8411 | 3896855151.3803 | 3901619375.9194 | 3906383600.4585 | 3911147824.9977 | 3915912049.5368 |
| Humelink | missing | missing | missing | missing | missing | 4892000000 | 4899558139.4147 | 4907315615.2229 | 4915247921.727 | 4923343158.5516 | 4931585388.424 | 4939978851.8721 | 4948523548.8958 | 4957219479.4952 | 4966028835.2762 | 4975027233.0269 | 4984176864.3532 | 4993477729.2551 | 5002929827.7326 | 5012268501.0285 | 5021644982.7182 | 5031021464.4079 | 5040360137.7038 | 5049736619.3935 | 5059113101.0833 | 5068489582.773 | 5077866064.4627 | 5087242546.1525 | 5096619027.8422 | 5105995509.5319 | 5115371991.2217 | 5124748472.9114 | 5134124954.6012 |
| Project Marinus Stage 1 | missing | missing | missing | missing | missing | missing | missing | missing | missing | \$ 3840 M | \$ 3866 M | \$ 3876 M | \$ 3885 M | \$ 3894 M | \$ 3904 M | \$ 3913 M | \$ 3923 M | \$ 3933 M | \$ 3943 M | \$ 3954 M | \$ 3964 M | \$ 3974 M | \$ 3984 M | \$ 3994 M | \$ 4004 M | \$ 4014 M | \$ 4024 M | \$ 4034 M | \$ 4044 M | \$ 4055 M | \$ 4065 M | \$ 4075 M | \$ 4085 M |
| Project Marinus Stage 2 | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | \$ 2735 M | \$ 2750 M | \$ 2754 M | \$ 2758 M | \$ 2763 M | \$ 2767 M | \$ 2771 M | \$ 2775 M | \$ 2780 M | \$ 2784 M | \$ 2788 M | \$ 2793 M | \$ 2797 M | \$ 2801 M | \$ 2806 M | \$ 2810 M | \$ 2814 M | \$ 2819 M | \$ 2823 M | \$ 2827 M | \$ 2832 M | \$ 2836 M | \$ 2849 M |


### Layout artifact

Source block: role `helper`; range `Flow Path costs forecast!J1:J1`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
flow_path_costs_forecast_layout_artifact =
    read_source_range("Flow Path costs forecast", "J1:J1");
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
