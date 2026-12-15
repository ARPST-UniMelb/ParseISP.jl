# 2026 ISP: Demand reductions in `DER`

`DER.csv` lists the demand reductions a model may dispatch.
Each row is attached to one demand by `DER.id_dem`, and `DER_pred_sched.csv` gives the MW by which the row can reduce that demand at each timestamp.
The 2026 ISP build has 35 rows of two kinds.
There are 20 demand-side participation (DSP) rows, three price bands and the reliability response for each region, and 15 EV rows, one for each subregion.

| Component | Rows | Attached to (`id_dem`) | `cost_red` (\$/MWh) | `DER_pred_sched.csv` values |
| --- | --- | --- | --- | --- |
| `DEM_<node>_DSP_BAND1` | 5 | Demand on the region's reference-node bus | 500 | One value per season, changing on 1 November and 1 April |
| `DEM_<node>_DSP_BAND2` | 5 | Demand on the region's reference-node bus | 7,500 | One value per season, changing on 1 November and 1 April |
| `DEM_<node>_DSP_BAND3` | 5 | Demand on the region's reference-node bus | 7,501 | One value per season, changing on 1 November and 1 April |
| `DEM_<node>_DSP_BANDRR` | 5 | Demand on the region's reference-node bus | 43,060 | One value per season, changing on 1 November and 1 April |
| `DEM_<subregion>_EV` | 15 | The subregion's demand | 43,060 | One value per half-hour |

`<node>` is SQ, SNW, MEL, TAS, or CSA, the subregions that hold the [regional reference nodes](isp2026-demand-schedules.md#Regional-reference-nodes).
Every row has `active = true`, `investment = false`, `reduct = true`, `n = 1`, `capacity = 0.0`, and `pred_max = 0.0`.
`DER_pred_sched.csv` overlays `pred_max` through `id_der`, so the MW a row can reduce is its schedule value, not the static 0.

## How a model uses a `DER` row

A model leaves the demand schedules unchanged.
At each timestamp it may reduce the demand named by `DER.id_dem` by up to the row's `DER_pred_sched.csv` value, at a cost of `cost_red` \$/MWh.
Never add `DER_pred_sched.csv` to `Demand_load_poe<poe>_sched.csv` or `Demand_load_modelling_poe<poe>_sched.csv`.
DSP is not inside the demand schedules, because AEMO forecasts demand "gross" of DSP, so adding it would add load that AEMO's forecast does not have.
About 95% of the EV value is charging that is already inside the demand schedules, so adding it would count that charging twice, and the other 5% is the V2G and V2H charging that the [profile table](#EV-charging-available-for-reduction) lists.

## Demand-side participation price bands

`DEM_<node>_DSP_BAND1`, `DEM_<node>_DSP_BAND2`, and `DEM_<node>_DSP_BAND3` are the demand that consumers reduce when wholesale prices reach each band.
The [`DSP`](../generated/isp2026/reference/sources/inputs_and_assumptions/dsp.md) worksheet of the inputs workbook gives cumulative MW by scenario, region, season, and financial year for the price bands `$300-$500`, `$500-$7500`, and `$7500+`, and for `Reliability Response`.
ParseISP subtracts each band's cumulative MW from the next band's, so each row carries only the MW its band adds.
`cost_red` is each band's upper price, 500 and 7,500 \$/MWh, and 7,501 \$/MWh for the open-ended `$7500+` band.
A summer value takes effect on 1 November and a winter value on 1 April.

DSP is outside the demand schedules.
The worksheet says "Forecast maximum demand is 'gross' of this demand response", and the [2025 IASR, p. 117](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117) says AEMO's published demand forecasts "reflect what peak demand would be expected in the absence of DSP".
A model controls DSP, dispatching each band when its cost is below the alternatives.

AEMO's 2026 ISP PLEXOS model gives these three bands to each region object (`QLD1`, `NSW1`, `VIC1`, `SA1`, and `TAS1`) as `DSP Bid Quantity` and `DSP Bid Price`, with prices of 500, 7,500, and 7,501 \$/MWh and quantities tagged with the `Summer` and `Not Summer` timeslices.
PLEXOS applies the bids to the region, and ParseISP attaches them to the demand on the region's reference-node bus.
For QLD in Step Change, summer 2026-27, ParseISP gives 31.92, 43.46, and 78.67 MW for the three bands, and AEMO's model gives 32, 43, and 79 MW.

The [2025 IASR, pp. 117–118](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117) describes DSP as a response to irregular, event-based triggers, such as high market prices or Lack of Reserve conditions, estimated for each price trigger from the 50th percentile of observed historical responses.
Step Change grows DSP to 4.25% of peak demand by 2050 and Accelerated Transition to 8.5%, while Slower Growth keeps current levels ([2025 IASR, p. 119](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=119)).
The [2026 ISP, p. 107](../../../data/ISP26/pisp-reports/2026-integrated-system-plan.pdf#page=107) says DSP would make over 2 GW available by 2050 under Step Change, "though it would not be called on often".

## Demand-side participation reliability response

`DEM_<node>_DSP_BANDRR` is the demand reduction during Lack of Reserve (LOR2 or LOR3) events.
The `DSP` worksheet says "The Reliability Response value reflects responses to both price and network reliability programs combined", and the [2025 IASR, p. 118](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=118) says these responses "are added to the price-triggered response to generate a total reliability response".
ParseISP subtracts the `$7500+` total, so the row carries only the MW added by reliability events.
A reliability-response total that rounds below the `$7500+` total gives 0 MW.
Like the price bands, it is outside the demand schedules and a model controls it.
`cost_red` is 43,060 \$/MWh, the AER's 2025 NEM residential value of customer reliability ([AER 2025 VCR annual adjustment summary, p. 2](https://www.aer.gov.au/system/files/2025-12/Values%20of%20Customer%20Reliability%202025%20Annual%20Adjustment%20Summary.pdf#page=2)).

AEMO's 2026 ISP PLEXOS model represents the reliability response as one generator per region, `QLD1_DSP`, `NSW1_DSP`, `VIC1_DSP`, `SA1_DSP`, and `TAS1_DSP`, on the SQ, SNW, MEL, CSA, and TAS nodes.
Its `Max Capacity` is the seasonal MW, its `VO&M Charge` is 20,300 \$/MWh, and its `Max Energy Day` limits the energy it can supply each day.
For QLD in Step Change, summer 2026-27, ParseISP gives 46.13 MW and AEMO's model gives 46 MW, and both give 0 MW in winter.
Over the whole planning horizon, QLD's `Max Energy Day` is between 0.09 and 0.30 GWh in summer and 0 in winter.

ParseISP has no daily energy limit for the reliability response.
The [2025 ISP Methodology, p. 71](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=71) says AEMO "applies limits to the daily energy contribution from DSP in the time-sequential model within the reliability-response band of DSP, to reflect expected DSP utilisation".
A model that uses `DEM_<node>_DSP_BANDRR` without such a limit can dispatch the full MW in every half-hour of a day.

## EV charging available for reduction

Each subregion has one `DEM_<subregion>_EV` row, and `DER_pred_sched.csv` gives its value in MW for every half-hour.
A model may reduce the subregion's demand by up to that value, at `cost_red` 43,060 \$/MWh, the reliability response price.

ParseISP builds the value from the 2025 IASR EV workbook.
For each state, it multiplies each static charging profile in `BEV_PHEV_Profile_kW (Weekday)` and `BEV_PHEV_Profile_kW (Weekend)` by BEV and PHEV numbers and that profile's share in `BEV_PHEV_Charge_Type (%)`.
It then splits the state total across subregions by each subregion's share of the state's EV energy on the inputs workbook sheet [`Battery & Plug-in EVs`](../generated/isp2026/reference/sources/inputs_and_assumptions/battery-plug-in-evs.md).
The [2025 IASR, p. 94](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=94) defines the static and dynamic charging types.
TOU Dynamic charging has no static profile, so the value never includes coordinated EV charging (`EVVPP`).

Not all of the value is charging inside the demand schedules.
Four of the six profiles are, and the V2G and V2H profiles are not:

| Profile | Inside `Demand_load`? | Share of the value's energy, Step Change 2035-36 weekdays |
| --- | --- | --- |
| Unscheduled Charging | Yes | 34.6% |
| Off-peak and Solar Charging | Yes | 33.1% |
| Public Charging | Yes | 20.5% |
| TOU Grid Solar Charging | Yes | 7.1% |
| Vehicle to Grid | No; V2G is storage, `VPP_CER_<subregion>` in `ESS.csv` and `<subregion> V2G Area<n>` batteries in AEMO's PLEXOS model | 2.3% |
| Vehicle to Home | No; V2H charging is not in AEMO's demand traces, and AEMO's PLEXOS model has no V2H object | 2.3% |

About 95% of the value is EV charging inside `Demand_load`, so reducing demand by the full value removes about 5% more than the EV charging it contains.
The [Electricity Demand Forecasting Methodology, pp. 62–63](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62) says EV charging is added with the other CER components to produce `OPSO`, and that V2H discharge is included but "the charging is excluded".

AEMO's 2026 ISP PLEXOS model has no object for EV charging reduction.
Each node loads its subregion's `OPSO_MODELLING_PVLITE` trace, which already contains the static-profile EV charging, and the model cannot reduce it.

## How `DER` relates to the other demand and storage outputs

| ParseISP output | Inside the demand schedules? | How a model uses it | AEMO PLEXOS model counterpart |
| --- | --- | --- | --- |
| `Demand_load_poe<poe>_sched.csv` | It is the demand | Fixed load on the demand's bus | None; AEMO's node load is `OPSO_MODELLING_PVLITE`, which also contains `EVVPP` |
| `Demand_load_modelling_poe<poe>_sched.csv` | It is the demand | Fixed load on the demand's bus | Node load `OPSO_MODELLING_PVLITE` |
| `DEM_<node>_DSP_BAND1` to `DEM_<node>_DSP_BAND3` in `DER.csv` | No | Reduce the reference-node demand at `cost_red` | Region `DSP Bid Quantity` and `DSP Bid Price` |
| `DEM_<node>_DSP_BANDRR` in `DER.csv` | No | Reduce the reference-node demand at `cost_red` | Generator `<REGION>1_DSP`, with `Max Energy Day` |
| `DEM_<subregion>_EV` in `DER.csv` | About 95%; the V2G and V2H profiles are not | Reduce the subregion's demand at `cost_red` | None; the charging is inside the node load `OPSO_MODELLING_PVLITE` |
| `EVVPP_<subregion>` in `EVVPP.csv` | Only in `Demand_load_modelling_poe<poe>_sched.csv` | Add `EVVPP_load_poe<poe>_sched.csv` to `Demand_load_poe<poe>_sched.csv`, or optimise it with `EVVPP_energy_sched.csv` and `EVVPP_lmax_sched.csv` | None; the charging is inside the node load `OPSO_MODELLING_PVLITE` |
| `VPP_CER_<subregion>` in `ESS.csv` | No | Storage that charges and discharges | Batteries `<subregion> Battery - Coordinated CER Storages Area<n>` and `<subregion> V2G Area<n>` |

[2026 ISP: Demand schedules](isp2026-demand-schedules.md#Choosing-demand-schedules) explains which demand schedules each kind of model reads, and [Coordinated EV charging (`EVVPP`) outputs](isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs) describes the `EVVPP` schedules.
ISP 2024 uses the lower price of each of its four price bands (300, 500, 1,000, and 7,500 \$/MWh). It prices both reliability response (the fifth band) and EV demand reduction at the AER 2024 NEM residential value of customer reliability (41,480 \$/MWh).
Both editions build EV rows by subregion. ISP 2024 takes each share from the `Sub-regional demand allocation` worksheet.
AEMO's 2024 ISP PLEXOS model combines the five bands into two blocks per region. It bids the first three bands together at 300 \$/MWh and the remaining MW, including reliability response, at 16,600 \$/MWh.
