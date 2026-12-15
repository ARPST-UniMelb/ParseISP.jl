```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/h2_gpg_emissions_reduction.jl"
```

# 2024 ISP: H2 GPG_emissions reduction

## What this is

`H2 GPG_emissions reduction`.


## How it is read

### Gas fired generation emissions reduction factor from hydrogen — Kogan Gas

Table set ranges: title `H2 GPG_emissions reduction !B2:B2`; notes `H2 GPG_emissions reduction !B3:B7`; table `H2 GPG_emissions reduction !A8:AH11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
h2_gpg_emissions_reduction_kogan_gas = parse_table_set(
    "H2 GPG_emissions reduction ",
    "Gas fired generation emissions reduction factor from hydrogen — Kogan Gas";
    title_range = "B2:B2",
    note_ranges = ["B3:B7"],
    table_range = "A8:AH11",
)
show_table(h2_gpg_emissions_reduction_kogan_gas)
````

```@raw html
</details>
```

Gas fired generation emissions reduction factor from hydrogen — Kogan Gas: 3 rows × 34 columns [H2 GPG_emissions reduction !A8:AH11]

| Value 1 | Kogan Gas | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Kogan Gas | Progressive Change | N/A | N/A | N/A | N/A | 1 | 1 | 0.95 | 0.9 | 0.85 | 0.65 | 0.5 | 0.3 | 0.15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Kogan Gas | Step Change | N/A | N/A | N/A | N/A | 1 | 1 | 0.95 | 0.85 | 0.75 | 0.5 | 0.3 | 0.15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Kogan Gas | Green Energy Exports | N/A | N/A | N/A | N/A | 1 | 1 | 0.9 | 0.7 | 0.5 | 0.3 | 0.1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


### Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine

Table set ranges: title `H2 GPG_emissions reduction !B2:B2`; notes `H2 GPG_emissions reduction !B3:B7`; table `H2 GPG_emissions reduction !A15:AH18`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
h2_gpg_emissions_reduction_sa_hydrogen_turbine = parse_table_set(
    "H2 GPG_emissions reduction ",
    "Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine";
    title_range = "B2:B2",
    note_ranges = ["B3:B7"],
    table_range = "A15:AH18",
)
show_table(h2_gpg_emissions_reduction_sa_hydrogen_turbine)
````

```@raw html
</details>
```

Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine: 3 rows × 34 columns [H2 GPG_emissions reduction !A15:AH18]

| Value 1 | SA Hydrogen Turbine | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| SA Hydrogen Turbine | Progressive Change | N/A | N/A | N/A | 0.9 | 0.75 | 0.5 | 0.3 | 0.15 | 0.1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SA Hydrogen Turbine | Step Change | N/A | N/A | N/A | 0.9 | 0.75 | 0.5 | 0.3 | 0.15 | 0.1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SA Hydrogen Turbine | Green Energy Exports | N/A | N/A | N/A | 0.9 | 0.75 | 0.5 | 0.3 | 0.15 | 0.1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
