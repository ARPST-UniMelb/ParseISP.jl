```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/storage_properties.jl"
```

# 2026 ISP: Storage properties

## What this is

The `Storage properties` worksheet gives the power, duration, and efficiency of batteries and pumped hydro, and the capital cost of on-site diesel storage.
The diesel storage cost applies only to storage beyond the 30 hours that the gas turbines of the inputs workbook already include (`Storage properties!B39`).


## How it is read

### Battery properties

The table is in `Storage properties!B4:J13`, its title is in `B2:J2`, and its notes are in `B14:J19`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_battery_properties = parse_table_set(
    "Storage properties",
    "Battery properties";
    title_range = "B2:J2",
    note_ranges = ["B14:J19"],
    table_range = "B4:J13",
    header_rows = 2,
)
show_table(storage_properties_battery_properties)
````

```@raw html
</details>
```

Battery properties: 8 rows × 9 columns [Storage properties!B4:J13]

| Technology | Maximum power1 — MW | Energy capacity2 — Hours | Charge efficiency — % | Discharge efficiency — % | Allowable max state of charge3 — % | Allowable min state of charge — % | Round trip efficiency4 — % | Annual degradation5 — % |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| Battery storage (1hr storage) | 1 | 1 | 92 | 92 | 99.15 | 0 | 84 | 1.8 |
| Battery storage (2hrs storage) | 1 | 2 | 92 | 92 | 99.05 | 0 | 84 | 1.8 |
| Battery storage (4hrs storage) | 1 | 4 | 92.5 | 92.5 | 98.8 | 0 | 85 | 1.4 |
| Battery storage (8hrs storage) | 1 | 8 | 93 | 93 | 98.25 | 0 | 85 | 1.2 |
| Compressed air | 1 | 8 | 81 | 81 | 100 | 0 | 0 | missing |
| Distributed Resources Batteries | 1 | 2 | 92 | 92 | 99.05 | 0 | 84 | 1.8 |
| VPP (aggregated ESS) - Coordinated CER | 1 | 2.2 | 92.2 | 92.2 | 85 | 0 | 85 | 1.6 |
| VPP (aggregated ESS) - V2G | 1 | 2.2 | 92.2 | 92.2 | 85 | 0 | 85 | 1.6 |


The worksheet gives a round-trip efficiency of 0 for compressed air, but its charge and discharge efficiencies of 81% each give 66%.

#### Battery auxiliary load

> "Accounts for auxiliary load that downrates effective power and depth" (`Storage properties!B17`, on the maximum state of charge)

The maximum state of charge of a large-scale battery is 100% minus its new-entrant auxiliary load in [`Auxiliary`](auxiliary.md#New-entrant-auxiliary-load).
The three 2026 ISP PLEXOS models use this limit as the `Battery` property `Max SoC`.
They also subtract the auxiliary load from `Charge Efficiency` and `Discharge Efficiency`:

| Battery | Auxiliary load (%) | Maximum state of charge (%) | Workbook efficiency, each way (%) | PLEXOS efficiency, each way (%) |
| --- | --- | --- | --- | --- |
| 1 hour | 0.85 | 99.15 | 92 | 91.15 |
| 2 hours | 0.95 | 99.05 | 92 | 91.05 |
| 4 hours | 1.2 | 98.8 | 92.5 | 91.3 |
| 8 hours | 1.75 | 98.25 | 93 | 91.25 |

AEMO has already subtracted auxiliary load from the PLEXOS efficiencies, so subtracting auxiliary load again from those values counts it twice.

### Existing pumped-hydro properties

The table is in `Storage properties!B23:E30`, its title is in `B21:E21`, and its notes are in `B31:E35`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_existing_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "Existing pumped-hydro properties";
    title_range = "B21:E21",
    note_ranges = ["B31:E35"],
    table_range = "B23:E30",
)
show_table(storage_properties_existing_pumped_hydro_properties)
````

```@raw html
</details>
```

Existing pumped-hydro properties: 7 rows × 4 columns [Storage properties!B23:E30]

| Power Station | Installed capacity (MW) | Storage capacity (hours) | Pumping efficiency (%) |
|:--|--:|--:|--:|
| Snowy 2.0 | 2200 | 159 | 76 |
| Lower Tumut | 1800 | missing | 78 |
| Wivenhoe | 570 | 10 | 70 |
| Shoalhaven | 240 | 64 | 70 |
| Kidston | 250 | 6 | 80 |
| Phoenix Pumped Hydro Project | 810 | 12 | 76 |
| Borumba | 1998 | 24 | 76 |


### New entrant pumped-hydro properties

The table is in `Storage properties!G23:J27`, its title is in `G21:J21`, and its notes are in `G22:J22`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_new_entrant_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "New entrant pumped-hydro properties";
    title_range = "G21:J21",
    note_ranges = ["G22:J22"],
    table_range = "G23:J27",
)
show_table(storage_properties_new_entrant_pumped_hydro_properties)
````

```@raw html
</details>
```

New entrant pumped-hydro properties: 4 rows × 4 columns [Storage properties!G23:J27]

| Power Station / Technology | Installed capacity (MW) | Storage capacity (hours) | Pumping efficiency (%) |
|:--|--:|--:|--:|
| BOTN - Cethana - 20h | 750 | 20 | 80 |
| Pumped Hydro (10hrs storage) | 1 | 10 | 76 |
| Pumped Hydro (24hrs storage) | 1 | 24 | 76 |
| Pumped Hydro (48hrs storage) | 1 | 48 | 76 |


#### Pumping efficiency

> "Snowy 2.0 is proposed to have a cycle efficiency of 76%." ([NEM outlook and Snowy 2.0, p. 50](https://www.snowyhydro.com.au/wp-content/uploads/2018/01/MJA_ReportFinal_Jan2018.pdf#page=58), which AEMO cites for this value in `Storage properties!B32`)

`Pumping efficiency` is the round-trip efficiency, which is the energy that a station generates divided by the energy that it used for pumping.
The report explains a cycle efficiency of 70% as "for every 1 MWh of pumping the amount of generation that results is 0.7 MWh".
In AEMO's three 2026 ISP PLEXOS models, the values of the other stations are also round-trip efficiencies:

| Pumped hydro | `Pumping efficiency` (%) | PLEXOS properties (%) | Round trip in PLEXOS (%) |
| --- | --- | --- | --- |
| Snowy 2.0 | 76 | `Pump Efficiency` 76 | 76 |
| Tumut 3 (`Lower Tumut`) | 78 | `Pump Efficiency` 78 | 78 |
| Wivenhoe and Shoalhaven | 70 | `Pump Efficiency` 70 | 70 |
| Kidston | 80 | `Pump Efficiency` 80 | 80 |
| Borumba, Phoenix, and new pumped hydro | 76 | `Charge Efficiency` 75, `Discharge Efficiency` 99 | 74.25 |
| Cethana | 80 | `Charge Efficiency` 79, `Discharge Efficiency` 99 | 78.21 |

`Pump Efficiency` is a property of PLEXOS's pumped storage model, where "the pump efficiency here is the storage round-trip efficiency" ([Zhang et al. (2020), section 3](https://doi.org/10.3389/fenrg.2020.527910)).
[Known issues in AEMO inputs](../../known-issues-in-aemo-inputs.md#Storage) lists the stations whose efficiencies differ between the worksheet and PLEXOS.

### On-site diesel storage

The table is in `Storage properties!B41:C42`, its title is in `B38:C38`, and its notes are in `B39:C39` and `B43:C45`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_properties_on_site_diesel_storage = parse_table_set(
    "Storage properties",
    "On-site diesel storage";
    title_range = "B38:C38",
    note_ranges = ["B39:C39", "B43:C45"],
    table_range = "B41:C42",
)
show_table(storage_properties_on_site_diesel_storage)
````

```@raw html
</details>
```

On-site diesel storage: 1 rows × 2 columns [Storage properties!B41:C42]

| Property | On-site Diesel Storage |
|:--|--:|
| Capital cost (\$/GJ) | 312.6 |


## How ParseISP uses it

The charge and discharge efficiencies of batteries go to `ESS.ch_eff` and `ESS.dch_eff`.
For large-scale batteries, these efficiencies and `ESS.emax` do not include the [auxiliary load](#Battery-auxiliary-load) that AEMO's PLEXOS models subtract.
For pumped hydro, ParseISP divides the [round-trip efficiency](#Pumping-efficiency) evenly between charging and discharging, so `ESS.ch_eff` and `ESS.dch_eff` both contain its square root.
The even division is ParseISP's convention, and AEMO's PLEXOS models put almost the whole loss on pumping.
The minimum state of charge of batteries goes to `ESS.emin`, and the annual degradation of New Entrant batteries goes to [`ESS.emax_derating_ann`](../../output-tables.md#Generic-BESS-energy-derating).
The durations of New Entrant batteries and New Entrant pumped hydro set their energy in `ESS_emax_sched`.
For coordinated customer storage (`VPP_CER_<subregion>`), `ESS.emax` and `ESS_emax_sched` contain the energy of AEMO's Core outlook multiplied by the maximum state of charge, 85%.
AEMO's battery forecast already contains the degradation of 1.6% per year (`Storage properties!B19`), so reducing this energy again counts the ageing twice.
For Tumut 3 (`Lower Tumut` in the worksheet), the installed capacity goes to `ESS.capacity` and `ESS.pmax`, and the pump capacity of 600 MW (`Storage properties!B33`) goes to `ESS.lmax`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
