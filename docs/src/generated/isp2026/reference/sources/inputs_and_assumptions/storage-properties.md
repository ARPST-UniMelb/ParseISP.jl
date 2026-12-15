```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/storage_properties.jl"
```

# 2026 ISP: Storage properties

## What this is

`Storage properties`. Battery storage to power ratio and round-trip efficiency.


## How it is read

### Battery properties

Table set ranges: title `Storage properties!B2:J2`; notes `Storage properties!B14:J19`; table `Storage properties!B4:J13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_battery_properties = parse_table_set(
    "Storage properties",
    "Battery properties";
    title_range = "B2:J2",
    note_ranges = ["B14:J19"],
    table_range = "B4:J13",
    header_rows = 2,
)
show_table(storage_properties_battery_properties)
````

```@raw html
</details>
```

Battery properties: 8 rows × 9 columns [Storage properties!B4:J13]

| Technology | Maximum power1 — MW | Energy capacity2 — Hours | Charge efficiency — % | Discharge efficiency — % | Allowable max state of charge3 — % | Allowable min state of charge — % | Round trip efficiency4 — % | Annual degradation5 — % |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| Battery storage (1hr storage) | 1 | 1 | 92 | 92 | 99.15 | 0 | 84 | 1.8 |
| Battery storage (2hrs storage) | 1 | 2 | 92 | 92 | 99.05 | 0 | 84 | 1.8 |
| Battery storage (4hrs storage) | 1 | 4 | 92.5 | 92.5 | 98.8 | 0 | 85 | 1.4 |
| Battery storage (8hrs storage) | 1 | 8 | 93 | 93 | 98.25 | 0 | 85 | 1.2 |
| Compressed air | 1 | 8 | 81 | 81 | 100 | 0 | 0 | missing |
| Distributed Resources Batteries | 1 | 2 | 92 | 92 | 99.05 | 0 | 84 | 1.8 |
| VPP (aggregated ESS) - Coordinated CER | 1 | 2.2 | 92.2 | 92.2 | 85 | 0 | 85 | 1.6 |
| VPP (aggregated ESS) - V2G | 1 | 2.2 | 92.2 | 92.2 | 85 | 0 | 85 | 1.6 |


### Existing pumped-hydro properties

Table set ranges: title `Storage properties!B21:E21`; notes `Storage properties!B31:E35`; table `Storage properties!B23:E30`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_existing_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "Existing pumped-hydro properties";
    title_range = "B21:E21",
    note_ranges = ["B31:E35"],
    table_range = "B23:E30",
)
show_table(storage_properties_existing_pumped_hydro_properties)
````

```@raw html
</details>
```

Existing pumped-hydro properties: 7 rows × 4 columns [Storage properties!B23:E30]

| Power Station | Installed capacity (MW) | Storage capacity (hours) | Pumping efficiency (%) |
|:--|--:|--:|--:|
| Snowy 2.0 | 2200 | 159 | 76 |
| Lower Tumut | 1800 | missing | 78 |
| Wivenhoe | 570 | 10 | 70 |
| Shoalhaven | 240 | 64 | 70 |
| Kidston | 250 | 6 | 80 |
| Phoenix Pumped Hydro Project | 810 | 12 | 76 |
| Borumba | 1998 | 24 | 76 |


### New entrant pumped-hydro properties

Table set ranges: title `Storage properties!G21:J21`; notes `Storage properties!G22:J22`; table `Storage properties!G23:J27`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_new_entrant_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "New entrant pumped-hydro properties";
    title_range = "G21:J21",
    note_ranges = ["G22:J22"],
    table_range = "G23:J27",
)
show_table(storage_properties_new_entrant_pumped_hydro_properties)
````

```@raw html
</details>
```

New entrant pumped-hydro properties: 4 rows × 4 columns [Storage properties!G23:J27]

| Power Station / Technology | Installed capacity (MW) | Storage capacity (hours) | Pumping efficiency (%) |
|:--|--:|--:|--:|
| BOTN - Cethana - 20h | 750 | 20 | 80 |
| Pumped Hydro (10hrs storage) | 1 | 10 | 76 |
| Pumped Hydro (24hrs storage) | 1 | 24 | 76 |
| Pumped Hydro (48hrs storage) | 1 | 48 | 76 |


### On-site diesel storage

Table set ranges: title `Storage properties!B38:C38`; notes `Storage properties!B39:C39`, `Storage properties!B43:C45`; table `Storage properties!B41:C42`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_on_site_diesel_storage = parse_table_set(
    "Storage properties",
    "On-site diesel storage";
    title_range = "B38:C38",
    note_ranges = ["B39:C39", "B43:C45"],
    table_range = "B41:C42",
)
show_table(storage_properties_on_site_diesel_storage)
````

```@raw html
</details>
```

On-site diesel storage: 1 rows × 2 columns [Storage properties!B41:C42]

| Property | On-site Diesel Storage |
|:--|--:|
| Capital cost (\$/GJ) | 312.6 |


## How ParseISP uses it

`static`. Read by `read_isp2026_battery_storage_properties`, `read_isp2026_existing_pumped_hydro_storage_properties`, `read_isp2026_new_entrant_pumped_hydro_storage_properties`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
