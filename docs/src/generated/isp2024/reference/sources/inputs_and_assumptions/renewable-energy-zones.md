```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/renewable_energy_zones.jl"
```

# 2024 ISP: Renewable Energy Zones

## What this is

The `Renewable Energy Zones` worksheet lists the renewable energy zones (REZs) that AEMO considers for new wind and solar farms, with the subregion and the cost zone of each one.
The cost zone selects the factor in [Locational Cost Factors](locational-cost-factors.md) that multiplies the build cost.
The digit after a cost zone is the number of a note (`Renewable Energy Zones!B53:B59`), so `Low1` is the cost zone `Low`.
Offshore zones have the cost zone `Low`, because their build cost is already for an offshore place (`Renewable Energy Zones!B58`).
The workbook also contains maps of the REZs and of the cost zones, and AEMO publishes the REZ boundaries as a KMZ file (`Renewable Energy Zones!B5`).


## How it is read

### Candidate renewable energy zones

The table is in `Renewable Energy Zones!B7:G50`, its title is in `B2`, and its notes are in `B3:B5`.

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


## How ParseISP uses it

ParseISP uses the ISP subregion of each zone to choose the weather traces for the `Generator` rows `LSPV_<subregion>` and `WIND_<subregion>`.
In `Generator_pmax_sched`, the trace of a zone applies to the capacity that AEMO's Core outlook has in that zone, except for named farms, which have their own traces.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
