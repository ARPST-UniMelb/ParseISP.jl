```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/capacity_factors.jl"
```

# 2026 ISP: Capacity Factors

## What this is

The `Capacity Factors` worksheet gives approximate capacity factors of new solar and wind farms, based on the quality of the sun and wind.
The factors do not depend on the year in which a farm is built, because AEMO does not model better technology or a decline as the best sites are used (`Capacity Factors!B4`).
A technology has no values in the zones where its build limit is 0 MW (`Capacity Factors!B5`).
[Solar and wind by reference year](../../../analyses/solar-and-wind-by-reference-year.md) compares the reference years in AEMO's traces.


## How it is read

### Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year

The table is in `Capacity Factors !B7:V214`, its title is in `B2:V2`, and its notes are in `B3:V5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology =
    parse_table_set(
        "Capacity Factors ",
        "Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year";
        title_range = "B2:V2",
        note_ranges = ["B3:V5"],
        table_range = "B7:V214",
    )
show_table(
    capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology,
)
````

```@raw html
</details>
```

Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year: 207 rows × 21 columns [Capacity Factors !B7:V214] (showing first 10 of 207 rows)

| REZ ID / Subregion | REZ Name / Subregion Name | Technology | Region | 2010-11 | 2011-12 | 2012-13 | 2013-14 | 2014-15 | 2015-16 | 2016-17 | 2017-18 | 2018-19 | 2019-20 | 2020-21 | 2021-22 | 2022-23 | 2023-24 | 2024-25 | Avg of reference years | Comment |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|:--|
| N0 | New South Wales Non-REZ | Wind High | NSW | 0.3495 | 0.3209 | 0.3417 | 0.3305 | 0.3315 | 0.3333 | 0.3351 | 0.3502 | 0.3252 | 0.3694 | 0.3475 | 0.3629 | 0.3564 | 0.2932 | 0.3313 | 0.3386 | missing |
| N1 | North West NSW | Wind High | NSW | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | missing | Resource limit of 0 MW |
| N2 | New England | Wind High | NSW | 0.3902 | 0.3663 | 0.3863 | 0.3762 | 0.3808 | 0.3747 | 0.3629 | 0.4012 | 0.4115 | 0.3796 | 0.3858 | 0.4118 | 0.3963 | 0.347 | 0.3752 | 0.383 | missing |
| N3 | Central-West Orana | Wind High | NSW | 0.392 | 0.3725 | 0.3877 | 0.375 | 0.3911 | 0.3807 | 0.3755 | 0.4043 | 0.3962 | 0.407 | 0.3987 | 0.4084 | 0.3936 | 0.36 | 0.3768 | 0.388 | missing |
| N4 | Broken Hill | Wind High | NSW | 0.4239 | 0.4475 | 0.4468 | 0.4468 | 0.4365 | 0.4273 | 0.4224 | 0.4685 | 0.4525 | 0.4623 | 0.4495 | 0.4389 | 0.45 | 0.4223 | 0.4496 | 0.443 | missing |
| N5 | South West NSW | Wind High | NSW | 0.3498 | 0.3686 | 0.3789 | 0.3874 | 0.3627 | 0.3597 | 0.3623 | 0.3855 | 0.3868 | 0.3903 | 0.3796 | 0.3809 | 0.3773 | 0.3336 | 0.367 | 0.3714 | missing |
| N6 | Wagga Wagga | Wind High | NSW | 0.3343 | 0.3351 | 0.3488 | 0.3485 | 0.3533 | 0.3385 | 0.3338 | 0.3567 | 0.3672 | 0.3607 | 0.353 | 0.3541 | 0.356 | 0.3157 | 0.3452 | 0.3467 | missing |
| N7 | Tumut | Wind High | NSW | 0.3497 | 0.3349 | 0.3546 | 0.3647 | 0.3411 | 0.3406 | 0.3602 | 0.3697 | 0.3648 | 0.3822 | 0.3537 | 0.3627 | 0.3683 | 0.3168 | 0.3439 | 0.3539 | missing |
| N8 | Cooma-Monaro | Wind High | NSW | 0.3485 | 0.3461 | 0.3774 | 0.3859 | 0.3539 | 0.3642 | 0.3758 | 0.3906 | 0.3813 | 0.3902 | 0.3781 | 0.3727 | 0.3861 | 0.3275 | 0.3539 | 0.3688 | missing |
| N9a | Hunter-Central Coast | Wind High | NSW | 0.3341 | 0.2939 | 0.32 | 0.3047 | 0.3005 | 0.3125 | 0.3092 | 0.3323 | 0.3 | 0.3178 | 0.3256 | 0.3276 | 0.3187 | 0.2693 | 0.311 | 0.3118 | missing |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
