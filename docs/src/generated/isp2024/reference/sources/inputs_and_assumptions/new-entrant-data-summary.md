```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/new_entrant_data_summary.jl"
```

# 2024 ISP: New Entrant Data Summary

## What this is

`New Entrant Data Summary`. Summary (calculated) of the new entrant generation and storage technical data.


## How it is read

### Generator Summary - New Entrants

Text source ranges: title `New Entrant Data Summary!B2:B2`; notes `New Entrant Data Summary!B3:B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
new_entrant_data_summary_text_01_title =
    read_source_range("New Entrant Data Summary", "B2:B2");
new_entrant_data_summary_text_01_notes =
    [read_source_range("New Entrant Data Summary", cell_range) for cell_range in ["B3:B6"]];
````

```@raw html
</details>
```

### New entrant generators

Table set ranges: title `New Entrant Data Summary!B8:B8`; notes `New Entrant Data Summary!B3:B6`; table `New Entrant Data Summary!B9:X299`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
new_entrant_data_summary_generators = parse_table_set(
    "New Entrant Data Summary",
    "New entrant generators";
    title_range = "B8:B8",
    note_ranges = ["B3:B6"],
    table_range = "B9:X299",
    header_rows = 3,
)
show_table(new_entrant_data_summary_generators)
````

```@raw html
</details>
```

New entrant generators: 288 rows × 23 columns [New Entrant Data Summary!B9:X299] (showing first 10 of 288 rows)

| Technology type | Fuel type | Region | ISP sub-region | REZ location | Cost zone | Seasonal rating — Summer Peak (% of nameplate) | Seasonal rating — Summer Typical (% of nameplate) | Seasonal rating — Winter (% of nameplate) | Maintenance — % of time out | Equivalent average days per year on planned outage | Build cost (\$/kW) — Green Energy Exports — 2022-23 | Connection cost (\$/kW) | Total lead time (years) | Economic life (years) | Technical life (years) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ)1 — Green Energy Exports — 2047-48 | Emissions (kg/MWh) — Green Energy Exports — 2051-52 | Auxiliary load (%) | SRMC (\$/MWh) |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | Gas | QLD | NQ | N/A | QLD Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 110.4943 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 16.9304 | 248.8123 | 1.7 | 185.356 |
| OCGT (small GT) | Gas | QLD | CQ | N/A | QLD Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 110.4943 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 16.9304 | 248.8123 | 1.7 | 185.356 |
| OCGT (small GT) | Gas | QLD | GG | N/A | QLD Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 110.4943 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 16.9304 | 248.8123 | 1.7 | 185.356 |
| OCGT (small GT) | Gas | QLD | SQ | N/A | QLD Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 110.4943 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 16.9304 | 248.8123 | 1.7 | 185.356 |
| OCGT (small GT) | Gas | NSW | NNSW | N/A | NSW Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 85.544 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 17.4592 | 248.8123 | 1.7 | 190.7453 |
| OCGT (small GT) | Gas | NSW | CNSW | N/A | NSW Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 85.544 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 17.4592 | 248.8123 | 1.7 | 190.7453 |
| OCGT (small GT) | Gas | NSW | SNW | N/A | NSW Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 85.544 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 17.4592 | 248.8123 | 1.7 | 190.7453 |
| OCGT (small GT) | Gas | NSW | SNSW | N/A | NSW Medium | 97.7017 | 100 | 100 | 0.8219 | 3 | 1672.1251 | 85.544 | 4 | 25 | 40 | 14.551 | 13.8581 | 10.1902 | 17.4592 | 248.8123 | 1.7 | 191.7718 |
| OCGT (small GT) | Gas | VIC | VIC | N/A | VIC Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 115.4844 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 16.7312 | 248.8123 | 1.7 | 183.3263 |
| OCGT (small GT) | Gas | SA | CSA | N/A | SA Low | 97.7017 | 100 | 100 | 0.8219 | 3 | 1602.8807 | 110.4943 | 4 | 25 | 40 | 13.4732 | 12.8316 | 10.1902 | 16.983 | 248.8123 | 1.7 | 185.8927 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
