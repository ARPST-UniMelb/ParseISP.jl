```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/aggregated_energy_storages.jl"
```

# 2026 ISP: Aggregated energy storages

## What this is

The `Aggregated energy storages` worksheet gives the power and energy of the customer batteries that a retailer or aggregator operates as a virtual power plant (VPP).
These batteries are part of the batteries in [`Embedded energy storages`](embedded-energy-storages.md), so adding the two worksheets counts them twice.
The `VPP_CER_<subregion>` rows of `ESS` already contain these batteries, together with the vehicle batteries in [`EV V2G`](ev-v2g.md).
The energy already includes the loss of capacity as batteries age, 1.6% per year ([`Storage properties!B19`](storage-properties.md)), so reducing it again counts the ageing twice.
The `WEM` rows are for Western Australia, which is not in the NEM.
[Demand and distributed resources](../../../../shared/source-material/demand-and-distributed-resources.md) explains the subject and how ParseISP uses it.


## How it is read

### Forecast mapping

The table is in `Aggregated energy storages!B8:E9`, and its title is in `B7:E7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_forecast_mapping = parse_table_set(
    "Aggregated energy storages",
    "Forecast mapping";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(aggregated_energy_storages_forecast_mapping)
````

```@raw html
</details>
```

Forecast mapping: 1 rows × 4 columns [Aggregated energy storages!B8:E9]

| Mapping field | Slower Growth | Step Change | Accelerated Transition |
|:--|:--|:--|:--|
| Source | CSIRO | AEMO | AEMO |


### Aggregated embedded energy storages (small-scale batteries, MW)

The table is in `Aggregated energy storages!B14:AH62`, its title is in `B11:AH11`, and its notes are in `Q2:R2`, `B3:B4`, and `B12:AH12`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_aggregated_energy_storage_capacity = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW)";
    title_range = "B11:AH11",
    note_ranges = ["Q2:R2", "B3:B4", "B12:AH12"],
    table_range = "B14:AH62",
)
show_table(aggregated_energy_storages_aggregated_energy_storage_capacity)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, MW): 48 rows × 33 columns [Aggregated energy storages!B14:AH62] (showing first 10 of 48 rows)

| Subregion | Region | Scenario | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW | NSW | Slower Growth | 25.5387 | 29.1995 | 32.5226 | 35.9307 | 40.3205 | 44.2306 | 48.5664 | 49.5793 | 51.0755 | 52.6887 | 55.6956 | 58.7272 | 61.436 | 65.6598 | 68.9287 | 75.1162 | 81.2341 | 84.9297 | 87.3905 | 89.8789 | 92.2981 | 94.7281 | 97.1708 | 99.6283 | 102.1292 | 103.0871 | 103.9998 | 104.9177 | 105.8146 | 106.7159 |
| NNSW | NSW | Slower Growth | 33.5038 | 38.2116 | 42.4352 | 46.7389 | 52.304 | 57.2985 | 62.8369 | 64.0715 | 65.9383 | 67.9647 | 71.7949 | 75.6578 | 79.1061 | 84.5096 | 88.6837 | 96.6159 | 104.4527 | 109.1694 | 112.2994 | 115.4612 | 118.521 | 121.5794 | 124.6374 | 127.695 | 130.7875 | 131.8856 | 132.9096 | 133.9277 | 134.9083 | 135.8858 |
| SNSW | NSW | Slower Growth | 39.7355 | 45.4471 | 50.6417 | 55.9769 | 62.8603 | 68.9799 | 75.7655 | 77.3607 | 79.7099 | 82.2398 | 86.9477 | 91.6932 | 95.9347 | 102.5448 | 107.6592 | 117.3383 | 126.909 | 132.6915 | 136.5416 | 140.4359 | 144.2275 | 148.0391 | 151.8757 | 155.7404 | 159.6782 | 161.2096 | 162.6744 | 164.1509 | 165.5976 | 167.0537 |
| SNW | NSW | Slower Growth | 154.5421 | 177.023 | 197.6427 | 218.9598 | 246.6141 | 271.0306 | 298.1259 | 304.7475 | 314.348 | 324.6494 | 343.5951 | 362.708 | 379.8543 | 406.44 | 427.0747 | 465.925 | 504.3959 | 527.8048 | 543.51 | 559.4294 | 575.0376 | 590.8027 | 606.7721 | 622.9622 | 639.5662 | 646.6613 | 653.5908 | 660.6582 | 667.6919 | 674.8444 |
| CQ | QLD | Slower Growth | 9.136 | 11.4409 | 13.9188 | 16.4585 | 19.4645 | 20.1368 | 20.9444 | 21.7726 | 22.7863 | 24.7238 | 28.0381 | 30.2183 | 32.7086 | 36.533 | 39.4809 | 43.4482 | 47.1719 | 50.0393 | 52.132 | 54.2856 | 56.3785 | 58.8357 | 61.8056 | 64.9467 | 68.1296 | 69.8919 | 71.2615 | 72.6927 | 73.9849 | 75.2048 |
| GG | QLD | Slower Growth | 1.2061 | 1.4996 | 1.8133 | 2.1335 | 2.5341 | 2.6171 | 2.7171 | 2.8207 | 2.9489 | 3.2028 | 3.6441 | 3.9284 | 4.2551 | 4.7628 | 5.1498 | 5.6746 | 6.1636 | 6.5361 | 6.8023 | 7.0761 | 7.3425 | 7.6564 | 8.0405 | 8.4474 | 8.8594 | 9.0859 | 9.2592 | 9.4406 | 9.603 | 9.7554 |
| NQ | QLD | Slower Growth | 14.2361 | 17.7854 | 21.6062 | 25.5116 | 30.2086 | 31.2512 | 32.5044 | 33.787 | 35.3656 | 38.3984 | 43.5949 | 47.0069 | 50.91 | 56.911 | 61.5386 | 67.7717 | 73.6257 | 78.1435 | 81.4513 | 84.8574 | 88.1468 | 92.0062 | 96.6723 | 101.6045 | 106.5985 | 109.3666 | 111.5171 | 113.7649 | 115.7954 | 117.7134 |
| SQ | QLD | Slower Growth | 69.9096 | 87.1718 | 105.7273 | 124.6973 | 147.9012 | 152.9716 | 159.0756 | 165.3592 | 173.1099 | 188.1064 | 213.8978 | 230.7859 | 250.146 | 279.9768 | 302.9507 | 333.9335 | 362.9894 | 385.3756 | 401.6987 | 418.4987 | 434.7558 | 453.8219 | 476.931 | 501.3556 | 526.0749 | 539.7797 | 550.3758 | 561.4394 | 571.3964 | 580.7734 |
| CSA | SA | Slower Growth | 127.5429 | 136.6092 | 143.407 | 148.2132 | 152.4502 | 158.2183 | 163.3211 | 170.0052 | 176.1575 | 183.4607 | 191.2784 | 200.0521 | 207.7825 | 222.2791 | 234.0274 | 250.5448 | 265.1694 | 278.2962 | 286.5912 | 296.1631 | 304.1879 | 313.3869 | 321.3843 | 330.5531 | 338.5378 | 341.1024 | 343.5511 | 346.2217 | 348.5572 | 350.6974 |
| NSA | SA | Slower Growth | 7.1945 | 7.7167 | 8.1153 | 8.4021 | 8.6474 | 9.0049 | 9.3275 | 9.74 | 10.1228 | 10.5742 | 11.0534 | 11.5892 | 12.0661 | 12.9199 | 13.6238 | 14.5952 | 15.4629 | 16.2558 | 16.781 | 17.3831 | 17.8952 | 18.4787 | 18.994 | 19.5814 | 20.1016 | 20.2988 | 20.4911 | 20.6967 | 20.885 | 21.0636 |


### Aggregated embedded energy storages (small-scale batteries, degraded MWh)

The table is in `Aggregated energy storages!B68:AH116`, its title is in `B65:AH65`, and its notes are in `Q2:R2`, `B3:B4`, and `B66:AH66`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aggregated_energy_storages_aggregated_energy_storage_degraded_energy = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh)";
    title_range = "B65:AH65",
    note_ranges = ["Q2:R2", "B3:B4", "B66:AH66"],
    table_range = "B68:AH116",
)
show_table(aggregated_energy_storages_aggregated_energy_storage_degraded_energy)
````

```@raw html
</details>
```

Aggregated embedded energy storages (small-scale batteries, degraded MWh): 48 rows × 33 columns [Aggregated energy storages!B68:AH116] (showing first 10 of 48 rows)

| Subregion | Region | Scenario | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW | NSW | Slower Growth | 55.9964 | 62.9885 | 68.0645 | 73.1037 | 80.6787 | 87.6695 | 91.8145 | 92.4613 | 93.0961 | 94.5425 | 99.831 | 105.0606 | 109.3646 | 117.3598 | 122.7569 | 135.363 | 147.5542 | 153.4534 | 156.1277 | 158.7843 | 161.1904 | 163.544 | 165.8636 | 168.1498 | 170.4776 | 170.2319 | 169.8898 | 169.5785 | 169.2315 | 168.9125 |
| NNSW | NSW | Slower Growth | 73.495 | 82.4562 | 88.8321 | 95.1186 | 104.6967 | 113.6363 | 118.8753 | 119.5898 | 120.3031 | 122.0951 | 128.8621 | 135.547 | 141.0286 | 151.2794 | 158.1771 | 174.3724 | 190.0212 | 197.5549 | 200.9382 | 204.2903 | 207.3019 | 210.2237 | 213.0767 | 215.8577 | 218.6627 | 218.138 | 217.4722 | 216.8341 | 216.1422 | 215.4811 |
| SNSW | NSW | Slower Growth | 87.1501 | 98.0543 | 105.9875 | 113.8763 | 125.76 | 136.6991 | 143.1959 | 144.2285 | 145.2392 | 147.5109 | 155.7856 | 163.9686 | 170.7085 | 183.2185 | 191.6627 | 211.3777 | 230.4443 | 239.6732 | 243.8568 | 248.0158 | 251.7931 | 255.4937 | 259.1487 | 262.7594 | 266.4426 | 266.1135 | 265.6383 | 265.2146 | 264.7375 | 264.3061 |
| SNW | NSW | Slower Growth | 339.2367 | 382.117 | 413.6467 | 445.2482 | 493.0935 | 536.7007 | 562.8586 | 567.4606 | 571.9523 | 581.3137 | 614.4475 | 647.2856 | 674.5359 | 724.7282 | 758.7676 | 837.6671 | 914.0812 | 951.3976 | 968.602 | 985.8028 | 1001.6477 | 1017.2996 | 1032.9271 | 1048.5419 | 1064.6144 | 1064.8614 | 1064.6268 | 1064.6826 | 1064.5968 | 1064.7544 |
| CQ | QLD | Slower Growth | 20.0426 | 24.6427 | 29.1309 | 33.7135 | 38.7587 | 39.485 | 40.5273 | 41.2769 | 42.436 | 46.1561 | 53.2377 | 57.2521 | 62.0474 | 70.0755 | 75.7552 | 83.8622 | 91.0752 | 96.1195 | 99.1109 | 102.1701 | 104.9928 | 108.4864 | 113.3266 | 118.4791 | 123.6149 | 126.0134 | 127.3903 | 128.8986 | 130.0336 | 130.9688 |
| GG | QLD | Slower Growth | 2.6678 | 3.2512 | 3.8122 | 4.3827 | 5.0522 | 5.1359 | 5.2625 | 5.351 | 5.4942 | 5.9871 | 6.9385 | 7.4667 | 8.1021 | 9.1769 | 9.9293 | 11.0104 | 11.9654 | 12.6251 | 13.004 | 13.391 | 13.7489 | 14.1956 | 14.8264 | 15.4992 | 16.1698 | 16.4808 | 16.654 | 16.8449 | 16.9852 | 17.0985 |
| NQ | QLD | Slower Growth | 31.2866 | 38.3616 | 45.2596 | 52.2844 | 60.1617 | 61.2831 | 62.9053 | 64.0603 | 65.8734 | 71.7192 | 82.8503 | 89.16 | 96.7066 | 109.3388 | 118.2909 | 131.0681 | 142.4528 | 150.4521 | 155.2443 | 160.1487 | 164.6255 | 170.1525 | 177.7937 | 185.9162 | 193.9999 | 197.779 | 199.9494 | 202.3247 | 204.1158 | 205.5941 |
| SQ | QLD | Slower Growth | 154.0256 | 188.3962 | 221.7804 | 255.7842 | 294.6605 | 300.0423 | 307.9256 | 313.5521 | 322.4325 | 351.3979 | 406.7228 | 438.0048 | 475.4959 | 538.3647 | 582.8672 | 646.4488 | 703.0145 | 742.6714 | 766.2643 | 790.4013 | 812.5211 | 839.8307 | 877.7364 | 918.0415 | 958.1499 | 976.9481 | 987.6793 | 999.4112 | 1008.1933 | 1015.3881 |
| CSA | SA | Slower Growth | 259.5256 | 274.3066 | 281.8081 | 285.9561 | 290.9317 | 297.4134 | 302.3601 | 308.9432 | 315.0624 | 323.8397 | 334.3121 | 346.1016 | 355.6974 | 381.0964 | 399.8732 | 429.2437 | 454.1182 | 473.7421 | 481.7328 | 491.611 | 498.2963 | 506.5726 | 512.6128 | 520.1863 | 525.6506 | 523.3053 | 520.7136 | 518.7239 | 515.9326 | 512.7024 |
| NSA | SA | Slower Growth | 14.4203 | 15.274 | 15.7349 | 16.0055 | 16.2919 | 16.6944 | 17.0135 | 17.4268 | 17.8123 | 18.3496 | 18.9789 | 19.6839 | 20.2647 | 21.718 | 22.811 | 24.4901 | 25.9237 | 27.0781 | 27.59 | 28.2127 | 28.6483 | 29.1766 | 29.5783 | 30.0702 | 30.4425 | 30.3578 | 30.2601 | 30.1954 | 30.0869 | 29.9543 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
