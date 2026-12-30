```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/renewable_energy_zones.jl"
```

# 2026 ISP: Renewable energy zones

## What this is

The `Renewable energy zones` worksheet lists the renewable energy zones (REZs) that AEMO considers for new wind and solar farms, with the subregion of each one.
V3 and V4 are both called `Western Victoria`, so only the ID distinguishes them.
AEMO's Core outlook and [`Build limits - REZs`](build-limits-rezs.md) divide two zones: Q8 into Q8a, Q8b, and Q8c, and N9 into N9a and N9b.
The Victorian zones follow the 2025 Victorian Transmission Plan, and the five zones that the Victorian Government declared in May 2026 differ slightly (`Renewable energy zones!B59`).
The workbook also contains a map of the REZs, and AEMO publishes the REZ boundaries as a KMZ file (`Renewable energy zones!B4`).
[Renewable energy zones](../../../../shared/source-material/renewable-energy-zones.md) explains what a REZ is and lists the other worksheets about REZs.


## How it is read

### Candidate renewable energy zones

The table is in `Renewable energy zones!B6:E53`, its title is in `B3:E3`, and its notes are in `B4:E4`.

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


## How ParseISP uses it

ParseISP uses the ISP subregion of each zone to choose the weather traces for the `Generator` rows `LSPV_<subregion>` and `WIND_<subregion>`.
In `Generator_pmax_sched`, the trace of a zone applies to the capacity that AEMO's Core outlook has in that zone, except for named farms, which have their own traces.
The worksheet lists N9 in CNSW, but ParseISP assigns N9b to SNW, where AEMO connects it (`Build limits - REZs!Q29`).
With [`spatial_resolution = :rez`](../../../../../api.md#REZ-resolution), each zone has its own rows, and `Generator.id_rez` and `ESS.id_rez` give its ID.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
