# 2026 ISP: Demand schedules

ParseISP writes three 2026 ISP demand schedules, plus separate coordinated EV charging (`EVVPP`) outputs.
Their [POE coverage](#ParseISP-demand-schedules) and [combination](#Choosing-demand-schedules) depend on which loads and losses the model optimises.

## Demand trace files

The 2026 ISP model bundle has demand-related files only for the `RefYear_5000` token and `POE10`, in separate demand and rooftop-PV folders:

| Model family | Folder and filename pattern | Coverage |
| --- | --- | --- |
| Demand | `Traces/demand/*_OPSO_MODELLING_PVLITE.csv` | 15 files per scenario, one per ISP subregion; for example, `CNSW_RefYear_5000_ACCELERATED_TRANSITION_POE10_OPSO_MODELLING_PVLITE.csv` |
| Rooftop PV | `Traces/rooftop PV/*_PV_TOT.csv` | 19 files per scenario, by ISP subregion and area, such as `MEL_Area1` and `MEL_Area2` |

ParseISP reads every other reference year and POE from AEMO's separate demand trace archives, described below.

## Demand components

AEMO publishes 13 [demand components](#Demand-trace-components) for each of the five NEM regions.
The 15 subregions have only `OPSO_MODELLING`, `OPSO_MODELLING_PVLITE`, and `PV_TOT`.
`ESS`, `EVVPP`, `RES_VTOH`, and `ICL` are regional traces only.

The subregional product also publishes `PV_TOT` for each PV area within a subregion.
Every subregion has an `Area1` trace, and MEL, SNSW, SNW, and WNV also have an `Area2` trace, so there are 19 PV area traces.
ParseISP builds `RTPV` from [these area traces](../generated/isp2026/validation/reftrace5000-rooftop-year-by-year.md).

### Demand trace components

The table lists AEMO's 13 regional demand trace components and whether AEMO also publishes each one for subregions.
The [Electricity Demand Forecasting Methodology, p. 64](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) defines every component except `OPSO_MODELLING_PVLITE`.

| Component | Meaning | Regional trace | Subregional trace |
| --- | --- | --- | --- |
| `OPSO` | [Operational demand after embedded PV](../generated/isp2026/analyses/low-demand-and-synchronous-units.md#Minimum-demand-falls-below-zero) | Yes | No |
| `OPSO_PVLITE` | Operational demand before embedded PV | Yes | No |
| `OPSO_MODELLING` | `OPSO - ICL + EVVPP` | Yes | Yes |
| `OPSO_MODELLING_PVLITE` | [Modelling demand before embedded-PV reduction](../generated/isp2026/analyses/sa-demand-evening-peak.md) | Yes | Yes |
| `PV` | Rooftop PV only | Yes | No |
| `PV_TOT` | Rooftop PV plus PVNSG | Yes | Yes |
| `EV` | Aggregate EV charging | Yes | No |
| `ESS` | Customer-battery charge minus discharge | Yes | No |
| `VTOH` | Vehicle-to-home discharge in Step Change; filename token `RES_VTOH` | Yes | No |
| `EVVPP` | Coordinated EV charging (TOU Dynamic) | Yes | No |
| `ELECTRIFICATION_BUS` | Business electrification | Yes | No |
| `ELECTRIFICATION_RES` | Residential electrification | Yes | No |
| `ICL` | Estimated interconnector losses | Yes | No |

### AEMO trace identities

The [Electricity Demand Forecasting Methodology, p. 64](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) defines the first identity.
The second comes from AEMO's traces because the methodology does not list `OPSO_MODELLING_PVLITE`.
[How the demand schedules add up](../generated/isp2026/analyses/demand-schedule-sums.md) checks the half-hourly relationships for Queensland.
The third follows from the published `OPSO_PVLITE = OPSO + PV_TOT` and the first two identities.

```math
\begin{aligned}
&\mathrm{OPSO\_MODELLING} &= \mathrm{OPSO} - \mathrm{ICL} + \mathrm{EVVPP} \\
&\mathrm{OPSO\_MODELLING\_PVLITE} &= \mathrm{OPSO\_MODELLING} + \mathrm{PV\_TOT} \\
&&= \mathrm{OPSO} - \mathrm{ICL} + \mathrm{EVVPP} + \mathrm{PV\_TOT} \\
&\mathrm{OPSO\_PVLITE} &= \mathrm{OPSO\_MODELLING\_PVLITE} - \mathrm{EVVPP} + \mathrm{ICL} \\
&&= \mathrm{OPSO} - \mathrm{ICL} + \mathrm{EVVPP} + \mathrm{PV\_TOT} - \mathrm{EVVPP} + \mathrm{ICL} \\
&&= \mathrm{OPSO} + \mathrm{PV\_TOT}
\end{aligned}
```

`PV_TOT` is rooftop PV plus PVNSG.
`EVVPP` is coordinated EV charging (TOU Dynamic), which AEMO places in low-demand periods.

`ICL` is AEMO's estimate of the interconnector losses that are already inside `OPSO`.
Its values are mostly positive, so it adds to `OPSO`.
AEMO subtracts it from `OPSO` to form `OPSO_MODELLING`, because AEMO's model calculates interconnector losses from interconnector flows and allocates them to regions as additional demand ([2025 ISP Methodology, p. 28](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=28) and [p. 94](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=94)).
Subtracting `ICL` therefore lowers demand in most half-hours.
In the 2026 Step Change regional traces, `ICL` is negative in 4% of NSW half-hours (minimum −21.5 MW) and 17% of QLD half-hours (minimum −14.7 MW); its maximum is 265.7 MW in NSW.
`ICL` is identical for every reference year and POE.

### ParseISP demand schedules

For subregion ``s`` in region ``r``, ParseISP constructs these half-hourly values before [negative-demand reallocation](#Negative-subregional-demand):

```math
\begin{aligned}
\mathrm{Demand\_load\_modelling}_s &= \mathrm{OPSO\_MODELLING\_PVLITE}_s \\
\mathrm{EVVPP\_load}_s &= \alpha_s \, \mathrm{EVVPP}_r \\
\mathrm{Demand\_load}_s &= \mathrm{Demand\_load\_modelling}_s - \mathrm{EVVPP\_load}_s \\
\mathrm{Demand\_icl}_s &= \begin{cases} \mathrm{ICL}_r & \text{if } s \text{ holds the reference node of } r \\ 0 & \text{otherwise} \end{cases} \\
\mathrm{RTPV}_s &= \sum_{a \in s} \mathrm{PV\_TOT}_a
\end{aligned}
```

``\alpha_s`` is the subregion's share of the region's EV energy, and the shares sum to 1 over the region.
For a model that optimises the charging, ParseISP also writes `EVVPP_energy_sched.csv` and `EVVPP_lmax_sched.csv`, described in [Coordinated EV charging (`EVVPP`) outputs](#Coordinated-EV-charging-(EVVPP)-outputs).
``\mathrm{RTPV}_s`` is the `RTPV_<subregion>` row of `Generator_pmax_sched.csv`, the sum of the subregion's PV area traces ``a`` rounded to 4 decimals.
Subregions without the reference node have no `Demand_icl` row, which reads as 0.
Summing over the subregions of ``r`` and applying the AEMO identities gives:

```math
\begin{aligned}
\sum_{s \in r} \left( \mathrm{Demand\_load}_s + \mathrm{Demand\_icl}_s \right) &= \mathrm{OPSO\_PVLITE}_r \\
\sum_{s \in r} \left( \mathrm{Demand\_load\_modelling}_s + \mathrm{Demand\_icl}_s \right) &= \mathrm{OPSO\_PVLITE}_r + \mathrm{EVVPP}_r
\end{aligned}
```

The figure compares ParseISP's regional sums (solid) with AEMO's traces (dashed) for Queensland, Step Change, POE50, reference year 2017, on 4–10 June 2035.
The difference between the two demand sums is non-negative `EVVPP`; adding `ICL` raises demand when `ICL` is positive and lowers it when negative.
[How the demand schedules add up](../generated/isp2026/analyses/demand-schedule-sums.md) gives the code and each equation's largest difference over the year.

![Queensland POE50 ParseISP demand and rooftop PV schedules against the AEMO regional traces](../generated/isp2026/analyses/demand-schedule-sums-fig-1.png)

The three demand schedules cover these POEs:

| Schedule | Source basis before negative-demand reallocation | POE |
| --- | --- | --- |
| `Demand_load_poe<poe>_sched.csv` | `OPSO_MODELLING_PVLITE - EVVPP` for each subregion, with `EVVPP` allocated from the regional trace as described below | 10 and 50 |
| `Demand_load_modelling_poe<poe>_sched.csv` | AEMO's subregional `OPSO_MODELLING_PVLITE` | 10, 50, and 90 |
| `Demand_icl_poe<poe>_sched.csv` | AEMO's regional `ICL`, on the demand row of each region's reference-node subregion only | 10 and 50 |

The regional archives have no POE90 files, so POE90 has no `EVVPP` or `ICL`.
A POE90 build writes `Demand_load_modelling_poe90_sched.csv` only and warns that `EVVPP` is not supported for POE90.
For `reftrace = [5000]`, the regional `EVVPP` and `ICL` traces are composed with the same reference-year sequence as subregional demand (see [Creating RefYear5000](isp2026-preprocessing.md#Creating-RefYear5000)).

Summed over each region, `Demand_load_modelling_poe<poe>_sched.csv` equals `Demand_load_poe<poe>_sched.csv` plus `EVVPP_load_poe<poe>_sched.csv`, including after negative-demand reallocation.
It already contains `EVVPP` and excludes `ICL`, so adding the `EVVPP` schedules to it counts coordinated EV charging twice.

### Negative subregional demand

See [South Australian negative demand](../generated/isp2026/analyses/negative-demand-reallocation.md) for the `reallocate_negative_demand` method and options, and the CSA, NSA, and SESA before-and-after plot.

### Regional reference nodes

AEMO publishes no subregional split of `ICL`.
AEMO defines inter-regional losses on a notional interconnector between regional reference nodes ([2025 ISP Methodology, p. 28](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=28)), so ParseISP places each region's whole `ICL` on the subregion that holds the region's reference node.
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

### Demand trace components in ParseISP outputs

ParseISP reads subregional `OPSO_MODELLING_PVLITE`, `PV_TOT` by PV area, and regional `EVVPP` and `ICL`.
The other components are embedded in these traces or follow from their identities.
Sums ``\sum_{s \in r}`` run over the subregions of region ``r``.

| Component | ParseISP output | Rebuild from ParseISP outputs |
| --- | --- | --- |
| `OPSO` | Inside the demand schedules | ``\sum_{s \in r} (\mathrm{Demand\_load}_s + \mathrm{Demand\_icl}_s - \mathrm{RTPV}_s)``, approximately |
| `OPSO_PVLITE` | Inside the demand schedules | ``\sum_{s \in r} (\mathrm{Demand\_load}_s + \mathrm{Demand\_icl}_s)`` |
| `OPSO_MODELLING` | Inside the demand schedules | ``\sum_{s \in r} (\mathrm{Demand\_load\_modelling}_s - \mathrm{RTPV}_s)``, approximately, for the region |
| `OPSO_MODELLING_PVLITE` | `Demand_load_modelling_poe<poe>_sched.csv` | ``\sum_{s \in r} \mathrm{Demand\_load\_modelling}_s`` for the region |
| `PV` | Inside `RTPV` | Not separable |
| `PV_TOT` | `RTPV_<subregion>` rows of `Generator_pmax_sched.csv`, the sum of the subregion's PV areas rounded to 4 decimals | ``\mathrm{RTPV}_s`` |
| `EV` | Inside the demand schedules; ParseISP writes the [EV charging available for reduction](isp2026-der.md#EV-charging-available-for-reduction) to `DER_pred_sched.csv` | Not separable |
| `ESS` | Inside the demand schedules | Not separable |
| `VTOH` | Inside the demand schedules | Not separable |
| `EVVPP` | `EVVPP_load_poe<poe>_sched.csv`, with `EVVPP.csv`, `EVVPP_energy_sched.csv`, and `EVVPP_lmax_sched.csv` | ``\mathrm{EVVPP\_load}_s``; its regional sum equals the difference between the two regional demand sums |
| `ELECTRIFICATION_BUS` | Inside the demand schedules | Not separable |
| `ELECTRIFICATION_RES` | Inside the demand schedules | Not separable |
| `ICL` | `Demand_icl_poe<poe>_sched.csv` on the reference-node demand row (`Demand.icl = true`) | ``\mathrm{Demand\_icl}_s`` |

A rebuild marked approximately uses `RTPV`, which ParseISP sums from AEMO's PV area traces rather than the regional or subregional `PV_TOT` trace.
[How the demand schedules add up](../generated/isp2026/analyses/demand-schedule-sums.md) shows the difference for Queensland.
PV areas such as `MEL_Area1` and `MEL_Area2` are summed into one `RTPV_MEL` series; `Generator_pmax_sched` records available power, not dispatched generation.
[Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md) traces the `RTPV` rows back to `PV_TOT`, the Core outlook, and the inputs workbook.
EV availability uses workbook profiles, vehicle counts, charging shares, and subregional allocations; values are converted to MW and rounded to 3 decimals.
The `ESS` demand component is not an `ESS_*_sched` storage-asset operating limit.

## Choosing demand schedules

`Demand_load_poe<poe>_sched.csv` contains neither coordinated EV charging (`EVVPP`) nor AEMO's interconnector-loss estimate (`ICL`).
A model adds each one back only when it keeps AEMO's value instead of optimising it.
A model that optimises `EVVPP` also reads `EVVPP_energy_sched.csv` and `EVVPP_lmax_sched.csv`.

| Model | Demand schedules | Regional sum of the schedules in AEMO trace components |
| --- | --- | --- |
| Optimises `EVVPP` and calculates interconnector losses from flows | `Demand_load_poe<poe>_sched.csv` | `OPSO_MODELLING_PVLITE - EVVPP` |
| Keeps AEMO's `EVVPP` and calculates interconnector losses from flows | `Demand_load_modelling_poe<poe>_sched.csv` | `OPSO_MODELLING_PVLITE` |
| Keeps AEMO's `EVVPP` and AEMO's `ICL` | `Demand_load_modelling_poe<poe>_sched.csv` + `Demand_icl_poe<poe>_sched.csv` | `OPSO_PVLITE + EVVPP` |
| Optimises `EVVPP` and keeps AEMO's `ICL` | `Demand_load_poe<poe>_sched.csv` + `Demand_icl_poe<poe>_sched.csv` | `OPSO_PVLITE` |

AEMO uses the second setup: each PLEXOS node reads its subregion's `OPSO_MODELLING_PVLITE`, and the model calculates interconnector losses from flows (see [AEMO trace identities](#AEMO-trace-identities)).
POE90 supports only this setup because AEMO publishes no POE90 `EVVPP` or `ICL` traces.
Treat `DER_pred_sched.csv` as demand reductions, not additional load (see [2026 ISP: Demand reductions in `DER`](isp2026-der.md)).
The arc-furnace and electrolyser baseload schedules are fixed loads outside every demand schedule; [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md) adds them to `Demand_load_poe50_sched.csv` half-hour by half-hour.

## Other loads and flexibility

`OPSO_MODELLING_PVLITE`, the source of `Demand_load_modelling_poe<poe>_sched.csv`, contains the loads and effects marked below.

| Load or effect | Inside `OPSO_MODELLING_PVLITE`? | AEMO treatment | Source |
| --- | --- | --- | --- |
| Large industrial loads | Yes | Modelled separately from other demand in AEMO's half-hourly model, so the trace captures industrial load growth | [Electricity Demand Forecasting Methodology, p. 62](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) |
| Queensland CSG/LNG industry electricity use | Yes | Electricity drawn from the NEM by coal-seam-gas fields is part of business demand; this is distinct from gas fuel consumption | [2025 IASR, p. 108](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=108) |
| Residential and business electrification | Yes | Added to `OPSO` in the last step of trace development; business electrification is spread evenly over the year and residential electrification follows gas use | [Electricity Demand Forecasting Methodology, p. 63](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| Uncoordinated EV charging (`EV`) | Yes | Added with the other CER components to produce the final `OPSO` trace | [Electricity Demand Forecasting Methodology, pp. 62–63](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) |
| Vehicle-to-home (`VTOH`) | Discharge only | Discharge is included like `ESS`; charging is excluded and optimised in AEMO's dispatch models | [Electricity Demand Forecasting Methodology, p. 63](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) |
| Transmission and distribution losses other than `ICL` | Yes | Operational demand includes distribution and transmission losses, and `OPSO_MODELLING` subtracts only `ICL` | [Electricity Demand Forecasting Methodology, pp. 14 and 64](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=14) |
| Non-aggregated customer batteries (`ESS`) | Yes | "Not optimised but instead incorporated into the traces"; removing `ESS` from `OPSO` means subtracting it | [2025 ISP Methodology, p. 35](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35); [Electricity Demand Forecasting Methodology, p. 64](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) |
| Aggregated customer batteries (VPPs) | No | Modelled as VPPs, similar to large-scale battery storage | [2025 ISP Methodology, p. 35](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35) |
| EVs discharging to the grid (V2G) | No | Modelled as controllable battery storage, similar to VPPs | [2025 ISP Methodology, p. 35](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35) |
| Coordinated EV charging (`EVVPP`, TOU Dynamic) | Yes | Not in `OPSO`; added through `OPSO_MODELLING = OPSO - ICL + EVVPP`; dynamic charging profiles are optimised within AEMO's supply modelling | [Electricity Demand Forecasting Methodology, p. 64](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64); [2025 IASR, p. 97](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=97) |
| Interconnector losses (`ICL`) | No | Subtracted through `OPSO_MODELLING = OPSO - ICL + EVVPP`; AEMO's model calculates interconnector losses from flows and allocates them to regions as additional demand. AEMO defines inter-regional losses between regional reference nodes, so `Demand_icl_poe<poe>_sched.csv` holds `ICL` on each region's `ref` bus | [Electricity Demand Forecasting Methodology, p. 64](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64); [2025 ISP Methodology, pp. 28 and 94](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=28) |
| Other non-scheduled generation (ONSG) | Netted out | Forecast ONSG output offsets the forecast consumption; peaking-only ONSG is in the DSP forecast | [2025 IASR, pp. 57–58](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57) |
| Demand-side participation (DSP) | No | Event-driven response that operational demand forecasts do not capture | [2025 IASR, p. 117](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117) |
| Hydrogen electrolysers | No | Modelled as additional flexible demand that must meet energy consumption targets | [2025 ISP Methodology, p. 14](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=14) |
| Additional hydrogen conversion and green-commodity plant | No | Modelled with the hydrogen loads, including additional inflexible plant demand; this does not exclude existing industrial loads from the base trace | [2025 ISP Methodology, pp. 59–60](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=59) |
| Generator auxiliary load | No | Demand profiles are on a sent-out basis, and auxiliary loads are subtracted from gross generation | [2025 ISP Methodology, p. 40](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40) |

Adding a load that is inside the trace counts it twice, and a load outside the trace needs its own model.
ParseISP writes the electrolyser and arc-furnace loads outside the demand schedules, in the `Electrolyser` schedules and `Demand_furnace_sched`, described in [Electrolysers and arc furnaces](output-data-model.md#Electrolysers-and-arc-furnaces).
[Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md#Electrolyser-baseload-by-REZ) gives the code that sums the electrolyser baseload per bus.

Other non-scheduled generation (ONSG) is generation under 30 MW that is not PV ([2025 IASR, p. 57](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)).
AEMO estimates its output from installed capacity and historical capacity factors, then subtracts it from forecast consumption ([2025 IASR, p. 58](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=58)).
Peaking-only ONSG belongs to AEMO's DSP forecast ([2025 IASR, p. 57](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=57)); ParseISP writes DSP to [`DER_pred_sched.csv`](isp2026-der.md).
Adding ONSG as generators would count its output twice.
[Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md#Other-non-scheduled-generation-(ONSG)) explains why the 2026 ISP outputs have no ONSG generators.

## Customer batteries and EVs in ParseISP outputs

`ESS` and `RES_VTOH` remain in both demand schedules.
`EVVPP` remains only in `Demand_load_modelling_poe<poe>_sched.csv` and has separate charging outputs.
ParseISP represents V2G as storage outside the demand traces.

| AEMO name | What it is | Controllable? | In AEMO data | In ParseISP output |
| --- | --- | --- | --- | --- |
| `ESS` | Passive, non-aggregated customer batteries, charging and discharging on their own | No | Netted off operational demand (`OPSO`) | Inside both demand schedules |
| `RES_VTOH` | Vehicle-to-home discharge | No | Already accounted for in the demand traces (`OPSO`) | Inside both demand schedules |
| `EVVPP` | Coordinated, charging-only EV charging (TOU Dynamic) | Yes; AEMO optimises its timing in supply modelling | Added through `OPSO_MODELLING = OPSO - ICL + EVVPP` | `EVVPP_<subregion>` rows in `EVVPP.csv`, with `EVVPP_load_poe<poe>_sched.csv`, `EVVPP_energy_sched.csv`, and `EVVPP_lmax_sched.csv`; inside `Demand_load_modelling_poe<poe>_sched.csv` only |
| `EV` | All other EV charging on static profiles | No | Inside `OPSO` | Inside both demand schedules; `DEM_<subregion>_EV` rows in `DER_pred_sched.csv` give the [EV charging available for reduction](isp2026-der.md#EV-charging-available-for-reduction) |
| Coordinated CER storage: aggregated (VPP) batteries plus V2G EVs | Batteries and vehicles dispatched by a retailer or aggregator | Yes; optimised as storage | Not in the demand traces; Core outlook `Coordinated CER storage`, model batteries `<subregion> Battery - Coordinated CER Storages Area<n>` and `<subregion> V2G Area<n>` | `VPP_CER_<subregion>` rows in `ESS.csv`, with `ESS_pmax_sched.csv`, `ESS_lmax_sched.csv`, and `ESS_emax_sched.csv` |

The 2026 inputs workbook sheet `Embedded energy storages` states that non-aggregated batteries are netted off operational demand, while the aggregated share is modelled like a virtual power plant.
The [2025 ISP Methodology, p. 35](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=35) says non-aggregated storage is "not optimised but instead incorporated into the traces", and that V2G is modelled as controllable battery storage.
The [2023 ISP Methodology, p. 35](../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=35) says EV charging from the grid and vehicle-to-home discharge are already accounted for in the demand traces.
The [2025 Inputs, Assumptions and Scenarios Report, p. 97](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=97) says dynamic charging profiles are optimised within AEMO's supply modelling.
Adding `ESS` or `RES_VTOH` to either demand schedule counts them twice; adding `EVVPP` to `Demand_load_modelling_poe<poe>_sched.csv` does the same.
`VPP_CER_<subregion>` represents V2G and aggregated batteries outside the demand trace.

## Coordinated EV charging (`EVVPP`) outputs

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

The subregional EV energy share is the subregion's share of its state's EV energy in the 2026 inputs workbook, the same share ParseISP uses for `DEM_<subregion>_EV`.
`EVVPP_energy_sched.csv` does not depend on POE or reference year.
The FY sum of `EVVPP_load_poe<poe>_sched.csv` matches it across POE and differs by at most 0.17% across reference years.
AEMO publishes no charging limit for TOU Dynamic charging, so `EVVPP_lmax_sched.csv` is ParseISP's choice, not an AEMO input.
It uses the build's reference year and the larger of POE10 and POE50, so AEMO's own profile for either POE never exceeds it.
