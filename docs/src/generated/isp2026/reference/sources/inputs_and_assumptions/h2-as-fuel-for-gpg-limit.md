```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/h2_as_fuel_for_gpg_limit.jl"
```

# 2026 ISP: H2 as fuel for GPG Limit

## What this is

The `H2 as fuel for GPG Limit` worksheet gives the most hydrogen that gas-fired generators can burn, in million tonnes (Mt) per year.
Only Accelerated Transition has limits above 0, because AEMO considers hydrogen as a fuel for these generators only in that scenario ([2025 IASR, p. 74](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=74)).
The limits start in FY2030–31, or in FY2032–33 in Tasmania, and the highest is 0.055 Mt in Victoria.
[`Hydrogen demand - Domestic`](hydrogen-demand-domestic.md) already includes this hydrogen, so adding it counts it twice (`H2 as fuel for GPG Limit!B4`).


## How it is read

### Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year

The table is in `H2 as fuel for GPG Limit!B6:AG21`, its title is in `B2:AG2`, and its notes are in `B3:AG4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit = parse_table_set(
    "H2 as fuel for GPG Limit",
    "Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year";
    title_range = "B2:AG2",
    note_ranges = ["B3:AG4"],
    table_range = "B6:AG21",
)
show_table(h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit)
````

```@raw html
</details>
```

Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year: 15 rows × 32 columns [H2 as fuel for GPG Limit!B6:AG21] (showing first 10 of 15 rows)

| Region | Scenario | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SA | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| TAS | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| VIC | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| NSW | Step Change | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| QLD | Step Change | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SA | Step Change | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| TAS | Step Change | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| VIC | Step Change | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
