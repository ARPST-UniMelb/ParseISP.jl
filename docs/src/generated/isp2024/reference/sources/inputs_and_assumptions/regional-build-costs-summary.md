```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/regional_build_costs_summary.jl"
```

# 2024 ISP: Regional Build Costs Summary

## What this is

`Regional Build Costs Summary`. Summary (calculated) of regional build costs for a selectable scenario / technology.


## How it is read

### Source notes 1

Text source ranges: title `Regional Build Costs Summary!B2:B2`; notes `Regional Build Costs Summary!B3:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_text_01_title =
    read_source_range("Regional Build Costs Summary", "B2:B2");
regional_build_costs_summary_text_01_notes = [
    read_source_range("Regional Build Costs Summary", cell_range) for
    cell_range in ["B3:B5"]
];
````

```@raw html
</details>
```

### Large-scale renewables — technology and scenario drop-down selection

Table set ranges: title `Regional Build Costs Summary!B7:B7`; notes none; table `Regional Build Costs Summary!B9:C10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_large_scale_renewables_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — technology and scenario drop-down selection";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B9:C10",
)
show_table(regional_build_costs_summary_large_scale_renewables_selection)
````

```@raw html
</details>
```

Large-scale renewables — technology and scenario drop-down selection: 1 rows × 2 columns [Regional Build Costs Summary!B9:C10]

| Technology: | Scenario: |
|:--|:--|
| Solar Thermal (15hrs Storage) | Green Energy Exports |


### Large-scale renewables — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)

Table set ranges: title none; notes `Regional Build Costs Summary!B2:B4`; table `Regional Build Costs Summary!B12:AM55`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_large_scale_renewables_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — regional build costs (\\\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)";
    title_range = nothing,
    note_ranges = ["B2:B4"],
    table_range = "B12:AM55",
)
show_table(regional_build_costs_summary_large_scale_renewables_build_costs)
````

```@raw html
</details>
```

Large-scale renewables — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10): 43 rows × 38 columns [Regional Build Costs Summary!B12:AM55] (showing first 10 of 43 rows)

| Technology type | Cost scenario | Candidate REZ | Sub-region | Cost zone | Locational cost factor | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Solar Thermal (15hrs Storage) | Green Energy Exports | Far North QLD | NQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | North Qld Clean Energy Hub | NQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Northern Qld | NQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Isaac | CQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Barcaldine | CQ | QLD Medium | 1.0694 | 7461.399 | 7281.868 | 7039.444 | 6747.8491 | 6480.2679 | 6274.4362 | 6076.6091 | 5850.1942 | 5622.6358 | 5427.0957 | 5283.0135 | 5146.9359 | 5032.585 | 4914.8035 | 4815.3182 | 4714.6893 | 4620.9216 | 4503.1401 | 4385.3586 | 4253.855 | 4141.7911 | 4025.1532 | 3932.5289 | 3844.4787 | 3773.5811 | 3706.114 | 3643.221 | 3581.4715 | 3530.0136 | 3479.6992 | 3429.3848 | 3380.2138 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Fitzroy | CQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Wide Bay | SQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Darling Downs | SQ | QLD Low | 1 | 6977.1825 | 6809.3024 | 6582.6108 | 6309.9393 | 6059.7231 | 5867.2491 | 5682.2602 | 5470.5388 | 5257.7481 | 5074.8978 | 4940.166 | 4812.9193 | 4705.9893 | 4595.8514 | 4502.8223 | 4408.7239 | 4321.0413 | 4210.9034 | 4100.7655 | 3977.796 | 3873.0046 | 3763.936 | 3677.3227 | 3594.9866 | 3528.69 | 3465.6013 | 3406.7898 | 3349.0476 | 3300.9291 | 3253.8799 | 3206.8307 | 3160.8508 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | Banana | CQ | QLD Medium | 1.0694 | 7461.399 | 7281.868 | 7039.444 | 6747.8491 | 6480.2679 | 6274.4362 | 6076.6091 | 5850.1942 | 5622.6358 | 5427.0957 | 5283.0135 | 5146.9359 | 5032.585 | 4914.8035 | 4815.3182 | 4714.6893 | 4620.9216 | 4503.1401 | 4385.3586 | 4253.855 | 4141.7911 | 4025.1532 | 3932.5289 | 3844.4787 | 3773.5811 | 3706.114 | 3643.221 | 3581.4715 | 3530.0136 | 3479.6992 | 3429.3848 | 3380.2138 |
| Solar Thermal (15hrs Storage) | Green Energy Exports | North West NSW | NNSW | NSW Medium | 1.0599 | 7395.1157 | 7217.1796 | 6976.9092 | 6687.9047 | 6422.7005 | 6218.6973 | 6022.6276 | 5798.2241 | 5572.6872 | 5378.8842 | 5236.0819 | 5101.2132 | 4987.8781 | 4871.1429 | 4772.5414 | 4672.8065 | 4579.8717 | 4463.1365 | 4346.4014 | 4216.066 | 4104.9976 | 3989.3958 | 3897.5943 | 3810.3263 | 3740.0585 | 3673.1908 | 3610.8565 | 3549.6556 | 3498.6548 | 3448.7873 | 3398.9199 | 3350.1858 |


### Technology helper list

Source block: role `helper`; range `Regional Build Costs Summary!AY18:AY39`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_helper =
    read_source_range("Regional Build Costs Summary", "AY18:AY39");
````

```@raw html
</details>
```

### Thermal generation and storage — technology and scenario drop-down selection

Table set ranges: title `Regional Build Costs Summary!B58:B58`; notes none; table `Regional Build Costs Summary!B60:C61`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_thermal_generation_and_storage_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Thermal generation and storage — technology and scenario drop-down selection";
    title_range = "B58:B58",
    note_ranges = String[],
    table_range = "B60:C61",
)
show_table(regional_build_costs_summary_thermal_generation_and_storage_selection)
````

```@raw html
</details>
```

Thermal generation and storage — technology and scenario drop-down selection: 1 rows × 2 columns [Regional Build Costs Summary!B60:C61]

| Technology: | Scenario: |
|:--|:--|
| Pumped Hydro (8hrs storage) | Progressive Change |


### Thermal generation and storage — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)

Table set ranges: title none; notes `Regional Build Costs Summary!B2:B4`; table `Regional Build Costs Summary!B63:AM75`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
regional_build_costs_summary_thermal_generation_and_storage_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Thermal generation and storage — regional build costs (\\\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)";
    title_range = nothing,
    note_ranges = ["B2:B4"],
    table_range = "B63:AM75",
)
show_table(regional_build_costs_summary_thermal_generation_and_storage_build_costs)
````

```@raw html
</details>
```

Thermal generation and storage — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61): 12 rows × 38 columns [Regional Build Costs Summary!B63:AM75] (showing first 10 of 12 rows)

| Technology type | Cost scenario | REZ | Sub-region | Cost zone | Locational cost factor | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Pumped Hydro (8hrs storage) | Progressive Change | - | NQ | QLD Low | 1.01 | 3389.018 | 3323.1385 | 3259.4189 | 3195.6993 | 3131.9797 | 3066.1001 | 3000.2206 | 2933.261 | 2867.3814 | 2864.1414 | 2859.8215 | 2856.5815 | 2853.3415 | 2850.1015 | 2846.8615 | 2843.6216 | 2840.3816 | 2837.1416 | 2833.9016 | 2829.5817 | 2825.2617 | 2820.9417 | 2816.6217 | 2812.3018 | 2807.9818 | 2803.6618 | 2799.3419 | 2796.1019 | 2791.7819 | 2786.3819 | 2782.062 | 2776.662 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | CQ | QLD Low | 1.01 | 3389.018 | 3323.1385 | 3259.4189 | 3195.6993 | 3131.9797 | 3066.1001 | 3000.2206 | 2933.261 | 2867.3814 | 2864.1414 | 2859.8215 | 2856.5815 | 2853.3415 | 2850.1015 | 2846.8615 | 2843.6216 | 2840.3816 | 2837.1416 | 2833.9016 | 2829.5817 | 2825.2617 | 2820.9417 | 2816.6217 | 2812.3018 | 2807.9818 | 2803.6618 | 2799.3419 | 2796.1019 | 2791.7819 | 2786.3819 | 2782.062 | 2776.662 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | SQ | QLD Low | 1.114 | 3737.9862 | 3665.323 | 3595.0422 | 3524.7614 | 3454.4806 | 3381.8174 | 3309.1542 | 3235.2997 | 3162.6365 | 3159.0629 | 3154.2981 | 3150.7245 | 3147.1509 | 3143.5773 | 3140.0037 | 3136.4301 | 3132.8565 | 3129.2829 | 3125.7093 | 3120.9445 | 3116.1797 | 3111.4149 | 3106.6501 | 3101.8853 | 3097.1205 | 3092.3557 | 3087.5909 | 3084.0173 | 3079.2525 | 3073.2965 | 3068.5317 | 3062.5757 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | GG | QLD Low | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | NNSW | NSW Low | 0.881 | 2956.1633 | 2898.698 | 2843.1169 | 2787.5357 | 2731.9546 | 2674.4893 | 2617.0241 | 2558.6168 | 2501.1515 | 2498.3254 | 2494.5571 | 2491.731 | 2488.9048 | 2486.0787 | 2483.2525 | 2480.4263 | 2477.6002 | 2474.774 | 2471.9479 | 2468.1796 | 2464.4114 | 2460.6432 | 2456.875 | 2453.1068 | 2449.3386 | 2445.5704 | 2441.8022 | 2438.976 | 2435.2078 | 2430.4975 | 2426.7293 | 2422.019 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | CNSW | NSW Low | 1.025 | 3439.35 | 3372.492 | 3307.8261 | 3243.1602 | 3178.4942 | 3111.6363 | 3044.7783 | 2976.8243 | 2909.9663 | 2906.6782 | 2902.2941 | 2899.006 | 2895.7179 | 2892.4298 | 2889.1417 | 2885.8536 | 2882.5655 | 2879.2774 | 2875.9893 | 2871.6051 | 2867.221 | 2862.8369 | 2858.4528 | 2854.0686 | 2849.6845 | 2845.3004 | 2840.9162 | 2837.6281 | 2833.244 | 2827.7638 | 2823.3797 | 2817.8996 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | SNSW | NSW Medium | 1.044 | 3503.1038 | 3435.0065 | 3369.1419 | 3303.2773 | 3237.4127 | 3169.3154 | 3101.2181 | 3032.0044 | 2963.9071 | 2960.5581 | 2956.0927 | 2952.7436 | 2949.3946 | 2946.0455 | 2942.6965 | 2939.3474 | 2935.9984 | 2932.6493 | 2929.3003 | 2924.8349 | 2920.3695 | 2915.9041 | 2911.4387 | 2906.9733 | 2902.5079 | 2898.0425 | 2893.5771 | 2890.2281 | 2885.7627 | 2880.1809 | 2875.7155 | 2870.1338 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | SNW | NSW Low | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | VIC | VIC Low | 1 | 3355.4634 | 3290.2361 | 3227.1474 | 3164.0587 | 3100.97 | 3035.7427 | 2970.5154 | 2904.2188 | 2838.9915 | 2835.7836 | 2831.5064 | 2828.2985 | 2825.0906 | 2821.8827 | 2818.6748 | 2815.4669 | 2812.259 | 2809.0511 | 2805.8432 | 2801.566 | 2797.2888 | 2793.0116 | 2788.7344 | 2784.4572 | 2780.18 | 2775.9028 | 2771.6256 | 2768.4177 | 2764.1405 | 2758.794 | 2754.5168 | 2749.1703 |
| Pumped Hydro (8hrs storage) | Progressive Change | - | CSA | SA Low | 1.351 | 4533.2311 | 4445.109 | 4359.8761 | 4274.6433 | 4189.4105 | 4101.2884 | 4013.1663 | 3923.5996 | 3835.4775 | 3831.1436 | 3825.3651 | 3821.0313 | 3816.6974 | 3812.3635 | 3808.0297 | 3803.6958 | 3799.3619 | 3795.028 | 3790.6942 | 3784.9157 | 3779.1372 | 3773.3587 | 3767.5802 | 3761.8017 | 3756.0232 | 3750.2447 | 3744.4662 | 3740.1323 | 3734.3538 | 3727.1307 | 3721.3522 | 3714.1291 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
