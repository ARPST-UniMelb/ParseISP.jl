```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/appliance_uptake_forecasts.jl"
```

# 2026 ISP: Appliance Uptake Forecasts

## What this is

The `Appliance Uptake Forecasts` worksheet gives the change in household electricity use since FY2024–25 that comes from the number, size, and use of appliances, so a negative value is a decrease (`Appliance Uptake Forecasts!B11`).
The values leave out efficiency gains and the change from gas to electricity, which AEMO forecasts separately in [`Energy Efficiency`](energy-efficiency.md) and [`Electrification`](electrification.md) ([Electricity Demand Forecasting Methodology, pp. 78–79](../../../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=78)).
AEMO uses the values to forecast the growth of demand, so the demand schedules already include their effect ([Growth, heating, and cooling](../../demand-components.md#Growth,-heating,-and-cooling)).
The `WEM` rows are for Western Australia, which is not in the NEM, and in Accelerated Transition they are based on another scenario, Green Energy Exports (`Appliance Uptake Forecasts!B39`).


## How it is read

### Residential appliance uptake forecasts (TWh) — Slower Growth

The table is in `Appliance Uptake Forecasts!B14:AG20`, its title is in `B13:AG13`, and its notes are in `B3:B6`, `B8`, and `B10:B11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
appliance_uptake_forecasts_residential_appliance_uptake_slower_growth = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Slower Growth";
    title_range = "B13:AG13",
    note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
    table_range = "B14:AG20",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_slower_growth)
````

```@raw html
</details>
```

Residential appliance uptake forecasts (TWh) — Slower Growth: 6 rows × 32 columns [Appliance Uptake Forecasts!B14:AG20]

| Value 1 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0 | -0.1402 | -0.1324 | -0.1406 | -0.1707 | -0.2118 | -0.261 | -0.3122 | -0.3501 | -0.3684 | -0.3756 | -0.3824 | -0.3899 | -0.3929 | -0.3855 | -0.3645 | -0.3704 | -0.3656 | -0.3607 | -0.3555 | -0.3501 | -0.3445 | -0.3387 | -0.3326 | -0.3263 | -0.3198 | -0.313 | -0.3061 | -0.2989 | -0.2915 | -0.2839 |
| QLD | 0 | -0.1194 | -0.131 | -0.1526 | -0.1874 | -0.2284 | -0.2744 | -0.3207 | -0.3566 | -0.3781 | -0.3865 | -0.3909 | -0.394 | -0.3928 | -0.383 | -0.363 | -0.3634 | -0.3553 | -0.3468 | -0.3379 | -0.3286 | -0.3189 | -0.3088 | -0.2983 | -0.2873 | -0.2758 | -0.2639 | -0.2516 | -0.2388 | -0.2255 | -0.2118 |
| SA | 0 | -0.0157 | -0.0009 | 0.0104 | 0.0183 | 0.0244 | 0.0286 | 0.0321 | 0.0388 | 0.0518 | 0.0691 | 0.089 | 0.1112 | 0.1366 | 0.1662 | 0.2008 | 0.2254 | 0.2543 | 0.2835 | 0.313 | 0.3429 | 0.3729 | 0.4033 | 0.434 | 0.4648 | 0.496 | 0.5274 | 0.559 | 0.5908 | 0.6229 | 0.6552 |
| TAS | 0 | -0.0114 | -0.0061 | -0.0023 | 0 | 0.0021 | 0.0037 | 0.0059 | 0.0109 | 0.0192 | 0.0304 | 0.0431 | 0.0572 | 0.073 | 0.0905 | 0.1101 | 0.1253 | 0.1424 | 0.1596 | 0.1769 | 0.1943 | 0.2117 | 0.2293 | 0.2469 | 0.2646 | 0.2824 | 0.3003 | 0.3183 | 0.3363 | 0.3544 | 0.3726 |
| VIC | 0 | -0.0797 | -0.0676 | -0.0701 | -0.0914 | -0.1263 | -0.1751 | -0.2235 | -0.2611 | -0.2843 | -0.2971 | -0.3063 | -0.3152 | -0.3204 | -0.3174 | -0.3055 | -0.3129 | -0.3126 | -0.3122 | -0.3117 | -0.311 | -0.3103 | -0.3094 | -0.3083 | -0.3071 | -0.3057 | -0.3042 | -0.3025 | -0.3006 | -0.2986 | -0.2964 |
| WEM | 0 | -0.045 | -0.0559 | -0.07 | -0.0872 | -0.1052 | -0.1234 | -0.1408 | -0.1543 | -0.1624 | -0.1675 | -0.172 | -0.177 | -0.1815 | -0.1841 | -0.1845 | -0.1896 | -0.193 | -0.1963 | -0.1997 | -0.2032 | -0.2066 | -0.2101 | -0.2136 | -0.2171 | -0.2206 | -0.2241 | -0.2277 | -0.2313 | -0.235 | -0.2376 |


### Residential appliance uptake forecasts (TWh) — Step Change

The table is in `Appliance Uptake Forecasts!B23:AG29`, its title is in `B22:AG22`, and its notes are in `B3:B6`, `B8`, and `B10:B11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
appliance_uptake_forecasts_residential_appliance_uptake_step_change = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Step Change";
    title_range = "B22:AG22",
    note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
    table_range = "B23:AG29",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_step_change)
````

```@raw html
</details>
```

Residential appliance uptake forecasts (TWh) — Step Change: 6 rows × 32 columns [Appliance Uptake Forecasts!B23:AG29]

| Value 1 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0 | 0.0425 | 0.0767 | 0.1023 | 0.1219 | 0.1385 | 0.1548 | 0.1688 | 0.1803 | 0.192 | 0.2038 | 0.2158 | 0.2298 | 0.2458 | 0.2629 | 0.2814 | 0.2978 | 0.3157 | 0.334 | 0.3527 | 0.3718 | 0.3913 | 0.4112 | 0.4315 | 0.4523 | 0.4734 | 0.4949 | 0.5168 | 0.5391 | 0.5619 | 0.585 |
| QLD | 0 | 0.0151 | 0.0265 | 0.0341 | 0.0396 | 0.0452 | 0.0525 | 0.0607 | 0.0694 | 0.0801 | 0.0927 | 0.1074 | 0.1251 | 0.1455 | 0.1677 | 0.1918 | 0.2134 | 0.2371 | 0.2615 | 0.2866 | 0.3124 | 0.339 | 0.3663 | 0.3943 | 0.4231 | 0.4525 | 0.4827 | 0.5136 | 0.5452 | 0.5775 | 0.6105 |
| SA | 0 | 0.0238 | 0.045 | 0.0645 | 0.0839 | 0.103 | 0.1218 | 0.1399 | 0.1581 | 0.1782 | 0.201 | 0.2264 | 0.255 | 0.2867 | 0.3206 | 0.3574 | 0.3893 | 0.4239 | 0.459 | 0.4947 | 0.5308 | 0.5675 | 0.6047 | 0.6424 | 0.6805 | 0.7192 | 0.7584 | 0.7982 | 0.8384 | 0.8792 | 0.9205 |
| TAS | 0 | 0.0098 | 0.0193 | 0.0281 | 0.0369 | 0.0462 | 0.0558 | 0.0662 | 0.0781 | 0.0915 | 0.1066 | 0.1232 | 0.1414 | 0.1611 | 0.1817 | 0.2034 | 0.223 | 0.2437 | 0.2645 | 0.2855 | 0.3067 | 0.3279 | 0.3494 | 0.3709 | 0.3926 | 0.4145 | 0.4366 | 0.4588 | 0.4812 | 0.5037 | 0.5265 |
| VIC | 0 | 0.0382 | 0.0692 | 0.0907 | 0.1047 | 0.1113 | 0.1094 | 0.1085 | 0.1086 | 0.1107 | 0.1148 | 0.1203 | 0.1282 | 0.1381 | 0.1492 | 0.1617 | 0.1717 | 0.1833 | 0.1951 | 0.2073 | 0.2199 | 0.2327 | 0.2459 | 0.2594 | 0.2732 | 0.2873 | 0.3018 | 0.3166 | 0.3317 | 0.3471 | 0.3629 |
| WEM | 0 | -0.0027 | -0.0077 | -0.0142 | -0.0204 | -0.0256 | -0.029 | -0.0313 | -0.0327 | -0.0334 | -0.0339 | -0.0344 | -0.0349 | -0.0353 | -0.0358 | -0.0363 | -0.0368 | -0.0373 | -0.0379 | -0.0384 | -0.0389 | -0.0394 | -0.0399 | -0.0404 | -0.0409 | -0.0414 | -0.0419 | -0.0425 | -0.043 | -0.0435 | -0.0437 |


### Residential appliance uptake forecasts (TWh) — Accelerated Transition

The table is in `Appliance Uptake Forecasts!B32:AG38`, its title is in `B31:AG31`, and its notes are in `B3:B6`, `B8`, `B10:B11`, `B38`, and `B39`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition =
    parse_table_set(
        "Appliance Uptake Forecasts",
        "Residential appliance uptake forecasts (TWh) — Accelerated Transition";
        title_range = "B31:AG31",
        note_ranges = ["B3:B6", "B8:B8", "B10:B11", "B38:B38", "B39:B39"],
        table_range = "B32:AG38",
    )
show_table(appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition)
````

```@raw html
</details>
```

Residential appliance uptake forecasts (TWh) — Accelerated Transition: 6 rows × 32 columns [Appliance Uptake Forecasts!B32:AG38]

| Value 1 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0 | 0.3042 | 0.4653 | 0.5814 | 0.6734 | 0.7524 | 0.824 | 0.9031 | 1.0119 | 1.1537 | 1.3182 | 1.5003 | 1.6949 | 1.9027 | 2.1102 | 2.3045 | 2.5298 | 2.7526 | 2.9815 | 3.2166 | 3.4579 | 3.7054 | 3.9592 | 4.2192 | 4.4856 | 4.7582 | 5.0372 | 5.3226 | 5.6146 | 5.9132 | 6.2183 |
| QLD | 0 | 0.202 | 0.3036 | 0.378 | 0.4408 | 0.4983 | 0.5538 | 0.618 | 0.7051 | 0.8176 | 0.945 | 1.0852 | 1.2363 | 1.3984 | 1.5614 | 1.7188 | 1.8962 | 2.0742 | 2.2578 | 2.4472 | 2.6425 | 2.8437 | 3.0507 | 3.2635 | 3.4821 | 3.7067 | 3.937 | 4.1733 | 4.4155 | 4.6637 | 4.9179 |
| SA | 0 | 0.0792 | 0.1275 | 0.1664 | 0.2016 | 0.2348 | 0.2659 | 0.2984 | 0.3368 | 0.3841 | 0.4384 | 0.4993 | 0.5655 | 0.6373 | 0.7114 | 0.7855 | 0.8597 | 0.9361 | 1.0137 | 1.0926 | 1.1728 | 1.2544 | 1.3372 | 1.4214 | 1.5068 | 1.5935 | 1.6816 | 1.771 | 1.8617 | 1.9537 | 2.0471 |
| TAS | 0 | 0.04 | 0.0643 | 0.0838 | 0.1015 | 0.1189 | 0.1358 | 0.1547 | 0.1781 | 0.2064 | 0.2382 | 0.2732 | 0.3106 | 0.3508 | 0.3916 | 0.4322 | 0.4728 | 0.514 | 0.5557 | 0.5977 | 0.6401 | 0.683 | 0.7262 | 0.7697 | 0.8137 | 0.8581 | 0.903 | 0.9484 | 0.9942 | 1.0405 | 1.0872 |
| VIC | 0 | 0.2075 | 0.3233 | 0.4075 | 0.4735 | 0.5266 | 0.566 | 0.6143 | 0.6854 | 0.7828 | 0.8944 | 1.0198 | 1.1545 | 1.2991 | 1.4452 | 1.5836 | 1.7432 | 1.9026 | 2.0672 | 2.2372 | 2.4127 | 2.5935 | 2.7798 | 2.9714 | 3.1684 | 3.3709 | 3.5789 | 3.7922 | 4.0111 | 4.2356 | 4.4657 |
| WEM\* | 0 | 0.062 | 0.0646 | 0.0633 | 0.0612 | 0.0598 | 0.0599 | 0.0608 | 0.0617 | 0.0626 | 0.0636 | 0.0645 | 0.0655 | 0.0665 | 0.0675 | 0.0686 | 0.0696 | 0.0706 | 0.0717 | 0.0727 | 0.0738 | 0.0749 | 0.076 | 0.0771 | 0.0781 | 0.0792 | 0.0803 | 0.0814 | 0.0825 | 0.0836 | 0.0842 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
