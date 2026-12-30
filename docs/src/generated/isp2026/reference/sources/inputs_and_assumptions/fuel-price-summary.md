```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/fuel_price_summary.jl"
```

# 2026 ISP: Fuel Price Summary

## What this is

The `Fuel Price Summary` worksheet gives the fuel price of each generator in one scenario, calculated from AEMO's price forecasts, in real June 2025 dollars per GJ.
The published workbook selects Step Change (`Fuel Price Summary!C7`), and [Coal and Biomass price](coal-and-biomass-price.md) and [Gas, Liquid fuel, H2 price](gas-liquid-fuel-h2-price.md) give the prices of all scenarios.
The prices of gas generators already include the biomethane that AEMO assumes in the gas network, so blending it again counts it twice.


## How it is read

### Fuel-price scenario selection

The table is in `Fuel Price Summary!B7:C9`, and its notes are in `B2:C3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_scenario_selection = parse_table_set(
    "Fuel Price Summary",
    "Fuel-price scenario selection";
    title_range = nothing,
    note_ranges = ["B2:C3"],
    table_range = "B7:C9",
    column_names = ["Mapping field", "Workbook selection"],
)
show_table(fuel_price_summary_scenario_selection)
````

```@raw html
</details>
```

Fuel-price scenario selection: 2 rows × 2 columns [Fuel Price Summary!B7:C9]

| Mapping field | Workbook selection |
|:--|:--|
| Gas price scenario | Step Change |
| Coal price scenario | Step Change |


### Price scenarios of each ISP scenario

The table is in `Fuel Price Summary!H7:U9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_consultant_scenario_mapping = parse_table_set(
    "Fuel Price Summary",
    "Price scenarios of each ISP scenario";
    title_range = nothing,
    note_ranges = String[],
    table_range = "H7:U9",
    column_names = [
        "Consultant mapping field",
        "Step Change",
        "Slower Growth",
        "Accelerated Transition",
    ],
)
show_table(fuel_price_summary_consultant_scenario_mapping)
````

```@raw html
</details>
```

Price scenarios of each ISP scenario: 2 rows × 4 columns [Fuel Price Summary!H7:U9]

| Consultant mapping field | Step Change | Slower Growth | Accelerated Transition |
|:--|:--|:--|:--|
| Gas price scenario | Step Change | Slower Growth | Accelerated Transition |
| Coal and biomass price scenario | Step Change | Slower Growth | Accelerated Transition |


### Existing generator fuel prices

The table is in `Fuel Price Summary!B12:AK738`, and its title is in `B11:AK11`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_existing_generator_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "Existing generator fuel prices";
    title_range = "B11:AK11",
    note_ranges = String[],
    table_range = "B12:AK738",
)
show_table(fuel_price_summary_existing_generator_fuel_prices)
````

```@raw html
</details>
```

Existing generator fuel prices: 726 rows × 36 columns [Fuel Price Summary!B12:AK738] (showing first 10 of 726 rows)

| Generator | Status | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| BW01 | Existing | NSW | Black Coal | CNSW | Bayswater | 4.1241 | 3.8288 | 3.7473 | 4.2769 | 4.3481 | 3.9306 | 3.839 | 3.7473 | 3.6659 | 3.5742 | 3.4826 | 3.4011 | 3.3095 | 3.228 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 |
| BW02 | Existing | NSW | Black Coal | CNSW | Bayswater | 4.1241 | 3.8288 | 3.7473 | 4.2769 | 4.3481 | 3.9306 | 3.839 | 3.7473 | 3.6659 | 3.5742 | 3.4826 | 3.4011 | 3.3095 | 3.228 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 |
| BW03 | Existing | NSW | Black Coal | CNSW | Bayswater | 4.1241 | 3.8288 | 3.7473 | 4.2769 | 4.3481 | 3.9306 | 3.839 | 3.7473 | 3.6659 | 3.5742 | 3.4826 | 3.4011 | 3.3095 | 3.228 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 |
| BW04 | Existing | NSW | Black Coal | CNSW | Bayswater | 4.1241 | 3.8288 | 3.7473 | 4.2769 | 4.3481 | 3.9306 | 3.839 | 3.7473 | 3.6659 | 3.5742 | 3.4826 | 3.4011 | 3.3095 | 3.228 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 | 3.1771 |
| CALL_B_1 | Existing | QLD | Black Coal | CQ | Callide B | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 |
| CALL_B_2 | Existing | QLD | Black Coal | CQ | Callide B | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 |
| CPP_3 | Existing | QLD | Black Coal | CQ | Callide C | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 |
| CPP_4 | Existing | QLD | Black Coal | CQ | Callide C | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 | 3.3197 |
| ER01 | Existing | NSW | Black Coal | SNW | Eraring | 7.0161 | 6.3542 | 5.6923 | 5.0304 | 4.3685 | 3.9917 | 3.9103 | 3.8186 | 3.7372 | 3.6455 | 3.564 | 3.4826 | 3.3909 | 3.3095 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 |
| ER02 | Existing | NSW | Black Coal | SNW | Eraring | 7.0161 | 6.3542 | 5.6923 | 5.0304 | 4.3685 | 3.9917 | 3.9103 | 3.8186 | 3.7372 | 3.6455 | 3.564 | 3.4826 | 3.3909 | 3.3095 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 | 3.2687 |


### New entrant fuel prices

The table is in `Fuel Price Summary!B744:AK1268`, and its title is in `B743:AK743`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fuel_price_summary_new_entrant_fuel_prices = parse_table_set(
    "Fuel Price Summary",
    "New entrant fuel prices";
    title_range = "B743:AK743",
    note_ranges = String[],
    table_range = "B744:AK1268",
)
show_table(fuel_price_summary_new_entrant_fuel_prices)
````

```@raw html
</details>
```

New entrant fuel prices: 524 rows × 36 columns [Fuel Price Summary!B744:AK1268] (showing first 10 of 524 rows)

| Generator | Status | Region | Fuel type | REZ/Sub-region | Fuel cost mapping | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NQ SAT - Distributed Resources | New Entrant | QLD | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| CQ SAT - Distributed Resources | New Entrant | QLD | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| GG SAT - Distributed Resources | New Entrant | QLD | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SQ SAT - Distributed Resources | New Entrant | QLD | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| NNSW SAT - Distributed Resources | New Entrant | NSW | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| CNSW SAT - Distributed Resources | New Entrant | NSW | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SNW SAT - Distributed Resources | New Entrant | NSW | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SNSW SAT - Distributed Resources | New Entrant | NSW | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| MEL SAT - Distributed Resources | New Entrant | VIC | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| SEV SAT - Distributed Resources | New Entrant | VIC | Solar | Not Applicable | Solar | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |


## How ParseISP uses it

ParseISP writes the price of FY2025–26 to `Generator.cfuel` and uses it in `Generator.cvar`.
Both columns have one value for all scenarios and years, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the price of another scenario or year.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
