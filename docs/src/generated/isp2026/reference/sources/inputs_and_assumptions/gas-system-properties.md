```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/gas_system_properties.jl"
```

# 2026 ISP: Gas System Properties

## What this is

`Gas System Properties`. Key properties of Natural Gas Pipelines, Processing Facilities, Storage Facilities, Reserves and Resources, Pipeline Transmission Tariffs, and Production Costs.


## How it is read

### Gas pipelines

Table set ranges: title `Gas System Properties!B7:F7`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B8:F9`; table `Gas System Properties!B11:F49`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_gas_pipelines = parse_table_set(
    "Gas System Properties",
    "Gas pipelines";
    title_range = "B7:F7",
    note_ranges = ["B3:B3", "B8:F9"],
    table_range = "B11:F49",
)
show_table(gas_system_properties_gas_pipelines)
````

```@raw html
</details>
```

Gas pipelines: 38 rows × 5 columns [Gas System Properties!B11:F49] (showing first 10 of 38 rows)

| Name | Status | Location | Capacity (TJ per day) | Source |
|:--|:--|:--|:--|:--|
| Braemar Gas Pipeline | Online | QLD | 80 | Data shown from 2026 GSOO |
| Berwyndale Wallumbilla Pipeline (“BWP”) | Online | QLD | 164 West 276 East | Data shown from 2026 GSOO |
| Carpentaria Gas Pipeline (“CGP”) | Online | QLD | 119 North                                                  65 South | Data shown from 2026 GSOO |
| Moomba to Sydney Pipeline System (“MSP”) | Online | SA / QLD / NSW | 565 South 195 North | Data shown from 2026 GSOO |
| Victorian Northern Interconnect (“VNI”) | Online | VIC/NSW | 195 South 223 North | Data shown from 2026 GSOO |
| Roma - Brisbane Pipeline (“RBP”) | Online | QLD | 167 East 125 West | Data shown from 2026 GSOO |
| South West Pipeline (“SWP”) | Online | VIC | 500 East 340 West | Data shown from 2026 GSOO |
| South West Queensland Pipeline (“SWQP”) | Online | QLD/SA | 365 East 512 West | Data shown from 2026 GSOO |
| Wallumbilla Gladstone Pipeline (“WGP”) | Online | QLD | 1588 | Data shown from 2026 GSOO |
| Longford to Melbourne Gas Pipeline (“LMP”) | Online | VIC | 1114 forward 304 reverse | Data shown from 2026 GSOO |


### Gas processing facilities

Table set ranges: title `Gas System Properties!B51:G51`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B52:G53`; table `Gas System Properties!B55:G105`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_gas_processing_facilities = parse_table_set(
    "Gas System Properties",
    "Gas processing facilities";
    title_range = "B51:G51",
    note_ranges = ["B3:B3", "B52:G53"],
    table_range = "B55:G105",
)
show_table(gas_system_properties_gas_processing_facilities)
````

```@raw html
</details>
```

Gas processing facilities: 50 rows × 6 columns [Gas System Properties!B55:G105] (showing first 10 of 50 rows)

| Name | Status | Location | Basin | Capacity (TJ per day) | Source |
|:--|:--|:--|:--|--:|:--|
| Wallumbilla Gas Plant | Online | QLD | Surat | 36 | Data shown from 2026 GSOO |
| Orbost Gas Plant | Online | VIC | Gippsland Basin | 68 | Data shown from 2026 GSOO |
| Condabri Central Gas Plant | Online | QLD | Bowen Surat | 176.286 | Data shown from 2026 GSOO |
| Condabri North Gas Plant | Online | QLD | Bowen Surat | 182.16 | Data shown from 2026 GSOO |
| Condabri South Gas Plant | Online | QLD | Bowen Surat | 177.81 | Data shown from 2026 GSOO |
| Orana Gas Plant | Online | QLD | Bowen Surat | 172.7786 | Data shown from 2026 GSOO |
| Peat Gas Plant | Online | QLD | Bowen Surat Basin | 10.4503 | Data shown from 2026 GSOO |
| Spring Gully Gas Plant | Online | QLD | Bowen Surat Basin | 56.2452 | Data shown from 2026 GSOO |
| Strathblane Gas Plant | Online | QLD | Bowen Surat Basin | 78 | Data shown from 2026 GSOO |
| Talinga Gas Plant | Online | QLD | Bowen Surat Basin | 97.9957 | Data shown from 2026 GSOO |


### Gas storage facilities

Table set ranges: title `Gas System Properties!B108:H108`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B109:H110`, `Gas System Properties!B122:H122`; table `Gas System Properties!B112:H121`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_gas_storage_facilities = parse_table_set(
    "Gas System Properties",
    "Gas storage facilities";
    title_range = "B108:H108",
    note_ranges = ["B3:B3", "B109:H110", "B122:H122"],
    table_range = "B112:H121",
)
show_table(gas_system_properties_gas_storage_facilities)
````

```@raw html
</details>
```

Gas storage facilities: 9 rows × 7 columns [Gas System Properties!B112:H121]

| Storage Facility Name | Status | Location | Injection Rate into Storage (TJ/day) | Withdrawl Rate from Storage (TJ/day) | Storage Capacity (PJ) | Source |
|:--|:--|:--|--:|:--|:--|:--|
| Newcastle Gas Storage Facility | Online | Tomago NSW | 11 | 120 | 1.6 | Data shown from 2026 GSOO |
| Silver Springs Gas Storage | Online | Surat QLD | 5 | 10 | 45 | Data shown from 2026 GSOO |
| Dandenong LNG Storage | Online | VIC | 8.2 | 87\* | 0.68 | Data shown from 2026 GSOO |
| Iona Underground Gas Storage | Online | Port Campbell, Victoria | 155 | 570 | Up to a maximum of 24.4 | Data shown from 2026 GSOO |
| Heytesbury Underground Gas Storage Project (HUGS) | Execute Project Phase | Port Campbell, Victoria | 0 | 45 | Up to 3 | Data shown from 2026 GSOO |
| Roma Underground Storage | Online | QLD | 92 | 75 | 54 | Data shown from 2026 GSOO |
| Moomba Underground Gas Storage | Online | SA | 100 | 10-120 | 70 | Data shown from 2026 GSOO |
| Golden Beach | Proposed | Gas Plant 10KM SE of Longford Gas Plant in Victoria. Storage field crest 3 km offshore in Victorian waters, 23 km south and east of the Longford Gas Plant. | 187.5 | 375 | 42 | Data shown from 2026 GSOO |
| Kurri Kurri Lateral Pipeline (KKLP) | Online | Newcastle, New South Wales | 52.8 | 60 | 0.072 | Data shown from 2026 GSOO |


### Gas reserves and resources summary (PJ)

Gives the aggregate developed and undeveloped 2P reserves and 2C resources reported from the Gas Bulletin Board.
This catalogue preview describes the source; builds read this block only as a note on the basin specification, without a summary reader or output row.

Table set ranges: title `Gas System Properties!B127:F127`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B124:F125`; table `Gas System Properties!B128:F130`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_gas_reserves_and_resources_summary = parse_table_set(
    "Gas System Properties",
    "Gas reserves and resources summary (PJ)";
    title_range = "B127:F127",
    note_ranges = ["B3:B3", "B124:F125"],
    table_range = "B128:F130",
    header_rows = 2,
)
show_table(gas_system_properties_gas_reserves_and_resources_summary)
````

```@raw html
</details>
```

Gas reserves and resources summary (PJ): 1 rows × 5 columns [Gas System Properties!B128:F130]

| Basin | 2P — Developed | 2P — Undeveloped | 2C | Source |
|:--|--:|--:|--:|:--|
| Total | 16773 | 14654 | 40378 | Gas Bulletin Board (Data shown from 2026 GSOO) |


### Gas reserves and resources by basin (PJ)

Lists 2P reserves and 2C resources for the ten named gas basins.
The published Total at `B144:F144` and national summary at `B127:F130` are source-spec notes, outside the component data range.

Table set ranges: title `Gas System Properties!B132:F132`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B124:F125`, `Gas System Properties!B144:F144`, `Gas System Properties!B127:F130`; table `Gas System Properties!B133:F143`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_gas_reserves_and_resources_by_basin = parse_table_set(
    "Gas System Properties",
    "Gas reserves and resources by basin (PJ)";
    title_range = "B132:F132",
    note_ranges = ["B3:B3", "B124:F125", "B144:F144", "B127:F130"],
    table_range = "B133:F143",
)
show_table(gas_system_properties_gas_reserves_and_resources_by_basin)
````

```@raw html
</details>
```

Gas reserves and resources by basin (PJ): 10 rows × 4 columns [Gas System Properties!B133:F143]

| Basin (1,2) | 2P | 2C (3) | Source |
|:--|:--|--:|:--|
| Amadeus | 230.016 | 195.4 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Bass | 18.91 | 135.4 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Beetaloo | - | 5109.1 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Bowen/Surat | 28910.917 | 23270.042 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Cooper/Eromanga | 850.153 | 1602.672 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Galilee-Drummond | - | 2788 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Gippsland | 1108.089 | 1992.63 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Gunnedah | 5.294 | 2156.194 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| McArthur | - | 2835.537 | Gas Bulletin Board (Data shown from 2026 GSOO) |
| Otway | 303.549 | 292.659 | Gas Bulletin Board (Data shown from 2026 GSOO) |


### Pipeline transmission tariffs

Table set ranges: title `Gas System Properties!B146:E146`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B147:E147`, `Gas System Properties!B169:E169`; table `Gas System Properties!B149:E168`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_pipeline_transmission_tariffs = parse_table_set(
    "Gas System Properties",
    "Pipeline transmission tariffs";
    title_range = "B146:E146",
    note_ranges = ["B3:B3", "B147:E147", "B169:E169"],
    table_range = "B149:E168",
)
show_table(gas_system_properties_pipeline_transmission_tariffs)
````

```@raw html
</details>
```

Pipeline transmission tariffs: 19 rows × 4 columns [Gas System Properties!B149:E168] (showing first 10 of 19 rows)

| Pipeline | Direction | Tariff | Source |
|:--|:--|--:|:--|
| AGP | Both directions | 0.4 | Data shown from 2026 GSOO |
| BWP | Both directions | 0.3015 | Data shown from 2026 GSOO |
| CGP | Northern flow | 1.524 | Data shown from 2026 GSOO |
| CGP | Southern flow | 1.3992 | Data shown from 2026 GSOO |
| DDP | Both directions | 0.1736 | Data shown from 2026 GSOO |
| DTS\* | Both directions | 0.6965 | Data shown from 2026 GSOO |
| EGP | Northern flow | 1.5841 | Data shown from 2026 GSOO |
| MAP | Both directions | 0.974 | Data shown from 2026 GSOO |
| MSP | Both directions | 1.3992 | Data shown from 2026 GSOO |
| NGP | South-eastern flow | 1.8308 | Data shown from 2026 GSOO |


### Gas production costs per GJ of sales gas

Table set ranges: title `Gas System Properties!B171:F171`; notes `Gas System Properties!B3:B3`, `Gas System Properties!B172:F172`, `Gas System Properties!B185:F185`; table `Gas System Properties!B174:F184`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
gas_system_properties_gas_production_costs = parse_table_set(
    "Gas System Properties",
    "Gas production costs per GJ of sales gas";
    title_range = "B171:F171",
    note_ranges = ["B3:B3", "B172:F172", "B185:F185"],
    table_range = "B174:F184",
)
show_table(gas_system_properties_gas_production_costs)
````

```@raw html
</details>
```

Gas production costs per GJ of sales gas: 10 rows × 4 columns [Gas System Properties!B174:F184]

| Basin | 2P | 2C | Source |
|:--|:--|--:|:--|
| Amadeus | - | 16.94 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Bass | 5.72 | 15.82 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Beetaloo2 | - | 9.15 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Bowen/Surat | 3.65 | 6.65 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Cooper/Eromanga | 8.45 | 11.63 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Galilee-Drummond | - | 10.17 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Gippsland | 5.16 | 15.76 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Gunnedah | - | 9.5608 | EnergyQuest (adjusted for inflation)3 |
| McArthur | - | 9.15 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |
| Otway | 7.27 | 15.62 | Rystad Energy and previous GSOO inputs (Data shown from 2026 GSOO) |


## Static output use

Runtime readers use six component/cost specifications through `ISP2026InputsWorkbook` and `read_xlsx_cells`.
These six specifications name their `read_isp2026_*` consumers, so ordinary `tables = :used` loading includes their data and notes in one open; the separate summary catalogue specification has no runtime consumer.
`read_isp2026_gas_sources` preserves the six heterogeneous data schemas; `normalize_isp2026_gas_sources` joins them into four static tables.
Pipeline tariffs live on `GasPipeline`, processing/storage retain their own facility records, and costs live on the ten named `GasBasin` rows.
Published totals and source attribution stay in the source-specification notes and this documentation; output tables omit provenance and national-summary columns.
Gunnedah's production-cost attribution remains `EnergyQuest (adjusted for inflation)3`; other basins cite Rystad Energy and previous GSOO inputs.
See [Static gas tables](../../output-tables.md#Static-gas-tables) for every output column, unit, null/raw rule, join and source limitation.
Processing basin labels retain their geological detail while `id_gbas` refers to the source reserve/resource reporting group, including the combined `Bowen/Surat` row.
Gas facilities expose vector `id_area`/`area_name` memberships, including NT=6. Processing/storage retain site locations; Pipeline omits redundant location text.
Pipeline additionally exposes scalar `id_area_from`/`id_area_to` aligned with its forward tariff and capacity direction. The first directional tariff defines forward; both-direction tariffs retain the source capacity order. Seven explicit cross-border state pairs preserve the source-ordered membership vectors. Basin has no inferred area.
No gas schedules or electrical assets are inferred from these tables.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
