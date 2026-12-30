```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/distribution_network.jl"
```

# 2026 ISP: Distribution network

## What this is

The `Distribution network` worksheet gives the limits and costs that AEMO's model uses for solar and batteries in the distribution network.


## How it is read

### Mid-scale generation and storage build limits (MW)

Mid-scale projects are solar farms and batteries of 5 MW to 30 MW (`Distribution network!B8`).
Their build limits are in addition to the solar and batteries in AEMO's forecasts (`Distribution network!B14`).
The connections pipeline is 0 in every row, so AEMO's model allows no mid-scale project before 1 July 2030.

The table is in `Distribution network!B18:G38`, its title is in `B11:G11`, and its notes are in `B7:B9` and `B12:G16`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
distribution_network_mid_scale_generation_and_storage_build_limits = parse_table_set(
    "Distribution network",
    "Mid-scale generation and storage build limits (MW)";
    title_range = "B11:G11",
    note_ranges = ["B7:B9", "B12:G16"],
    table_range = "B18:G38",
    header_rows = 2,
)
show_table(distribution_network_mid_scale_generation_and_storage_build_limits)
````

```@raw html
</details>
```

Mid-scale generation and storage build limits (MW): 19 rows × 6 columns [Distribution network!B18:G38] (showing first 10 of 19 rows)

| Sub-region | Distribution Network Service Provider(s) | Solar PV (MW) | Battery storage (MW) | Connections pipeline to 2029-30 — Solar PV (MW) | Connections pipeline to 2029-30 — Battery storage (MW) |
|:--|:--|--:|--:|--:|--:|
| NQ | Ergon Energy | 3170 | 39234 | 0 | 0 |
| GG | Ergon Energy | 243 | 2370 | 0 | 0 |
| CQ | Ergon Energy | 2699 | 24677 | 0 | 0 |
| SQ | Energex, Ergon Energy | 6913 | 90136 | 0 | 0 |
| NNSW | Essential Energy | 1378 | 8769 | 0 | 0 |
| CNSW | Essential Energy | 1872 | 13675 | 0 | 0 |
| SNW | Ausgrid | 369 | 2432 | 0 | 0 |
| SNW | Endeavour Energy | 521 | 3292 | 0 | 0 |
| SNSW | Essential Energy | 3180 | 25796 | 0 | 0 |
| SNSW | Evoenergy | 41 | 763 | 0 | 0 |


### Distribution CER augmentation tranche costs

The table gives the cost of network upgrades that let consumer energy resources (CER), such as rooftop PV and customer batteries, export more.
`Tranche upper range (MW)` is a running total, so voltage management in Ausgrid's network adds 7,890 − 4,760 = 3,130 MW ([2026 ISP Appendix A9, p. 32](../../../../../../../data/ISP26/pisp-reports/a9-demand-side-factors-statement.pdf#page=32)).
The costs are in 2024 dollars, and [`Distribution cost forecasts`](distribution-cost-forecasts.md) gives them in 2025 dollars (`Distribution network!B41`).

The table is in `Distribution network!B43:H57`, its title is in `B40:H40`, and its notes are in `B41:H41`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
distribution_network_distribution_cer_augmentation_tranche_costs = parse_table_set(
    "Distribution network",
    "Distribution CER augmentation tranche costs";
    title_range = "B40:H40",
    note_ranges = ["B41:H41"],
    table_range = "B43:H57",
    header_rows = 2,
)
show_table(distribution_network_distribution_cer_augmentation_tranche_costs)
````

```@raw html
</details>
```

Distribution CER augmentation tranche costs: 13 rows × 7 columns [Distribution network!B43:H57] (showing first 10 of 13 rows)

| Distribution Network Service Provider | Use existing capacity — Cost (\$/MW) | Use existing capacity — Tranche upper range (MW) | Voltage management optimisation — Cost (\$/MW) | Voltage management optimisation — Tranche upper range (MW) | Network augmentation — Cost (\$/MW) | Network augmentation — Tranche upper range (MW) |
|:--|--:|--:|--:|--:|--:|--:|
| Ausgrid | 0 | 4760 | 251000 | 7890 | 730000 | 20000 |
| AusNet | 0 | 4520 | 275000 | 6720 | 2400000 | 11950 |
| CitiPower | 0 | 1240 | 400000 | 2880 | 2400000 | 8900 |
| Endeavour Energy | 0 | 8170 | 400000 | 12190 | 2400000 | 21860 |
| Energex | 0 | 12570 | 400000 | 16880 | 2400000 | 30570 |
| Ergon Energy | 0 | 6650 | 400000 | 10100 | 2400000 | 18740 |
| Essential Energy | 0 | 7030 | 400000 | 10790 | 2400000 | 20390 |
| Evoenergy | 0 | 1520 | 400000 | 2340 | 2400000 | 4500 |
| Jemena | 0 | 1980 | 400000 | 3050 | 2400000 | 5820 |
| Powercor | 0 | 2310 | 400000 | 5260 | 2400000 | 16040 |


### Average CER generation-limit time-of-day profile

Each value is an average over all days of the financial year, and AEMO's model has a limit for each half-hour in its [`dnsp` traces](../../../../../editions/trace-coverage.md).
A low limit at night does not mean that the network is full, because "CER generation in any interval is limited to the total amount of possible CER generation in the interval, less any curtailment occurring due to distribution network limitations" ([2026 ISP Appendix A9, p. 34](../../../../../../../data/ISP26/pisp-reports/a9-demand-side-factors-statement.pdf#page=34)).
In South Australia, the limits of FY2036–37 are higher at night than at midday in Slower Growth and Accelerated Transition, and in no other year.

The table is in `Distribution network!B65:AZ1433`, its title is in `B59:AZ59`, and its notes are in `B60:AZ62` and `B64:AZ64`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
distribution_network_average_cer_generation_limit_time_of_day_profile = parse_table_set(
    "Distribution network",
    "Average CER generation-limit time-of-day profile";
    title_range = "B59:AZ59",
    note_ranges = ["B60:AZ62", "B64:AZ64"],
    table_range = "B65:AZ1433",
)
show_table(distribution_network_average_cer_generation_limit_time_of_day_profile)
````

```@raw html
</details>
```

Average CER generation-limit time-of-day profile: 1368 rows × 51 columns [Distribution network!B65:AZ1433] (showing first 10 of 1368 rows)

| Scenario | Distribution network area | Financial year | 00:00:00 | 00:30:00 | 01:00:00 | 01:30:00 | 02:00:00 | 02:30:00 | 03:00:00 | 03:30:00 | 04:00:00 | 04:30:00 | 05:00:00 | 05:30:00 | 06:00:00 | 06:30:00 | 07:00:00 | 07:30:00 | 08:00:00 | 08:30:00 | 09:00:00 | 09:30:00 | 10:00:00 | 10:30:00 | 11:00:00 | 11:30:00 | 12:00:00 | 12:30:00 | 13:00:00 | 13:30:00 | 14:00:00 | 14:30:00 | 15:00:00 | 15:30:00 | 16:00:00 | 16:30:00 | 17:00:00 | 17:30:00 | 18:00:00 | 18:30:00 | 19:00:00 | 19:30:00 | 20:00:00 | 20:30:00 | 21:00:00 | 21:30:00 | 22:00:00 | 22:30:00 | 23:00:00 | 23:30:00 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Slower Growth | NNSW - Essential Energy | 2026-27 | 3.4384 | 3.4219 | 3.411 | 3.411 | 3.4329 | 3.4411 | 3.4521 | 3.463 | 3.474 | 3.0247 | 8.0411 | 15.7123 | 53.726 | 106.2685 | 203.1726 | 313.6384 | 418.1096 | 517.6521 | 592.0932 | 657.2192 | 707.4219 | 750.0219 | 764.4137 | 767.8521 | 758.3781 | 742.5945 | 709.6329 | 668.789 | 606.8575 | 536.9973 | 463.6219 | 386.5397 | 286.7616 | 181.6767 | 105.8959 | 44.0822 | 17.8932 | 4.2247 | 1 | 0.9425 | 0.9726 | 1.1151 | 1.3753 | 1.5205 | 1.5452 | 1.5452 | 1.5452 | 1.5726 |
| Slower Growth | NNSW - Essential Energy | 2027-28 | 4.0027 | 3.888 | 3.888 | 3.8279 | 3.8525 | 3.8525 | 3.8415 | 3.8415 | 3.8224 | 3.3443 | 8.6038 | 16.0464 | 55.6202 | 110.1585 | 215.1667 | 335.5191 | 448.2104 | 556.0792 | 637.5628 | 708.9153 | 765.6967 | 814.765 | 835.5027 | 844.6257 | 832.2459 | 810.8934 | 773.0874 | 728.3169 | 662.2459 | 587.612 | 502.8962 | 413.7842 | 303.5984 | 189.9617 | 109.6257 | 44.4973 | 17.959 | 4.6093 | 1.2951 | 1.1694 | 1.2514 | 1.3962 | 1.7049 | 2.1366 | 2.2213 | 2.2514 | 2.2514 | 2.2678 |
| Slower Growth | NNSW - Essential Energy | 2028-29 | 4.7178 | 4.611 | 4.5781 | 4.5781 | 4.6027 | 4.5863 | 4.5863 | 4.5863 | 4.5644 | 4.1699 | 10 | 18.1507 | 64.2603 | 127.2 | 241.5178 | 371.2849 | 493.589 | 611.1507 | 704.3041 | 787.5699 | 851.1644 | 905.2438 | 925.2932 | 931.863 | 917.8849 | 895.4712 | 855.2356 | 806.7233 | 734.8521 | 653.6301 | 558.326 | 457.3068 | 335.6438 | 210.6904 | 121.5233 | 48.937 | 19.8575 | 5.3644 | 1.7507 | 1.7288 | 1.8658 | 2.0329 | 2.3233 | 2.8082 | 2.8877 | 2.8877 | 2.8849 | 2.937 |
| Slower Growth | NNSW - Essential Energy | 2029-30 | 3.2164 | 2.8301 | 2.8301 | 2.8301 | 2.8904 | 2.9808 | 3.0027 | 2.9918 | 2.989 | 2.9589 | 9.8164 | 21.1233 | 72.7589 | 142.8192 | 265.126 | 402.7507 | 532.1233 | 656.1452 | 749.8959 | 832.0932 | 893.4959 | 945.9726 | 965.7151 | 973.2274 | 962.4466 | 943.6384 | 903.9123 | 855.1644 | 783.0247 | 700.4466 | 602.674 | 495.6055 | 366.8904 | 233.8082 | 138.1397 | 57.4247 | 24.211 | 6.2521 | 1.6466 | 1.5534 | 1.5781 | 1.7096 | 1.863 | 2.0164 | 2.0849 | 2.0849 | 2.0849 | 2.1808 |
| Slower Growth | NNSW - Essential Energy | 2030-31 | 3.9041 | 3.9452 | 3.9452 | 3.9507 | 4.011 | 4.1479 | 4.1644 | 4.1836 | 4.1699 | 3.5808 | 10.5671 | 22.589 | 75.9342 | 148.6384 | 275.7671 | 417.8548 | 551.7562 | 678.5288 | 773.2493 | 855.4795 | 916.8219 | 971.5233 | 992.9342 | 1001.1918 | 989.7808 | 970.526 | 928.2822 | 876.7342 | 801.8575 | 714.7589 | 615.9123 | 507.1973 | 376.9699 | 241.1836 | 143.3123 | 60.9233 | 25.9233 | 7.0356 | 2.2986 | 2.0795 | 2.0877 | 2.1562 | 2.2795 | 2.5068 | 2.537 | 2.5589 | 2.5562 | 2.5644 |
| Slower Growth | NNSW - Essential Energy | 2031-32 | 3.6967 | 3.7459 | 3.7213 | 3.7404 | 3.7377 | 3.776 | 3.7923 | 3.8005 | 3.776 | 3.7432 | 5.2678 | 19.041 | 60.306 | 145.0956 | 282.388 | 438.8552 | 585.6366 | 717.3443 | 828.7978 | 918.0847 | 980.4563 | 1033.8197 | 1068.2951 | 1076.7896 | 1060.3361 | 1021.2596 | 982.8825 | 924.8962 | 845.7678 | 750.2486 | 637.8443 | 517.6913 | 379.6967 | 238.8169 | 125.8798 | 51.2869 | 14.9863 | 3.653 | 2.1448 | 1.8962 | 1.929 | 1.9098 | 2.0847 | 2.276 | 2.3361 | 2.3552 | 2.3525 | 2.3579 |
| Slower Growth | NNSW - Essential Energy | 2032-33 | 3.8219 | 3.7781 | 3.7836 | 3.9151 | 3.9918 | 4.1918 | 4.2438 | 4.2438 | 4.2438 | 4.2219 | 5.4603 | 19.7562 | 61.1589 | 140.063 | 264.4849 | 412.8438 | 555.3315 | 684.9178 | 796.3644 | 885.2877 | 948.5096 | 1000.8822 | 1032.2 | 1036.6658 | 1016.8904 | 977.4384 | 939.1425 | 877.6301 | 798.8082 | 704.537 | 599.7068 | 488.0904 | 356.1342 | 224.0164 | 115.1452 | 47.2164 | 14.3863 | 3.5671 | 2.1616 | 1.9781 | 1.9726 | 2.0082 | 2.0438 | 2.1973 | 2.1973 | 2.1973 | 2.1973 | 2.2027 |
| Slower Growth | NNSW - Essential Energy | 2033-34 | 4.5507 | 4.7123 | 4.7123 | 4.7452 | 4.8685 | 4.9644 | 4.9836 | 5 | 5.0027 | 5.0055 | 6.2548 | 20.2 | 61.1288 | 145.7288 | 287.6822 | 458.9315 | 621.6575 | 770.1123 | 895.9918 | 997.8 | 1066.8932 | 1124.2356 | 1160.8712 | 1167.1781 | 1149.4849 | 1104.8027 | 1065.9534 | 1006.5205 | 923.474 | 816.4548 | 695.7726 | 564.7123 | 413.1808 | 257.6767 | 128.6822 | 52.3315 | 16.4164 | 4.7507 | 3.3589 | 3.2137 | 3.1041 | 3.1808 | 3.2274 | 3.4466 | 3.4849 | 3.4822 | 3.474 | 3.4274 |
| Slower Growth | NNSW - Essential Energy | 2034-35 | 8.2329 | 8.274 | 8.274 | 8.3726 | 8.611 | 8.7863 | 8.8384 | 8.9233 | 8.9397 | 8.9014 | 9.3918 | 23.3589 | 64 | 148.1644 | 290.1918 | 463.5041 | 626.2603 | 771.9397 | 894.2493 | 989.1151 | 1053.7068 | 1108.7425 | 1142.6438 | 1152.211 | 1138.2849 | 1096.6411 | 1053.5918 | 990.0685 | 909.2137 | 809.3123 | 690.1315 | 560.6493 | 410.2 | 256.9808 | 130.0849 | 55.2 | 18.3479 | 7.1205 | 5.0603 | 4.6384 | 4.5562 | 4.6548 | 4.863 | 5.2027 | 5.3178 | 5.3178 | 5.3096 | 5.2795 |
| Slower Growth | NNSW - Essential Energy | 2035-36 | 9.8934 | 10.5437 | 10.5437 | 10.5437 | 10.5847 | 10.6885 | 10.8197 | 10.8251 | 10.8251 | 10.7377 | 11.8197 | 29.3087 | 74.0628 | 158.7459 | 297.6913 | 462.7896 | 616.6503 | 753.4016 | 870.0464 | 959.8279 | 1016.9699 | 1063.9918 | 1094.724 | 1100.959 | 1087.6612 | 1052.3251 | 1010.2923 | 951.0055 | 872.7705 | 774.4153 | 663.388 | 545.6967 | 403.9563 | 254.6421 | 129.4372 | 56.2678 | 20.3169 | 7.5246 | 5.7486 | 5.3251 | 5.2951 | 5.5765 | 5.8005 | 6.4098 | 6.4918 | 6.5055 | 6.5055 | 6.571 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
