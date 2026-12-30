# 2026 ISP: New in 2026 ISP

A study built on the 2024 ISP needs changes before it can use the 2026 ISP.
In the 2026 ISP, AEMO divides VIC into three subregions, and some bus and zone IDs refer to different places than in the 2024 ISP.
`Demand_load_poe<poe>_sched.csv` is in both editions, but in the 2026 ISP it does not include coordinated EV charging.

## Scenarios

| 2024 ISP | 2026 ISP |
| --- | --- |
| Progressive Change (ID 1), Step Change (ID 2), and Green Energy Exports (ID 3) | Slower Growth (ID 1), Step Change (ID 2), and Accelerated Transition (ID 3) |
| 9 sensitivity outlook workbooks | 6 sensitivity outlook workbooks |

The ID is the value of `scenario` in ParseISP's schedules.
Each 2026 ISP scenario succeeds the 2024 ISP scenario with the same ID, and [Scenarios and sensitivities](../generated/shared/source-material/scenarios-and-sensitivities.md) compares them.
AEMO publishes one Core outlook workbook for each scenario in both editions.

## Subregions

The 2026 ISP has 15 subregions instead of 12.
VIC is now `MEL`, `SEV`, and `WNV`.
SA has `NSA` as well as `CSA` and `SESA`.
`NSA` contains four renewable energy zones (REZs) that were in `CSA`: Northern SA, Roxby Downs, Eastern Eyre Peninsula, and Western Eyre Peninsula.

`Bus.csv` has one row for each subregion, and some values of `id_bus` changed.
For example, bus 10 is `TAS` in the 2024 ISP and `SEV`, in Victoria, in the 2026 ISP.
`name` is the better key between the editions, but `VIC` has no single counterpart, and `CSA` has a different area.

### Renewable energy zones

The list of REZs has 47 zones instead of 43, and AEMO reassigned some IDs to different zones:

| ID | 2024 ISP | 2026 ISP |
| --- | --- | --- |
| `V1` | Ovens Murray | North West VIC |
| `V2` | Murray River | Central Highlands VIC |
| `V4` | South West Victoria | Western Victoria |
| `V5` | Gippsland | South West VIC |
| `V6` | Central North Vic | Gippsland Onshore |
| `V7` | Gippsland Coast | Central North VIC |
| `V8` | Southern Ocean | Gippsland Offshore |
| `S6` | Leigh Creek | Roxby Downs |
| `S7` | Roxby Downs | Eastern Eyre Peninsula |
| `S8` | Eastern Eyre Peninsula | Western Eyre Peninsula |

A comparison of the two editions by REZ ID can therefore compare different places in VIC and SA.
The name does not identify every zone either, because the 2026 workbook calls both `V3` and `V4` Western Victoria.
The new IDs are `Q10` (Collinsville), `N13` (South Cobar), `V9` (Southern Ocean), `DN1` (Dubbo), `DN2` (Yass), and `DN3` (Marulan), and `S9` and `S10` are no longer used.
The names come from the [`Renewable energy zones`](../generated/isp2026/reference/sources/inputs_and_assumptions/renewable-energy-zones.md) worksheet and its 2024 counterpart.

## Inputs and assumptions workbook

The workbook is `2026-isp-inputs-and-assumptions-workbook.xlsm`, a macro-enabled file with 84 worksheets (2024 ISP: an `.xlsx` file with 76).
The [workbook overview](../generated/isp2026/reference/sources/inputs_and_assumptions/overview.md) lists every worksheet in workbook order.

These worksheets are new, and some of them replace a worksheet that AEMO removed:

| Subject | Worksheets |
| --- | --- |
| Demand | `End use fuel consumption data`, `Appliance Uptake Forecasts`, `Elec. Retail Price Indices`, `Connections Forecasts`, `ONSG` (other non-scheduled generation), and `Data Centre Forecasts` |
| Network | `Distribution network`, `Distribution cost forecasts`, and `Hybrid site limits` |
| Generators and storage | `Build limits - REZs`, `First-of-a-kind premium`, `Coal Min Stable Level`, and `Power System Security` |
| Gas | `Gas System Properties` |
| Hydrogen | `New Electrolyser Data Summary`, `Hydrogen demand-Export&Commod`, `Hydrogen consumption locations`, `Water for Hydrogen`, `Desalination demand for H2`, `H2 as fuel for GPG Limit`, and `Build Cost - Hydrogen pipeline` |

AEMO removed 13 worksheets:

| 2024 ISP worksheet | Where the data is in the 2026 workbook |
| --- | --- |
| `Sub-regional demand allocation` | The worksheets for rooftop PV, PVNSG, EVs, and customer batteries give their forecasts for each subregion |
| `Build limits` | `Build limits - REZs` |
| `Generation limits` | `Coal Min Stable Level` |
| `Power System Constraints` | `Power System Security` |
| `CCGT Unit Max Capacity` | `Maximum capacity` |
| `Costs Summary - PEM` and `Build Costs - PEM` | `Build costs`, `Fixed OPEX`, `Variable OPEX`, and `Locational Cost Factors`, for alkaline electrolysers instead of PEM |
| `Hydrogen demand_Export&Steel` | `Hydrogen demand-Export&Commod` |
| `Hydrogen export ports` | `Hydrogen consumption locations` |
| `Non-REZ Assumptions` | `Build limits - REZs` (rows N0 and V0), `Connection cost`, and `Connection cost forecasts` |
| `H2 GPG_emissions reduction` | AEMO no longer uses these factors |
| `Hydro Climate Factor` | AEMO no longer uses these factors |
| `Min Up&Down Times` | AEMO gives no minimum up and down times. ParseISP uses the values of the 2024 and 2019 workbooks ([Existing and planned projects](isp2026-preprocessing.md#Existing-and-planned-projects)) |

For the hydro climate factor, AEMO gives this reason:

> "Impacts of Climate Change on hydro inflow variability is captured through the use of a wide range of hydro inflow pattern reference years, which include extreme drought and extreme wet weather." (2026 inputs workbook, [`Change Log!D543`](../generated/isp2026/reference/sources/inputs_and_assumptions/change-log.md))

ParseISP follows AEMO, and [Hydro climate factor](../api.md#Hydro-climate-factor) shows how to apply the 2024 factor to a 2026 ISP build.

Seven other worksheets have a slightly different name, so code that opens them by their 2024 name fails: `Flow Path costs forecast` → `Flow path cost forecasts`, `Connection Costs forecast` → `Connection cost forecasts`, `REZ Costs forecast` → `REZ cost forecasts`, `Renewable Energy Zones` → `Renewable energy zones`, `Network Capability` → `Network capability`, `Flow Path Augmentation options` → `Flow path augmentation options`, and `REZ Augmentations Options` → `REZ augmentations options`.

`Battery & Plug-in EVs` gives the energy and number of battery electric vehicles (BEVs) and plug-in hybrid electric vehicles (PHEVs) for each subregion.
In the 2024 workbook, the worksheet with this name gives them for each region, and `Sub-regional demand allocation` gives the share of each subregion in the energy.

These worksheets have a different table layout or different values:

| Worksheet | 2026 ISP |
| --- | --- |
| `Existing Gen Data Summary` | One row per unit, with IASR IDs and status fields (2024 ISP: one row per station) |
| `Generator Reliability Settings` | For existing generators, one row for each fuel type and property, with a column for each year from FY2025–26 to FY2034–35. Gas and liquid fuels share one average (2024 ISP: separate rows, such as `OCGT` and `CCGT + Steam Turbine`) |
| `Network capability` and `Flow path augmentation options` | Revised limits, and augmentation costs in 2025 dollars (2024 ISP: 2023 dollars) |
| `Renewable energy zones` | The list of zones no longer has the columns `NTNDP Zone` and `Regional Cost Zones`. `Q2` has a new name, Hughenden Hub instead of North Qld Clean Energy Hub, and [some IDs refer to other zones](#Renewable-energy-zones) |
| `Retirement` | Adds the technology and status of each unit, and no longer has the closure years of the Queensland Energy and Jobs Plan (QEJP). Some expected closure years changed, for example Callide B (`CALL_B_1` and `CALL_B_2`) from 2028 to 2031 |
| `DSP` | One row for each region, price band, scenario, and season (2024 ISP: a separate block for each scenario, region, and season). The bands \$500–\$1,000 and \$1,000–\$7,500 are now one band, \$500–\$7,500 |
| `Hydro Scheme Inflows` | One table for each scheme, with a row for each reference year from 2011 to 2024 and for the dry year 2007. Only the Tasmanian table is still in GWh. The Snowy table gives net inflows in GL, and the other tables give the water released, in GL |

## Electric-vehicle workbook

The 2025 IASR EV workbook `aemo-2025-iasr-ev-workbook.xlsx` replaces the 2023 IASR EV workbook.
It adds the [`Hybrid_Numbers`](../generated/isp2026/reference/sources/iasr_ev/hybrid-numbers.md) worksheet, for hybrid vehicles, and has new charging types, where TOU means time of use:

| Charging | 2023 IASR EV workbook | 2025 IASR EV workbook |
| --- | --- | --- |
| With a fixed daily profile | Convenience, Daytime, Highway Fast, and Nighttime | Unscheduled, TOU Grid Solar, Off-peak and Solar, and Public |
| Coordinated, without a fixed profile | Coordinated | TOU Dynamic, which AEMO publishes as the `EVVPP` trace |

Vehicle to Home and Vehicle to Grid are in both workbooks.

## Model and traces

| Subject | 2026 ISP |
| --- | --- |
| Trace folders | Adds `dnsp` (limits on the generation of consumer energy resources in each distribution network), `gas` (daily gas availability for each gas zone), and `rooftop PV` (the `PV_TOT` traces) to the demand, hydro, load-subtractor, solar, timeslice, and wind folders. The demand trace archives of both editions also contain `PV_TOT` traces. |
| Demand in the PLEXOS model | Before the reduction for rooftop PV and small non-scheduled PV (`OPSO_MODELLING_PVLITE`), with this PV as separate generation traces (2024 ISP: after the reduction, `OPSO_MODELLING`). ParseISP uses `OPSO_MODELLING_PVLITE` in both editions. |
| Reference years | 2011 to 2025, and 2003 to 2025 for the regional demand traces (2024 ISP: 2011 to 2023) |
| Rolling reference trace | `RefYear5000`, which repeats 16 historical weather years ([2026 ISP PLEXOS Model Instructions, p. 5](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)) and is described in [Creating RefYear5000](isp2026-preprocessing.md#Creating-RefYear5000) (2024 ISP: `RefYear4006`, which repeats 14) |
| Regional demand traces | 13 traces for each region, including coordinated EV charging (`EVVPP`) and interconnector losses (`ICL`). The 2024 ISP demand traces have only `OPSO_MODELLING`, `OPSO_MODELLING_PVLITE`, and `PV_TOT`. |

## ParseISP outputs

The 2026 ISP build writes these outputs, which the 2024 ISP build does not:

| Output | Content |
| --- | --- |
| `Demand_load_modelling_poe<poe>_sched.csv` | AEMO's subregional `OPSO_MODELLING_PVLITE`, including `EVVPP` |
| `Demand_icl_poe<poe>_sched.csv` | AEMO's regional `ICL`, on each region's reference-node subregion |
| `EVVPP.csv`, `EVVPP_load_poe<poe>_sched.csv`, `EVVPP_energy_sched.csv`, and `EVVPP_lmax_sched.csv` | Coordinated EV charging, in two forms that describe the same load: AEMO's half-hourly profile, or the energy for each financial year with a power limit, for a model that chooses the charging times |
| `Electrolyser.csv`, `Electrolyser_lmax_sched.csv`, `Electrolyser_load_sched.csv`, and `Electrolyser_energy_sched.csv` | Electrolysers: a fixed baseload, and flexible load within a power limit that meets monthly energy |
| `Demand_furnace_sched.csv` | Arc-furnace load for green steel |
| `DataCentre_energy_sched.csv` | Electricity use of data centres in each region, which is [already in the demand schedules](output-data-model.md#Annual-data-centre-energy) |
| `GasPipeline.csv`, `GasProcessing.csv`, `GasStorage.csv`, `GasBasin.csv`, and `GasOfftake.csv` | [Gas facilities and reserves](../generated/isp2026/reference/output-tables.md#Static-gas-tables), and the groups of generators that share a gas supply |
| `GasOfftake_limit_sched.csv` | Daily limit on the natural gas of each group of generators |

`Demand_load_poe<poe>_sched.csv` is in both editions, but its contents are different.
In the 2024 ISP it is AEMO's `OPSO_MODELLING_PVLITE`, which the 2026 ISP build writes as `Demand_load_modelling_poe<poe>_sched.csv`.
In the 2026 ISP it does not include coordinated EV charging (`EVVPP`), so a model that reads only this file leaves that load out.
[ParseISP demand schedules](isp2026-demand-schedules.md#How-ParseISP-calculates-each-schedule) gives the equations that relate these schedules to AEMO's traces.

Some labels in `Generator`, such as the fuel of gas-fired plants, are different in the two editions, and [Names of generators](isp2024.md#Names-of-generators) lists them.
Both builds take new thermal generators and utility-scale storage from the Core outlook, and only the 2024 ISP build accepts [a buildout workbook](../api.md#Buildout-rules) instead.

## Reports

The 2026 ISP report set that ParseISP downloads adds `A9 Demand Side Factors Statement`, `A10 Gas Development Projections`, the 2026 ISP infographic, AEMO's Electricity Demand Forecasting Methodology (July 2025), and five gas reports, such as the 2026 Gas Statement of Opportunities (GSOO).
The 2026 ISP explainer is a short summary of the ISP, as the 2024 ISP overview was.
The 2026 ISP report set has no counterpart to the consumer risk preferences reports, the Delphi panel overview, or the workforce projections of the 2024 ISP.
`A2 Generation and Storage Development Opportunities` is renamed `A2 ISP Development Opportunities`.
The [2026 ISP source data](../generated/isp2026/reference/source-data.md#Reports) page lists every report.
