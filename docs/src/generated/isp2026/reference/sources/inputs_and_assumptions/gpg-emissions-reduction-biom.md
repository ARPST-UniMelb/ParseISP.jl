```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/gpg_emissions_reduction_biom.jl"
```

# 2026 ISP: GPG emissions reduction - BioM

## What this is

The `GPG emissions reduction - BioM` worksheet gives the factors for the biomethane that AEMO expects in the gas network.
AEMO multiplies the emissions of each gas generator in [`Emissions intensity`](emissions-intensity.md) by the factor (`GPG emissions reduction - BioM!B4`).
The factor is the share of the emissions that remains, so 0.77 for Step Change in FY2049–50 lowers them by 23%.
Every region has the same factor, because AEMO calculates one ratio of natural gas to biomethane for the whole NEM (`GPG emissions reduction - BioM!B5`).


## How it is read

### GPG biomethane-blending emissions factor

The table is in `GPG emissions reduction - BioM!B8:AF11`, its title is in `B2:AF2`, and its notes are in `B3:AF6` and `B12:AF12`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "GPG biomethane-blending emissions factor";
    title_range = "B2:AF2",
    note_ranges = ["B3:AF6", "B12:AF12"],
    table_range = "B8:AF11",
)
show_table(gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor)
````

```@raw html
</details>
```

GPG biomethane-blending emissions factor: 3 rows × 31 columns [GPG emissions reduction - BioM!B8:AF11]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Slower Growth | 0.9999 | 0.9997 | 0.9974 | 0.9947 | 0.9922 | 0.9898 | 0.9898 | 0.9892 | 0.9886 | 0.9871 | 0.9873 | 0.9865 | 0.9849 | 0.9815 | 0.9768 | 0.9721 | 0.9666 | 0.959 | 0.9504 | 0.9429 | 0.9315 | 0.9155 | 0.8971 | 0.8754 | 0.8453 | 0.8238 | 0.8013 | 0.7837 | 0.7696 | 0.7616 |
| Step Change | 0.9998 | 0.9943 | 0.9899 | 0.9862 | 0.9823 | 0.9781 | 0.9734 | 0.9705 | 0.9683 | 0.9661 | 0.9639 | 0.9619 | 0.9597 | 0.9571 | 0.954 | 0.9502 | 0.9454 | 0.9391 | 0.9305 | 0.9178 | 0.8972 | 0.8706 | 0.8382 | 0.8045 | 0.7684 | 0.7472 | 0.731 | 0.7214 | 0.7152 | 0.7092 |
| Accelerated Transition | 0.9995 | 0.9905 | 0.9673 | 0.9325 | 0.8933 | 0.8503 | 0.8106 | 0.783 | 0.7608 | 0.7409 | 0.7193 | 0.7035 | 0.6853 | 0.6607 | 0.6338 | 0.6171 | 0.6045 | 0.6011 | 0.604 | 0.6158 | 0.6385 | 0.6576 | 0.6754 | 0.687 | 0.6964 | 0.7039 | 0.7106 | 0.7178 | 0.7234 | 0.7243 |


## How ParseISP uses it

For new gas generators, `Generator.co2` already includes the factor for Step Change in FY2033–34, so multiplying it by another factor counts the biomethane twice.
For existing and planned gas generators, `Generator.co2` does not include a factor.
[Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the emissions of another scenario or year.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
