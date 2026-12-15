```@meta
EditURL = "../../../../literate/isp2026/reference/buildout_defaults.jl"
```

# 2026 ISP: Build-out defaults

ParseISP reconstructs new thermal generators, utility storage, and network augmentations from each scenario's optimal development path in the Core outlook.
The [preprocessing workflow](../../../editions/isp2026-preprocessing.md#New-entrants) places these steps in the whole build.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames

function source_rows(ids)
    return DataFrame([
        (
            source = String(id),
            workbook = spec.workbook,
            worksheet = spec.worksheet,
            range = something(spec.cell_range, ""),
        ) for id in ids for spec in (ParseISP.source_spec(id, 2026),)
    ])
end
````

```@raw html
</details>
```

## Development path

The Core workbooks label the optimal development path `CDP4 (ODP)`.

## Thermal generators

For each scenario, subregion, Core technology, and financial year, `ParseISP.build_isp2026_thermal_odp_residual_table` subtracts the capacity of the named and fixed units in the inputs workbook's [Summary Mapping](sources/inputs_and_assumptions/summary-mapping.md) from the Core `Capacity` outlook.
The remaining capacity is built as new-entrant units of the candidate technology below, using the candidate's unit size from the [Maximum capacity](sources/inputs_and_assumptions/maximum-capacity.md) worksheet.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
source_rows((:core_capacity_outlook, :new_entrant_maximum_capacity))
````

```@raw html
</details>
```

| source | workbook | worksheet | range |
|:--|:--|:--|:--|
| core_capacity_outlook | Core scenarios/2026 ISP - {scenario} - Core.xlsx | Capacity | A3:AC7737 |
| new_entrant_maximum_capacity | 2026-isp-inputs-and-assumptions-workbook.xlsm | Maximum capacity | L10:O31 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
thermal_candidates = DataFrame([
    (
        core_technology = technology,
        candidate = candidate === missing ? "`OCGT (large GT)` and `OCGT (small GT)`" :
                    "`$(candidate.technology)`",
        fuel = candidate === missing ? "Gas" : candidate.fuel,
    ) for technology in sort(collect(ParseISP._ISP26_CORE_THERMAL_TECHNOLOGIES)) for
    candidate in (ParseISP._isp2026_core_thermal_candidate(technology),)
])
thermal_candidates
````

```@raw html
</details>
```

| core_technology | candidate | fuel |
|:--|:--|:--|
| Black coal | `Black coal` | Coal |
| Brown coal | `Brown coal` | Coal |
| Flexible gas | `OCGT (large GT)` and `OCGT (small GT)` | Gas |
| Flexible gas with CCS | `CCGT with CCS` | Gas |
| Mid-merit gas | `CCGT` | Gas |
| Other renewable fuels | `Biomass` | Biomass |


`ParseISP.build_isp2026_thermal_odp_integerisation_table` converts the cumulative remaining capacity of each financial year into whole units.
A technology with one unit size rounds half up.
`Flexible gas` has two sizes, so integer division takes as many large OCGT units as fit, and the small-unit remainder rounds half up.
`ParseISP.build_isp2026_thermal_odp_generator_n_events` writes the resulting unit counts by financial year to `Generator_n_sched`.

## Utility storage

For each scenario, subregion, and storage depth, `ParseISP.build_isp2026_utility_storage_residuals` subtracts the named utility storage from the Core `Storage Capacity` and `Storage Energy` outlooks.
`ParseISP.build_isp2026_new_entrant_storage_reconstruction` then reconstructs each financial year's remaining power and energy from the new-entrant storage options allowed in that scenario and subregion.
Battery options take their properties from the `Battery storage (Nhrs storage)` rows of the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet, and pumped-hydro options take theirs from the same worksheet's new-entrant pumped hydro table.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
source_rows((
    :core_storage_capacity_outlook,
    :core_storage_energy_outlook,
    :battery_storage_properties,
    :new_entrant_pumped_hydro_storage_properties,
))
````

```@raw html
</details>
```

| source | workbook | worksheet | range |
|:--|:--|:--|:--|
| core_storage_capacity_outlook | Core scenarios/2026 ISP - {scenario} - Core.xlsx | Storage Capacity | A3:AB3432 |
| core_storage_energy_outlook | Core scenarios/2026 ISP - {scenario} - Core.xlsx | Storage Energy | A3:AB3420 |
| battery_storage_properties | 2026-isp-inputs-and-assumptions-workbook.xlsm | Storage properties | B4:J13 |
| new_entrant_pumped_hydro_storage_properties | 2026-isp-inputs-and-assumptions-workbook.xlsm | Storage properties | G23:J27 |


`ParseISP.ISP26_NEW_ENTRANT_STORAGE_OPTIONS` lists the allowed options.
Each entry copies one storage option that the released 2026 ISP PLEXOS model of a scenario enables, with the date from which its `Max Units Built` turns positive.
An option with no start date has no `Max Units Built` in any released model and is available throughout.
The Core outlook sets how much new storage exists, and these options only choose which archetypes can hold it.
`depth` is the class that `ParseISP.storage_depth` gives the option's duration.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
scenario_labels = Dict(s.id => s.label for s in ParseISP.ISP26_SCENARIOS)
storage_options = DataFrame([
    (
        option = option.asset_key,
        subregion = option.subregion,
        family = option.family,
        duration_hours = option.duration_hours,
        depth = string(ParseISP.storage_depth(option.duration_hours)),
        available_from = option.available_from === nothing ? "" :
                         string(option.available_from),
        scenarios = join([scenario_labels[id] for id in option.scenarios], ", "),
    ) for option in ParseISP.ISP26_NEW_ENTRANT_STORAGE_OPTIONS
])
storage_options
````

```@raw html
</details>
```

| option | subregion | family | duration_hours | depth | available_from | scenarios |
|:--|:--|:--|--:|:--|:--|:--|
| CNSW Battery - 2h | CNSW | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth |
| N3 Battery - 2h | CNSW | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| CNSW Battery - 8h | CNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| N3 Battery - 8h | CNSW | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| N9a Battery - 8h | CNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| CNSW Pumped Hydro - 24h | CNSW | PHES | 24.0 | deep | 2035-07-01 | Slower Growth, Step Change, Accelerated Transition |
| CQ Battery - 4h | CQ | BESS | 4.0 | medium | 2028-07-01 | Step Change |
| CQ Battery - 8h | CQ | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| Q4 Battery - 8h | CQ | BESS | 8.0 | medium | 2028-07-01 | Step Change, Accelerated Transition |
| Q5 Battery - 8h | CQ | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| CQ Pumped Hydro - 24h | CQ | PHES | 24.0 | deep | 2035-07-01 | Slower Growth, Step Change, Accelerated Transition |
| CSA Battery - 2h | CSA | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| CSA Battery - 4h | CSA | BESS | 4.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| CSA Battery - 8h | CSA | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| MN1 Battery - 8h | CSA | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| S4 Battery - 8h | CSA | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| GG Battery - 4h | GG | BESS | 4.0 | medium | 2028-07-01 | Step Change |
| GG Battery - 8h | GG | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| MEL Battery - 2h | MEL | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| MEL Battery - 4h | MEL | BESS | 4.0 | medium | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| N2 Battery - 2h | NNSW | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| N1 Battery - 8h | NNSW | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| N2 Battery - 8h | NNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| NNSW Battery - 8h | NNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| NNSW Pumped Hydro - 24h | NNSW | PHES | 24.0 | deep | 2035-07-01 | Slower Growth, Step Change, Accelerated Transition |
| NQ Battery - 8h | NQ | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| NQ2 Battery - 8h | NQ | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| NSA Battery - 4h | NSA | BESS | 4.0 | medium | 2028-07-01 | Slower Growth, Step Change |
| NSA Battery - 8h | NSA | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| NSA1 Battery - 8h | NSA | BESS | 8.0 | medium | 2028-07-01 | Step Change, Accelerated Transition |
| S8 Battery - 8h | NSA | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| SESA Battery - 8h | SESA | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| SEV Battery - 4h | SEV | BESS | 4.0 | medium | 2028-07-01 | Step Change |
| N5 Battery - 2h | SNSW | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| N4 Battery - 8h | SNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth |
| N5 Battery - 8h | SNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| SNSW Battery - 8h | SNSW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| SNW Battery - 2h | SNW | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| SNW Battery - 4h | SNW | BESS | 4.0 | medium | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| N9b Battery - 8h | SNW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| SNW Battery - 8h | SNW | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| SNW Pumped Hydro - 24h | SNW | PHES | 24.0 | deep |  | Slower Growth, Step Change, Accelerated Transition |
| SNW Pumped Hydro - 48h | SNW | PHES | 48.0 | deep |  | Slower Growth, Step Change, Accelerated Transition |
| SQ Battery - 4h | SQ | BESS | 4.0 | medium | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| SQ Battery - 8h | SQ | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| SQ1 Battery - 8h | SQ | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| SWQLD1 Battery - 8h | SQ | BESS | 8.0 | medium | 2028-07-01 | Step Change, Accelerated Transition |
| T3 Battery - 2h | TAS | BESS | 2.0 | shallow | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| TAS Battery - 4h | TAS | BESS | 4.0 | medium | 2027-07-01 | Slower Growth, Step Change, Accelerated Transition |
| T3 Battery - 8h | TAS | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| BOTN - Cethana - 20h | TAS | PHES | 20.0 | deep | 2035-07-01 | Slower Growth, Step Change, Accelerated Transition |
| TAS Pumped Hydro - 24h | TAS | PHES | 24.0 | deep | 2035-07-01 | Slower Growth, Step Change, Accelerated Transition |
| TAS Pumped Hydro - 48h | TAS | PHES | 48.0 | deep | 2035-07-01 | Accelerated Transition |
| V3 Battery - 2h | WNV | BESS | 2.0 | shallow |  | Slower Growth, Step Change, Accelerated Transition |
| V2 Battery - 8h | WNV | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| V3 Battery - 8h | WNV | BESS | 8.0 | medium |  | Slower Growth, Step Change, Accelerated Transition |
| V4 Battery - 8h | WNV | BESS | 8.0 | medium | 2028-07-01 | Accelerated Transition |
| WNV Battery - 8h | WNV | BESS | 8.0 | medium | 2028-07-01 | Slower Growth, Step Change, Accelerated Transition |
| WNV Pumped Hydro - 24h | WNV | PHES | 24.0 | deep | 2035-07-01 | Slower Growth, Step Change, Accelerated Transition |


New battery storage counts at its average capacity over its technical life, as [Domain concepts](../../../concepts.md#Named-BESS-and-generic-new-entrant-storage) explains.

## Network augmentations

`ParseISP.build_isp2026_line_buildout_events` reads each scenario's Core `Timings` table and keeps the development-path rows whose option name matches a modelled augmentation in the inputs workbook's [Flow path augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) worksheet.
Names are compared in upper case, with each run of punctuation and spaces replaced by an underscore.
Each matched augmentation line gets one build event per scenario in the financial year that AEMO's `StartFYE` names.
Core gives the financial year only, so the day comes from the scenario's PLEXOS model: the one step in that line's corridor `Max Flow` or `Min Flow` inside the financial year, or 1 July when the corridor has no other step that year.
Committed and anticipated options in the inputs workbook's project timing table, such as Project Marinus Stage 1, are built on their service date in every scenario instead, and are not investment candidates.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
source_rows((:core_timings_1, :flow_path_augmentation_options))
````

```@raw html
</details>
```

| source | workbook | worksheet | range |
|:--|:--|:--|:--|
| core_timings_1 | Core scenarios/2026 ISP - Slower Growth - Core.xlsx | Timings | A1:F716 |
| flow_path_augmentation_options | 2026-isp-inputs-and-assumptions-workbook.xlsm | Flow path augmentation options | B11:Q127 |


Each scenario has its own `Timings` table in its own Core workbook; the table shows the Slower Growth one.

## Other new capacity

New solar and wind capacity, rooftop PV, and coordinated consumer storage also follow the Core outlook, as the [preprocessing workflow](../../../editions/isp2026-preprocessing.md#New-entrants) explains.
[Rooftop PV in the Generator tables](../tutorials/rooftop-pv-generators.md) traces the rooftop PV rows to the Core outlook.
Field meanings and units are defined in the [output tables](output-tables.md).
