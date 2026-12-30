```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/connection_cost.jl"
```

# 2026 ISP: Connection cost

## What this is

The `Connection cost` worksheet gives the cost of connecting a new project to the grid, in \$/kW, in addition to its [build cost](build-costs.md) (`Connection cost!B3`).
The costs are those of Step Change in FY2025–26, in real 2025 dollars, and [Connection cost forecasts](connection-cost-forecasts.md) gives the other scenarios and years.
They leave out system strength, which [Power System Security](power-system-security.md) gives in \$/kW (`Connection cost!B60`).
In [New Entrant Data Summary](new-entrant-data-summary.md), AEMO also multiplies the connection cost by the [locational cost factor](locational-cost-factors.md) of the technology.


## How it is read

### Initial connection costs (\$/kW), Wind and solar connection costs

Five offshore zones have `-` instead of a cost, because the build cost of offshore wind already includes the connection (`Connection cost!B61`).

The table is in `Connection cost!B7:J57`, its title is in `B6:J6`, and its notes are in `B2:B4` and `B58:J61`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_wind_and_solar_connection_costs = parse_table_set(
    "Connection cost",
    "Initial connection costs (\$/kW), Wind and solar connection costs";
    title_range = "B6:J6",
    note_ranges = ["B2:B4", "B58:J61"],
    table_range = "B7:J57",
)
show_table(connection_cost_wind_and_solar_connection_costs)
````

```@raw html
</details>
```

Initial connection costs (\$/kW), Wind and solar connection costs: 50 rows × 8 columns [Connection cost!B7:J57] (showing first 10 of 50 rows)

| REZ ID | REZ names | Region | REZ network voltage (kV) | Connection capacity (MVA) | Feeder length (km) | Total cost (\$M) | \$/kW |
|:--|:--|:--|--:|--:|--:|--:|--:|
| N0 | Non REZ NSW | NSW | 500 | 600 | 20 | 184.035 | 306.7249 |
| N1 | North West NSW | NSW | 330 | 400 | 10 | 74.2282 | 185.5706 |
| N2 | New England | NSW | 330 | 400 | 10 | 74.2282 | 185.5706 |
| N3 | Central-West Orana | NSW | 330 | 400 | 10 | 77.4471 | 193.6177 |
| N4 | Broken Hill | NSW | 220 | 250 | 10 | 57.3833 | 229.5333 |
| N5 | South West NSW | NSW | 330 | 400 | 10 | 77.7042 | 194.2605 |
| N6 | Wagga Wagga | NSW | 330 | 400 | 10 | 77.4471 | 193.6177 |
| N7 | Tumut | NSW | 330 | 400 | 5 | 59.9639 | 149.9097 |
| N8 | Cooma-Monaro | NSW | 330 | 400 | 5 | 59.9639 | 149.9097 |
| N9a | Hunter-Central Coast | NSW | 330 | 400 | 5 | 55.0917 | 137.7293 |


### Connection costs of other generation by region (\$/kW)

The row `Table Note Number` contains the numbers of AEMO's notes, and not costs.
Distributed resources solar and batteries are mid-scale projects (`Connection cost!B73`).

The table is in `Connection cost!B63:R69`, its title is in `B62:R62`, and its notes are in `B2:B4`, `B64:R64`, and `B70:R73`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
connection_cost_other_generation_regional_connection_costs = parse_table_set(
    "Connection cost",
    "Connection costs of other generation by region (\$/kW)";
    title_range = "B62:R62",
    note_ranges = ["B2:B4", "B64:R64", "B70:R73"],
    table_range = "B63:R69",
)
show_table(connection_cost_other_generation_regional_connection_costs)
````

```@raw html
</details>
```

Connection costs of other generation by region (\$/kW): 6 rows × 17 columns [Connection cost!B63:R69]

| Region | CCGT | CCGT with CCS | OCGT (small GT) | OCGT (large GT) | Distributed resources solar | Distributed resources batteries | Biomass | Battery storage (1hr storage) | Battery storage (2hrs storage) | Battery storage (4hrs storage) | Battery Storage (8hrs storage) | Pumped Hydro (10hrs storage) | Pumped Hydro (24hrs storage) | Pumped Hydro (48hrs storage) | Alkaline Electrolyser | BOTN - Cethana |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Table Note Number | 2 | missing | 2 | missing | 3 | 3 | missing | missing | missing | missing | missing | 3 | missing | missing | missing | missing |
| QLD | 120.3165 | 120.3165 | 120.3165 | 120.3165 | 197.8762 | 140.8755 | 120.3165 | 99.3914 | 99.3914 | 99.3914 | 99.3914 | 120.3165 | 120.3165 | 120.3165 | 120.3165 | 0 |
| NSW | 101.5023 | 101.5023 | 101.5023 | 101.5023 | 197.8762 | 140.8755 | 101.5023 | 84.7585 | 84.7585 | 84.7585 | 84.7585 | 101.5023 | 101.5023 | 101.5023 | 101.5023 | 0 |
| VIC | 77.761 | 77.761 | 129.7751 | 129.7751 | 197.8762 | 140.8755 | 129.7751 | 107.5374 | 107.5374 | 107.5374 | 107.5374 | 129.7751 | 129.7751 | 129.7751 | 129.7751 | 0 |
| SA | 120.3165 | 120.3165 | 120.3165 | 120.3165 | 197.8762 | 140.8755 | 120.3165 | 99.3914 | 99.3914 | 99.3914 | 99.3914 | 120.3165 | 120.3165 | 120.3165 | 120.3165 | 0 |
| TAS | 129.7751 | 129.7751 | 129.7751 | 129.7751 | 197.8762 | 140.8755 | 129.7751 | 107.5374 | 107.5374 | 107.5374 | 107.5374 | 129.7751 | 129.7751 | 129.7751 | 129.7751 | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
