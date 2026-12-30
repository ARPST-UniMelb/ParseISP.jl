```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/summary_mapping.jl"
```

# 2024 ISP: Summary Mapping

## What this is

The `Summary Mapping` worksheet lists the technology, location, status, and worksheet lookup keys of generators, storage, and new entrants.


## How it is read

### Existing generators

The table is in `Summary Mapping!B4:AG258`, and its title is in `B2`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_table_01 = parse_table_set(
    "Summary Mapping",
    "Existing generators";
    title_range = "B2:B2",
    note_ranges = String[],
    table_range = "B4:AG258",
    header_rows = 3,
)
show_table(summary_mapping_table_01)
````

```@raw html
</details>
```

Existing generators: 252 rows × 27 columns [Summary Mapping!B4:AG258] (showing first 10 of 252 rows)

| Existing generator | Technology type | Region | Sub-region | REZ location | Status | Regional build cost zone | Fuel type | Fuel cost mapping | Summer rating (MW) | Winter rating (MW) | Forced outage rate — Full outage (% of time) — Until 2022 | Forced outage rate — Full outage (% of time) — Post 2022 | Forced outage rate — Partial outage (% of time) — Until 2022 | Forced outage rate — Partial outage (% of time) — Post 2022 | Mean time to repair — Full outage — Until 2022 | Mean time to repair — Full outage — Post 2022 | Mean time to repair — Partial outage — Until 2022 | Mean time to repair — Partial outage — Post 2022 | Maintenance duration (%) | Minimum load (MW) | Maximum capacity factor (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | MLF | Auxiliary load (%) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| Bayswater | Steam Sub Critical | NSW | CNSW | N/A | Existing | N/A | Black Coal | Bayswater | Bayswater | Bayswater | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal | BW01 | NSW Coal | Bayswater | Bayswater | Bayswater | Bayswater | Black Coal NSW |
| Eraring | Steam Sub Critical | NSW | SNW | N/A | Existing | N/A | Black Coal | Eraring | Eraring | Eraring | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal | ER01 | NSW Coal | Eraring | Eraring | Eraring | Eraring | Black Coal NSW |
| Mt Piper | Steam Sub Critical | NSW | CNSW | N/A | Existing | N/A | Black Coal | Mt Piper | Mt Piper | Mt Piper | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal | MP1 | NSW Coal | Mt Piper | Mt Piper | Mt Piper | Mt Piper | Black Coal NSW |
| Vales Point B | Steam Sub Critical | NSW | SNW | N/A | Existing | N/A | Black Coal | Vales Point B | Vales Point B | Vales Point B | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal NSW | Black Coal | VP5 | NSW Coal | Vales Point B | Vales Point B | Vales Point B | Vales Point B | Black Coal NSW |
| Callide B | Steam Sub Critical | QLD | CQ | N/A | Existing | N/A | Black Coal | Callide B | Callide B | Callide B | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal | CALL_B_1 | missing | Callide B | Callide B | Callide B | Callide B | Black Coal QLD |
| Callide C | Steam Super Critical | QLD | CQ | N/A | Existing | N/A | Black Coal | Callide C | Callide C | Callide C | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal | CPP_3 | missing | Callide C | Callide C | Callide C | Callide C | Black Coal QLD |
| Gladstone | Steam Sub Critical | QLD | GG | N/A | Existing | N/A | Black Coal | Gladstone | Gladstone | Gladstone | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal | GSTONE1 | missing | Gladstone | Gladstone | Gladstone | Gladstone | Black Coal QLD |
| Kogan Creek | Steam Super Critical | QLD | SQ | N/A | Existing | N/A | Black Coal | Kogan Creek | Kogan Creek | Kogan Creek | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal | KPP_1 | missing | Kogan Creek | Kogan Creek | Kogan Creek | Kogan Creek | Black Coal QLD |
| Millmerran | Steam Super Critical | QLD | SQ | N/A | Existing | N/A | Black Coal | Millmerran | Millmerran | Millmerran | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal | MPP_1 | missing | Millmerran | Millmerran | Millmerran | Millmerran | Black Coal QLD |
| Stanwell | Steam Sub Critical | QLD | CQ | N/A | Existing | N/A | Black Coal | Stanwell | Stanwell | Stanwell | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal QLD | Black Coal | STAN-1 | missing | Stanwell | Stanwell | Stanwell | Stanwell | Black Coal QLD |


### Committed generators

The table is in `Summary Mapping!B261:AG290`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_table_02 = parse_table_set(
    "Summary Mapping",
    "Committed generators";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B261:AG290",
    header_rows = 3,
)
show_table(summary_mapping_table_02)
````

```@raw html
</details>
```

Committed generators: 27 rows × 25 columns [Summary Mapping!B261:AG290] (showing first 10 of 27 rows)

| Committed generator | Technology type | Region | Sub-region | REZ location | Status | Regional build cost zone | Fuel type | Fuel cost mapping | Summer rating (MW) | Winter rating (MW) | Forced outage rate — Full outage (% of time) — Until 2022 | Forced outage rate — Full outage (% of time) — Post 2022 | Forced outage rate — Partial outage (% of time) — Until 2022 | Forced outage rate — Partial outage (% of time) — Post 2022 | Mean time to repair — Full outage — Until 2022 | Mean time to repair — Full outage — Post 2022 | Mean time to repair — Partial outage — Until 2022 | Mean time to repair — Partial outage — Post 2022 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | MLF | Auxiliary load (%) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| Kurri Kurri OCGT | OCGT | NSW | SNW | N/A | Committed | N/A | Gas | Kurri Kurri | Kurri Kurri OCGT | Kurri Kurri OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | Kurri Kurri OCGT | Kurri Kurri OCGT | Kurri Kurri OCGT2 | Kurri Kurri OCGT | OCGT |
| Tallawarra B\* | OCGT | NSW | SNW | N/A | Committed | N/A | Gas | Tallawarra B | Tallawarra B\* | Tallawarra B\* | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | OCGT | Tallawarra B | Tallawarra B | Tallawarra B | Tallawarra B\* | OCGT |
| Kidston | Pumped Hydro | QLD | NQ | N/A | Committed | N/A | Water | Hydro | Kidston | Kidston | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | All Hydro | All Hydro | missing | Kidston | Hydro |
| Snowy 2.0 | Pumped Hydro | NSW | SNSW | Tumut | Committed | N/A | Water | Hydro | Snowy 2.0 | Snowy 2.0 | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | All Hydro | All Hydro | missing | Snowy 2.0 | Hydro |
| Girgarre Solar Farm | Large scale Solar PV | VIC | VIC | Central North Vic | Committed | N/A | Solar | Solar | Girgarre Solar Farm | Girgarre Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Girgarre Solar Farm | Solar |
| Glenrowan Solar Farm | Large scale Solar PV | VIC | VIC | Central North Vic | Committed | N/A | Solar | Solar | Glenrowan Solar Farm | Glenrowan Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Glenrowan Solar Farm | Solar |
| Mannum Solar Farm 2\* | Large scale Solar PV | SA | CSA | Riverland | Committed | N/A | Solar | Solar | Mannum Solar Farm 2\* | Mannum Solar Farm 2\* | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Mannum Solar Farm 2\* | Solar |
| Metz Solar Farm | Large scale Solar PV | NSW | NNSW | New England | Committed | N/A | Solar | Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Metz Solar Farm | Solar |
| Riverina Solar Farm | Large scale Solar PV | NSW | SNSW | N/A | Committed | N/A | Solar | Solar | Riverina Solar Farm | Riverina Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Riverina Solar Farm | Solar |
| Sebastopol Solar Farm | Large scale Solar PV | NSW | SNSW | Wagga Wagga | Committed | N/A | Solar | Solar | Sebastopol Solar Farm | Sebastopol Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Sebastopol Solar Farm | Solar |


### Anticipated projects

The table is in `Summary Mapping!B293:AG311`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_table_03 = parse_table_set(
    "Summary Mapping",
    "Anticipated projects";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B293:AG311",
    header_rows = 3,
)
show_table(summary_mapping_table_03)
````

```@raw html
</details>
```

Anticipated projects: 16 rows × 25 columns [Summary Mapping!B293:AG311] (showing first 10 of 16 rows)

| Anticipated projects | Technology type | Region | Sub-region | REZ location | Status | Regional build cost zone | Fuel type | Fuel cost mapping | Summer rating (MW) | Winter rating (MW) | Forced outage rate — Full outage (% of time) — Until 2022 | Forced outage rate — Full outage (% of time) — Post 2022 | Forced outage rate — Partial outage (% of time) — Until 2022 | Forced outage rate — Partial outage (% of time) — Post 2022 | Mean time to repair — Full outage — Until 2022 | Mean time to repair — Full outage — Post 2022 | Mean time to repair — Partial outage — Until 2022 | Mean time to repair — Partial outage — Post 2022 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | MLF | Auxiliary load (%) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| SA Hydrogen Turbine | Hydrogen-based gas turbines | SA | CSA | N/A | Anticipated | SA Low | Hyblend | SA new OCGT | SA Hydrogen Turbine | SA Hydrogen Turbine | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | SA Hydrogen Turbine | SA Hydrogen Turbine | SA Hydrogen Turbine | SA Hydrogen Turbine | Hydrogen-based gas turbines |
| Borumba | Pumped Hydro | QLD | SQ | Banana | Anticipated | N/A | Water | Hydro | Borumba | Borumba | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | Hydro | All Hydro | All Hydro | missing | Borumba | Hydro |
| Aramara Solar Farm | Large scale Solar PV | QLD | SQ | Wide Bay | Anticipated | N/A | Solar | Solar | Aramara Solar Farm | Aramara Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Aramara Solar Farm | Solar |
| Banksia Solar Farm | Large scale Solar PV | QLD | SQ | Wide Bay | Anticipated | N/A | Solar | Solar | Banksia Solar Farm | Banksia Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Banksia Solar Farm | Solar |
| Culcairn Solar Farm | Large scale Solar PV | NSW | SNSW | Wagga Wagga | Anticipated | N/A | Solar | Solar | Culcairn Solar Farm | Culcairn Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Culcairn Solar Farm | Solar |
| Cultana Solar Farm | Large scale Solar PV | SA | CSA | Northern SA | Anticipated | N/A | Solar | Solar | Cultana Solar Farm | Cultana Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Cultana Solar Farm | Solar |
| Derby Solar Farm | Large scale Solar PV | VIC | VIC | Murray River | Anticipated | N/A | Solar | Solar | Derby Solar Farm | Derby Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Derby Solar Farm | Solar |
| Frasers Solar Farm | Large scale Solar PV | VIC | VIC | Gippsland | Anticipated | N/A | Solar | Solar | Frasers Solar Farm | Frasers Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Frasers Solar Farm | Solar |
| Horsham Solar Farm | Large scale Solar PV | VIC | VIC | Western Victoria | Anticipated | N/A | Solar | Solar | Frasers Solar Farm | Frasers Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Horsham Solar Farm | Solar |
| Lockhart Hybrid Facility - Solar | Large scale Solar PV | NSW | SNSW | Wagga Wagga | Anticipated | N/A | Solar | Solar | Lockhart Hybrid Facility - Solar | Lockhart Hybrid Facility - Solar | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Lockhart Hybrid Facility - Solar | Solar |


### Batteries

The table is in `Summary Mapping!B314:AG370`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_table_04 = parse_table_set(
    "Summary Mapping",
    "Batteries";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B314:AG370",
    header_rows = 3,
)
show_table(summary_mapping_table_04)
````

```@raw html
</details>
```

Batteries: 54 rows × 24 columns [Summary Mapping!B314:AG370] (showing first 10 of 54 rows)

| Batteries | Technology type | Region | Sub-region | REZ location | Status | Regional build cost zone | Fuel type | Fuel cost mapping | Summer rating (MW) | Winter rating (MW) | Forced outage rate — Full outage (% of time) — Until 2022 | Forced outage rate — Full outage (% of time) — Post 2022 | Forced outage rate — Partial outage (% of time) — Until 2022 | Forced outage rate — Partial outage (% of time) — Post 2022 | Mean time to repair — Full outage — Until 2022 | Mean time to repair — Full outage — Post 2022 | Mean time to repair — Partial outage — Until 2022 | Mean time to repair — Partial outage — Post 2022 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | MLF | Auxiliary load (%) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| Adelaide Desalination Plant BESS | Battery Storage | SA | CSA | N/A | Existing | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Adelaide Desalination Plant BESS | Battery Storage |
| Aldoga BESS Stage 1 | Battery Storage | QLD | GG | N/A | Anticipated | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (1hr storage) | All Battery storage (1hr storage) | Aldoga BESS Stage 1 | Battery Storage |
| Ballarat Energy Storage System | Battery Storage | VIC | VIC | Western Victoria | Existing | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (1hr storage) | All Battery storage (1hr storage) | Ballarat Energy Storage System | Battery Storage |
| Blyth BESS | Battery Storage | SA | CSA | Mid-North SA | Anticipated | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Blyth BESS | Battery Storage |
| Bolivar Waste Water Treatment BESS | Battery Storage | SA | CSA | N/A | Existing | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Bolivar Waste Water Treatment BESS | Battery Storage |
| Bouldercombe Battery project | Battery Storage | QLD | CQ | Fitzroy | Anticipated | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Bouldercombe Battery project | Battery Storage |
| Broken Hill BESS | Battery Storage | NSW | SNSW | Broken Hill | Committed\* | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (1hr storage) | All Battery storage (1hr storage) | Broken Hill BESS | Battery Storage |
| Bulgana Green Power Hub BESS | Battery Storage | VIC | VIC | Western Victoria | Existing | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Bulgana Green Power Hub BESS | Battery Storage |
| Bungama Solar BESS | Battery Storage | SA | CSA | Mid-North SA | Anticipated | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Bungama Solar BESS | Battery Storage |
| Capital Battery | Battery Storage | NSW | SNSW | Tumut | Committed | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | Capital Battery | Battery Storage |


### Additional projects

The table is in `Summary Mapping!B372:AG387`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_table_05 = parse_table_set(
    "Summary Mapping",
    "Additional projects";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B372:AG387",
    header_rows = 3,
)
show_table(summary_mapping_table_05)
````

```@raw html
</details>
```

Additional projects: 13 rows × 25 columns [Summary Mapping!B372:AG387] (showing first 10 of 13 rows)

| Additional projects | Technology type | Region | Sub-region | REZ location | Status | Regional build cost zone | Fuel type | Fuel cost mapping | Summer rating (MW) | Winter rating (MW) | Forced outage rate — Full outage (% of time) — Until 2022 | Forced outage rate — Full outage (% of time) — Post 2022 | Forced outage rate — Partial outage (% of time) — Until 2022 | Forced outage rate — Partial outage (% of time) — Post 2022 | Mean time to repair — Full outage — Until 2022 | Mean time to repair — Full outage — Post 2022 | Mean time to repair — Partial outage — Until 2022 | Mean time to repair — Partial outage — Post 2022 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | MLF | Auxiliary load (%) |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| Coppabella Wind Farm | Wind | NSW | SNSW | Tumut | Additional projects | N/A | Wind | Wind | Mortlake South Wind Farm | Mortlake South Wind Farm | Wind | Wind | Wind | Wind | Wind | Wind | Wind | Wind | Wind | All Wind | All Wind | missing | Coppabella Wind Farm | Wind |
| Derby Solar Project BESS | Battery Storage | VIC | VIC | Murray River | Additional projects | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | missing | Derby Solar Project BESS | Battery Storage |
| Fulham Solar Farm | Large scale Solar PV | VIC | VIC | Gippsland | Additional projects | N/A | Solar | Solar | Frasers Solar Farm | Frasers Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Fulham Solar Farm | Solar |
| Fulham Solar Farm BESS | Battery Storage | VIC | VIC | Gippsland | Additional projects | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (1hr storage) | All Battery storage (1hr storage) | missing | Fulham Solar Farm BESS | Battery Storage |
| Goulburn River BESS | Battery Storage | NSW | CNSW | N/A | Additional projects | N/A | Battery | Battery | Goulburn River BESS | Goulburn River BESS | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (8hrs storage) | All Battery storage (8hrs storage) | missing | Goulburn River BESS | Battery Storage |
| Horsham Solar Farm BESS | Battery Storage | VIC | VIC | Western Victoria | Additional projects | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | missing | Horsham Solar Farm BESS | Battery Storage |
| Kiamal Solar Farm – Stage 2 | Large scale Solar PV | VIC | VIC | Murray River | Additional projects | N/A | Solar | Solar | Frasers Solar Farm | Frasers Solar Farm | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | Large scale Solar PV | All Large scale solar PV | All Large scale solar PV | missing | Kiamal Solar Farm – Stage 2 | Solar |
| Kiamal Solar Farm – Stage 2 BESS | Battery Storage | VIC | VIC | Murray River | Additional projects | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (2hrs storage) | All Battery storage (2hrs storage) | missing | Kiamal Solar Farm – Stage 2 BESS | Battery Storage |
| Kogan Gas | Hydrogen-based gas turbines | QLD | SQ | N/A | Additional projects | QLD Low | Hyblend | QLD new OCGT | Kogan Gas | Kogan Gas | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Hydrogen-based gas turbines | Kogan Gas | Kogan Gas | Kogan Gas | Kogan Gas | Hydrogen-based gas turbines |
| Limondale BESS | Battery Storage | NSW | SNSW | South West NSW | Additional projects | N/A | Battery | Battery | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | Battery Storage | All Battery storage (8hrs storage) | All Battery storage (8hrs storage) | missing | Limondale BESS | Battery Storage |


### New entrants

The table is in `Summary Mapping!B390:AG680`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
summary_mapping_table_06 = parse_table_set(
    "Summary Mapping",
    "New entrants";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B390:AG680",
    header_rows = 3,
)
show_table(summary_mapping_table_06)
````

```@raw html
</details>
```

New entrants: 288 rows × 30 columns [Summary Mapping!B390:AG680] (showing first 10 of 288 rows)

| New entrants | Technology type | Region | Sub-region | REZ location | Status | Regional build cost zone | Fuel type | Fuel cost mapping | Summer rating (MW) | Winter rating (MW) | Forced outage rate — Full outage (% of time) — Until 2022 | Forced outage rate — Full outage (% of time) — Post 2022 | Forced outage rate — Partial outage (% of time) — Until 2022 | Forced outage rate — Partial outage (% of time) — Post 2022 | Mean time to repair — Full outage — Until 2022 | Mean time to repair — Full outage — Post 2022 | Mean time to repair — Partial outage — Until 2022 | Mean time to repair — Partial outage — Post 2022 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate | MLF | Auxiliary load (%) | Connection cost — Technology | Connection cost — REZ/Region | Build limit — Technology | Build limit — Region | Total lead time |
|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|:--|
| OCGT (small GT) | OCGT (small GT) | QLD | NQ | N/A | New Entrant | QLD Low | Gas | QLD new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | QLD Low | QLD Low | OCGT (small GT) | NE_NQ | OCGT (small GT) | Small OCGT2 | QLD | OCGT (small GT) | QLD | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | QLD | CQ | N/A | New Entrant | QLD Low | Gas | QLD new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | QLD Low | QLD Low | OCGT (small GT) | NE_CQ | OCGT (small GT) | Small OCGT2 | QLD | OCGT (small GT) | QLD | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | QLD | GG | N/A | New Entrant | QLD Low | Gas | QLD new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | QLD Low | QLD Low | OCGT (small GT) | NE_GG | OCGT (small GT) | Small OCGT2 | QLD | OCGT (small GT) | QLD | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | QLD | SQ | N/A | New Entrant | QLD Low | Gas | QLD new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | QLD Low | QLD Low | OCGT (small GT) | NE_SQ | OCGT (small GT) | Small OCGT2 | QLD | OCGT (small GT) | QLD | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | NSW | NNSW | N/A | New Entrant | NSW Low | Gas | NSW new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | NSW Low | NSW Low | OCGT (small GT) | NE_NNSW | OCGT (small GT) | Small OCGT2 | NSW | OCGT (small GT) | NSW | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | NSW | CNSW | N/A | New Entrant | NSW Low | Gas | NSW new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | NSW Low | NSW Low | OCGT (small GT) | NE_CNSW | OCGT (small GT) | Small OCGT2 | NSW | OCGT (small GT) | NSW | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | NSW | SNW | N/A | New Entrant | NSW Low | Gas | NSW new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | NSW Low | NSW Low | OCGT (small GT) | NE_SNW | OCGT (small GT) | Small OCGT2 | NSW | OCGT (small GT) | NSW | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | NSW | SNSW | N/A | New Entrant | NSW Medium | Gas | NSW new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | NSW Medium | NSW Medium | OCGT (small GT) | NE_SNSW | OCGT (small GT) | Small OCGT2 | NSW | OCGT (small GT) | NSW | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | VIC | VIC | N/A | New Entrant | VIC Low | Gas | VIC new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | VIC Low | VIC Low | OCGT (small GT) | NE_VIC1 | OCGT (small GT) | Small OCGT2 | VIC | OCGT (small GT) | VIC | OCGT (small GT) |
| OCGT (small GT) | OCGT (small GT) | SA | CSA | N/A | New Entrant | SA Low | Gas | SA new OCGT | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | OCGT (small GT) | SA Low | SA Low | OCGT (small GT) | NE_CSA | OCGT (small GT) | Small OCGT2 | SA | OCGT (small GT) | SA | OCGT (small GT) |


## How ParseISP uses it

ParseISP uses the worksheet for the fuel of each thermal station, the outage category of each station, and the subregion and storage duration of each named battery.
It also uses the worksheet to match station names between the other worksheets ([Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md)).

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
