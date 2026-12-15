```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/gpg_emissions_reduction_biom.jl"
```

# 2024 ISP: GPG emissions reduction - BioM

## What this is

`GPG emissions reduction - BioM`. Factors projecting emissions reduction from GPG due to blending of biomethane into fuel gas.


## How it is read

### Gas fired generation emissions reduction factor from biomethane

Table set ranges: title `GPG emissions reduction - BioM!B2:B2`; notes `GPG emissions reduction - BioM!B3:B6`; table `GPG emissions reduction - BioM!B8:AH11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_emissions_reduction_biom_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "Gas fired generation emissions reduction factor from biomethane";
    title_range = "B2:B2",
    note_ranges = ["B3:B6"],
    table_range = "B8:AH11",
)
show_table(gpg_emissions_reduction_biom_factor)
````

```@raw html
</details>
```

Gas fired generation emissions reduction factor from biomethane: 3 rows × 33 columns [GPG emissions reduction - BioM!B8:AH11]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 0.9866 | 0.8511 | 0.715 | 0.5836 | 0.555 | 0.5083 | 0.4756 | 0.4749 |
| Step Change | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 0.9958 | 0.9958 | 0.9958 |
| Green Energy Exports | 1 | 1 | 1 | 1 | 0.9269 | 0.8522 | 0.8259 | 0.8126 | 0.7906 | 0.7555 | 0.7213 | 0.7016 | 0.6898 | 0.6766 | 0.6562 | 0.6291 | 0.6166 | 0.6102 | 0.601 | 0.5898 | 0.5826 | 0.5746 | 0.5694 | 0.5676 | 0.5597 | 0.5494 | 0.5099 | 0.4799 | 0.4807 | 0.4594 | 0.4146 | 0.4131 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
