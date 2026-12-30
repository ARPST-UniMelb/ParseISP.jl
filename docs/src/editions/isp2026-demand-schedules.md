# 2026 ISP: ParseISP demand schedules

ParseISP converts AEMO's 2026 ISP demand traces into half-hourly schedules for each subregion.
Some models calculate PV generation, coordinated EV charging, or interconnector losses instead of using AEMO's values, so ParseISP writes each of these separately from the rest of the demand.
[AEMO demand components](../generated/isp2026/reference/demand-components.md) defines the components of the traces and lists the loads that are in no trace, such as hydrogen electrolysers.

## Which output contains each component

| [Demand component](../generated/isp2026/reference/demand-components.md#Demand-components) | ParseISP output |
| --- | --- |
| Rooftop PV and small non-scheduled PV | `RTPV_<subregion>` rows of `Generator_pmax_sched.csv`, as one sum |
| Coordinated EV charging (`EVVPP`) | `EVVPP_load_poe<poe>_sched.csv` |
| Interconnector losses (`ICL`) | `Demand_icl_poe<poe>_sched.csv` |
| Other EV charging, passive customer batteries, vehicle-to-home, business electrification, residential electrification, and the remainder | `Demand_load_poe<poe>_sched.csv`, as one sum |

`Demand_load_modelling_poe<poe>_sched.csv` is AEMO's `OPSO_MODELLING_PVLITE`, which contains `Demand_load` and `EVVPP`.

### Changing one component

`Demand_load` is one value per subregion and half-hour, so ParseISP's outputs do not give its six components separately.
To study a change in one of them, such as heating in a cold snap, calculate the change from AEMO's regional traces and add it to `Demand_load`:

- **Components with a trace** are `EV`, `ESS`, `RES_VTOH`, `ELECTRIFICATION_BUS`, and `ELECTRIFICATION_RES`. For example, `ELECTRIFICATION_RES` includes the heating load of households that change from gas to electricity.
- **The remainder** has no trace. Calculate it as `OPSO_PVLITE` minus those five traces and `ICL`.

The remainder contains all other heating and cooling, and AEMO publishes no split of it ([Growth, heating, and cooling](../generated/isp2026/reference/demand-components.md#Growth,-heating,-and-cooling)).
It already includes the weather of the reference year, [AEMO's projected warming](../generated/isp2026/reference/demand-components.md#Calendar-and-growth-of-the-traces), and the [scaling to the demand targets](../generated/isp2026/reference/demand-components.md#Peaks-across-reference-years), so do not add these effects again.
AEMO publishes the traces of these components for the five regions only, so dividing a change between subregions is a modelling assumption.

!!! warning "Do not add a component twice"
    - Do not add `EV`, `ESS`, `RES_VTOH`, or an electrification trace to `Demand_load` or `Demand_load_modelling`, because both already contain it.
    - Do not add an `EVVPP` schedule to `Demand_load_modelling`.
    - The `ESS` demand trace is not an operating limit of a storage asset; those are the `ESS_*_sched` files.

### Other demand-side outputs

| Data | ParseISP output | Already in `Demand_load_modelling`? |
| --- | --- | --- |
| [Data-centre energy](output-data-model.md#Annual-data-centre-energy) | `DataCentre_energy_sched.csv`, TWh per financial year for each region | Yes; for reporting only |
| [EV charging available for reduction](isp2026-der.md#EV-charging-available-for-reduction) | `DEM_<subregion>_EV` rows of `DER.csv`, in MW rounded to 3 decimals: AEMO's half-hourly regional `EV` × the subregion's EV energy share | Yes |
| [Demand-side participation](isp2026-der.md) | `DEM_<node>_DSP_BAND1` to `DEM_<node>_DSP_BAND3` and `DEM_<node>_DSP_BANDRR` rows of `DER.csv`, on the reference-node bus | No |
| [Coordinated CER storage](#Customer-batteries-and-EVs-in-ParseISP-outputs) | `VPP_CER_<subregion>` rows of `ESS.csv` | No |
| [Arc furnaces](output-data-model.md#Electrolysers-and-arc-furnaces) | `Demand_furnace_sched.csv`, MW per financial year on the `id_dem` of each subregion with green steel | No |
| [Electrolyser baseload](output-data-model.md#Electrolysers-and-arc-furnaces) | `Electrolyser_load_sched.csv`, fixed MW per financial year for each REZ, on the REZ's bus | No |
| [Flexible electrolysers](output-data-model.md#Electrolysers-and-arc-furnaces) | `Electrolyser_lmax_sched.csv` for each electrolyser, and monthly `Electrolyser_energy_sched.csv` for each hydrogen demand | No |

[Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md#Electrolyser-baseload-by-REZ) gives the code that sums the electrolyser baseload per bus.

## Choosing demand schedules

`Demand_load_poe<poe>_sched.csv` contains neither coordinated EV charging (`EVVPP`) nor AEMO's interconnector-loss estimate (`ICL`).
A model adds each one back only when it keeps AEMO's value instead of optimising it.
A model that optimises `EVVPP` also reads `EVVPP_energy_sched.csv` and `EVVPP_lmax_sched.csv`.

| Model | Demand schedules | Regional sum of the schedules, in AEMO traces |
| --- | --- | --- |
| Optimises `EVVPP` and calculates interconnector losses from flows | `Demand_load_poe<poe>_sched.csv` | `OPSO_MODELLING_PVLITE - EVVPP` |
| Keeps AEMO's `EVVPP` and calculates interconnector losses from flows | `Demand_load_modelling_poe<poe>_sched.csv` | `OPSO_MODELLING_PVLITE` |
| Keeps AEMO's `EVVPP` and AEMO's `ICL` | `Demand_load_modelling_poe<poe>_sched.csv` + `Demand_icl_poe<poe>_sched.csv` | `OPSO_PVLITE + EVVPP` |
| Optimises `EVVPP` and keeps AEMO's `ICL` | `Demand_load_poe<poe>_sched.csv` + `Demand_icl_poe<poe>_sched.csv` | `OPSO_PVLITE` |

AEMO uses the second setup: each PLEXOS node reads its subregion's `OPSO_MODELLING_PVLITE`, and the model calculates [interconnector losses](../generated/isp2026/reference/demand-components.md#Interconnector-losses) from flows.
POE90 supports only this setup because AEMO publishes no POE90 `EVVPP` or `ICL` traces.
Treat `DER_pred_sched.csv` as demand reductions, not additional load (see [2026 ISP: Demand reductions in `DER`](isp2026-der.md)).
The arc-furnace and electrolyser baseload schedules are fixed loads that no demand schedule includes; [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md) adds them to `Demand_load_poe50_sched.csv` in every half-hour.

## How ParseISP calculates each schedule

ParseISP reads subregional `OPSO_MODELLING_PVLITE`, `PV_TOT` by PV area, and regional `EVVPP` and `ICL`.
It reads the traces of the historical reference years from AEMO's demand trace archives.
For `reftrace = [5000]`, it combines those reference years in AEMO's sequence ([Creating RefYear5000](isp2026-preprocessing.md#Creating-RefYear5000)). The regional `EVVPP` and `ICL` use the same sequence as subregional demand, and rooftop PV has its own.

For subregion ``s`` in region ``r``, ParseISP calculates these half-hourly values before [negative-demand reallocation](#Negative-subregional-demand):

```math
\begin{aligned}
\mathrm{Demand\_load\_modelling}_s &= \mathrm{OPSO\_MODELLING\_PVLITE}_s \\
\mathrm{EVVPP\_load}_s &= \alpha_s \, \mathrm{EVVPP}_r \\
\mathrm{Demand\_load}_s &= \mathrm{Demand\_load\_modelling}_s - \mathrm{EVVPP\_load}_s \\
\mathrm{Demand\_icl}_s &= \begin{cases} \mathrm{ICL}_r & \text{if } s \text{ contains the reference node of } r \\ 0 & \text{otherwise} \end{cases} \\
\mathrm{RTPV}_s &= \sum_{a \in s} \mathrm{PV\_TOT}_a
\end{aligned}
```

``\alpha_s`` is the subregion's share of the region's EV energy, and the shares sum to 1 over the region.
For a model that optimises the charging, ParseISP also writes `EVVPP_energy_sched.csv` and `EVVPP_lmax_sched.csv`, described in [Coordinated EV charging (`EVVPP`) outputs](#Coordinated-EV-charging-(EVVPP)-outputs).
``\mathrm{RTPV}_s`` is the `RTPV_<subregion>` row of `Generator_pmax_sched.csv`, the sum of the subregion's PV area traces ``a`` rounded to 4 decimals.
Subregions without the reference node have no `Demand_icl` row, so their `ICL` is 0.
Summing over the subregions of ``r`` and applying the equations of the [AEMO totals](../generated/isp2026/reference/demand-components.md#Demand-totals) gives:

```math
\begin{aligned}
\sum_{s \in r} \left( \mathrm{Demand\_load}_s + \mathrm{Demand\_icl}_s \right) &= \mathrm{OPSO\_PVLITE}_r \\
\sum_{s \in r} \left( \mathrm{Demand\_load\_modelling}_s + \mathrm{Demand\_icl}_s \right) &= \mathrm{OPSO\_PVLITE}_r + \mathrm{EVVPP}_r
\end{aligned}
```

The three demand schedules cover these POEs:

| Schedule | Source basis before negative-demand reallocation | POE |
| --- | --- | --- |
| `Demand_load_poe<poe>_sched.csv` | `OPSO_MODELLING_PVLITE - EVVPP` for each subregion, with `EVVPP` allocated from the regional trace with ``\alpha_s`` | 10 and 50 |
| `Demand_load_modelling_poe<poe>_sched.csv` | AEMO's subregional `OPSO_MODELLING_PVLITE` | 10, 50, and 90 |
| `Demand_icl_poe<poe>_sched.csv` | AEMO's regional `ICL`, on the demand row of each region's reference-node subregion only | 10 and 50 |

The regional archives have no POE90 files, so POE90 has no `EVVPP` or `ICL`.
A POE90 build writes `Demand_load_modelling_poe90_sched.csv` only and warns that `EVVPP` is not supported for POE90.

The schedules share the keys `id_dem`, `scenario`, and `date`.
They do not have rooftop PV subtracted, so their peaks change with the reference year in `reftrace` ([Peaks across reference years](../generated/isp2026/reference/demand-components.md#Peaks-across-reference-years)).

Summed over each region, `Demand_load_modelling_poe<poe>_sched.csv` equals `Demand_load_poe<poe>_sched.csv` plus `EVVPP_load_poe<poe>_sched.csv`, including after negative-demand reallocation.

### Negative subregional demand

See [South Australian negative demand](../generated/isp2026/analyses/negative-demand-reallocation.md) for the `reallocate_negative_demand` method and options, and the CSA, NSA, and SESA before-and-after plot.

### Regional reference nodes

AEMO publishes no subregional split of `ICL`.
AEMO defines inter-regional losses on a notional interconnector between regional reference nodes ([2025 ISP Methodology, p. 28](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=28)), so ParseISP places each region's whole `ICL` on the subregion that contains the region's reference node.
`Bus.ref` is `true` on that bus, read from the inputs workbook `Network representation` table `Regional Reference Nodes`:

| Region | Subregion with `ref = true` | Regional reference node |
| --- | --- | --- |
| QLD | SQ | South Pine 275 kV |
| NSW | SNW | Sydney West 330 kV |
| VIC | MEL | Thomastown 66 kV |
| SA | CSA | Torrens Island 66 kV |
| TAS | TAS | George Town 220 kV |

`Demand.icl` is `true` on the demand row of that bus, and `Demand_icl_poe<poe>_sched.csv` has values for these five rows only.
The same `ref` bus is where ParseISP places each region's DSP.

### AEMO traces from ParseISP outputs

The sums ``\sum_{s \in r}`` add the subregions of region ``r``.

| AEMO trace | Region | Subregion |
| --- | --- | --- |
| `OPSO_MODELLING_PVLITE` | ``\sum_{s \in r} \mathrm{Demand\_load\_modelling}_s`` | ``\mathrm{Demand\_load\_modelling}_s`` |
| `OPSO_MODELLING` | ``\sum_{s \in r} (\mathrm{Demand\_load\_modelling}_s - \mathrm{RTPV}_s)``, approximately | None, because AEMO's subregional traces do not match this equation ([2026 ISP: Known issues in AEMO inputs](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Demand)) |
| `OPSO_PVLITE` | ``\sum_{s \in r} (\mathrm{Demand\_load}_s + \mathrm{Demand\_icl}_s)`` | Not published |
| `OPSO` | ``\sum_{s \in r} (\mathrm{Demand\_load}_s + \mathrm{Demand\_icl}_s - \mathrm{RTPV}_s)``, approximately | Not published |
| `PV_TOT` | ``\sum_{s \in r} \mathrm{RTPV}_s``, approximately | ``\mathrm{RTPV}_s``, approximately |
| `EVVPP` | ``\sum_{s \in r} \mathrm{EVVPP\_load}_s`` | Not published |
| `ICL` | ``\sum_{s \in r} \mathrm{Demand\_icl}_s`` | Not published |

An equation marked approximately uses `RTPV`, which ParseISP sums from AEMO's PV area traces and not from the regional or subregional `PV_TOT` trace.
The subregion equations are valid before [negative-demand reallocation](#Negative-subregional-demand), which moves demand between the subregions of a region.
ParseISP adds PV areas such as `MEL_Area1` and `MEL_Area2` into one `RTPV_MEL` series.
`Generator_pmax_sched` gives available power, not dispatched generation.
[Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md) traces the `RTPV` rows back to `PV_TOT`, the Core outlook, and the inputs workbook.

The figure compares the sums (solid) with AEMO's traces (dashed) for Queensland, Step Change, POE50, reference year 2017, on 4 June 2035.
The difference between the two demand sums is `EVVPP`, which is never negative.
Adding `ICL` raises demand when `ICL` is positive and lowers it when `ICL` is negative.
[Demand schedules and AEMO's regional traces](../generated/isp2026/validation/generated-output-consistency.md#Demand-schedules-and-AEMO's-regional-traces) gives the largest difference in every region.

![ParseISP POE50 demand and rooftop PV schedules of Queensland compared with the AEMO regional traces](../generated/isp2026/validation/generated-output-consistency-fig-1.png)

## Customer batteries and EVs in ParseISP outputs

[How AEMO builds each component](../generated/isp2026/reference/demand-components.md#How-AEMO-builds-each-component) describes the AEMO traces in this table.

| AEMO data | Can a model control it? | ParseISP output |
| --- | --- | --- |
| `ESS`: passive customer batteries, which charge and discharge on their own | No | Included in both demand schedules |
| `RES_VTOH`: battery flow of vehicle-to-home EVs | No | Included in both demand schedules |
| `EV`: all EV charging on static profiles | No | Included in both demand schedules; `DEM_<subregion>_EV` rows in `DER_pred_sched.csv` give the [EV charging available for reduction](isp2026-der.md#EV-charging-available-for-reduction) |
| `EVVPP`: coordinated EV charging (TOU Dynamic), which never discharges | Yes; AEMO optimises its timing in supply modelling | Included in `Demand_load_modelling_poe<poe>_sched.csv` only; `EVVPP_<subregion>` rows in `EVVPP.csv`, with the [`EVVPP` schedules](#Coordinated-EV-charging-(EVVPP)-outputs) |
| Core outlook `Coordinated CER storage`: aggregated (VPP) batteries and V2G EVs that a retailer or aggregator dispatches | Yes; AEMO optimises it as storage, with the model batteries `<subregion> Battery - Coordinated CER Storages Area<n>` and `<subregion> V2G Area<n>` | `VPP_CER_<subregion>` rows in `ESS.csv`, with `ESS_pmax_sched.csv`, `ESS_lmax_sched.csv`, and `ESS_emax_sched.csv` |

`VPP_CER_<subregion>` contains both V2G and aggregated batteries, and no demand schedule includes them, so do not add the `EV V2G` sheet to it.

## Coordinated EV charging (`EVVPP`) outputs

> "Dynamic charging profiles are optimised within AEMO's supply modelling assessments, such as the ISP, reflecting the availability of electricity supply." ([2025 Inputs, Assumptions and Scenarios Report, p. 97](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=97))

The 2025 IASR EV workbook sheet `BEV_PHEV_Profile_kW (Weekday)` gives no static time-of-day profiles for Dynamic TOU or Vehicle to Grid charging.
Dynamic TOU charging favours low-demand periods during demand-trace development.
The workbook gives FY consumption and the TOU Dynamic charging share, but no charging profile, power limit, or daily energy for TOU Dynamic charging.
ParseISP provides AEMO's charging trace and the energy and power constraints for optimising it, for the 2026 ISP only:

| Output | Value | Use |
| --- | --- | --- |
| `EVVPP.csv` | One `EVVPP_<subregion>` row per bus | Identity table for the schedules below |
| `EVVPP_load_poe<poe>_sched.csv` | AEMO's half-hourly regional `EVVPP` × the subregion's EV energy share, POE10 and POE50 | Keep AEMO's charging pattern: add to `Demand_load_poe<poe>_sched.csv` |
| `EVVPP_energy_sched.csv` | FY energy: EV workbook BEV and PHEV consumption × TOU Dynamic charging share × the subregion's EV energy share, in MWh | Optimise the charging: the FY energy that must be served |
| `EVVPP_lmax_sched.csv` | The largest half-hourly value of `EVVPP_load_poe10_sched.csv` and `EVVPP_load_poe50_sched.csv` in the FY, dated at the first problem start in that FY | Optimise the charging: the charging power limit |

The subregional EV energy share is the subregion's share of its state's EV energy in the 2026 inputs workbook, the same share ParseISP uses for `DEM_<subregion>_EV` ([EV charging by subregion](../generated/isp2026/reference/ev-charging-by-subregion.md)).
`EVVPP_energy_sched.csv` does not depend on POE or reference year.
The FY sum of `EVVPP_load_poe<poe>_sched.csv` matches it across POE and differs by at most 0.17% across reference years.
AEMO publishes no charging limit for TOU Dynamic charging, so `EVVPP_lmax_sched.csv` is ParseISP's choice, not an AEMO input.
It uses the build's reference year and the larger of POE10 and POE50, so AEMO's own profile for either POE never exceeds it.
