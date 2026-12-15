```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/capacity_factors.jl"
```

# 2024 ISP: Capacity Factors

## What this is

`Capacity Factors`. Capacity factors for renewable generators in the renewable energy zones.


## How it is read

### Workbook description

Text source ranges: title `Capacity Factors !B2:B2`; notes `Capacity Factors !B3:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_description_title = read_source_range("Capacity Factors ", "B2:B2");
capacity_factors_description_notes =
    [read_source_range("Capacity Factors ", cell_range) for cell_range in ["B3:B5"]];
````

```@raw html
</details>
```

### Capacity factors for new large-scale renewables — Wind High

Table set ranges: title `Capacity Factors !B7:R7`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !B8:R48`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_wind_high = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Wind High";
    title_range = "B7:R7",
    note_ranges = ["B2:B5"],
    table_range = "B8:R48",
    header_rows = 2,
)
show_table(capacity_factors_wind_high)
````

```@raw html
</details>
```

Capacity factors for new large-scale renewables — Wind High: 39 rows × 17 columns [Capacity Factors !B8:R48] (showing first 10 of 39 rows)

| REZ ID | REZ Name | Region | Reference year (Financial year ending) — 2011 | Reference year (Financial year ending) — 2012 | Reference year (Financial year ending) — 2013 | Reference year (Financial year ending) — 2014 | Reference year (Financial year ending) — 2015 | Reference year (Financial year ending) — 2016 | Reference year (Financial year ending) — 2017 | Reference year (Financial year ending) — 2018 | Reference year (Financial year ending) — 2019 | Reference year (Financial year ending) — 2020 | Reference year (Financial year ending) — 2021 | Reference year (Financial year ending) — 2022 | Reference year (Financial year ending) — 2023 | Avg of ref years |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Q1 | Far North QLD | QLD | 0.4264 | 0.4626 | 0.4662 | 0.4913 | 0.4756 | 0.4323 | 0.4633 | 0.491 | 0.4867 | 0.4616 | 0.4436 | 0.4196 | 0.4195 | 0.4569 |
| Q2 | North Qld Clean Energy Hub | QLD | 0.4141 | 0.4219 | 0.4328 | 0.4544 | 0.4285 | 0.3911 | 0.4063 | 0.435 | 0.4478 | 0.4141 | 0.4109 | 0.3769 | 0.389 | 0.4171 |
| Q3 | Northern Qld | QLD | Resource limit of 0 MW | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| Q4 | Isaac | QLD | 0.3229 | 0.3238 | 0.3387 | 0.3671 | 0.3409 | 0.3294 | 0.3351 | 0.3371 | 0.3947 | 0.3333 | 0.3632 | 0.3529 | 0.3377 | 0.3444 |
| Q5 | Barcaldine | QLD | 0.3267 | 0.3124 | 0.3451 | 0.3441 | 0.3467 | 0.322 | 0.3154 | 0.3279 | 0.3578 | 0.3112 | 0.3228 | 0.3078 | 0.2985 | 0.326 |
| Q6 | Fitzroy | QLD | 0.3738 | 0.3762 | 0.3683 | 0.3735 | 0.3737 | 0.3538 | 0.3646 | 0.3515 | 0.4061 | 0.3446 | 0.3772 | 0.3611 | 0.3474 | 0.3671 |
| Q7 | Wide Bay | QLD | 0.2985 | 0.3027 | 0.302 | 0.2838 | 0.2918 | 0.2821 | 0.2807 | 0.2905 | 0.3059 | 0.2706 | 0.2859 | 0.2935 | 0.2856 | 0.2903 |
| Q8 | Darling Downs | QLD | 0.3817 | 0.3685 | 0.3716 | 0.3527 | 0.3805 | 0.3564 | 0.3509 | 0.3738 | 0.3936 | 0.363 | 0.3811 | 0.3955 | 0.3777 | 0.3728 |
| Q9 | Banana | QLD | 0.3043 | 0.2975 | 0.3018 | 0.2927 | 0.3029 | 0.2833 | 0.2889 | 0.2983 | 0.3198 | 0.2824 | 0.2959 | 0.2954 | 0.2826 | 0.2958 |
| N1 | North West NSW | NSW | Resource limit of 0 MW | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |


### Capacity factors for new large-scale renewables — Wind Medium

Table set ranges: title `Capacity Factors !T7:AJ7`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !T8:AJ48`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_wind_medium = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Wind Medium";
    title_range = "T7:AJ7",
    note_ranges = ["B2:B5"],
    table_range = "T8:AJ48",
    header_rows = 2,
)
show_table(capacity_factors_wind_medium)
````

```@raw html
</details>
```

Capacity factors for new large-scale renewables — Wind Medium: 39 rows × 17 columns [Capacity Factors !T8:AJ48] (showing first 10 of 39 rows)

| REZ ID | REZ Name | Region | Reference year (Financial year ending) — 2011 | Reference year (Financial year ending) — 2012 | Reference year (Financial year ending) — 2013 | Reference year (Financial year ending) — 2014 | Reference year (Financial year ending) — 2015 | Reference year (Financial year ending) — 2016 | Reference year (Financial year ending) — 2017 | Reference year (Financial year ending) — 2018 | Reference year (Financial year ending) — 2019 | Reference year (Financial year ending) — 2020 | Reference year (Financial year ending) — 2021 | Reference year (Financial year ending) — 2022 | Reference year (Financial year ending) — 2023 | Avg of ref years |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Q1 | Far North QLD | QLD | 0.401 | 0.4334 | 0.4467 | 0.4601 | 0.4498 | 0.4014 | 0.4226 | 0.4481 | 0.4408 | 0.4193 | 0.4043 | 0.3827 | 0.3828 | 0.4225 |
| Q2 | North Qld Clean Energy Hub | QLD | 0.3209 | 0.3295 | 0.3454 | 0.3722 | 0.3496 | 0.3116 | 0.3171 | 0.3306 | 0.3501 | 0.3178 | 0.3176 | 0.2997 | 0.296 | 0.3275 |
| Q3 | Northern Qld | QLD | Resource limit of 0 MW | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| Q4 | Isaac | QLD | 0.2929 | 0.2857 | 0.3019 | 0.3306 | 0.3009 | 0.2871 | 0.2973 | 0.2997 | 0.3453 | 0.2852 | 0.3148 | 0.3013 | 0.2942 | 0.3028 |
| Q5 | Barcaldine | QLD | 0.2989 | 0.2801 | 0.3142 | 0.3167 | 0.3131 | 0.2918 | 0.2862 | 0.3006 | 0.3289 | 0.2807 | 0.294 | 0.2799 | 0.2725 | 0.2967 |
| Q6 | Fitzroy | QLD | 0.3188 | 0.3178 | 0.3172 | 0.329 | 0.3176 | 0.3056 | 0.3129 | 0.304 | 0.3554 | 0.2981 | 0.3258 | 0.3106 | 0.2978 | 0.3162 |
| Q7 | Wide Bay | QLD | 0.2863 | 0.2962 | 0.2996 | 0.2828 | 0.2869 | 0.279 | 0.2768 | 0.2899 | 0.2977 | 0.2649 | 0.279 | 0.2908 | 0.281 | 0.2855 |
| Q8 | Darling Downs | QLD | 0.325 | 0.3133 | 0.3222 | 0.3095 | 0.3307 | 0.3105 | 0.3052 | 0.3259 | 0.3465 | 0.3212 | 0.3321 | 0.3412 | 0.3263 | 0.3238 |
| Q9 | Banana | QLD | 0.2527 | 0.2495 | 0.2573 | 0.2492 | 0.2582 | 0.2372 | 0.2517 | 0.2527 | 0.2741 | 0.2446 | 0.2545 | 0.2542 | 0.2386 | 0.2519 |
| N1 | North West NSW | NSW | Resource limit of 0 MW | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |


### Capacity factors for new large-scale renewables — Solar PV

Table set ranges: title `Capacity Factors !B50:R50`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !B51:R91`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_solar_pv = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Solar PV";
    title_range = "B50:R50",
    note_ranges = ["B2:B5"],
    table_range = "B51:R91",
    header_rows = 2,
)
show_table(capacity_factors_solar_pv)
````

```@raw html
</details>
```

Capacity factors for new large-scale renewables — Solar PV: 39 rows × 17 columns [Capacity Factors !B51:R91] (showing first 10 of 39 rows)

| REZ ID | REZ Name | Region | Reference year (Financial year ending) — 2011 | Reference year (Financial year ending) — 2012 | Reference year (Financial year ending) — 2013 | Reference year (Financial year ending) — 2014 | Reference year (Financial year ending) — 2015 | Reference year (Financial year ending) — 2016 | Reference year (Financial year ending) — 2017 | Reference year (Financial year ending) — 2018 | Reference year (Financial year ending) — 2019 | Reference year (Financial year ending) — 2020 | Reference year (Financial year ending) — 2021 | Reference year (Financial year ending) — 2022 | Reference year (Financial year ending) — 2023 | Avg of ref years |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Q1 | Far North QLD | QLD | 0.2303 | 0.2599 | 0.2724 | 0.2603 | 0.2853 | 0.282 | 0.276 | 0.2831 | 0.2738 | 0.2904 | 0.2715 | 0.2663 | 0.2665 | 0.2706 |
| Q2 | North Qld Clean Energy Hub | QLD | 0.263 | 0.2891 | 0.2994 | 0.2995 | 0.3141 | 0.3115 | 0.3098 | 0.307 | 0.3097 | 0.3242 | 0.3065 | 0.3026 | 0.2951 | 0.3024 |
| Q3 | Northern Qld | QLD | 0.2258 | 0.2617 | 0.2808 | 0.2713 | 0.2902 | 0.2974 | 0.29 | 0.2912 | 0.2877 | 0.3082 | 0.2806 | 0.2918 | 0.2785 | 0.2812 |
| Q4 | Isaac | QLD | 0.2344 | 0.2695 | 0.2798 | 0.2855 | 0.2969 | 0.2971 | 0.2895 | 0.2965 | 0.2925 | 0.3094 | 0.2874 | 0.2912 | 0.2793 | 0.2853 |
| Q5 | Barcaldine | QLD | 0.2771 | 0.2974 | 0.315 | 0.3237 | 0.3312 | 0.3213 | 0.3135 | 0.3248 | 0.333 | 0.3327 | 0.3241 | 0.3153 | 0.3028 | 0.3163 |
| Q6 | Fitzroy | QLD | 0.2335 | 0.2658 | 0.273 | 0.2899 | 0.2889 | 0.2955 | 0.2876 | 0.2908 | 0.2927 | 0.3038 | 0.2865 | 0.2813 | 0.2726 | 0.2817 |
| Q7 | Wide Bay | QLD | 0.2219 | 0.2492 | 0.2599 | 0.276 | 0.2673 | 0.2762 | 0.2756 | 0.2787 | 0.2781 | 0.2868 | 0.2694 | 0.258 | 0.2522 | 0.2653 |
| Q8 | Darling Downs | QLD | 0.231 | 0.2557 | 0.272 | 0.2859 | 0.2756 | 0.2825 | 0.2849 | 0.2925 | 0.294 | 0.2973 | 0.2789 | 0.2661 | 0.2719 | 0.276 |
| Q9 | Banana | QLD | 0.2403 | 0.2724 | 0.2829 | 0.3014 | 0.2968 | 0.2986 | 0.2969 | 0.3033 | 0.3036 | 0.3113 | 0.2938 | 0.2877 | 0.2777 | 0.2898 |
| N1 | North West NSW | NSW | 0.2515 | 0.2651 | 0.2927 | 0.2983 | 0.2917 | 0.2971 | 0.2881 | 0.3056 | 0.3082 | 0.2956 | 0.2852 | 0.2768 | 0.2899 | 0.2881 |


### Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage)

Table set ranges: title `Capacity Factors !T50:AJ50`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !T51:AJ91`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_solar_thermal = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage)";
    title_range = "T50:AJ50",
    note_ranges = ["B2:B5"],
    table_range = "T51:AJ91",
    header_rows = 2,
)
show_table(capacity_factors_solar_thermal)
````

```@raw html
</details>
```

Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage): 39 rows × 17 columns [Capacity Factors !T51:AJ91] (showing first 10 of 39 rows)

| REZ ID | REZ Name | Region | Reference year (Financial year ending) — 2011 | Reference year (Financial year ending) — 2012 | Reference year (Financial year ending) — 2013 | Reference year (Financial year ending) — 2014 | Reference year (Financial year ending) — 2015 | Reference year (Financial year ending) — 2016 | Reference year (Financial year ending) — 2017 | Reference year (Financial year ending) — 2018 | Reference year (Financial year ending) — 2019 | Reference year (Financial year ending) — 2020 | Reference year (Financial year ending) — 2021 | Reference year (Financial year ending) — 2022 | Reference year (Financial year ending) — 2023 | Avg of ref years |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Q1 | Far North QLD | QLD | 0.331 | 0.4101 | 0.4423 | 0.4106 | 0.4571 | 0.449 | 0.4496 | 0.4682 | 0.4438 | 0.4767 | 0.4492 | 0.4209 | 0.4533 | 0.4355 |
| Q2 | North Qld Clean Energy Hub | QLD | 0.3969 | 0.4754 | 0.4978 | 0.5044 | 0.5614 | 0.5272 | 0.5201 | 0.5218 | 0.5248 | 0.5778 | 0.5222 | 0.5063 | 0.4893 | 0.5097 |
| Q3 | Northern Qld | QLD | 0.2835 | 0.3526 | 0.3949 | 0.3766 | 0.4166 | 0.445 | 0.4375 | 0.451 | 0.4436 | 0.491 | 0.4188 | 0.4378 | 0.4193 | 0.4129 |
| Q4 | Isaac | QLD | 0.3341 | 0.406 | 0.446 | 0.4646 | 0.4915 | 0.4876 | 0.4901 | 0.5075 | 0.4929 | 0.5306 | 0.481 | 0.4797 | 0.4495 | 0.4662 |
| Q5 | Barcaldine | QLD | 0.4506 | 0.4988 | 0.5553 | 0.5841 | 0.6119 | 0.5669 | 0.5646 | 0.5837 | 0.6202 | 0.6125 | 0.5862 | 0.5591 | 0.5328 | 0.5636 |
| Q6 | Fitzroy | QLD | 0.3304 | 0.3909 | 0.4182 | 0.4671 | 0.4537 | 0.4556 | 0.4358 | 0.443 | 0.4297 | 0.4789 | 0.4308 | 0.4158 | 0.4175 | 0.4283 |
| Q7 | Wide Bay | QLD | 0.3111 | 0.3699 | 0.3917 | 0.4288 | 0.4112 | 0.4186 | 0.4181 | 0.4219 | 0.3974 | 0.4258 | 0.3781 | 0.3579 | 0.359 | 0.3915 |
| Q8 | Darling Downs | QLD | 0.3498 | 0.3969 | 0.4457 | 0.482 | 0.4569 | 0.4772 | 0.4991 | 0.5225 | 0.4979 | 0.51 | 0.4582 | 0.4183 | 0.445 | 0.4584 |
| Q9 | Banana | QLD | 0.3599 | 0.4325 | 0.4718 | 0.5212 | 0.5125 | 0.5119 | 0.5226 | 0.5486 | 0.5268 | 0.5448 | 0.5026 | 0.485 | 0.4723 | 0.4933 |
| N1 | North West NSW | NSW | 0.3924 | 0.4551 | 0.5134 | 0.5438 | 0.5268 | 0.5108 | 0.4998 | 0.5634 | 0.5574 | 0.5228 | 0.505 | 0.4686 | 0.5199 | 0.5061 |


### Capacity factors for new large-scale renewables — Offshore Wind - Fixed

Table set ranges: title `Capacity Factors !B93:R93`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !B94:R102`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_offshore_fixed = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Offshore Wind - Fixed";
    title_range = "B93:R93",
    note_ranges = ["B2:B5"],
    table_range = "B94:R102",
    header_rows = 2,
)
show_table(capacity_factors_offshore_fixed)
````

```@raw html
</details>
```

Capacity factors for new large-scale renewables — Offshore Wind - Fixed: 7 rows × 17 columns [Capacity Factors !B94:R102]

| REZ ID | REZ Name | Region | Reference year (Financial year ending) — 2011 | Reference year (Financial year ending) — 2012 | Reference year (Financial year ending) — 2013 | Reference year (Financial year ending) — 2014 | Reference year (Financial year ending) — 2015 | Reference year (Financial year ending) — 2016 | Reference year (Financial year ending) — 2017 | Reference year (Financial year ending) — 2018 | Reference year (Financial year ending) — 2019 | Reference year (Financial year ending) — 2020 | Reference year (Financial year ending) — 2021 | Reference year (Financial year ending) — 2022 | Reference year (Financial year ending) — 2023 | Avg of ref years |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| N10 | Hunter Coast | NSW | Resource limit of 0 MW | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing |
| N11 | Illawarra Coast | NSW | 0.4197 | 0.3935 | 0.4185 | 0.4251 | 0.4079 | 0.404 | 0.4051 | 0.4215 | 0.398 | 0.4054 | 0.4092 | 0.4053 | 0.4258 | 0.4107 |
| V7 | Gippsland Coast | VIC | 0.4556 | 0.4529 | 0.45 | 0.4825 | 0.4474 | 0.4556 | 0.4692 | 0.4833 | 0.4674 | 0.4969 | 0.4843 | 0.4878 | 0.459 | 0.4686 |
| V8 | Portland Coast | VIC | 0.4281 | 0.465 | 0.4451 | 0.4718 | 0.4258 | 0.425 | 0.437 | 0.4501 | 0.4541 | 0.4845 | 0.4459 | 0.4822 | 0.4446 | 0.4507 |
| S10 | South East SA Coast | SA | 0.4201 | 0.4607 | 0.4358 | 0.477 | 0.4368 | 0.4402 | 0.4271 | 0.4526 | 0.4559 | 0.4732 | 0.4411 | 0.482 | 0.4529 | 0.4504 |
| T4 | North Tasmanian Coast | TAS | 0.4785 | 0.4875 | 0.4558 | 0.5051 | 0.4566 | 0.4688 | 0.4801 | 0.4986 | 0.4959 | 0.5222 | 0.4944 | 0.4957 | 0.4736 | 0.4856 |
| T5 | North East Tasmanian Coast | TAS | 0.4766 | 0.475 | 0.4587 | 0.4975 | 0.4669 | 0.4738 | 0.5111 | 0.5055 | 0.5052 | 0.5331 | 0.4879 | 0.4968 | 0.4636 | 0.4886 |


### Capacity factors for new large-scale renewables — Offshore Wind - Floating

Table set ranges: title `Capacity Factors !T93:AJ93`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !T94:AJ102`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_offshore_floating = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Offshore Wind - Floating";
    title_range = "T93:AJ93",
    note_ranges = ["B2:B5"],
    table_range = "T94:AJ102",
    header_rows = 2,
)
show_table(capacity_factors_offshore_floating)
````

```@raw html
</details>
```

Capacity factors for new large-scale renewables — Offshore Wind - Floating: 7 rows × 17 columns [Capacity Factors !T94:AJ102]

| REZ ID | REZ Name | Region | Reference year (Financial year ending) — 2011 | Reference year (Financial year ending) — 2012 | Reference year (Financial year ending) — 2013 | Reference year (Financial year ending) — 2014 | Reference year (Financial year ending) — 2015 | Reference year (Financial year ending) — 2016 | Reference year (Financial year ending) — 2017 | Reference year (Financial year ending) — 2018 | Reference year (Financial year ending) — 2019 | Reference year (Financial year ending) — 2020 | Reference year (Financial year ending) — 2021 | Reference year (Financial year ending) — 2022 | Reference year (Financial year ending) — 2023 | Avg of ref years |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| N10 | Hunter Coast | NSW | 0.4528 | 0.3863 | 0.4351 | 0.4025 | 0.4083 | 0.4175 | 0.4399 | 0.4267 | 0.4354 | 0.4219 | 0.4512 | 0.4452 | 0.4144 | 0.4259 |
| N11 | Illawarra Coast | NSW | 0.4373 | 0.4129 | 0.4377 | 0.4314 | 0.4246 | 0.4187 | 0.4233 | 0.4372 | 0.411 | 0.4188 | 0.4229 | 0.4198 | 0.4349 | 0.4254 |
| V7 | Gippsland Coast | VIC | 0.4732 | 0.4885 | 0.4688 | 0.5054 | 0.4511 | 0.4755 | 0.4894 | 0.5015 | 0.4909 | 0.5331 | 0.4951 | 0.5003 | 0.4689 | 0.4878 |
| V8 | Portland Coast | VIC | 0.4295 | 0.467 | 0.4448 | 0.4725 | 0.4253 | 0.4253 | 0.4426 | 0.4505 | 0.4556 | 0.4883 | 0.4506 | 0.4853 | 0.4467 | 0.4526 |
| S10 | South East SA Coast | SA | 0.4203 | 0.4612 | 0.4355 | 0.4736 | 0.4339 | 0.4375 | 0.4257 | 0.4508 | 0.4528 | 0.4737 | 0.4391 | 0.4811 | 0.4508 | 0.4489 |
| T4 | North Tasmanian Coast | TAS | 0.4716 | 0.4707 | 0.451 | 0.4898 | 0.4427 | 0.4667 | 0.4851 | 0.4893 | 0.4858 | 0.5204 | 0.4751 | 0.4802 | 0.4551 | 0.4757 |
| T5 | North East Tasmanian Coast | TAS | 0.4751 | 0.4704 | 0.4572 | 0.494 | 0.4467 | 0.4733 | 0.4994 | 0.4974 | 0.4909 | 0.5248 | 0.4759 | 0.4792 | 0.4543 | 0.4799 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
