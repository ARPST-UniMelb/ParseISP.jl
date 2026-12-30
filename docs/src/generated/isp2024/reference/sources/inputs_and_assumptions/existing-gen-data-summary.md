```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/existing_gen_data_summary.jl"
```

# 2024 ISP: Existing Gen Data Summary

## What this is

The `Existing Gen Data Summary` worksheet summarises the location, technical data, and operating costs of each existing and planned power station and battery, calculated from other worksheets.
The fuel prices, the emissions, and the ratings are only for the scenario and the year in the headers, and the short-run marginal cost (`SRMC`) uses that fuel price.
Eraring, for example, has a rating of 0 MW, because the ratings are for FY2030–31, after it closes.
The emissions of `SA Hydrogen Turbine` are for FY2027–28, although the header says `2041-42`.
The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).
`Expected retirement year` is the year in which the first unit of a station closes (`Existing Gen Data Summary!B7`).


## How it is read

### Existing generators

The table is in `Existing Gen Data Summary!B10:U264`, and its title is in `B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
existing_gen_data_summary_table_01 = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generators";
    title_range = "B9:B9",
    note_ranges = String[],
    table_range = "B10:U264",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_01)
````

```@raw html
</details>
```

Existing generators: 252 rows × 20 columns [Existing Gen Data Summary!B10:U264] (showing first 10 of 252 rows)

| Generator | Generator type | Region | ISP sub-region | REZ location | Fuel/technology type | Maximum capacity (MW) | Summer rating (MW) — 2030-31 | Summer typical rating (MW) — 2030-31 | Winter rating (MW) — 2031 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ) — Green Energy Exports — 2041-42 | Emissions (kg/MWh) — Green Energy Exports — 2024-25 | MLF | Auxiliary load (%) | SRMC (\$/MWh) | Expected retirement year |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Bayswater | Steam Sub Critical | NSW | CNSW | N/A | Black Coal NSW | 2715 | 2595 | 2715 | 2715 | 5.4795 | 64.5 | 5.1012 | 9.4488 | 2.537 | 889.202 | 0.9651 | 5.4639 | 29.0731 | 2033 |
| Eraring | Steam Sub Critical | NSW | SNW | N/A | Black Coal NSW | 2880 | 0 | 0 | 0 | 5.4795 | 64.5 | 5.1012 | 9.5491 | 2.6433 | 878.938 | 0.9848 | 5.4639 | 30.3427 | 2025 |
| Mt Piper | Steam Sub Critical | NSW | CNSW | N/A | Black Coal NSW | 1390 | 1380 | 1390 | 1430 | 5.4795 | 64.5 | 5.1012 | 9.2545 | 2.6433 | 801.1644 | 0.9164 | 5.4639 | 29.564 | 2040 |
| Vales Point B | Steam Sub Critical | NSW | SNW | N/A | Black Coal NSW | 1320 | 1320 | 1320 | 1320 | 5.4795 | 64.5 | 5.1012 | 9.6774 | 2.8406 | 944.7033 | 0.9869 | 5.4639 | 32.5906 | 2033 |
| Callide B | Steam Sub Critical | QLD | CQ | N/A | Black Coal QLD | 700 | 0 | 0 | 0 | 5.4795 | 63.48 | 5.0237 | 9.1603 | 2.3328 | 942.8409 | 0.9138 | 6.671 | 26.3926 | 2028 |
| Callide C | Steam Super Critical | QLD | CQ | N/A | Black Coal QLD | 844 | 854 | 886 | 886 | 5.4795 | 63.48 | 5.0237 | 9.3023 | 2.3328 | 873.9527 | 0.9138 | 6.671 | 26.7239 | 2051 |
| Gladstone | Steam Sub Critical | QLD | GG | N/A | Black Coal QLD | 1680 | 1680 | 1680 | 1680 | 5.4795 | 63.48 | 5.0237 | 9.4737 | 2.7836 | 985.8045 | 0.9323 | 6.671 | 31.3951 | 2035 |
| Kogan Creek | Steam Super Critical | QLD | SQ | N/A | Black Coal QLD | 744 | 710 | 730 | 750 | 5.4795 | 63.48 | 5.0237 | 8.802 | 1.6188 | 861.9335 | 0.9673 | 6.671 | 19.2723 | 2042 |
| Millmerran | Steam Super Critical | QLD | SQ | N/A | Black Coal QLD | 852 | 670 | 800 | 852 | 5.4795 | 63.48 | 5.0237 | 9.2072 | 1.4726 | 825.2499 | 0.9763 | 6.671 | 18.5819 | 2051 |
| Stanwell | Steam Sub Critical | QLD | CQ | N/A | Black Coal QLD | 1460 | 1460 | 1460 | 1460 | 5.4795 | 63.48 | 5.0237 | 9.068 | 2.4296 | 863.4613 | 0.9181 | 6.671 | 27.0556 | 2043 |


### Committed generators

The table is in `Existing Gen Data Summary!B268:U297`, and its title is in `B267`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
existing_gen_data_summary_table_02 = parse_table_set(
    "Existing Gen Data Summary",
    "Committed generators";
    title_range = "B267:B267",
    note_ranges = String[],
    table_range = "B268:U297",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_02)
````

```@raw html
</details>
```

Committed generators: 27 rows × 20 columns [Existing Gen Data Summary!B268:U297] (showing first 10 of 27 rows)

| Generator | Generator type | Region | ISP sub-region | REZ location | Fuel/technology type | Maximum capacity (MW) | Summer rating (MW) — 2030-31 | Summer typical rating (MW) — 2030-31 | Winter rating (MW) — 2031 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ) — Green Energy Exports — 2041-42 | Emissions (kg/MWh) — Green Energy Exports — 2041-42 | MLF | Auxiliary load (%) | SRMC (\$/MWh) | Expected retirement year |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Kurri Kurri OCGT | OCGT | NSW | SNW | N/A | OCGT | 750 | 660 | 660 | 660 | 1.3699 | 10.91 | 7.806 | 10.9312 | 17.3809 | 342.6843 | 0.9831 | 0.6143 | 197.8005 | 2064 |
| Tallawarra B\* | OCGT | NSW | SNW | N/A | OCGT | 320 | 318 | 318 | 320 | 1.3699 | 10.91 | 7.806 | 10.9312 | 16.84 | 342.6843 | 0.9856 | 0.6143 | 191.8883 | 2053 |
| Kidston | Pumped Hydro | QLD | NQ | N/A | Hydro | 250 | 250 | 250 | 250 | 0.274 | 69.51 | 8.5797 | 0 | 0 | 0 | 0.9222 | 0.3427 | 8.5797 | 2105 |
| Snowy 2.0 | Pumped Hydro | NSW | SNSW | Tumut | Hydro | 2200 | 2200.2 | 2200.2 | 2200.2 | 0.274 | 69.51 | 8.5797 | 0 | 0 | 0 | 0.9092 | 0.3427 | 8.5797 | 2129 |
| Girgarre Solar Farm | Large scale Solar PV | VIC | VIC | Central North Vic | Solar | 93.48 | 69.54 | 75.81 | 75.81 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9738 | 0.0175 | 0 | 2054 |
| Glenrowan Solar Farm | Large scale Solar PV | VIC | VIC | Central North Vic | Solar | 126.5 | 101.98 | 101.98 | 101.98 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9671 | 0.0175 | 0 | 2053 |
| Mannum Solar Farm 2\* | Large scale Solar PV | SA | CSA | Riverland | Solar | 29.99 | 29.98 | 29.98 | 29.98 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9943 | 0.0175 | 0 | 2058 |
| Metz Solar Farm | Large scale Solar PV | NSW | NNSW | New England | Solar | 135 | 107.08 | 111.72 | 115.02 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.8831 | 0.0175 | 0 | 2052 |
| Riverina Solar Farm | Large scale Solar PV | NSW | SNSW | N/A | Solar | 32.4 | 32.4 | 32.4 | 32.4 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.8894 | 0.0175 | 0 | 2047 |
| Sebastopol Solar Farm | Large scale Solar PV | NSW | SNSW | Wagga Wagga | Solar | 90 | 85.8 | 90 | 90 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9108 | 0.0175 | 0 | 2052 |


### Anticipated projects

The table is in `Existing Gen Data Summary!A301:U319`, and its title is in `B300`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
existing_gen_data_summary_table_03 = parse_table_set(
    "Existing Gen Data Summary",
    "Anticipated projects";
    title_range = "B300:B300",
    note_ranges = String[],
    table_range = "A301:U319",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_03)
````

```@raw html
</details>
```

Anticipated projects: 16 rows × 21 columns [Existing Gen Data Summary!A301:U319] (showing first 10 of 16 rows)

| Value 1 | Generator | Generator type | Region | ISP sub-region | REZ location | Fuel/technology type | Maximum capacity (MW) | Summer rating (MW) — 2030-31 | Summer typical rating (MW) — 2030-31 | Winter rating (MW) — 2027 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ) — Green Energy Exports — 2041-42 | Emissions (kg/MWh) — Green Energy Exports — 2041-42 | MLF | Auxiliary load (%) | SRMC (\$/MWh) | Expected retirement year |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| missing | SA Hydrogen Turbine | Hydrogen-based gas turbines | SA | CSA | N/A | Hydrogen-based gas turbines | 200 | 200 | 200 | 200 | 1.37 | 69.5045 | 40.6334 | 12.72 | 22.8511 | 290.4923 | 0.9601 | 1.5 | 331.2989 | 2065 |
| missing | Borumba | Pumped Hydro | QLD | SQ | Banana | Hydro | 1998 | 0 | 0 | 0 | 0.274 | 69.51 | 8.5797 | 0 | 0 | 0 | 0.9736 | 0.3427 | 8.5797 | 2130 |
| missing | Aramara Solar Farm | Large scale Solar PV | QLD | SQ | Wide Bay | Solar | 101.4 | 101.4 | 101.4 | 101.4 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9704 | 0.0175 | 0 | 2048 |
| missing | Banksia Solar Farm | Large scale Solar PV | QLD | SQ | Wide Bay | Solar | 60 | 58.8 | 60 | 60 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9704 | 0.0175 | 0 | 2055 |
| missing | Culcairn Solar Farm | Large scale Solar PV | NSW | SNSW | Wagga Wagga | Solar | 349.98 | 332.44 | 349.98 | 349.98 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.907 | 0.0175 | 0 | 2050 |
| missing | Cultana Solar Farm | Large scale Solar PV | SA | CSA | Northern SA | Solar | 357.45 | 279.76 | 279.76 | 279.76 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9601 | 0.0175 | 0 | 2055 |
| missing | Derby Solar Farm | Large scale Solar PV | VIC | VIC | Murray River | Solar | 95.1 | 95.1 | 95.1 | 95.1 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9413 | 0.0175 | 0 | 2053 |
| missing | Frasers Solar Farm | Large scale Solar PV | VIC | VIC | Gippsland | Solar | 77 | 77 | 77 | 77 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9764 | 0.0175 | 0 | 2054 |
| missing | Horsham Solar Farm | Large scale Solar PV | VIC | VIC | Western Victoria | Solar | 118.8 | 118.8 | 118.8 | 118.8 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.8775 | 0.0175 | 0 | 2066 |
| missing | Lockhart Hybrid Facility - Solar | Large scale Solar PV | NSW | SNSW | Wagga Wagga | Solar | 10 | 9.9 | 9.9 | 9.9 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.907 | 0.0175 | 0 | 2055 |


### Existing, Committed and Anticipated batteries

The table is in `Existing Gen Data Summary!B322:U378`, its title is in `B321`, and its notes are in `B2:B7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
existing_gen_data_summary_existing_committed_and_anticipated_batteries = parse_table_set(
    "Existing Gen Data Summary",
    "Existing, Committed and Anticipated batteries";
    title_range = "B321:B321",
    note_ranges = ["B2:B7"],
    table_range = "B322:U378",
    header_rows = 3,
)
show_table(existing_gen_data_summary_existing_committed_and_anticipated_batteries)
````

```@raw html
</details>
```

Existing, Committed and Anticipated batteries: 54 rows × 20 columns [Existing Gen Data Summary!B322:U378] (showing first 10 of 54 rows)

| Generator | Generator type | Region | ISP sub-region | REZ location | Fuel/technology type | Maximum capacity (MW) | Summer rating (MW) — 2030-31 | Summer typical rating (MW) — 2030-31 | Winter rating (MW) — 2027 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ) — Green Energy Exports — 2041-42 | Emissions (kg/MWh) — Green Energy Exports — 2041-42 | MLF | Auxiliary load (%) | SRMC (\$/MWh) | Expected retirement year |
|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Adelaide Desalination Plant BESS | Battery Storage | SA | CSA | N/A | Battery Storage | 6.27 | 6 | 6 | 6 | 0 | 10.8 | 0 | 0 | 0 | 0 | 1.0036 | 0 | 0 | 2041 |
| Aldoga BESS Stage 1 | Battery Storage | QLD | GG | N/A | Battery Storage | 400 | 400 | 400 | 400 | 0 | 7.59 | 0 | 0 | 0 | 0 | 0.9329 | 0 | 0 | 2045 |
| Ballarat Energy Storage System | Battery Storage | VIC | VIC | Western Victoria | Battery Storage | 30 | 19.2 | 19.9 | 29.9 | 0 | 7.59 | 0 | 0 | 0 | 0 | 0.9756 | 0 | 0 | 2033 |
| Blyth BESS | Battery Storage | SA | CSA | Mid-North SA | Battery Storage | 200 | 193.98 | 200 | 200 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.8968 | 0 | 0 | 2044 |
| Bolivar Waste Water Treatment BESS | Battery Storage | SA | CSA | N/A | Battery Storage | 2.46 | 2 | 2 | 2 | 0 | 10.8 | 0 | 0 | 0 | 0 | 1.0002 | 0 | 0 | 2045 |
| Bouldercombe Battery project | Battery Storage | QLD | CQ | Fitzroy | Battery Storage | 50 | 50 | 50 | 50 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.9181 | 0 | 0 | 2042 |
| Broken Hill BESS | Battery Storage | NSW | SNSW | Broken Hill | Battery Storage | 50 | 50 | 50 | 50 | 0 | 7.59 | 0 | 0 | 0 | 0 | 0.8324 | 0 | 0 | 2043 |
| Bulgana Green Power Hub BESS | Battery Storage | VIC | VIC | Western Victoria | Battery Storage | 20 | 20 | 20 | 20 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.8821 | 0 | 0 | 2049 |
| Bungama Solar BESS | Battery Storage | SA | CSA | Mid-North SA | Battery Storage | 150 | 150 | 150 | 150 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.8968 | 0 | 0 | 2045 |
| Capital Battery | Battery Storage | NSW | SNSW | Tumut | Battery Storage | 100.32 | 99 | 99.99 | 99.99 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.9575 | 0 | 0 | 2048 |


### Additional projects

The table is in `Existing Gen Data Summary!A382:U397`, and its title is in `B381`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
existing_gen_data_summary_table_05 = parse_table_set(
    "Existing Gen Data Summary",
    "Additional projects";
    title_range = "B381:B381",
    note_ranges = String[],
    table_range = "A382:U397",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_05)
````

```@raw html
</details>
```

Additional projects: 13 rows × 21 columns [Existing Gen Data Summary!A382:U397] (showing first 10 of 13 rows)

| Value 1 | Generator | Generator type | Region | ISP sub-region | REZ location | Fuel/technology type | Maximum capacity (MW) | Summer rating (MW) — 2030-31 | Summer typical rating (MW) — 2030-31 | Winter rating (MW) — 2031 | Maintenance duration (%) | FOM (\$/kW/annum) | VOM (\$/MWh sent-out) | Heat rate (GJ/MWh HHV s.o.) | Fuel cost (\$/GJ) — Green Energy Exports — 2023-24 | Emissions (kg/MWh) — Green Energy Exports — 2027-28 | MLF | Auxiliary load (%) | SRMC (\$/MWh) | Expected retirement year |
|:--|:--|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| missing | Coppabella Wind Farm | Wind | NSW | SNSW | Tumut | Wind | 289.8 | 270.48 | 270.48 | 270.48 | 0 | 26.73 | 0 | 0 | 0 | 0 | 0.9437 | 0.0698 | 0 | 2057 |
| missing | Derby Solar Project BESS | Battery Storage | VIC | VIC | Murray River | Battery Storage | 85 | 85 | 85 | 85 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.9756 | 0 | 0 | 2045 |
| missing | Fulham Solar Farm | Large scale Solar PV | VIC | VIC | Gippsland | Solar | 100.8 | 83.28 | 83.28 | 83.28 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.9804 | 0.0175 | 0 | 2055 |
| missing | Fulham Solar Farm BESS | Battery Storage | VIC | VIC | Gippsland | Battery Storage | 64.8 | 64.8 | 64.8 | 64.8 | 0 | 7.59 | 0 | 0 | 0 | 0 | 0.9804 | 0 | 0 | 2045 |
| missing | Goulburn River BESS | Battery Storage | NSW | CNSW | N/A | Battery Storage | 49 | 49 | 49 | 49 | 0 | 30.6889 | 0 | 0 | 0 | 0 | 0.9831 | 0 | 0 | 2045 |
| missing | Horsham Solar Farm BESS | Battery Storage | VIC | VIC | Western Victoria | Battery Storage | 50.01 | 50.01 | 50.01 | 50.01 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.8821 | 0 | 0 | 2045 |
| missing | Kiamal Solar Farm – Stage 2 | Large scale Solar PV | VIC | VIC | Murray River | Solar | 150.04 | 141.9 | 148.5 | 150.04 | 0 | 18.18 | 0 | 0 | 0 | 0 | 0.8775 | 0.0175 | 0 | 2056 |
| missing | Kiamal Solar Farm – Stage 2 BESS | Battery Storage | VIC | VIC | Murray River | Battery Storage | 150.04 | 141.9 | 148.5 | 150.04 | 0 | 10.8 | 0 | 0 | 0 | 0 | 0.8775 | 0 | 0 | 2046 |
| missing | Kogan Gas | Hydrogen-based gas turbines | QLD | SQ | N/A | Hydrogen-based gas turbines | 200 | 168 | 184 | 200 | 1.37 | 69.5045 | 40.6334 | 12.72 | 0 | 580.9847 | 0.9673 | 1.5 | 40.6334 | 2066 |
| missing | Limondale BESS | Battery Storage | NSW | SNSW | South West NSW | Battery Storage | 50 | 50 | 50 | 50 | 0 | 30.6889 | 0 | 0 | 0 | 0 | 0.8255 | 0 | 0 | 2045 |


## How ParseISP uses it

For existing and planned thermal and hydro generators, ParseISP writes the costs to `Generator`: the fuel price to `cfuel`, the `SRMC` to `cvar`, the `VOM` to `cvom`, and the `FOM` to `cfom` (in \$/MW per year).
The heat rate goes to `hrate`, and the auxiliary load to `aux`.
`cfuel` and `cvar` therefore use the Green Energy Exports price of FY2041–42 in every scenario and year, except for `Kogan Gas` ([Fuel prices and outage rates](../../../../../editions/isp2024.md#Fuel-prices-and-outage-rates)).
`Generator.co2` comes from [`Emissions intensity`](emissions-intensity.md) and does not include the biomethane factor of this summary.
The static `capacity` and `pmax` of `LSPV_<subregion>` and `WIND_<subregion>` are both the sum of the maximum capacity of the existing solar or wind farms in the subregion.
The subregion of each farm also decides which of these rows contains its output in `Generator_pmax_sched`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
