```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/desalination_demand_for_h2.jl"
```

# 2026 ISP: Desalination demand for H2

## What this is

The `Desalination demand for H2` worksheet gives the projected electricity demand for desalinating the water that electrolysers need.
The desalination plant can be in another subregion than the one in the table, because AEMO assumes that the water is desalinated at the coast and piped to the electrolysers (`Desalination demand for H2!B5`).


## How it is read

### Desalination electricity demand for hydrogen (GWh/annum)

The table is in `Desalination demand for H2!B7:AH52`, its title is in `B2:AH2`, and its notes are in `B3:AH5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen = parse_table_set(
    "Desalination demand for H2",
    "Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH5"],
    table_range = "B7:AH52",
)
show_table(desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen)
````

```@raw html
</details>
```

Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios: 45 rows × 33 columns [Desalination demand for H2!B7:AH52] (showing first 10 of 45 rows)

| Subregion | Region | Scenario | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW | NSW | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.01 | 0.0291 | 0.0599 | 0.1053 | 0.1664 | 0.2051 | 0.2419 | 0.2741 | 0.3007 | 0.323 | 0.3422 | 0.3626 | 0.3886 | 0.4209 | 0.4631 | 0.5187 | 0.5824 | 0.6472 | 0.7107 | 0.762 | 0.7949 | 0.8135 | 0.8225 | 0.8323 | 0.8504 |
| NNSW | NSW | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.01 | 0.0291 | 0.0599 | 0.1053 | 0.1664 | 0.2051 | 0.2419 | 0.2741 | 0.3007 | 0.323 | 0.3422 | 0.3626 | 0.3886 | 0.4209 | 0.4631 | 0.5187 | 0.5824 | 0.6472 | 0.7107 | 0.762 | 0.7949 | 0.8135 | 0.8225 | 0.8323 | 0.8504 |
| SNSW | NSW | Slower Growth | 0.0003 | 0.0003 | 0.0003 | 0.0003 | 0.0003 | 0.01 | 0.0291 | 0.0599 | 0.1053 | 0.1664 | 0.2051 | 0.2419 | 0.2741 | 0.3007 | 0.323 | 0.3422 | 0.3626 | 0.3886 | 0.4209 | 0.4631 | 0.5187 | 0.5824 | 0.6472 | 0.7107 | 0.762 | 0.7949 | 0.8135 | 0.8225 | 0.8323 | 0.8504 |
| SNW | NSW | Slower Growth | 0.0024 | 0.0024 | 0.0024 | 0.0024 | 0.0024 | 0.0701 | 0.2035 | 0.4195 | 0.737 | 1.1647 | 1.436 | 1.693 | 1.9189 | 2.1046 | 2.2609 | 2.3953 | 2.5382 | 2.7201 | 2.9463 | 3.2418 | 3.6308 | 4.0771 | 4.5306 | 4.9746 | 5.3338 | 5.5645 | 5.6945 | 5.7578 | 5.8263 | 5.9527 |
| CQ | QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.002 | 0.006 | 0.0132 | 0.0244 | 0.04 | 0.0499 | 0.0577 | 0.0639 | 0.0687 | 0.073 | 0.0775 | 0.0832 | 0.0902 | 0.098 | 0.1087 | 0.1245 | 0.1445 | 0.1679 | 0.195 | 0.2212 | 0.2408 | 0.255 | 0.2658 | 0.2732 | 0.2792 |
| GG | QLD | Slower Growth | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 | 0.1428 |
| NQ | QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.003 | 0.0091 | 0.0199 | 0.0367 | 0.0599 | 0.0748 | 0.0865 | 0.0958 | 0.1031 | 0.1096 | 0.1162 | 0.1249 | 0.1352 | 0.147 | 0.1631 | 0.1868 | 0.2167 | 0.2519 | 0.2925 | 0.3318 | 0.3612 | 0.3825 | 0.3987 | 0.4097 | 0.4187 |
| SQ | QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.014 | 0.0423 | 0.0927 | 0.1711 | 0.2797 | 0.349 | 0.4038 | 0.447 | 0.4811 | 0.5113 | 0.5424 | 0.5826 | 0.6311 | 0.686 | 0.761 | 0.8715 | 1.0115 | 1.1755 | 1.365 | 1.5483 | 1.6857 | 1.7852 | 1.8605 | 1.9121 | 1.9541 |
| CSA | SA | Slower Growth | 0.0082 | 0.0082 | 0.0082 | 0.0082 | 0.0082 | 0.0082 | 0.0091 | 0.0226 | 0.046 | 0.0801 | 0.1035 | 0.1246 | 0.1419 | 0.1544 | 0.1649 | 0.1759 | 0.1895 | 0.2069 | 0.2296 | 0.2596 | 0.3006 | 0.35 | 0.4049 | 0.4644 | 0.5213 | 0.5655 | 0.5993 | 0.6269 | 0.6493 | 0.6701 |
| NSA | SA | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.0015 | 0.0054 | 0.0136 | 0.0276 | 0.048 | 0.0621 | 0.0747 | 0.0852 | 0.0926 | 0.0989 | 0.1056 | 0.1137 | 0.1242 | 0.1377 | 0.1558 | 0.1804 | 0.21 | 0.2429 | 0.2787 | 0.3128 | 0.3393 | 0.3596 | 0.3761 | 0.3896 | 0.4021 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
