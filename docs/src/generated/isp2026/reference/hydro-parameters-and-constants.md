```@meta
EditURL = "../../../../literate/isp2026/reference/hydro_parameters_and_constants.jl"
```

# 2026 ISP: Hydro parameters and constants

These tables show which hydro stations use each AEMO inflow trace in the 2026 ISP, how ParseISP converts the trace to MW, and which values ParseISP uses for pumped hydro.
The assignments and the conversion efficiencies come from AEMO's PLEXOS models.
`Generator_inflow_sched` and `ESS_inflow_sched` give the resulting inflow, and the [output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) explains what the MW mean.

[Hydro inflows and energy constraints](../../shared/source-material/hydro-inflows-and-energy-constraints.md) shows where AEMO publishes the inflows and the annual energy limits.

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

AEMO names each inflow trace after the storage that receives the water.
The table gives the generators that use the water of each storage, as in `Generator.alias`, and their efficiency, which is `Efficiency Incr` in the PLEXOS model.
ParseISP multiplies the trace (m³/s) by the efficiency (MW per m³/s) and divides the result between the generators by capacity.
For example, 10 m³/s at Geehi is 42.58 MW for the ten units of Murray 1 together.

The models of the three scenarios give the same generators and efficiencies, with one exception.
In Step Change and Accelerated Transition, `Hydro Tas NS flexibility` also uses the Tasmanian storage.
The inputs workbook does not list this generator, so ParseISP has no row for it (`ParseISP.HYDRO2026_UNBUILT_HEAD_GENERATORS`).

`ParseISP.HYDRO2026_TRACE_GENERATORS` and `ParseISP.HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S` contain the table.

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


## Inflow traces of pumped hydro

Two of the inflow traces are for storages that supply pumped hydro, so their inflow is in `ESS_inflow_sched`:

- **`Tantangara`** supplies the six units of Snowy 2.0.
- **`Talbingo`** supplies Tumut 3, which ParseISP builds as [one pumped-hydro row](#Tumut-3-and-pumped-hydro-storage).

The table gives the units as in `ESS.alias`, and ParseISP divides the inflow of a storage between its units by `emax`.
`ParseISP.HYDRO2026_ESS_TRACE_GENERATORS` and `ParseISP.HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S` contain the table.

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


## Hydro cascades

In AEMO's PLEXOS model, the water that leaves some storages flows to the storage of a station below.
With `cascade_hydro_inflow = true`, the default, ParseISP adds the inflow of every storage above to the inflow of the lower storage.
For Murray 2 and Upper Tumut 2, it also adds the volume of the storages above to `Generator.emax` ([details](hydro-storage-and-cascades.md#How-ParseISP-represents-cascades)).
The table gives the links, which are in `ParseISP.HYDRO2026_CASCADE_DOWNSTREAM`.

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


Murray 2 has no natural inflow trace and receives only the water from Geehi.
The table gives its storage, generators, and efficiency, from `ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS` and `ParseISP.HYDRO2026_CASCADE_ONLY_EFFICIENCY_MW_PER_M3S`.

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

AEMO's `MaxEnergyYear_RefYear5000_Flat.csv` gives an annual energy limit for 41 hydro units, each in a column with the same name as `Generator.alias`.
When a unit also has an inflow trace, ParseISP uses only the trace.
[Hydro storage, energy limits, and cascades](hydro-storage-and-cascades.md) compares these limits with the storages and describes the stations limited only by an annual energy limit.

The file also has seasonal columns for the four Trevallyn units, and AEMO does not say how they relate to the annual columns.
ParseISP uses none of the Trevallyn columns, because these units have an inflow trace.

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

AEMO publishes the hydro traces of the 2026 ISP only as `RefYear5000`, which gives each financial year the inflow of one hydrological year.
With a historical reference year, the inflow of one of these hydrological years repeats in every financial year ([Weather and seasons](../../../editions/isp2026-preprocessing.md#Weather-and-seasons)).
[Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) shows the hydrological year of each financial year, including the dry year.
[Hydro inflow by financial year](../analyses/hydro-inflow-by-financial-year.md) compares the inflow of each financial year in these traces.

## Hydro Scheme Inflows worksheet

The inputs workbook's [Hydro Scheme Inflows](sources/inputs_and_assumptions/hydro-scheme-inflows.md) worksheet has one table for each hydro scheme, in GL or GWh.
The ParseISP schedules use the hydro traces and not this worksheet.
`ParseISP.read_isp2026_hydro_scheme_inflows` reads the eight tables for a comparison with the traces, as in [Hydro inflow by financial year](../analyses/hydro-inflow-by-financial-year.md#Checks-against-AEMO's-tables).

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

The 2026 inputs workbook gives only `Hydro` for every conventional hydro station.
ParseISP therefore takes the category (reservoir, run-of-river, or pumped storage) for `Generator.tech` and the turbine type for `Generator.type` from its 2024 ISP station table, `ParseISP.PROPERTIES_BY_STATION`.
Two station names have another spelling in that table (`ParseISP.ISP24_STATION_BY_ISP26_HYDRO_STATION`):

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


Meadowbank's turbine was replaced with an Andritz Kaplan unit in 2015 ([Meadowbank Power Station](https://en.wikipedia.org/wiki/Meadowbank_Power_Station)), so ParseISP changes its turbine type (`ParseISP.HYDRO2026_TURBINE_OVERRIDES`):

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

The inputs workbook lists Tumut 3 as `Hydro`, although the station can also pump.
ParseISP builds it as one pumped-hydro row in `ESS` and not as six generators.
AEMO's Core storage outlook does not include Tumut 3, so its values come from the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet, where its name is `Lower Tumut`:

- **Power:** the installed capacity of `Lower Tumut`.
- **Charging power:** the pump capacity in footnote 2, cell `B33`.
- **Energy:** the 60,000 MWh of Tumut 3 in ParseISP's 2024 ISP storage table, because the worksheet gives no storage duration for `Lower Tumut`.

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


`_PUMPED_HYDRO_STORED_ENERGY_PERCENT` is a ParseISP choice, because the workbook's pumped-hydro tables give no minimum storage level.
Every pumped-hydro row of `ESS` starts with this share of `emax` (`eini`) and cannot go below it (`emin`).

The first table below gives the stations that have another name in the Storage properties worksheet (`_ISP26_PHES_PROPERTY_STATIONS`).
The second gives `ESS.type`, which comes from ParseISP's 2024 ISP storage table (`_ISP26_PHES_2024_TYPE_KEYS` and `ParseISP.PARAMETERS_BY_PUMPED_STORAGE`).
Named pumped hydro that is not in the second table is `DEEP`.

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
