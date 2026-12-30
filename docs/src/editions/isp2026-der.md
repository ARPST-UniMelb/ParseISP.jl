# 2026 ISP: Demand reductions in `DER`

`DER.csv` lists the demand that a model can choose to reduce, and `DER_pred_sched.csv` gives the maximum demand reduction available for each row at each time, in MW.
`DER.id_dem` identifies the demand node where the reduction applies.
The 35 rows of the 2026 ISP are of two kinds:

- **Demand-side participation (DSP):** three price bands and the reliability response for each region.
- **EV charging:** one row for each subregion.

| Component | Rows | Attached to (`id_dem`) | `cost_red` (\$/MWh) | `DER_pred_sched.csv` values |
| --- | --- | --- | --- | --- |
| `DEM_<node>_DSP_BAND1` | 5 | Demand on the region's reference-node bus | 500 | One value per season, changing on 1 November and 1 April |
| `DEM_<node>_DSP_BAND2` | 5 | Demand on the region's reference-node bus | 7,500 | One value per season, changing on 1 November and 1 April |
| `DEM_<node>_DSP_BAND3` | 5 | Demand on the region's reference-node bus | 7,501 | One value per season, changing on 1 November and 1 April |
| `DEM_<node>_DSP_BANDRR` | 5 | Demand on the region's reference-node bus | 43,060 | One value per season, changing on 1 November and 1 April |
| `DEM_<subregion>_EV` | 15 | The subregion's demand | 43,060 | One value per half-hour |

`<node>` is SQ, SNW, MEL, TAS, or CSA, the subregions that contain the [regional reference nodes](isp2026-demand-schedules.md#Regional-reference-nodes).
The static columns `capacity` and `pred_max` are always zero, because the MW are in `DER_pred_sched.csv`.

## How a model uses a `DER` row

Each `DER` row is a demand reduction, not an additional load.
A model starts with the demand in the demand schedules and decides how much to reduce it at each time step.
For each `DER` row, `DER_pred_sched.csv` sets the limit in MW and `cost_red` gives the cost of the reduction in \$/MWh.

The demand schedules give the demand before any DSP.
The `DSP` worksheet says "Forecast maximum demand is 'gross' of this demand response", and the [2025 IASR, p. 117](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117) says AEMO's published demand forecasts "reflect what peak demand would be expected in the absence of DSP".

The demand schedules already include the EV charging available for reduction, so adding the MW in the EV rows to demand would count that charging twice.

### Price of a reduction and price of lost load

The reliability response and the EV rows cost 43,060 \$/MWh, which is more than the [value of lost load](output-data-model.md#Value-of-lost-load) in `Demand.voll` in every region, at most 36,356 \$/MWh (VIC).
A model that minimises cost with these values sheds load before it uses these rows.
AEMO's 2026 ISP PLEXOS model has the same values of lost load, but it uses the response first.
In that model, the response costs 20,300 \$/MWh, which is less than the value of lost load in NSW, QLD, and VIC, the only regions that have a response.

## Demand-side participation price bands

Some consumers reduce their demand when the wholesale price is high ([Demand-side participation](../generated/shared/source-material/demand-side-participation.md)).
The [`DSP`](../generated/isp2026/reference/sources/inputs_and_assumptions/dsp.md) worksheet of the inputs workbook gives the total reduction up to each price band, by scenario, region, season, and year.
ParseISP subtracts the previous band's total to find the additional MW available in each band.
The table shows the calculation for QLD in Step Change, summer 2026–27:

| Price band | Total in the worksheet (MW) | ParseISP row | MW of the row | MW in AEMO's PLEXOS model |
| --- | --- | --- | --- | --- |
| `$300-$500` | 31.92 | `DEM_SQ_DSP_BAND1` | 31.92 | 32 |
| `$500-$7500` | 75.38 | `DEM_SQ_DSP_BAND2` | 75.38 − 31.92 = 43.46 | 43 |
| `$7500+` | 154.05 | `DEM_SQ_DSP_BAND3` | 154.05 − 75.38 = 78.67 | 79 |
| `Reliability Response` | 200.18 | `DEM_SQ_DSP_BANDRR` | 200.18 − 154.05 = 46.13 | 46 |

- **Price:** the worksheet gives no single price for a band. `cost_red` is the upper price of each band, and 7,501 \$/MWh for `$7500+`, which has no upper price. AEMO's PLEXOS model uses the same prices (`DSP Bid Price`).
- **Season:** a summer value applies from 1 November and a winter value from 1 April, in every region ([Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md#Which-calendar-each-model-property-uses)).
- **Place:** AEMO's model gives the bands to a whole region (`DSP Bid Quantity`), and ParseISP puts them on the bus with the region's reference node. All the DSP of Queensland is therefore in SQ, so it cannot help with a shortage in NQ when the lines to NQ are at their limit.

AEMO estimates the current DSP for each price band from "the 50th percentile of observed historical responses" ([2025 IASR, p. 118](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=118)).
DSP then grows to 4.25% of peak demand by 2050 in Step Change and to 8.5% in Accelerated Transition, and stays at current levels in Slower Growth ([2025 IASR, p. 119](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=119)).
The [2026 ISP, p. 107](../../../data/ISP26/pisp-reports/2026-integrated-system-plan.pdf#page=107) says DSP would make over 2 GW available by 2050 under Step Change, "though it would not be called on often".

## Demand-side participation reliability response

`DEM_<node>_DSP_BANDRR` is the extra demand reduction when AEMO declares a Lack of Reserve (LOR2 or LOR3).
The `DSP` worksheet says "The Reliability Response value reflects responses to both price and network reliability programs combined", and the [2025 IASR, p. 118](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=118) says these responses "are added to the price-triggered response to generate a total reliability response".
ParseISP therefore subtracts the `$7500+` total, so the row gives only the MW that reliability events add, as in the last line of the table above.

Only NSW, QLD, and VIC have such a response, and QLD has one only in summer.
In SA, in TAS, and in QLD in winter, the two totals are almost equal, so the row is 0 or 0.01 MW.

`cost_red` is 43,060 \$/MWh, the AER's 2025 NEM residential value of customer reliability ([AER 2025 VCR annual adjustment summary, p. 2](https://www.aer.gov.au/system/files/2025-12/Values%20of%20Customer%20Reliability%202025%20Annual%20Adjustment%20Summary.pdf#page=2)).

AEMO's 2026 ISP PLEXOS model gives the same MW, rounded, to one generator per region, such as `QLD1_DSP`, at a cost of 20,300 \$/MWh (`VO&M Charge`).
The model also limits the energy of each day (`Max Energy Day`), to about two hours at full MW.
For QLD in Step Change, the limit is 0.09 GWh in summer 2026–27, when the response is 46 MW, and it rises to 0.30 GWh by summer 2049–50.

!!! warning "The daily energy limit of the reliability response is not yet supported"
    AEMO "applies limits to the daily energy contribution from DSP in the time-sequential model within the reliability-response band of DSP, to reflect expected DSP utilisation" ([2025 ISP Methodology, p. 71](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=71)).
    No ParseISP table contains these limits yet, so a model that uses only `DEM_<node>_DSP_BANDRR` can dispatch the full MW in every half-hour of a day.

## EV charging available for reduction

In AEMO's 2026 ISP PLEXOS model, EV charging on static profiles is part of the fixed load of each node (`OPSO_MODELLING_PVLITE`), so the model cannot reduce it.
ParseISP adds one `DEM_<subregion>_EV` row for each subregion, so that a model can reduce this charging at the price of the reliability response, 43,060 \$/MWh.

For each half-hour, ParseISP divides the MW in AEMO's regional `EV` trace among subregions in proportion to their EV energy for the financial year.
`DER_pred_sched.csv` gives the resulting limit in MW for each subregion ([EV charging by subregion](../generated/isp2026/reference/ev-charging-by-subregion.md)).

The trace contains the charging on the four static profiles of the [2025 IASR, p. 94](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=94): Unscheduled, Off-peak and Solar, TOU Grid Solar, and Public.
AEMO adds this charging to demand with the other CER components, to produce `OPSO` ([Electricity Demand Forecasting Methodology, pp. 62–63](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=62)), so `Demand_load` contains all of it.
[EV charging trace](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#EV-charging-trace) compares the trace with the charging profiles in the EV workbook.

The rows do not include two other kinds of EV charging:

- **Coordinated charging** (TOU Dynamic) has its own [`EVVPP` schedules](isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs).
- **The charging that V2G and V2H vehicles use to drive** has no trace of its own. The EV workbook gives only indicative profiles of this charging, which "do not include charging to support subsequent discharging for home/grid" (`BEV_PHEV_Profile_kW (Weekday)!B4`).

The energy that V2G and V2H vehicles store and later discharge is in other data:

- **V2G** is storage, in the `VPP_CER_<subregion>` rows of `ESS.csv`.
- **V2H** is in AEMO's `RES_VTOH` trace, which `Demand_load` contains. AEMO's PLEXOS model has no V2H object. The [Electricity Demand Forecasting Methodology, p. 63](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=63) says that demand includes the V2H discharge but "the charging is excluded". The published trace differs: it contains the charging for this later discharge as well as the discharge ([Known issues in AEMO inputs](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Vehicle-to-home-trace)).

## How `DER` relates to the other demand and storage outputs

The table shows which flexible demand and storage the demand schedules already contain, and how each appears in AEMO's PLEXOS model:

| ParseISP output | Inside the demand schedules? | How a model uses it | AEMO PLEXOS model counterpart |
| --- | --- | --- | --- |
| `DEM_<node>_DSP_BAND1` to `DEM_<node>_DSP_BAND3` in `DER.csv` | No; the schedules give the demand before DSP | Reduce the reference-node demand at `cost_red` | Region `DSP Bid Quantity` and `DSP Bid Price` |
| `DEM_<node>_DSP_BANDRR` in `DER.csv` | No; the schedules give the demand before DSP | Reduce the reference-node demand at `cost_red` | Generator `<REGION>1_DSP`, with `Max Energy Day` |
| `DEM_<subregion>_EV` in `DER.csv` | Yes, in both `Demand_load_poe<poe>_sched.csv` and `Demand_load_modelling_poe<poe>_sched.csv` | Reduce the subregion's demand at `cost_red` | None; the charging on static profiles is inside the node load `OPSO_MODELLING_PVLITE` |
| `EVVPP_<subregion>` in `EVVPP.csv` | Only in `Demand_load_modelling_poe<poe>_sched.csv` | Add `EVVPP_load_poe<poe>_sched.csv` to `Demand_load_poe<poe>_sched.csv`, or optimise it with `EVVPP_energy_sched.csv` and `EVVPP_lmax_sched.csv` | None; the charging is inside the node load `OPSO_MODELLING_PVLITE` |
| `VPP_CER_<subregion>` in `ESS.csv` | No | Storage that charges and discharges | Batteries `<subregion> Battery - Coordinated CER Storages Area<n>` and `<subregion> V2G Area<n>` |

[2026 ISP: ParseISP demand schedules](isp2026-demand-schedules.md#Choosing-demand-schedules) explains which demand schedules each kind of model reads, and [Coordinated EV charging (`EVVPP`) outputs](isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs) describes the `EVVPP` schedules.
The [2024 ISP overview](isp2024.md#Output-conventions) gives the price bands of the 2024 ISP.
