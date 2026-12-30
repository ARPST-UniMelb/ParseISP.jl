```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/storage_properties.jl"
```

# 2024 ISP: Storage properties

## What this is

The `Storage properties` worksheet gives the power, duration, and efficiency of batteries and pumped hydro.


## How it is read

### Battery properties

The table is in `Storage properties!B4:H13`, its title is in `B2`, and its notes are in `B14:B18`.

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

The table is in `Storage properties!B22:K26`, its title is in `B20`, and its notes are in `B27:B31`.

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


#### Pumping efficiency

> "Snowy 2.0 is proposed to have a cycle efficiency of 76%." ([NEM outlook and Snowy 2.0, p. 50](https://www.snowyhydro.com.au/wp-content/uploads/2018/01/MJA_ReportFinal_Jan2018.pdf#page=58), which AEMO cites for this value in `Storage properties!B28`)

`Pumping efficiency` is the round-trip efficiency, which is the energy that a station generates divided by the energy that it used for pumping.
The report explains a cycle efficiency of 70% as "for every 1 MWh of pumping the amount of generation that results is 0.7 MWh".
In AEMO's three 2024 ISP PLEXOS models, the values of the other stations are also round-trip efficiencies:

| Pumped hydro | `Pumping efficiency` (%) | PLEXOS properties (%) | Round trip in PLEXOS (%) |
| --- | --- | --- | --- |
| Snowy 2.0 | 76 | `Pump Efficiency` 76 | 76 |
| Tumut 3 (`Lower Tumut`) | 78 | `Pump Efficiency` 78 | 78 |
| Wivenhoe and Shoalhaven | 70 | `Pump Efficiency` 70 | 70 |
| Kidston | 80 | `Pump Efficiency` 80 | 80 |
| Borumba, Cethana, and new pumped hydro | 76 | `Charge Efficiency` 76, `Discharge Efficiency` 100 | 76 |

`Pump Efficiency` is a property of PLEXOS's pumped storage model, where "the pump efficiency here is the storage round-trip efficiency" ([Zhang et al. (2020), section 3](https://doi.org/10.3389/fenrg.2020.527910)).

## How ParseISP uses it

The charge and discharge efficiencies of utility batteries go to `ESS.ch_eff` and `ESS.dch_eff`.
For pumped hydro, ParseISP divides the [round-trip efficiency](#Pumping-efficiency) evenly between charging and discharging, so `ESS.ch_eff` and `ESS.dch_eff` both contain its square root.
The even division is ParseISP's convention, and AEMO's PLEXOS models put the whole loss on pumping.
For coordinated customer storage (`VPP_CER_<subregion>`, `Virtual Power Plants` in the worksheet), both columns contain the square root of the round-trip efficiency of 85% (`Storage properties!G7`).
The minimum state of charge of batteries goes to `ESS.emin`, and the annual degradation of New Entrant batteries goes to [`ESS.emax_derating_ann`](../../output-tables.md#Generic-BESS-energy-derating).
For coordinated customer storage, `ESS.emax` and `ESS_emax_sched` contain the energy of AEMO's Core outlook multiplied by the maximum state of charge, 85%.
For Snowy 2.0, Wivenhoe, Shoalhaven, Kidston, and Borumba, `ESS.emax` is the generating capacity in MW multiplied by the storage duration in hours.
`ESS.capacity` of these five is the larger of the generating and pumping capacities, so Kidston has its pumping capacity, 325 MW.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
