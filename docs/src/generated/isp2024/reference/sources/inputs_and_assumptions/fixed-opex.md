```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/fixed_opex.jl"
```

# 2024 ISP: Fixed OPEX

## What this is

The `Fixed OPEX` worksheet gives the operating and maintenance cost that a generator or storage unit has each year regardless of its output, in \$/kW per year and real 2023 dollars.
The costs of new technologies already include the `O&M costs` factor of [Locational Cost Factors](locational-cost-factors.md) (`Fixed OPEX!F29`), so multiplying them by it again counts it twice.
Existing and planned wind farms, solar farms, batteries, and pumped hydro have the new-technology cost of a low-cost zone, wherever they are (`Fixed OPEX!B80`).
For batteries, the cost includes extended warranties for a 20-year battery life (`Fixed OPEX!F31`).


## How it is read

### Existing, committed, anticipated, and additional generators (\$/kW/year, real 2023 dollars)

The table is in `Fixed OPEX!B6:D77`, its title is in `B5:D5`, and its notes are in `B2:B3` and `B78:D84`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fixed_opex_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Fixed OPEX",
    "existing, committed, anticipated, and additional generators (\\\$/kW/year, real 2023 dollars)";
    title_range = "B5:D5",
    note_ranges = ["B2:B3", "B78:D84"],
    table_range = "B6:D77",
    header_rows = 2,
)
show_table(fixed_opex_existing_committed_anticipated_and_additional_generators)
````

```@raw html
</details>
```

existing, committed, anticipated, and additional generators (\$/kW/year, real 2023 dollars): 70 rows × 3 columns [Fixed OPEX!B6:D77] (showing first 10 of 70 rows)

| Generator | Technology | Fixed OPEX (\$/kW/year) |
|:--|:--|--:|
| Bayswater | Steam Sub Critical | 64.5 |
| Eraring | Steam Sub Critical | 64.5 |
| Liddell | Steam Sub Critical | 64.5 |
| Mt Piper | Steam Sub Critical | 64.5 |
| Vales Point B | Steam Sub Critical | 64.5 |
| Callide B | Steam Sub Critical | 63.48 |
| Callide C | Steam Super Critical | 63.48 |
| Gladstone | Steam Sub Critical | 63.48 |
| Kogan Creek | Steam Super Critical | 63.48 |
| Millmerran | Steam Super Critical | 63.48 |


### New entrant technologies after applying locational cost factors (\$/kW sent out/year, real 2023 dollars)

The table is in `Fixed OPEX!F6:U26`, its title is in `F5:U5`, and its notes are in `B2:B3` and `F27:U32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "new entrant technologies after applying locational cost factors (\\\$/kW sent out/year, real 2023 dollars)";
    title_range = "F5:U5",
    note_ranges = ["B2:B3", "F27:U32"],
    table_range = "F6:U26",
    header_rows = 2,
)
show_table(fixed_opex_new_entrant_fixed_opex)
````

```@raw html
</details>
```

new entrant technologies after applying locational cost factors (\$/kW sent out/year, real 2023 dollars): 19 rows × 16 columns [Fixed OPEX!F6:U26] (showing first 10 of 19 rows)

| Generator | Fixed OPEX (\$/kW sent out/year) — NSW Low | Fixed OPEX (\$/kW sent out/year) — NSW Medium | Fixed OPEX (\$/kW sent out/year) — NSW High | Fixed OPEX (\$/kW sent out/year) — QLD Low | Fixed OPEX (\$/kW sent out/year) — QLD Medium | Fixed OPEX (\$/kW sent out/year) — QLD High | Fixed OPEX (\$/kW sent out/year) — SA Low | Fixed OPEX (\$/kW sent out/year) — SA Medium | Fixed OPEX (\$/kW sent out/year) — SA High | Fixed OPEX (\$/kW sent out/year) — TAS Low | Fixed OPEX (\$/kW sent out/year) — TAS Medium | Fixed OPEX (\$/kW sent out/year) — TAS High | Fixed OPEX (\$/kW sent out/year) — VIC Low | Fixed OPEX (\$/kW sent out/year) — VIC Medium | Fixed OPEX (\$/kW sent out/year) — VIC High |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | 13.4732 | 14.551 | 15.7636 | 13.4732 | 15.09 | 16.8415 | 13.4732 | 15.09 | 16.7067 | 13.4732 | 14.6858 | 15.7636 | 13.4732 | 13.8774 | 14.1468 |
| OCGT (large GT) | 10.9069 | 11.7794 | 12.761 | 10.9069 | 12.2157 | 13.6336 | 10.9069 | 12.2157 | 13.5245 | 10.9069 | 11.8885 | 12.761 | 10.9069 | 11.2341 | 11.4522 |
| CCGT | 11.6554 | 12.5878 | 13.6368 | 11.6554 | 13.054 | 14.5692 | 11.6554 | 13.054 | 14.4527 | 11.6554 | 12.7044 | 13.6368 | 11.6554 | 12.005 | 12.2381 |
| CCGT with CCS | 17.4831 | 18.8817 | 20.4552 | 17.4831 | 19.581 | 21.8538 | 17.4831 | 19.581 | 21.679 | 17.4831 | 19.0565 | 20.4552 | 17.4831 | 18.0075 | 18.3572 |
| Biomass | 161.4793 | 174.3976 | 188.9307 | 161.4793 | 180.8568 | 201.8491 | 161.4793 | 180.8568 | 200.2343 | 161.4793 | 176.0124 | 188.9307 | 161.4793 | 166.3236 | 169.5532 |
| Large scale Solar PV | 18.1781 | 19.6323 | 21.2684 | 18.1781 | 20.3595 | 22.7226 | 18.1781 | 20.3595 | 22.5408 | 18.1781 | 19.8141 | 21.2684 | 18.1781 | 18.7234 | 19.087 |
| Solar Thermal (15hrs storage) | 141.1476 | 152.4394 | 165.1427 | 141.1476 | 158.0853 | 176.4345 | 141.1476 | 158.0853 | 175.023 | 141.1476 | 153.8509 | 165.1427 | 141.1476 | 145.382 | 148.205 |
| Battery storage (1hr storage) | 7.592 | 8.1994 | 8.8827 | 7.592 | 8.5031 | 9.49 | 7.592 | 8.5031 | 9.4141 | 7.592 | 8.2753 | 8.8827 | 7.592 | 7.8198 | 7.9716 |
| Battery storage (2hrs storage) | 10.7999 | 11.6639 | 12.6359 | 10.7999 | 12.0959 | 13.4999 | 10.7999 | 12.0959 | 13.3919 | 10.7999 | 11.7719 | 12.6359 | 10.7999 | 11.1239 | 11.3399 |
| Battery storage (4hrs storage) | 17.3227 | 18.7085 | 20.2675 | 17.3227 | 19.4014 | 21.6533 | 17.3227 | 19.4014 | 21.4801 | 17.3227 | 18.8817 | 20.2675 | 17.3227 | 17.8423 | 18.1888 |


## How ParseISP uses it

ParseISP writes the costs of thermal and hydro generators to `Generator.cfom`, in \$/MW per year.
New thermal units have the cost of their cost zone.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
