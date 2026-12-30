```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/electrification.jl"
```

# 2026 ISP: Electrification

## What this is

The `Electrification` worksheet gives the electricity that replaces other fuels, such as gas for heating, cooking, and industrial processes.
The values exclude road transport (`Electrification!B4`), and the [`Battery & Plug-in EVs`](battery-plug-in-evs.md) worksheet gives the energy of EVs.
The demand traces already contain electrification, as `ELECTRIFICATION_BUS` and `ELECTRIFICATION_RES`, so adding the values to a demand schedule counts it twice ([Demand components](../../demand-components.md#Demand-components)).
The `WEM` rows are for Western Australia, which is not in the NEM, and in Accelerated Transition they are based on another scenario, Green Energy Exports (`Electrification!B10`).


## How it is read

### Consultant forecast mapping

The table is in `Electrification!B8:E9`, its title is in `B7:E7`, and its notes are in `B2:B5` and `B10:E10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_consultant_forecast_mapping = parse_table_set(
    "Electrification",
    "Consultant forecast mapping";
    title_range = "B7:E7",
    note_ranges = ["B2:B5", "B10:E10"],
    table_range = "B8:E9",
)
show_table(electrification_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 4 columns [Electrification!B8:E9]

| Mapping field | Slower Growth | Step Change | Accelerated Transition\* |
|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Step Change | Green Energy Industries |


### Electrification (TWh) — Slower Growth

The table is in `Electrification!B13:AF19`, its title is in `B12:AF12`, and its notes are in `B2:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_electrification_slower_growth = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Slower Growth";
    title_range = "B12:AF12",
    note_ranges = ["B2:B5"],
    table_range = "B13:AF19",
)
show_table(electrification_electrification_slower_growth)
````

```@raw html
</details>
```

Electrification (TWh) — Slower Growth: 6 rows × 31 columns [Electrification!B13:AF19]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.0348 | 0.1412 | 0.304 | 0.5214 | 0.7796 | 1.3334 | 2.1125 | 2.881 | 3.6071 | 4.3057 | 5.0231 | 5.5519 | 6.0451 | 6.493 | 6.9619 | 7.508 | 8.086 | 8.6721 | 9.2491 | 9.6387 | 10 | 10.3471 | 10.7226 | 11.1872 | 11.6305 | 11.766 | 11.8621 | 11.8992 | 11.9804 | 12.1751 |
| QLD | 0.0116 | 0.0455 | 0.1106 | 0.2248 | 0.4001 | 0.7381 | 1.3795 | 2.2125 | 3.1196 | 4.1202 | 5.1347 | 6.241 | 7.3473 | 8.4278 | 9.4584 | 10.1747 | 10.8353 | 11.4795 | 12.1097 | 12.5625 | 13.0081 | 13.493 | 14.105 | 15.1045 | 16.1441 | 16.7833 | 17.3554 | 17.6586 | 17.9362 | 18.1907 |
| SA | 0.012 | 0.038 | 0.0763 | 0.1233 | 0.1737 | 0.2358 | 0.3069 | 0.3725 | 0.4363 | 0.5062 | 0.5775 | 0.6625 | 0.7646 | 0.9181 | 1.0862 | 1.2406 | 1.4002 | 1.5687 | 1.7415 | 1.901 | 2.0401 | 2.188 | 2.3654 | 2.665 | 2.9635 | 3.1084 | 3.228 | 3.3212 | 3.4084 | 3.4814 |
| TAS | 0.0102 | 0.0529 | 0.1242 | 0.2163 | 0.3117 | 0.3845 | 0.4431 | 0.4856 | 0.5196 | 0.5468 | 0.5756 | 0.5931 | 0.6112 | 0.6308 | 0.6557 | 0.6929 | 0.7336 | 0.7655 | 0.7987 | 0.8298 | 0.8634 | 0.8966 | 0.9322 | 0.9687 | 1.0034 | 1.0174 | 1.0279 | 1.0276 | 1.0267 | 1.0247 |
| VIC | 0.1706 | 0.6937 | 1.3341 | 2.0032 | 2.6158 | 3.788 | 4.6744 | 5.2991 | 5.8001 | 6.2874 | 6.8006 | 7.4468 | 8.0957 | 8.6408 | 9.1574 | 9.5255 | 9.886 | 10.3192 | 10.7602 | 11.0608 | 11.4505 | 11.8423 | 12.2521 | 12.6492 | 13.0322 | 13.263 | 13.4846 | 13.7333 | 13.95 | 13.9558 |
| WEM | 0.0056 | 0.0334 | 0.188 | 0.4355 | 0.7458 | 0.9084 | 1.0902 | 1.2039 | 1.2983 | 1.3545 | 1.5248 | 1.6902 | 1.9166 | 2.3501 | 2.9188 | 3.4738 | 4.1283 | 4.8484 | 5.5802 | 6.1756 | 6.7669 | 7.477 | 8.3416 | 9.9298 | 11.522 | 12.3277 | 12.9723 | 13.3683 | 13.6764 | 13.8807 |


### Electrification (TWh) — Step Change

The table is in `Electrification!B22:AF28`, its title is in `B21:AF21`, and its notes are in `B2:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_electrification_step_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change";
    title_range = "B21:AF21",
    note_ranges = ["B2:B5"],
    table_range = "B22:AF28",
)
show_table(electrification_electrification_step_change)
````

```@raw html
</details>
```

Electrification (TWh) — Step Change: 6 rows × 31 columns [Electrification!B22:AF28]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.0358 | 0.1443 | 0.3207 | 0.5753 | 0.8966 | 1.4757 | 2.3503 | 3.5438 | 4.7458 | 5.7692 | 6.8144 | 7.8768 | 8.921 | 9.8907 | 10.8028 | 11.4225 | 11.9922 | 12.5388 | 13.0805 | 13.4954 | 13.9773 | 14.4048 | 14.8491 | 15.2355 | 15.625 | 15.9049 | 16.1914 | 16.3997 | 16.6278 | 16.8147 |
| QLD | 0.0151 | 0.0762 | 0.2355 | 0.5774 | 1.2225 | 2.988 | 5.3891 | 7.1675 | 8.6694 | 9.9709 | 11.3033 | 12.3681 | 13.3938 | 14.435 | 15.4822 | 16.376 | 17.2665 | 18.1372 | 18.968 | 19.3782 | 19.8146 | 20.1519 | 20.4974 | 20.7238 | 20.9673 | 21.1149 | 21.2908 | 21.3514 | 21.4572 | 21.5464 |
| SA | 0.0123 | 0.0426 | 0.0888 | 0.1497 | 0.2214 | 0.3264 | 0.4422 | 0.5731 | 0.7223 | 0.9951 | 1.2713 | 1.5619 | 1.8568 | 2.174 | 2.4791 | 2.6816 | 2.864 | 3.0326 | 3.1967 | 3.3237 | 3.4798 | 3.6159 | 3.7553 | 3.8773 | 3.9991 | 4.0897 | 4.1833 | 4.2575 | 4.3467 | 4.4429 |
| TAS | 0.0111 | 0.088 | 0.2198 | 0.3719 | 0.5284 | 0.6411 | 0.7253 | 0.7828 | 0.8269 | 0.8643 | 0.904 | 0.9368 | 0.9698 | 1.0022 | 1.0358 | 1.0604 | 1.086 | 1.1094 | 1.1341 | 1.1509 | 1.1683 | 1.1821 | 1.1941 | 1.1916 | 1.1828 | 1.1428 | 1.1004 | 1.0657 | 1.038 | 1.0209 |
| VIC | 0.1695 | 0.5425 | 1.0381 | 1.643 | 2.316 | 3.841 | 4.9362 | 5.7618 | 6.4309 | 7.0396 | 7.6707 | 8.32 | 8.967 | 9.578 | 10.1737 | 10.6541 | 11.1325 | 11.652 | 12.1748 | 12.5503 | 13.0333 | 13.4674 | 13.9131 | 14.3344 | 14.7562 | 15.095 | 15.4439 | 15.7849 | 16.1621 | 16.5323 |
| WEM | 0.0041 | 0.0269 | 0.084 | 0.3467 | 0.7391 | 1.1969 | 1.5681 | 1.9547 | 2.4135 | 3.2116 | 4.2181 | 5.1077 | 6.0913 | 7.406 | 8.7966 | 10.0408 | 11.257 | 12.4017 | 13.4458 | 13.9663 | 14.4532 | 14.8137 | 15.1468 | 15.3626 | 15.5776 | 15.7275 | 15.8947 | 15.9692 | 16.0754 | 16.1709 |


### Electrification (TWh) — Accelerated Transition

The table is in `Electrification!B31:AF37`, its title is in `B30:AF30`, and its notes are in `B2:B5` and `B10:E10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_electrification_accelerated_transition = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Accelerated Transition";
    title_range = "B30:AF30",
    note_ranges = ["B2:B5", "B10:E10"],
    table_range = "B31:AF37",
)
show_table(electrification_electrification_accelerated_transition)
````

```@raw html
</details>
```

Electrification (TWh) — Accelerated Transition: 6 rows × 31 columns [Electrification!B31:AF37]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.0403 | 0.2284 | 0.5346 | 0.9619 | 1.5553 | 2.419 | 3.4547 | 4.7093 | 5.8483 | 6.8303 | 7.8928 | 8.8695 | 9.8451 | 10.3083 | 10.7666 | 11.6087 | 12.4233 | 13.2205 | 14.0286 | 14.72 | 15.5335 | 16.2808 | 17.0286 | 17.6218 | 18.1862 | 18.6051 | 19.0141 | 19.3165 | 19.6422 | 19.9471 |
| QLD | 0.0213 | 0.1531 | 0.4216 | 0.9129 | 2.0143 | 3.6915 | 5.5497 | 7.0836 | 8.4415 | 9.9108 | 11.4454 | 12.8133 | 14.1104 | 15.2576 | 16.3891 | 17.4492 | 18.4977 | 19.4171 | 20.2985 | 20.8187 | 21.4715 | 22.0023 | 22.5383 | 22.896 | 23.2596 | 23.5106 | 23.7892 | 23.935 | 24.1366 | 24.3348 |
| SA | 0.0142 | 0.0616 | 0.1476 | 0.2808 | 0.4828 | 0.8639 | 1.1561 | 1.5324 | 1.8862 | 2.2766 | 2.6805 | 3.0734 | 3.4883 | 3.8006 | 4.1308 | 4.5529 | 4.9778 | 5.4068 | 5.8571 | 6.286 | 6.7424 | 7.2011 | 7.6728 | 8.0811 | 8.4672 | 8.7781 | 9.0673 | 9.288 | 9.5072 | 9.6998 |
| TAS | 0.0113 | 0.0925 | 0.2327 | 0.4037 | 0.5764 | 0.7016 | 0.795 | 0.8593 | 0.9074 | 0.9516 | 1.0011 | 1.0465 | 1.0906 | 1.1317 | 1.175 | 1.2104 | 1.2473 | 1.2815 | 1.3172 | 1.3404 | 1.3728 | 1.4019 | 1.4322 | 1.4508 | 1.4682 | 1.471 | 1.474 | 1.4714 | 1.4719 | 1.472 |
| VIC | 0.1705 | 0.543 | 1.0455 | 1.6454 | 2.3629 | 3.2946 | 4.1334 | 5.0419 | 5.951 | 7.3057 | 8.7164 | 9.9622 | 11.1147 | 11.9632 | 12.7507 | 13.4966 | 14.2033 | 14.8612 | 15.5011 | 15.9329 | 16.6296 | 17.1144 | 17.5925 | 18.0247 | 18.4602 | 18.8298 | 19.221 | 19.6033 | 20.0391 | 20.4794 |
| WEM | 0.0051 | 0.0487 | 0.1888 | 2.1989 | 2.67 | 4.6491 | 5.2537 | 5.6078 | 6.2812 | 7.3329 | 7.9442 | 8.5661 | 9.1938 | 9.9803 | 10.8531 | 11.8385 | 12.8434 | 13.7484 | 14.5875 | 15.075 | 15.5119 | 15.8772 | 16.223 | 16.46 | 16.6895 | 16.8484 | 17.0177 | 17.1148 | 17.2399 | 17.3603 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
