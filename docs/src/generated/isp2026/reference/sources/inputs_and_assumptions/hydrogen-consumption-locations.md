```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/hydrogen_consumption_locations.jl"
```

# 2026 ISP: Hydrogen consumption locations

## What this is

`Hydrogen consumption locations`. Location of hydrogen consumption and candidate hydrogen hubs and ports.


## How it is read

### Regional hydrogen consumption allocation rule

Defines the priority rule used to locate regional hydrogen consumption for green commodities and export.

Table set ranges: title `Hydrogen consumption locations!B6:D6`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B10:D12`; table `Hydrogen consumption locations!B7:D9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_consumption_locations_regional_allocation_rule = parse_table_set(
    "Hydrogen consumption locations",
    "Regional hydrogen consumption allocation rule";
    title_range = "B6:D6",
    note_ranges = ["B2:B3", "B10:D12"],
    table_range = "B7:D9",
)
show_table(hydrogen_consumption_locations_regional_allocation_rule)
````

```@raw html
</details>
```

Regional hydrogen consumption allocation rule: 2 rows × 2 columns [Hydrogen consumption locations!B7:D9]

| Type of region | Assumed location of hydrogen consumption |
|:--|:--|
| Contains a candidate hydrogen hub | Hydrogen hub1 |
| Contains a candidate hydrogen port but no hub | Hydrogen port2 |


### Subregional hydrogen consumption allocation rule

Defines the priority rule used to locate domestic hydrogen consumption within subregions.

Table set ranges: title `Hydrogen consumption locations!B14:D14`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B19:D21`; table `Hydrogen consumption locations!B15:D18`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_consumption_locations_subregional_allocation_rule = parse_table_set(
    "Hydrogen consumption locations",
    "Subregional hydrogen consumption allocation rule";
    title_range = "B14:D14",
    note_ranges = ["B2:B3", "B19:D21"],
    table_range = "B15:D18",
)
show_table(hydrogen_consumption_locations_subregional_allocation_rule)
````

```@raw html
</details>
```

Subregional hydrogen consumption allocation rule: 3 rows × 2 columns [Hydrogen consumption locations!B15:D18]

| Type of subregion | Assumed location of hydrogen consumption |
|:--|:--|
| Contains a candidate hydrogen hub | Hydrogen hub |
| Contains a candidate hydrogen port but no hub | Hydrogen port |
| Contains neither a candidate hub nor port | Sub-regional reference node (note this is where the hydrogen is assumed to be consumed for the purpose of ISP modelling, but is not necessarily the location of the electrolysers). |


### Hydrogen consumption allocation

Applies the allocation rules to green-commodity, export, and domestic hydrogen consumption by ISP subregion.

Table set ranges: title `Hydrogen consumption locations!B23:F23`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B19:D21`; table `Hydrogen consumption locations!B24:F40`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_consumption_locations_hydrogen_consumption_allocation = parse_table_set(
    "Hydrogen consumption locations",
    "Hydrogen consumption allocation";
    title_range = "B23:F23",
    note_ranges = ["B2:B3", "B19:D21"],
    table_range = "B24:F40",
    header_rows = 2,
)
show_table(hydrogen_consumption_locations_hydrogen_consumption_allocation)
````

```@raw html
</details>
```

Hydrogen consumption allocation: 15 rows × 5 columns [Hydrogen consumption locations!B24:F40] (showing first 10 of 15 rows)

| Region | ISP Subregion | Assumed location of consumption: — Green commodities | Assumed location of consumption: — Export | Assumed location of consumption: — Domestic |
|:--|:--|:--|:--|:--|
| NSW | SNSW | Newcastle Hub | Newcastle Hub | SRRN |
| NSW | CNSW | Newcastle Hub | Newcastle Hub | SRRN |
| NSW | SNW | Newcastle Hub | Newcastle Hub | Newcastle Hub |
| NSW | NNSW | Newcastle Hub | Newcastle Hub | SRRN |
| QLD | NQ | Gladstone Hub | Gladstone Hub | SRRN |
| QLD | GG | Gladstone Hub | Gladstone Hub | Gladstone Hub |
| QLD | CQ | Gladstone Hub | Gladstone Hub | SRRN |
| QLD | SQ | Gladstone Hub | Gladstone Hub | SRRN |
| SA | CSA | Port Bonython Hub | Port Bonython Hub | SRRN |
| SA | NSA | Port Bonython Hub | Port Bonython Hub | Port Bonython Hub |


### Hydrogen hubs

Text source ranges: title `Hydrogen consumption locations!B42:B42`; notes `Hydrogen consumption locations!B43:B44`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_consumption_locations_hydrogen_hubs_title =
    read_source_range("Hydrogen consumption locations", "B42:B42")
hydrogen_consumption_locations_hydrogen_hubs_notes = [
    read_source_range("Hydrogen consumption locations", cell_range) for
    cell_range in ["B43:B44"]
]
````

```@raw html
</details>
```

````
1-element Vector{Main.WorkbookDocs.SourceFrame}:
 Main.WorkbookDocs.SourceFrame(43, 2, Any["Candidate hydrogen hubs include locations aligned with recent Federal Government announcements, covering New South Wales, Queensland, Tasmania and South Australia. "; "See: https://www.dcceew.gov.au/energy/hydrogen/building-regional-hydrogen-hubs";;])
````

### Hydrogen and commodity export ports

Table set ranges: title `Hydrogen consumption locations!B46:D46`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B47:D49`; table `Hydrogen consumption locations!B50:D57`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_consumption_locations_hydrogen_and_commodity_export_ports = parse_table_set(
    "Hydrogen consumption locations",
    "Hydrogen and commodity export ports";
    title_range = "B46:D46",
    note_ranges = ["B2:B3", "B47:D49"],
    table_range = "B50:D57",
)
show_table(hydrogen_consumption_locations_hydrogen_and_commodity_export_ports)
````

```@raw html
</details>
```

Hydrogen and commodity export ports: 7 rows × 3 columns [Hydrogen consumption locations!B50:D57]

| NEM Region | Potential port location | Subregion |
|:--|:--|:--|
| New South Wales | Newcastle, Port Kembla | SNW |
| Queensland | Gladstone | GG |
| missing | Townsville, Mackay | NQ |
| South Australia | Port Bonython, Cape Hardy/Port Spencer | NSA |
| Tasmania | Bell Bay | TAS |
| Victoria | Geelong | MEL |
| missing | Portland | WNV |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
