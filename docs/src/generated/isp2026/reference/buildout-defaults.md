```@meta
EditURL = "../../../../literate/isp2026/reference/buildout_defaults.jl"
```

# 2026 ISP: Build-out defaults

The `Capacity` and `Storage Capacity` worksheets of the Core outlook give the total MW of each technology in each subregion and financial year, including existing units.
This page explains how ParseISP turns the new capacity of the optimal development path into generators, batteries, and pumped hydro, and how it dates the network upgrades.
The [preprocessing workflow](../../../editions/isp2026-preprocessing.md#New-entrants) shows where these steps are in the whole build.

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

New thermal capacity is the Core `Capacity` outlook minus the units that the inputs workbook names ([Summary Mapping](sources/inputs_and_assumptions/summary-mapping.md)), for each scenario, subregion, technology, and financial year.
The first table below gives the cell ranges for the outlook and the unit sizes ([Maximum capacity](sources/inputs_and_assumptions/maximum-capacity.md)), and the second lists the candidate technology that ParseISP builds as whole units for each Core technology.
The inputs workbook gives no unit for new coal, and the development path builds no new coal in any scenario, so the two coal rows add no generators.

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


AEMO rounds new fossil-fuelled capacity to whole units between its two capacity outlook models, the single-stage model (SSLT) and the detailed model (DLT):

> "These continuous MW builds are then converted into discrete builds of standard turbine size for use in subsequent models through a simple rounding process. If at least 50% of the notional generator size is built in the SSLT, then it is considered committed in the DLT." ([2025 ISP Methodology, p. 51](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=51))

The new capacity in the published Core outlook is still not always a whole number of units, so ParseISP rounds it in the same way, and half a unit or more becomes a whole unit.
In each financial year, it rounds only the MW that the units already built do not cover.
`Flexible gas` has two unit sizes, so ParseISP first builds as many large OCGT units as fit, and then rounds the rest to small units.
In MEL in Step Change, for example, the Core outlook has 1,000.11 MW of new flexible gas in FY2034–35, and ParseISP builds three large units (265 MW each) and six small units (33.7 MW each), 997.2 MW in total.
`Generator_n_sched` gives the number of units from 1 July of each financial year.

## Utility storage

New storage is the Core `Storage Capacity` and `Storage Energy` minus the named utility storage, for each scenario, subregion, storage depth, and financial year.
AEMO's sources disagree on the energy of Kidston and Wivenhoe, the first year of Waratah Super Battery, and the storage depth of six other assets, and ParseISP uses the values of the Core outlook for this calculation ([Known issues in AEMO inputs](known-issues-in-aemo-inputs.md#Storage)).
ParseISP divides the new MW and MWh between the durations that AEMO's PLEXOS model can build there, so that both totals match the Core outlook.
In CSA in Step Change, for example, the new medium storage at the start of 2045 is 1,071 MW and 6,542 MWh.
AEMO's model can build 4-hour and 8-hour batteries there, and only 506.4 MW of 4-hour batteries and 564.6 MW of 8-hour batteries match both totals.

Battery options take their properties from the `Battery storage (Nhrs storage)` rows of the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet, and pumped-hydro options take theirs from the table of new-entrant pumped hydro in the same worksheet.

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


The table lists the storage options that AEMO's PLEXOS model of each scenario can build.
`available_from` is the date from which the model can build an option (`Max Units Built` above zero).
The options without a date have no `Max Units Built` in any of the three models, and ParseISP treats them as available in every year.
`depth` is AEMO's storage class: shallow is less than four hours, medium is four to 12 hours, and deep is more than 12 hours ([2026 Integrated System Plan, p. 84](../../../../../data/ISP26/pisp-reports/2026-integrated-system-plan.pdf#page=84)).

When a scenario has several options with the same duration in a subregion, the subregional tables of the Core outlook do not say which one is built, so `ESS` combines them in one row.
`STORAGE_BESS_8H_CNSW`, for example, is the 8-hour battery storage of `CNSW Battery - 8h`, `N3 Battery - 8h`, and `N9a Battery - 8h`.
The row can therefore differ between scenarios: the new 8-hour batteries in CQ are in `CQ Battery - 8h` in Slower Growth, which has only this option, and in `STORAGE_BESS_8H_CQ` in the other two scenarios.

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


`ESS_emax_sched` gives the average energy of a new battery over its technical life, which is less than its power × duration ([Named BESS and generic new-entrant storage](../../../concepts.md#Named-BESS-and-generic-new-entrant-storage)).

## Network augmentations

The `Timings` table of the Core outlook gives the financial year in which the development path builds each option (`StartFYE`, the year in which the financial year ends).
ParseISP uses it for the options in [Flow path augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) that have a row in `Line`.
An option that does not raise a transfer limit, such as `CNSW-SNW Option 2d`, has no row.
The day comes from AEMO's PLEXOS model of the scenario: when the `Max Flow` or `Min Flow` of the corridor changes on a later day in that financial year, the option is built on that day, and otherwise on 1 July.
`CQ-NQ Option 4` in Accelerated Transition, for example, has `StartFYE` 2036, and the model raises the limits of the corridor on 1 December 2035, so `Line_fwcap_sched` and `Line_rvcap_sched` include the option from that day.

Project Marinus Stage 1 and the New England REZ Network Infrastructure Project are among the options, but AEMO lists them as committed or anticipated projects ([Network capability](sources/inputs_and_assumptions/network-capability.md)).
ParseISP builds them on their service date in every scenario, and their `investment` is `false`.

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


The table shows the range in the Slower Growth workbook, and the workbook of each other scenario has its own `Timings` table.

## Other new capacity

New solar and wind capacity, rooftop PV, and coordinated customer storage also follow the Core outlook, as the [preprocessing workflow](../../../editions/isp2026-preprocessing.md#New-entrants) explains.
[Rooftop PV in the Generator tables](../tutorials/rooftop-pv-generators.md) traces the rooftop PV rows to the Core outlook.
Field meanings and units are defined in the [output tables](output-tables.md).
