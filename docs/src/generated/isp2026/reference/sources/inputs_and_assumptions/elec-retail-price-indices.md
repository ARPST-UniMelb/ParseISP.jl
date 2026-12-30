```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/elec_retail_price_indices.jl"
```

# 2026 ISP: Elec. Retail Price Indices

## What this is

The `Elec. Retail Price Indices` worksheet gives the residential electricity price of the NEM as an index, with FY2024–25 equal to 1.
The index is an average of the regions, weighted by household consumption (`Elec. Retail Price Indices!B13`).
AEMO uses the indices to estimate how consumption responds to prices ([2025 IASR, p. 117](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117)), so its demand forecasts already include this response.


## How it is read

### NEM residential electricity price index

The table is in `Elec. Retail Price Indices!B9:AG12`, its title is in `B8:AG8`, and its notes are in `B3:B6` and `B13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
elec_retail_price_indices_nem_residential_electricity_price_index = parse_table_set(
    "Elec. Retail Price Indices",
    "NEM residential electricity price index";
    title_range = "B8:AG8",
    note_ranges = ["B3:B6", "B13:B13"],
    table_range = "B9:AG12",
)
show_table(elec_retail_price_indices_nem_residential_electricity_price_index)
````

```@raw html
</details>
```

NEM residential electricity price index: 3 rows × 32 columns [Elec. Retail Price Indices!B9:AG12]

| Value 1 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Slower Growth | 1 | 0.9799 | 0.9933 | 1.006 | 1.0921 | 1.0738 | 1.0042 | 0.9165 | 0.9117 | 1.0071 | 1.0909 | 1.1489 | 1.125 | 1.1129 | 1.1447 | 1.1691 | 1.2407 | 1.3068 | 1.3285 | 1.2928 | 1.2432 | 1.2297 | 1.222 | 1.23 | 1.2382 | 1.2456 | 1.252 | 1.2532 | 1.2524 | 1.2518 | 1.2518 |
| Step Change | 1 | 0.9811 | 1.0012 | 1.0128 | 1.0773 | 1.0868 | 1.0436 | 0.9738 | 0.9601 | 1.0378 | 1.1132 | 1.1167 | 1.0715 | 1.0456 | 1.0794 | 1.1074 | 1.1299 | 1.1601 | 1.1831 | 1.1932 | 1.1927 | 1.1895 | 1.2017 | 1.2105 | 1.2197 | 1.2276 | 1.2342 | 1.235 | 1.2336 | 1.2322 | 1.2322 |
| Accelerated Transition | 1 | 0.982 | 1.0039 | 1.0084 | 1.0093 | 0.9898 | 0.9513 | 0.9739 | 0.9882 | 1.0443 | 1.0266 | 1.0178 | 0.9944 | 1.0138 | 1.0787 | 1.1266 | 1.1584 | 1.1602 | 1.1527 | 1.1547 | 1.1605 | 1.1738 | 1.194 | 1.2119 | 1.2326 | 1.2533 | 1.2732 | 1.2775 | 1.2751 | 1.2725 | 1.2725 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
