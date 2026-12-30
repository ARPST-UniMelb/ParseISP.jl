```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/electrification.jl"
```

# 2024 ISP: Electrification

## What this is

The `Electrification` worksheet gives the electricity that replaces other fuels, such as gas for heating, cooking, and industrial processes.
The values include transport (`Electrification!B4`), so adding the EV energy of the [`Battery & Plug-in EVs`](battery-plug-in-evs.md) worksheet counts road transport twice.
The demand traces already contain electrification ([2023 ISP Methodology, p. 15](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=15)), so adding the values to the demand schedule counts it twice.
The `Electrification Alternatives` sensitivity is Step Change with slower and less widespread electrification of industry (`Electrification!B6`).


## How it is read

### Consultant forecast mapping

The table is in `Electrification!B9:F10`, its title is in `B8`, and its notes are in `B2:B6` and `K2:L2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_consultant_forecast_mapping = parse_table_set(
    "Electrification",
    "Consultant forecast mapping";
    title_range = "B8:B8",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B9:F10",
)
show_table(electrification_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 5 columns [Electrification!B9:F10]

| Mapping field | Progressive Change | Step Change | Green Energy Exports | Electrification Alternatives (Sensitivity) |
|:--|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Step Change | Hydrogen Export | Sensitivity based on Step Change |


### Electrification (TWh) — Progressive Change

The table is in `Electrification!B13:AG18`, its title is in `B12`, and its notes are in `B2:B6` and `K2:L2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_progressive_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Progressive Change";
    title_range = "B12:B12",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B13:AG18",
)
show_table(electrification_progressive_change)
````

```@raw html
</details>
```

Electrification (TWh) — Progressive Change: 5 rows × 32 columns [Electrification!B13:AG18]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.9119 | 1.8758 | 3.0036 | 4.0414 | 4.8511 | 5.3951 | 5.7914 | 6.1987 | 6.7341 | 7.2322 | 7.9022 | 8.6208 | 9.5222 | 10.3443 | 11.1817 | 12.0235 | 12.9529 | 13.6769 | 14.3602 | 14.8847 | 15.4259 | 16.0568 | 16.8352 | 17.7561 | 18.7248 | 19.668 | 20.6388 | 21.4991 | 22.352 | 23.0655 | 23.7615 |
| QLD | 0.1024 | 0.184 | 0.538 | 0.9272 | 1.4832 | 2.1419 | 3.052 | 3.9719 | 4.7093 | 5.7005 | 6.8732 | 8.1764 | 9.66 | 11.4527 | 12.5036 | 13.5833 | 15.3608 | 15.9968 | 16.6906 | 17.6588 | 18.7527 | 19.6915 | 20.7833 | 22.1849 | 23.3796 | 26.6981 | 29.3207 | 31.9893 | 32.3694 | 33.2028 | 34.3358 |
| SA | 0.0488 | 0.1839 | 0.4046 | 0.7361 | 1.0337 | 1.2729 | 1.3907 | 1.4782 | 1.5805 | 1.6834 | 1.7951 | 1.9371 | 2.2153 | 2.5061 | 2.7849 | 2.9668 | 3.1959 | 3.4754 | 3.7751 | 4.0402 | 4.2627 | 4.4339 | 4.5631 | 4.6362 | 4.7368 | 4.8553 | 5.0251 | 5.1757 | 5.377 | 5.5467 | 5.7328 |
| TAS | 0.0458 | 0.0831 | 0.1127 | 0.1534 | 0.2345 | 0.4285 | 0.7304 | 1.0045 | 1.2713 | 1.4067 | 1.5301 | 1.5567 | 1.6052 | 1.6644 | 1.7276 | 1.7891 | 1.87 | 1.9515 | 2.0456 | 2.1085 | 2.1691 | 2.2247 | 2.28 | 2.3336 | 2.4533 | 2.5177 | 2.4932 | 2.3672 | 2.263 | 2.2354 | 2.2408 |
| VIC | 0.7203 | 1.2435 | 1.6818 | 2.217 | 3.0157 | 4.0595 | 5.0259 | 5.9145 | 6.6847 | 7.3089 | 7.9193 | 8.5661 | 9.4575 | 10.5463 | 11.5886 | 12.6701 | 13.6406 | 14.7533 | 15.8839 | 17.0189 | 18.1502 | 19.2486 | 20.3268 | 21.4196 | 22.4148 | 23.4532 | 24.3633 | 25.1942 | 26.0176 | 26.7512 | 27.5272 |


### Electrification (TWh) — Step Change

The table is in `Electrification!B21:AG26`, its title is in `B20`, and its notes are in `B2:B6` and `K2:L2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_step_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change";
    title_range = "B20:B20",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B21:AG26",
)
show_table(electrification_step_change)
````

```@raw html
</details>
```

Electrification (TWh) — Step Change: 5 rows × 32 columns [Electrification!B21:AG26]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.51 | 1.2931 | 2.6978 | 4.596 | 6.2447 | 7.7664 | 8.9096 | 10.1693 | 11.3826 | 12.6034 | 13.9484 | 15.2674 | 16.823 | 18.3081 | 19.8066 | 21.2911 | 23.0178 | 24.7024 | 26.4419 | 27.9505 | 29.4004 | 30.6674 | 32.0298 | 33.3371 | 34.7508 | 35.9627 | 37.2339 | 37.8904 | 38.3219 | 38.5243 | 38.8891 |
| QLD | 0.783 | 1.9803 | 3.5106 | 4.7421 | 5.8312 | 7.257 | 8.8055 | 10.1921 | 11.4086 | 12.7305 | 14.033 | 14.9854 | 16.7634 | 18.455 | 20.2989 | 21.571 | 23.2033 | 24.804 | 26.4014 | 27.7417 | 29.0074 | 30.1191 | 31.2233 | 32.5467 | 33.6025 | 34.4126 | 35.1439 | 35.889 | 36.8013 | 37.5645 | 38.3744 |
| SA | 0.0572 | 0.1423 | 0.4038 | 0.7828 | 1.1693 | 1.6011 | 1.9748 | 2.3913 | 2.6709 | 2.942 | 3.2743 | 3.751 | 4.302 | 4.8715 | 5.2988 | 5.7131 | 6.075 | 6.5008 | 6.9224 | 7.3298 | 7.6771 | 7.986 | 8.2376 | 8.4167 | 8.6164 | 8.7641 | 8.9599 | 9.0159 | 9.0668 | 9.0767 | 9.1667 |
| TAS | 0.0359 | 0.1076 | 0.2038 | 0.2695 | 0.2895 | 0.318 | 0.363 | 0.569 | 1.0112 | 1.4478 | 1.7721 | 1.8774 | 1.9896 | 2.0976 | 2.2233 | 2.3512 | 2.4653 | 2.564 | 2.6831 | 2.8177 | 2.9539 | 3.0702 | 3.1609 | 3.237 | 3.3064 | 3.3326 | 3.3429 | 3.1685 | 2.894 | 2.6234 | 2.5149 |
| VIC | 0.2386 | 0.5783 | 1.164 | 1.9732 | 2.9907 | 4.1301 | 5.1628 | 6.3286 | 7.7457 | 9.2465 | 11.1144 | 12.9883 | 15.0196 | 16.8867 | 18.6235 | 20.2964 | 21.8241 | 23.2722 | 24.809 | 26.3413 | 28.0208 | 29.5026 | 31.0046 | 32.3894 | 33.9073 | 35.287 | 36.5416 | 37.1957 | 37.4909 | 37.5928 | 37.8042 |


### Electrification (TWh) — Green Energy Exports

The table is in `Electrification!B29:AG34`, its title is in `B28`, and its notes are in `B2:B6` and `K2:L2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_green_energy_exports = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Green Energy Exports";
    title_range = "B28:B28",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B29:AG34",
)
show_table(electrification_green_energy_exports)
````

```@raw html
</details>
```

Electrification (TWh) — Green Energy Exports: 5 rows × 32 columns [Electrification!B29:AG34]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.9015 | 1.6205 | 2.6124 | 3.5813 | 5.1695 | 7.0453 | 8.9955 | 11.3212 | 13.5364 | 15.7504 | 17.5212 | 19.2219 | 21.0557 | 22.9614 | 25.09 | 27.2213 | 29.4637 | 31.4268 | 33.2019 | 34.7935 | 36.5018 | 38.2216 | 39.4284 | 39.9978 | 40.5515 | 40.8581 | 41.2215 | 41.5341 | 42.0595 | 42.4608 | 43.2194 |
| QLD | 0.8916 | 1.7086 | 2.5811 | 3.172 | 4.4904 | 6.6745 | 9.638 | 12.6436 | 15.0606 | 16.6772 | 18.1423 | 19.9624 | 22.0908 | 24.1424 | 26.1466 | 28.2188 | 30.2558 | 32.1601 | 34.2008 | 36.1977 | 38.0497 | 39.4752 | 40.6243 | 41.3854 | 42.1838 | 42.592 | 42.6513 | 42.7229 | 43.6614 | 44.906 | 46.3286 |
| SA | 0.2407 | 0.4076 | 0.6748 | 1.2191 | 1.4253 | 1.6613 | 2.0371 | 2.8251 | 3.5343 | 4.2322 | 4.7356 | 5.1679 | 5.5529 | 6.0588 | 6.5807 | 7.0883 | 7.7677 | 8.4068 | 9.0623 | 9.4271 | 9.8171 | 10.1514 | 10.4294 | 10.5627 | 10.7248 | 10.7261 | 10.7329 | 10.6502 | 10.6027 | 10.5314 | 10.5695 |
| TAS | 0.0709 | 0.1141 | 0.3327 | 0.5505 | 0.7882 | 0.8816 | 0.9789 | 1.1931 | 1.616 | 2.0503 | 2.388 | 2.4659 | 2.5506 | 2.7007 | 2.8867 | 3.0734 | 3.2327 | 3.3891 | 3.5473 | 3.654 | 3.761 | 3.8394 | 3.9106 | 3.954 | 4.0077 | 4.0438 | 4.0788 | 4.0135 | 3.8127 | 3.571 | 3.4291 |
| VIC | 0.8183 | 1.4266 | 2.5482 | 4.5449 | 7.6704 | 10.6166 | 12.8739 | 14.7523 | 16.9436 | 19.3081 | 21.5547 | 23.2899 | 24.8743 | 26.5322 | 28.5236 | 30.452 | 32.4137 | 34.1978 | 36.0208 | 37.709 | 39.471 | 41.0641 | 41.9739 | 42.3289 | 42.4649 | 42.7071 | 43.0196 | 43.1028 | 42.7179 | 42.1383 | 42.1502 |


### Electrification (TWh) — Electrification Alternatives (Sensitivity)

The table is in `Electrification!B37:AG42`, its title is in `B36`, and its notes are in `B2:B6` and `K2:L2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
electrification_alternatives_sensitivity = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Electrification Alternatives (Sensitivity)";
    title_range = "B36:B36",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B37:AG42",
)
show_table(electrification_alternatives_sensitivity)
````

```@raw html
</details>
```

Electrification (TWh) — Electrification Alternatives (Sensitivity): 5 rows × 32 columns [Electrification!B37:AG42]

| Value 1 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 0.4455 | 1.0483 | 1.9643 | 3.0132 | 4.0339 | 5.0709 | 6.1018 | 7.2369 | 8.4592 | 10.0352 | 11.7414 | 13.4205 | 15.0402 | 16.569 | 18.1775 | 19.7654 | 21.472 | 23.0595 | 24.687 | 26.2584 | 27.8294 | 29.2399 | 30.7186 | 32.1244 | 33.61 | 34.9124 | 36.2484 | 36.973 | 37.4362 | 37.6758 | 38.0712 |
| QLD | 0.5346 | 1.2341 | 2.0442 | 2.758 | 3.3471 | 4.1787 | 5.1182 | 6.2826 | 7.5535 | 9.2353 | 10.8222 | 12.3552 | 13.9565 | 15.7002 | 17.3412 | 18.809 | 20.3438 | 21.7894 | 23.2956 | 24.6828 | 26.0063 | 27.1782 | 28.3484 | 29.7182 | 30.8322 | 31.6696 | 32.3926 | 33.0751 | 33.9057 | 34.6089 | 35.3652 |
| SA | 0.0572 | 0.1423 | 0.3264 | 0.5403 | 0.7918 | 1.0364 | 1.2895 | 1.5528 | 1.829 | 2.1423 | 2.5044 | 2.9906 | 3.565 | 4.1681 | 4.657 | 5.0549 | 5.4262 | 5.8328 | 6.2544 | 6.6496 | 6.993 | 7.3061 | 7.5588 | 7.7401 | 7.941 | 8.0883 | 8.2827 | 8.3351 | 8.3833 | 8.3963 | 8.4921 |
| TAS | 0.0354 | 0.0923 | 0.166 | 0.205 | 0.2095 | 0.235 | 0.2774 | 0.4894 | 0.9132 | 1.2054 | 1.5357 | 1.6677 | 1.9305 | 2.0405 | 2.1554 | 2.2764 | 2.3855 | 2.4816 | 2.5973 | 2.7284 | 2.8634 | 2.9811 | 3.074 | 3.1524 | 3.2231 | 3.2489 | 3.2571 | 3.078 | 2.7999 | 2.5262 | 2.4149 |
| VIC | 0.2337 | 0.5648 | 1.1424 | 1.9371 | 2.9471 | 4.0727 | 5.0943 | 6.2488 | 7.6605 | 9.1595 | 11.0114 | 12.8693 | 14.9003 | 16.7749 | 18.5029 | 20.1586 | 21.6623 | 23.1037 | 24.6187 | 26.1392 | 27.8046 | 29.2821 | 30.7793 | 32.1623 | 33.6769 | 35.0507 | 36.294 | 36.9285 | 37.2113 | 37.3014 | 37.5022 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
