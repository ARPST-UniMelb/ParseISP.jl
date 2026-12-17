```@meta
EditURL = "../../../../literate/isp2026/reference/hydro_parameters_and_constants.jl"
```

# 2026 ISP: Hydro parameters and constants

ParseISP uses package constants to connect hydro generators and pumped-hydro storage with the hydro traces of the released 2026 ISP PLEXOS model, to convert those traces to MW, and to build the pumped-hydro `ESS` rows.
These values directly affect `Generator_inflow_sched`, `ESS_inflow_sched`, and the static `Generator` and `ESS` tables.

[Hydro inflows and energy constraints](../../shared/source-material/hydro-inflows-and-energy-constraints.md) describes the subject, and the [output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) defines the inflow schedules and their unit.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames
using Markdown
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
````

```@raw html
</details>
```

## Hydro trace assignments

`ParseISP.HYDRO2026_TRACE_GENERATORS` assigns each released inflow trace, named by its storage, to the generators that storage feeds.
Each entry is one `Generator -[Head Storage]-> Storage` membership set from the released `2026 ISP <scenario> Model.xml`, and the scenario files carry identical memberships for all built units.
`ParseISP.HYDRO2026_UNBUILT_HEAD_GENERATORS` lists PLEXOS-only head generators with no IASR row (`Hydro Tas NS flexibility`, attached to `Hydro TAS` in Step Change and Accelerated Transition), which ParseISP skips when checking head-storage memberships and reading storage energy.
The generators are listed by their static `Generator.alias`.

`ParseISP.HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S` holds the released `Efficiency Incr` of each storage's generators in MW per m³/s.
The model carries one flat value per generator, the scenario files agree, and every generator under a storage carries the same value, so the constant records it once per storage.
A trace value in m³/s times this coefficient gives the storage's inflow in MW, which `Generator_inflow_sched` splits across the storage's generators by capacity.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_trace_assignments = DataFrame([
    (
        storage = storage,
        generators = join(generators, ", "),
        efficiency_mw_per_m3s = ParseISP.HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S[storage],
    ) for (storage, generators) in
    sort(collect(ParseISP.HYDRO2026_TRACE_GENERATORS); by = first)
])
hydro_trace_assignments
````

```@raw html
</details>
```

| storage | generators | efficiency_mw_per_m3s |
|:--|:--|--:|
| Blowering | BLOWERNG | 0.651 |
| Dartmouth | DARTM1 | 1.441 |
| Eildon | EILDON1, EILDON2 | 0.79 |
| Geehi | MURRAY01, MURRAY02, MURRAY03, MURRAY04, MURRAY05, MURRAY06, MURRAY07, MURRAY08, MURRAY09, MURRAY10 | 4.258 |
| Guthega | GUTHEGA1, GUTHEGA2 | 2.378 |
| Hume Dam | HUMENSW, HUMEV | 0.24 |
| Koombaloomba Dam | KAREEYA1, KAREEYA2, KAREEYA3, KAREEYA4 | 3.419 |
| Kuranda Weir | BARRON-1, BARRON-2 | 2.32 |
| Tasmania | BASTYAN, CA111-1, CA112-2, CETHANA, DEVILS_G, FISHER, GO181-1, GO182-2, GO183-3, JBUTTERS, LI111-1, LI112-2, LI113-3, LK_ECHO, LM111-1, MACKNTSH, MEADOWBK, PO161-1, PO162-2, PO163-3, PO164-4, PO165-5, PO166-6, REECE1, REECE2, TA111-1, TA111-2, TA111-3, TA112-4, TA112-5, TA112-6, TR111-1, TR111-2, TR112-3, TR112-4, TRIBUTE, TU111-1, TU112-2, TU113-3, TU114-4, TU115-5, WI111-1, WY111-1, WY111-2, WY111-3 | 3.6 |
| Tumut | TUMUT1_01, TUMUT1_02, TUMUT1_03, TUMUT1_04 | 2.81 |
| Tumut 2 | TUMUT2_01, TUMUT2_02, TUMUT2_03, TUMUT2_04 | 2.433 |


## Storage-fed inflow traces

`ParseISP.HYDRO2026_ESS_TRACE_GENERATORS` assigns the traces whose storage feeds an `ESS` row, listed by `ESS.alias`.
`Tantangara` feeds the Snowy 2.0 units, its released `Head Storage` members.
`Talbingo`'s released members are the Tumut 3 units, and ParseISP builds Tumut 3 as one pumped-hydro `ESS`, so the trace feeds that row.
`ParseISP.HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S` holds the released `Efficiency Incr` of each, and `ESS_inflow_sched` splits the resulting MW across the storage's `ESS` units by `emax`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ess_trace_assignments = DataFrame([
    (
        storage = storage,
        ess_units = join(units, ", "),
        efficiency_mw_per_m3s = ParseISP.HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S[storage],
    ) for (storage, units) in
    sort(collect(ParseISP.HYDRO2026_ESS_TRACE_GENERATORS); by = first)
])
ess_trace_assignments
````

```@raw html
</details>
```

| storage | ess_units | efficiency_mw_per_m3s |
|:--|:--|--:|
| Talbingo | Tumut 3 | 1.325 |
| Tantangara | SNO2PH01, SNO2PH02, SNO2PH03, SNO2PH04, SNO2PH05, SNO2PH06 | 5.713 |


A trace that resolves to neither a generator nor an `ESS` group stops the build.

## Hydro cascades

`ParseISP.HYDRO2026_CASCADE_DOWNSTREAM` lists, for each storage, the storage below it that receives its releases in the released model, spelled as the trace filenames spell them.
With `cascade_hydro_inflow = true` (the default), a storage below others receives their water as well as its own trace, and its units' `Generator.emax` adds their volumes ([details](hydro-storage-and-cascades.md#How-ParseISP-represents-cascades)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (upstream = from, downstream = to) for
    (from, to) in sort(collect(ParseISP.HYDRO2026_CASCADE_DOWNSTREAM); by = last)
])
````

```@raw html
</details>
```

| upstream | downstream |
|:--|:--|
| Geehi | Murray 2 Pondage |
| Tumut 2 | Talbingo |
| Tantangara | Talbingo |
| Tumut | Tumut 2 |


`ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS` names the storages that have no natural inflow trace and receive only the water above them, with their released `Head Storage` members.
`ParseISP.HYDRO2026_CASCADE_ONLY_EFFICIENCY_MW_PER_M3S` holds their released `Efficiency Incr`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (
        storage = storage,
        generators = join(generators, ", "),
        efficiency_mw_per_m3s = ParseISP.HYDRO2026_CASCADE_ONLY_EFFICIENCY_MW_PER_M3S[storage],
    ) for (storage, generators) in
    sort(collect(ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS); by = first)
])
````

```@raw html
</details>
```

| storage | generators | efficiency_mw_per_m3s |
|:--|:--|--:|
| Murray 2 Pondage | MURRAY11, MURRAY12, MURRAY13, MURRAY14 | 2.493 |


## Annual energy limits

The released `MaxEnergyYear_RefYear5000_Flat.csv` names its columns with the same aliases as the static `Generator` table, so each annual limit joins to its generator by alias and needs no name table.
A station that has both an inflow trace and an annual column takes the inflow trace, so the two never write the same generator.
[Hydro storage, energy limits and cascades](hydro-storage-and-cascades.md) compares these limits with the storages and describes the stations limited only by an annual energy limit.

`ParseISP.HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES` lists the column suffixes that mark seasonal columns beside the Trevallyn units' unsuffixed columns.
The release does not state how a seasonal column relates to its unsuffixed sibling, so ParseISP collects these columns and does not use them.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
Markdown.parse(
    "The seasonal suffixes are " *
    join("`" .* ParseISP.HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES .* "`", " and ") *
    ".",
)
````

```@raw html
</details>
```

The seasonal suffixes are `_summer` and `_winter`.


## Hydrological reference years

AEMO publishes the 2026 ISP hydro traces only as `RefYear5000`, so ParseISP reads them as published without composing them from historical years.
[Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) shows the hydrological year of each planning year, including the dry year.
[Hydro inflow by financial year](../analyses/hydro-inflow-by-financial-year.md) compares the inflow of each financial year in these traces.

## Hydro Scheme Inflows blocks

`ParseISP.read_isp2026_hydro_scheme_inflows` reads the physical blocks of the inputs workbook's [Hydro Scheme Inflows](sources/inputs_and_assumptions/hydro-scheme-inflows.md) worksheet listed in `_ISP26_HYDRO_SCHEME_BLOCKS`, and keeps each block's name and unit.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydro_scheme_blocks = DataFrame([
    (source_id = String(source_id), hydro_source = hydro_source, unit = unit) for
    (source_id, hydro_source, unit) in ParseISP._ISP26_HYDRO_SCHEME_BLOCKS
])
hydro_scheme_blocks
````

```@raw html
</details>
```

| source_id | hydro_source | unit |
|:--|:--|:--|
| hydro_inflow_blowering | Blowering | GL |
| hydro_inflow_hume | Hume | GL |
| hydro_inflow_eildon | Eildon | GL |
| hydro_inflow_dartmouth | Dartmouth | GL |
| hydro_inflow_kareeya | Kareeya | GL |
| hydro_inflow_barron_gorge | Barron Gorge (Kuranda Weir) | GL |
| hydro_inflow_tasmania | Hydro Tasmania Scheme | GWh |
| hydro_inflow_snowy_net | Representative Net Inflows | GL |


## Hydro generator category and turbine

The 2026 inputs workbook labels every conventional hydro station `Hydro`.
For these stations ParseISP takes the reservoir, run-of-river, or pumped-storage category for `Generator.tech` and the turbine type for `Generator.type` from the 2024 ISP station table `ParseISP.PROPERTIES_BY_STATION`.
`ParseISP.ISP24_STATION_BY_ISP26_HYDRO_STATION` maps the 2026 station names that the 2024 table spells differently.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (station_2026 = name_2026, station_2024 = name_2024) for (name_2026, name_2024) in
    sort(collect(ParseISP.ISP24_STATION_BY_ISP26_HYDRO_STATION); by = first)
])
````

```@raw html
</details>
```

| station_2026 | station_2024 |
|:--|:--|
| Bogong / Mackay | Bogong / MacKay |
| Devils Gate | Devils gate |


`ParseISP.HYDRO2026_TURBINE_OVERRIDES` replaces the turbine type of a station.
Meadowbank's turbine was replaced with an Andritz Kaplan unit in 2015 ([Meadowbank Power Station](https://en.wikipedia.org/wiki/Meadowbank_Power_Station)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (
        station = station,
        turbine_2024 = ParseISP._isp2026_generator_station_properties(station).type,
        turbine_2026 = turbine,
    ) for
    (station, turbine) in sort(collect(ParseISP.HYDRO2026_TURBINE_OVERRIDES); by = first)
])
````

```@raw html
</details>
```

| station | turbine_2024 | turbine_2026 |
|:--|:--|:--|
| Meadowbank | Francis | Kaplan |


## Tumut 3 and pumped-hydro storage

The released inventory labels Tumut 3 `Hydro`, so the workbook data would give one generator per unit.
ParseISP relabels the station named by `_ISP26_TUMUT3_STATION` as pumped hydro and builds it as one pumped-hydro `ESS` row instead.
Tumut 3 is absent from the Core storage outlook, so its row takes its power and energy from the Storage properties row `Lower Tumut`, and its charging limit from `_ISP26_TUMUT3_PUMP_CAPACITY_MW`.
Footnote 2 of [Storage properties](sources/inputs_and_assumptions/storage-properties.md), cell `B33`, gives Tumut 3's pumping capacity.
When the `Lower Tumut` row has no storage duration, the duration is `_ISP26_LOWER_TUMUT_2024_EMAX_MWH` divided by the row's installed capacity, using the 2024 ISP Tumut 3 energy.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
storage_spec = ParseISP.source_spec(:battery_storage_properties, 2026)
inputs_path = ParseISP.source_path(download_root, storage_spec)
pump_note = XLSX.openxlsx(inputs_path) do workbook
    workbook["Storage properties"]["B33"]
end
pump_mw = parse(
    Float64,
    only(match(r"(\d+(?:\.\d+)?)\s*MW of Pump Capacity", pump_note).captures),
)
DataFrame([
    (
        constant = "`_ISP26_TUMUT3_STATION`",
        value = ParseISP._ISP26_TUMUT3_STATION,
        unit = "",
    ),
    (constant = "`_ISP26_TUMUT3_PUMP_CAPACITY_MW`", value = string(pump_mw), unit = "MW"),
    (
        constant = "`_ISP26_LOWER_TUMUT_2024_EMAX_MWH`",
        value = string(ParseISP._ISP26_LOWER_TUMUT_2024_EMAX_MWH),
        unit = "MWh",
    ),
    (
        constant = "`_PUMPED_HYDRO_STORED_ENERGY_PERCENT`",
        value = string(ParseISP._PUMPED_HYDRO_STORED_ENERGY_PERCENT),
        unit = "% of `emax`",
    ),
])
````

```@raw html
</details>
```

| constant | value | unit |
|:--|:--|:--|
| `_ISP26_TUMUT3_STATION` | Tumut 3 |  |
| `_ISP26_TUMUT3_PUMP_CAPACITY_MW` | 600.0 | MW |
| `_ISP26_LOWER_TUMUT_2024_EMAX_MWH` | 60000.0 | MWh |
| `_PUMPED_HYDRO_STORED_ENERGY_PERCENT` | 10.0 | % of `emax` |


`_PUMPED_HYDRO_STORED_ENERGY_PERCENT` is a ParseISP decision, not an AEMO input.
Every pumped-hydro `ESS` row starts at and never falls below this share of `emax`, through `eini` and `emin`, because the IASR pumped hydro tables publish no minimum storage level.

`_ISP26_PHES_PROPERTY_STATIONS` maps inventory station names to the Storage properties row of a different spelling.
`_ISP26_PHES_2024_TYPE_KEYS` maps 2026 pumped-hydro names to the 2024 ISP storage table `ParseISP.PARAMETERS_BY_PUMPED_STORAGE`, which supplies `ESS.type`.
A named pumped-hydro station without an entry is `DEEP`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (station = station, storage_properties_row = row) for
    (station, row) in sort(collect(ParseISP._ISP26_PHES_PROPERTY_STATIONS); by = first)
])
````

```@raw html
</details>
```

| station | storage_properties_row |
|:--|:--|
| Borumba Pumped Hydro | Borumba |
| Tumut 3 | Lower Tumut |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (
        station_2026 = name,
        pumped_storage_key = key,
        ess_type = ParseISP.PARAMETERS_BY_PUMPED_STORAGE[key][9],
    ) for (name, key) in sort(collect(ParseISP._ISP26_PHES_2024_TYPE_KEYS); by = first)
])
````

```@raw html
</details>
```

| station_2026 | pumped_storage_key | ess_type |
|:--|:--|:--|
| BOTN - Cethana - 20h | Cethana | DEEP |
| Borumba | Borumba | DEEP |
| Kidston | Kidston | MEDIUM |
| Lower Tumut | Tumut 3 | DEEP |
| Shoalhaven | Shoalhaven | DEEP |
| Snowy 2.0 | Snowy 2.0 | DEEP |
| Wivenhoe | Wivenhoe | MEDIUM |


## Where the values are used

`ParseISP.read_isp2026_hydro_inflow_sources` reads the released traces and annual limits with `HYDRO2026_TRACE_GENERATORS`, `HYDRO2026_ESS_TRACE_GENERATORS`, both efficiency tables, and `HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES`, and applies the cascade tables when `cascade_hydro_inflow = true`.
`ParseISP._isp2026_hydro_storage_emax!` uses `HYDRO2026_UNBUILT_HEAD_GENERATORS` and the cascade tables for `Generator.emax`.
`ParseISP.build_isp2026_generator_hydro_inflow` writes `Generator_inflow_sched` from the generator groups, and `ParseISP.build_isp2026_ess_hydro_inflow` writes `ESS_inflow_sched` from the `ESS` groups.
The station-name and turbine tables set the hydro `Generator` rows, and the Tumut 3 and pumped-hydro constants set the pumped-hydro `ESS` rows.

These constants are active modelling inputs.
Changing a trace assignment, efficiency, station name, or storage constant can change generated tables even when the downloaded source data is unchanged.
