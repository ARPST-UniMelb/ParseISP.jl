```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/storage_properties.jl"
```

# 2024 ISP: Storage properties

## What this is

`Storage properties`. [Battery storage to power ratio and round-trip efficiency](../../../analyses/storage-characteristics.md#Source-fields).


## How it is read

### Battery properties

Table set ranges: title `Storage properties!B2:B2`; notes `Storage properties!B14:B18`; table `Storage properties!B4:H13`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_table_01 = parse_table_set(
    "Storage properties",
    "Battery properties";
    title_range = "B2:B2",
    note_ranges = ["B14:B18"],
    table_range = "B4:H13",
)
show_table(storage_properties_table_01)
````

```@raw html
</details>
```

Battery properties: 9 rows × 7 columns [Storage properties!B4:H13]

| Property | Battery storage (1hr storage) | Battery storage (2hrs storage) | Battery storage (4hrs storage) | Battery storage (8hrs storage) | Virtual Power Plants (aggregated ESS)4 | Units |
|:--|:--|:--|:--|:--|:--|:--|
| Maximum power1 | 1 | 1 | 1 | 1 | 1 | MW |
| Energy capacity2 | 1 | 2 | 4 | 8 | 2.2 | MWh |
| Round trip efficiency (aggregated)3 | not applicable | not applicable | not applicable | not applicable | 85 | % |
| Charge efficiency (utility) | 91.6515 | 91.6515 | 92.1954 | 91.1043 | not applicable | % |
| Discharge efficiency (utility) | 91.6515 | 91.6515 | 92.1954 | 91.1043 | not applicable | % |
| Round trip efficiency (utility) | 84 | 84 | 85 | 83 | not applicable | % |
| Annual degradation (utility) | 1.8 | 1.8 | 1.8 | 1.8 | missing | % |
| Allowable max state of charge | 100 | 100 | 100 | 100 | 85 | % |
| Allowable min state of charge | 0 | 0 | 0 | 0 | 0 | % |


### Pumped hydro properties

Table set ranges: title `Storage properties!B20:B20`; notes `Storage properties!B27:B31`; table `Storage properties!B22:K26`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_table_02 = parse_table_set(
    "Storage properties",
    "Pumped hydro properties";
    title_range = "B20:B20",
    note_ranges = ["B27:B31"],
    table_range = "B22:K26",
    header_rows = 2,
)
show_table(storage_properties_table_02)
````

```@raw html
</details>
```

Pumped hydro properties: 3 rows × 10 columns [Storage properties!B22:K26]

| Property | Existing and committed projects — Snowy 2.01 | Existing and committed projects — Lower Tumut2 | Existing and committed projects — Wivenhoe | Existing and committed projects — Shoalhaven | Existing and committed projects — Kidston3 | New entrant assumptions — Cethana4 | New entrant assumptions — Borumba4 | New entrant assumptions — New Entrant PHES4 | Units |
|:--|--:|--:|--:|--:|:--|--:|--:|--:|:--|
| Installed capacity3 | 2040 | missing | 570 | 240 | 250 (generation) 325 (pump) | 750 | 1998 | missing | MW |
| Storage capacity | 168 | missing | 10 | 63.5 | 6 | 20 | 24 | missing | hours |
| Pumping efficiency | 76 | 78 | 70 | 70 | 80 | 76 | 76 | 76 | % |


## How ParseISP uses it

`static`. Read by `bess_storage_properties`, `pumped_storage_properties`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
