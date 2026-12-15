```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/renewable_energy_zones.jl"
```

# 2026 ISP: Renewable energy zones

## What this is

`Renewable energy zones`. Renewable energy zones.
[Renewable energy zones](../../../../shared/source-material/renewable-energy-zones.md) explains the subject and how ParseISP uses it.


## How it is read

### Candidate renewable energy zones

Lists candidate REZ identifiers, names, NEM regions, and ISP sub-regions.

Table set ranges: title `Renewable energy zones!B3:E3`; notes `Renewable energy zones!B4:E4`; table `Renewable energy zones!B6:E53`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable energy zones",
    "Candidate renewable energy zones";
    title_range = "B3:E3",
    note_ranges = ["B4:E4"],
    table_range = "B6:E53",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)
````

```@raw html
</details>
```

Candidate renewable energy zones: 47 rows × 4 columns [Renewable energy zones!B6:E53] (showing first 10 of 47 rows)

| ID | Name | NEM region | ISP sub-region |
|:--|:--|:--|:--|
| Q1 | Far North QLD | QLD | NQ |
| Q2 | Hughenden Hub | QLD | NQ |
| Q3 | Northern Qld | QLD | NQ |
| Q4 | Isaac | QLD | CQ |
| Q5 | Barcaldine | QLD | CQ |
| Q6 | Fitzroy | QLD | CQ |
| Q7 | Wide Bay | QLD | SQ |
| Q8 | Darling Downs | QLD | SQ |
| Q9 | Banana | QLD | CQ |
| Q10 | Collinsville | QLD | NQ |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
