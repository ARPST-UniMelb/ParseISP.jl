```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/hydrogen_demand_domestic.jl"
```

# 2026 ISP: Hydrogen demand - Domestic

## What this is

The `Hydrogen demand - Domestic` worksheet gives the projected additional domestic hydrogen consumption.
The values leave out existing consumption (`Hydrogen demand - Domestic!B4`) and the hydrogen for green commodities.
AEMO assumes that electrolysers in REZs make all of this hydrogen (`Hydrogen demand - Domestic!B5`), so its electricity in TWh is the consumption in Mt multiplied by the rate in kWh/kg of [Other hydrogen assumptions](other-hydrogen-assumptions.md).


## How it is read

### Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum)

The table is in `Hydrogen demand - Domestic!B8:AH53`, its title is in `B2:AH2`, and its notes are in `B3:AH6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_demand_domestic_domestic_hydrogen_demand = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH6"],
    table_range = "B8:AH53",
)
show_table(hydrogen_demand_domestic_domestic_hydrogen_demand)
````

```@raw html
</details>
```

Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55: 45 rows × 33 columns [Hydrogen demand - Domestic!B8:AH53] (showing first 10 of 45 rows)

| Subregion | Region | Scenario | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| CNSW | NSW | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.0002 | 0.0007 | 0.0014 | 0.0024 | 0.0038 | 0.0047 | 0.0055 | 0.0063 | 0.0069 | 0.0074 | 0.0078 | 0.0083 | 0.0089 | 0.0096 | 0.0106 | 0.0118 | 0.0133 | 0.0148 | 0.0162 | 0.0174 | 0.0182 | 0.0186 | 0.0188 | 0.019 | 0.0194 |
| NNSW | NSW | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.0002 | 0.0007 | 0.0014 | 0.0024 | 0.0038 | 0.0047 | 0.0055 | 0.0063 | 0.0069 | 0.0074 | 0.0078 | 0.0083 | 0.0089 | 0.0096 | 0.0106 | 0.0118 | 0.0133 | 0.0148 | 0.0162 | 0.0174 | 0.0182 | 0.0186 | 0.0188 | 0.019 | 0.0194 |
| SNSW | NSW | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.0002 | 0.0007 | 0.0014 | 0.0024 | 0.0038 | 0.0047 | 0.0055 | 0.0063 | 0.0069 | 0.0074 | 0.0078 | 0.0083 | 0.0089 | 0.0096 | 0.0106 | 0.0118 | 0.0133 | 0.0148 | 0.0162 | 0.0174 | 0.0182 | 0.0186 | 0.0188 | 0.019 | 0.0194 |
| SNW | NSW | Slower Growth | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0016 | 0.0046 | 0.0096 | 0.0168 | 0.0266 | 0.0328 | 0.0387 | 0.0438 | 0.0481 | 0.0516 | 0.0547 | 0.058 | 0.0621 | 0.0673 | 0.0741 | 0.0829 | 0.0931 | 0.1035 | 0.1136 | 0.1218 | 0.1271 | 0.1301 | 0.1315 | 0.1331 | 0.136 |
| CQ | QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0.0001 | 0.0003 | 0.0006 | 0.0009 | 0.0011 | 0.0013 | 0.0014 | 0.0016 | 0.0017 | 0.0018 | 0.0019 | 0.002 | 0.0022 | 0.0025 | 0.0028 | 0.0033 | 0.0038 | 0.0044 | 0.005 | 0.0054 | 0.0058 | 0.006 | 0.0062 | 0.0063 |
| GG | QLD | Slower Growth | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 | 0.0032 |
| NQ | QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.0001 | 0.0002 | 0.0004 | 0.0008 | 0.0014 | 0.0017 | 0.002 | 0.0022 | 0.0023 | 0.0025 | 0.0026 | 0.0028 | 0.0031 | 0.0033 | 0.0037 | 0.0042 | 0.0049 | 0.0057 | 0.0066 | 0.0075 | 0.0082 | 0.0086 | 0.009 | 0.0093 | 0.0095 |
| SQ | QLD | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0.0003 | 0.001 | 0.0021 | 0.0039 | 0.0063 | 0.0079 | 0.0091 | 0.0101 | 0.0109 | 0.0116 | 0.0123 | 0.0132 | 0.0143 | 0.0155 | 0.0172 | 0.0197 | 0.0229 | 0.0266 | 0.0308 | 0.035 | 0.0381 | 0.0403 | 0.042 | 0.0432 | 0.0442 |
| CSA | SA | Slower Growth | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0001 | 0.0002 | 0.0004 | 0.0008 | 0.0014 | 0.0017 | 0.0021 | 0.0024 | 0.0026 | 0.0028 | 0.003 | 0.0032 | 0.0035 | 0.0039 | 0.0044 | 0.0051 | 0.0059 | 0.0068 | 0.0078 | 0.0088 | 0.0095 | 0.0101 | 0.0106 | 0.011 | 0.0113 |
| NSA | SA | Slower Growth | 0 | 0 | 0 | 0 | 0 | 0 | 0.0001 | 0.0002 | 0.0005 | 0.0008 | 0.001 | 0.0013 | 0.0014 | 0.0016 | 0.0017 | 0.0018 | 0.0019 | 0.0021 | 0.0023 | 0.0026 | 0.003 | 0.0035 | 0.0041 | 0.0047 | 0.0053 | 0.0057 | 0.0061 | 0.0063 | 0.0066 | 0.0068 |


## How ParseISP uses it

ParseISP converts this hydrogen to electricity and writes it to `Electrolyser_energy_sched`, in MWh for each month ([Electrolysers and arc furnaces](../../../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)).
Each month gets a share in proportion to its number of days.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
