```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/renewable_energy_zones.jl"
```

# 2024 ISP: Renewable Energy Zones

## What this is

`Renewable Energy Zones`. Candidate Renewable Energy Zones (identifiers, names, NEM/NTNDP zones, ISP subregions and regional cost-zone mappings).


## How it is read

### Candidate renewable energy zones

Table set ranges: title `Renewable Energy Zones!B2:B2`; notes `Renewable Energy Zones!B3:B5`; table `Renewable Energy Zones!B7:G50`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable Energy Zones",
    "candidate renewable energy zones";
    title_range = "B2:B2",
    note_ranges = ["B3:B5"],
    table_range = "B7:G50",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)
````

```@raw html
</details>
```

candidate renewable energy zones: 43 rows × 6 columns [Renewable Energy Zones!B7:G50] (showing first 10 of 43 rows)

| ID | Name | NEM Region | NTNDP Zone | ISP Sub-region | Regional Cost Zones |
|:--|:--|:--|:--|:--|:--|
| Q1 | Far North QLD | QLD | NQ | NQ | Low1 |
| Q2 | North Qld Clean Energy Hub | QLD | NQ | NQ | Low1 |
| Q3 | Northern Qld | QLD | NQ | NQ | Low |
| Q4 | Isaac | QLD | NQ | CQ | Low1 |
| Q5 | Barcaldine | QLD | CQ | CQ | Medium |
| Q6 | Fitzroy | QLD | CQ | CQ | Low |
| Q7 | Wide Bay | QLD | CQ | SQ | Low1 |
| Q8 | Darling Downs | QLD | SWQ | SQ | Low1 |
| Q9 | Banana | QLD | CQ | CQ | Medium |
| N1 | North West NSW | NSW | NNS | NNSW | Medium |


### Rez map

Text source ranges: title `Renewable Energy Zones!I2:I2`; notes `Renewable Energy Zones!I41:O47`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
renewable_energy_zones_rez_map_title = read_source_range("Renewable Energy Zones", "I2:I2");
renewable_energy_zones_rez_map_notes =
    [read_source_range("Renewable Energy Zones", cell_range) for cell_range in ["I41:O47"]];
````

```@raw html
</details>
```

### Regional cost zone map

Text source ranges: title `Renewable Energy Zones!Q2:Q2`; notes `Renewable Energy Zones!Q41:W45`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
renewable_energy_zones_regional_cost_zone_map_title =
    read_source_range("Renewable Energy Zones", "Q2:Q2");
renewable_energy_zones_regional_cost_zone_map_notes =
    [read_source_range("Renewable Energy Zones", cell_range) for cell_range in ["Q41:W45"]];
````

```@raw html
</details>
```

### Rez notes

Text source ranges: title `Renewable Energy Zones!B52:B52`; notes `Renewable Energy Zones!B53:B59`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
renewable_energy_zones_rez_notes_title =
    read_source_range("Renewable Energy Zones", "B52:B52");
renewable_energy_zones_rez_notes_notes =
    [read_source_range("Renewable Energy Zones", cell_range) for cell_range in ["B53:B59"]];
````

```@raw html
</details>
```

## How ParseISP uses it

`schedule`. Read by `renewable_energy_zones`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
