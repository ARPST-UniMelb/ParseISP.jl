```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/regional_build_costs_summary.jl"
```

# 2026 ISP: Regional Build Costs Summary

## What this is

The `Regional Build Costs Summary` worksheet gives the [build cost](build-costs.md) of a selected technology in each place, already multiplied by its [locational cost factor](locational-cost-factors.md).
AEMO's file has large-scale solar PV in Step Change selected.
The cost of another technology or scenario is its cost in `Build costs` multiplied by its factor in `Locational Cost Factors`.
The costs leave out the grid connection, system strength, and the reduction for auxiliary load that AEMO applies in [New Entrant Data Summary](new-entrant-data-summary.md) (`Regional Build Costs Summary!B3`).


## How it is read

### Build-cost selection

The table is in `Regional Build Costs Summary!B9:C10`, and its title is in `B7:C7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_build_cost_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Build-cost selection";
    title_range = "B7:C7",
    note_ranges = String[],
    table_range = "B9:C10",
)
show_table(regional_build_costs_summary_build_cost_selection)
````

```@raw html
</details>
```

Build-cost selection: 1 rows × 2 columns [Regional Build Costs Summary!B9:C10]

| Technology: | Scenario: |
|:--|:--|
| Large scale Solar PV | Step Change |


### Regional build costs (\$/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)

The table is in `Regional Build Costs Summary!B12:AJ75`, its title is in `B2`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_regional_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Regional build costs (\$/kW, real 2025 dollars) for the saved drop-down selection (B10:C10)";
    title_range = "B2:B2",
    note_ranges = ["B3:B4"],
    table_range = "B12:AJ75",
)
show_table(regional_build_costs_summary_regional_build_costs)
````

```@raw html
</details>
```

Regional build costs (\$/kW, real 2025 dollars) for the saved drop-down selection (B10:C10): 63 rows × 35 columns [Regional Build Costs Summary!B12:AJ75] (showing first 10 of 63 rows)

| Technology type | Cost scenario | Candidate REZ | Sub-region | Cost zone | Locational cost factor | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Large scale Solar PV | Step Change | Far North QLD | NQ | Q1 | 1.0641 | 1724.9015 | 1469.5182 | 1263.0833 | 1134.3276 | 1052.3921 | 989.6103 | 927.8927 | 884.2647 | 857.6623 | 838.5086 | 821.483 | 807.6497 | 797.0088 | 789.5601 | 781.0473 | 771.4704 | 762.9577 | 754.4449 | 749.1244 | 742.7398 | 735.2911 | 728.9065 | 722.522 | 718.2656 | 710.8169 | 706.5605 | 702.3041 | 701.24 | 698.0477 |
| Large scale Solar PV | Step Change | Hughenden Hub | NQ | Q2 | 1.2945 | 2098.4045 | 1787.7216 | 1536.5862 | 1379.9502 | 1280.2727 | 1203.8965 | 1128.8148 | 1075.7398 | 1043.377 | 1020.0757 | 999.3635 | 982.5349 | 969.5898 | 960.5282 | 950.1721 | 938.5215 | 928.1654 | 917.8093 | 911.3367 | 903.5696 | 894.508 | 886.741 | 878.9739 | 873.7958 | 864.7343 | 859.5562 | 854.3782 | 853.0836 | 849.2001 |
| Large scale Solar PV | Step Change | Northern Qld | NQ | Q3 | 1.1227 | 1819.8199 | 1550.3833 | 1332.5887 | 1196.7477 | 1110.3034 | 1044.0669 | 978.9531 | 932.9243 | 904.858 | 884.6503 | 866.6878 | 852.0933 | 840.8668 | 833.0082 | 824.027 | 813.9232 | 804.9419 | 795.9607 | 790.3474 | 783.6115 | 775.753 | 769.017 | 762.2811 | 757.7905 | 749.932 | 745.4413 | 740.9507 | 739.8281 | 736.4601 |
| Large scale Solar PV | Step Change | Isaac | CQ | Q4 | 1.1563 | 1874.3959 | 1596.879 | 1372.5527 | 1232.6379 | 1143.6012 | 1075.3783 | 1008.3117 | 960.9025 | 931.9945 | 911.1808 | 892.6796 | 877.6475 | 866.0842 | 857.99 | 848.7394 | 838.3325 | 829.082 | 819.8314 | 814.0498 | 807.1119 | 799.0176 | 792.0797 | 785.1418 | 780.5165 | 772.4223 | 767.797 | 763.1717 | 762.0154 | 758.5464 |
| Large scale Solar PV | Step Change | Barcaldine | CQ | Q5 | 1.2553 | 2034.8341 | 1733.5632 | 1490.0358 | 1338.1451 | 1241.4873 | 1167.4249 | 1094.6177 | 1043.1506 | 1011.7682 | 989.1729 | 969.0882 | 952.7693 | 940.2164 | 931.4293 | 921.3869 | 910.0893 | 900.0469 | 890.0046 | 883.7281 | 876.1963 | 867.4092 | 859.8775 | 852.3457 | 847.3245 | 838.5374 | 833.5163 | 828.4951 | 827.2398 | 823.4739 |
| Large scale Solar PV | Step Change | Fitzroy | CQ | Q6 | 1.1333 | 1837.0339 | 1565.0486 | 1345.1939 | 1208.068 | 1120.806 | 1053.943 | 988.2132 | 941.749 | 913.4172 | 893.0183 | 874.886 | 860.1535 | 848.8207 | 840.8878 | 831.8217 | 821.6222 | 812.556 | 803.4899 | 797.8235 | 791.0239 | 783.091 | 776.2913 | 769.4917 | 764.9586 | 757.0257 | 752.4926 | 747.9595 | 746.8263 | 743.4264 |
| Large scale Solar PV | Step Change | Wide Bay | SQ | Q7 | 1.0517 | 1704.7721 | 1452.369 | 1248.3433 | 1121.0901 | 1040.1108 | 978.0617 | 917.0643 | 873.9455 | 847.6535 | 828.7232 | 811.8964 | 798.2245 | 787.7078 | 780.346 | 771.9326 | 762.4675 | 754.054 | 745.6406 | 740.3822 | 734.0721 | 726.7104 | 720.4003 | 714.0902 | 709.8835 | 702.5217 | 698.315 | 694.1083 | 693.0566 | 689.9016 |
| Large scale Solar PV | Step Change | Darling Downs | SQ | Q8 | 1.0834 | 1756.1737 | 1496.1604 | 1285.9829 | 1154.8928 | 1071.4718 | 1007.5519 | 944.7153 | 900.2963 | 873.2116 | 853.7106 | 836.3764 | 822.2923 | 811.4584 | 803.8747 | 795.2076 | 785.4571 | 776.79 | 768.1229 | 762.7059 | 756.2056 | 748.6219 | 742.1215 | 735.6212 | 731.2876 | 723.7039 | 719.3704 | 715.0368 | 713.9534 | 710.7033 |
| Large scale Solar PV | Step Change | Banana | CQ | Q9 | 1.187 | 1924.139 | 1639.2572 | 1408.9778 | 1265.3499 | 1173.9503 | 1103.9169 | 1035.0705 | 986.4032 | 956.728 | 935.3618 | 916.3697 | 900.9386 | 889.0686 | 880.7595 | 871.2634 | 860.5804 | 851.0843 | 841.5883 | 835.6532 | 828.5312 | 820.2221 | 813.1001 | 805.978 | 801.23 | 792.921 | 788.1729 | 783.4249 | 782.2379 | 778.6769 |
| Large scale Solar PV | Step Change | Collinsville | NQ | Q10 | 1.1564 | 1874.4443 | 1596.9201 | 1372.5881 | 1232.6697 | 1143.6307 | 1075.406 | 1008.3377 | 960.9273 | 932.0186 | 911.2042 | 892.7026 | 877.6701 | 866.1066 | 858.0121 | 848.7613 | 838.3542 | 829.1034 | 819.8526 | 814.0708 | 807.1327 | 799.0382 | 792.1001 | 785.162 | 780.5366 | 772.4422 | 767.8168 | 763.1914 | 762.035 | 758.566 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
