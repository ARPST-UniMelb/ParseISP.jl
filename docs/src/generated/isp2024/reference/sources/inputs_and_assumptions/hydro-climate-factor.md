```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/hydro_climate_factor.jl"
```

# 2024 ISP: Hydro Climate Factor

## What this is

The `Hydro Climate Factor` worksheet gives the projected change in hydro inflow as a fraction of the historical inflow, so `-0.03` lowers the inflow by 3%.
AEMO's 2024 ISP hydro traces and annual energy limits already contain this hydro climate factor, so multiplying them by `1 + factor` again counts the climate effect twice.
By default, `Generator_inflow_sched` and `ESS_inflow_sched` contain the factor once, also in the Snowy inflow, which the [`Hydro Scheme Inflows`](hydro-scheme-inflows.md) worksheet gives without it.
An annual energy limit contains the factor of the next financial year, as in AEMO's files.
With `climate_factor_hydro_inflow = false`, both schedules leave the factor out ([Hydro climate factor](../../../../../api.md#Hydro-climate-factor)).


## How it is read

### Median Projections — North Queensland

The table is in `Hydro Climate Factor!B8:AH11`, its title is in `B6`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_climate_factor_median_north_queensland = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — North Queensland";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B8:AH11",
)
show_table(hydro_climate_factor_median_north_queensland)
````

```@raw html
</details>
```

Median Projections — North Queensland: 3 rows × 33 columns [Hydro Climate Factor!B8:AH11]

| North Queensland | RCP | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | 4.5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Step Change | 2.6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Green Energy Exports | 1.9 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Median Projections — South QLD, NSW, VIC

The table is in `Hydro Climate Factor!B13:AH16`, its title is in `B6`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_climate_factor_median_south_qld_nsw_vic = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — South QLD, NSW, VIC";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B13:AH16",
)
show_table(hydro_climate_factor_median_south_qld_nsw_vic)
````

```@raw html
</details>
```

Median Projections — South QLD, NSW, VIC: 3 rows × 33 columns [Hydro Climate Factor!B13:AH16]

| South QLD, NSW, VIC | RCP | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | 4.5 | -0.0347 | -0.0386 | -0.0424 | -0.0463 | -0.0501 | -0.054 | -0.0579 | -0.0581 | -0.0584 | -0.0587 | -0.059 | -0.0592 | -0.0595 | -0.0598 | -0.06 | -0.0603 | -0.0606 | -0.0609 | -0.0611 | -0.0614 | -0.0617 | -0.062 | -0.0622 | -0.0625 | -0.0628 | -0.063 | -0.0633 | -0.067 | -0.0707 | -0.0745 | -0.0768 |
| Step Change | 2.6 | -0.03 | -0.033 | -0.036 | -0.04 | -0.043 | -0.046 | -0.05 | -0.05 | -0.05 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.049 | -0.048 | -0.048 | -0.048 | -0.053 | -0.057 | -0.061 | -0.0639 |
| Green Energy Exports | 1.9 | -0.028 | -0.0311 | -0.0342 | -0.0373 | -0.0404 | -0.0435 | -0.0466 | -0.0464 | -0.0462 | -0.046 | -0.0458 | -0.0457 | -0.0455 | -0.0453 | -0.0451 | -0.0449 | -0.0447 | -0.0445 | -0.0443 | -0.0441 | -0.044 | -0.0438 | -0.0436 | -0.0434 | -0.0432 | -0.043 | -0.0428 | -0.0472 | -0.0517 | -0.0561 | -0.0587 |


### Median Projections — Tasmania

The table is in `Hydro Climate Factor!B18:AH21`, its title is in `B6`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_climate_factor_median_tasmania = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — Tasmania";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B18:AH21",
)
show_table(hydro_climate_factor_median_tasmania)
````

```@raw html
</details>
```

Median Projections — Tasmania: 3 rows × 33 columns [Hydro Climate Factor!B18:AH21]

| Tasmania | RCP | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | 4.5 | -0.0121 | -0.0134 | -0.0148 | -0.0161 | -0.0175 | -0.0188 | -0.0202 | -0.0199 | -0.0196 | -0.0193 | -0.0191 | -0.0188 | -0.0185 | -0.0182 | -0.0179 | -0.0177 | -0.0174 | -0.0171 | -0.0168 | -0.0165 | -0.0163 | -0.016 | -0.0157 | -0.0154 | -0.0151 | -0.0149 | -0.0146 | -0.0146 | -0.0147 | -0.0148 | -0.0147 |
| Step Change | 2.6 | -0.0126 | -0.014 | -0.0155 | -0.0169 | -0.0183 | -0.0197 | -0.0211 | -0.0202 | -0.0194 | -0.0185 | -0.0177 | -0.0168 | -0.016 | -0.0151 | -0.0143 | -0.0134 | -0.0126 | -0.0117 | -0.0109 | -0.01 | -0.0092 | -0.0083 | -0.0075 | -0.0066 | -0.0058 | -0.0049 | -0.0041 | -0.0042 | -0.0046 | -0.0049 | -0.0047 |
| Green Energy Exports | 1.9 | -0.0128 | -0.0143 | -0.0157 | -0.0171 | -0.0186 | -0.02 | -0.0214 | -0.0203 | -0.0193 | -0.0182 | -0.0172 | -0.0161 | -0.015 | -0.014 | -0.0129 | -0.0119 | -0.0108 | -0.0097 | -0.0087 | -0.0076 | -0.0065 | -0.0055 | -0.0044 | -0.0034 | -0.0023 | -0.0012 | -0.0002 | 0 | 0 | 0 | 0.0005 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
