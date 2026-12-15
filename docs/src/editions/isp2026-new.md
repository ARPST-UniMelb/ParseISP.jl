# 2026 ISP: New in 2026 ISP

This page lists what the 2026 ISP adds, removes, or renames compared with the 2024 ISP.
Each item links to the 2026 ISP page with the detail.

## Scenarios

| 2024 ISP | 2026 ISP |
| --- | --- |
| Progressive Change (ID 1), Step Change (ID 2), and Green Energy Exports (ID 3) | Slower Growth (ID 1), Step Change (ID 2), and Accelerated Transition (ID 3) |
| 9 sensitivity outlook workbooks | 6 sensitivity outlook workbooks |

Scenario IDs are ParseISP's `scenario` values.
Each edition keeps three Core outlook workbooks.

## Subregions

The 2026 ISP has 15 subregions instead of 12.
VIC is split into `MEL`, `SEV`, and `WNV`, and SA gains `NSA` next to `CSA` and `SESA`.
`Bus.csv` has one row per subregion.

## Inputs and assumptions workbook

The workbook is `2026-isp-inputs-and-assumptions-workbook.xlsm`, a macro-enabled file with 84 worksheets (2024 ISP: an `.xlsx` file with 76).
The [workbook overview](../generated/isp2026/reference/sources/inputs_and_assumptions/overview.md) lists every worksheet in workbook order.

| Change | Worksheets |
| --- | --- |
| Added | `New Electrolyser Data Summary`, `End use fuel consumption data`, `Appliance Uptake Forecasts`, `Elec. Retail Price Indices`, `Connections Forecasts`, `ONSG`, `Data Centre Forecasts`, `Distribution network`, `Distribution cost forecasts`, `Hybrid site limits`, `Build limits - REZs`, `First-of-a-kind premium`, `Coal Min Stable Level`, `Gas System Properties`, `Power System Security`, `Hydrogen demand-Export&Commod`, `Hydrogen consumption locations`, `Water for Hydrogen`, `Desalination demand for H2`, `H2 as fuel for GPG Limit`, and `Build Cost - Hydrogen pipeline` |
| Removed | `Sub-regional demand allocation`, `Generation limits`, `Hydro Climate Factor`, `Non-REZ Assumptions`, `Build limits`, `Power System Constraints`, `H2 GPG_emissions reduction`, `CCGT Unit Max Capacity`, `Min Up&Down Times`, `Costs Summary - PEM`, `Build Costs - PEM`, `Hydrogen demand_Export&Steel`, and `Hydrogen export ports` |
| Renamed | `Flow Path costs forecast` → `Flow path cost forecasts`, `Connection Costs forecast` → `Connection cost forecasts`, `REZ Costs forecast` → `REZ cost forecasts`, `Renewable Energy Zones` → `Renewable energy zones`, `Network Capability` → `Network capability`, `Flow Path Augmentation options` → `Flow path augmentation options`, and `REZ Augmentations Options` → `REZ augmentations options` |

Subregional BEV and PHEV energy and uptake, which the 2024 ISP gave on `Sub-regional demand allocation`, are on `Battery & Plug-in EVs`.

Some worksheets keep their name but change their table layout:

| Worksheet | 2026 ISP layout |
| --- | --- |
| `Existing Gen Data Summary` | One row per unit, with IASR IDs and status fields (2024 ISP: one row per station) |
| `Generator Reliability Settings` | Property-by-year rows, with long-duration storage separated |
| `Network capability` and `Flow path augmentation options` | Revised limits, reliability event rows, and augmentation costs in 2025 dollars (2024 ISP: 2023 dollars) |
| `Renewable energy zones` | A narrower leading REZ table; some retained REZ IDs have new names, for example `Q2` is Hughenden Hub instead of North Qld Clean Energy Hub |
| `Retirement` | Adds technology and status fields, drops the QEJP phase closure-year column, and revises some expected closure years, for example Callide B (`CALL_B_1` and `CALL_B_2`) from 2028 to 2031 |
| `DSP` | Normalised rows keyed by region, price band, scenario, and season (2024 ISP: scenario-region-season matrix blocks) |
| `Hydro Scheme Inflows` | Reorganised scheme blocks |

## Electric-vehicle workbook

The 2025 IASR EV workbook `aemo-2025-iasr-ev-workbook.xlsx` replaces the 2023 IASR EV workbook.
It adds the [`Hybrid_Numbers`](../generated/isp2026/reference/sources/iasr_ev/hybrid-numbers.md) worksheet and revises the charging categories.

## Model and traces

| Subject | 2026 ISP |
| --- | --- |
| Trace folders | Adds `dnsp`, `gas`, and `rooftop PV` to the demand, hydro, load-subtractor, solar, timeslice, and wind folders. Rooftop PV `PV_TOT` traces are in their own folder instead of beside each demand trace. |
| Reference years | 2011 to 2025 (2024 ISP: 2011 to 2023); the rolling sequence repeats 16 historical weather years (2024 ISP: 14), from the [2026 ISP PLEXOS Model Instructions, p. 5](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5) |
| Rolling reference trace | `RefYear5000` (2024 ISP: `RefYear4006`), described in [Creating RefYear5000](isp2026-preprocessing.md#Creating-RefYear5000) |
| Regional demand traces | 13 components for each region, including coordinated EV charging (`EVVPP`) and interconnector losses (`ICL`). The 2024 ISP demand traces have only `OPSO_MODELLING`, `OPSO_MODELLING_PVLITE`, and `PV_TOT`. |

## ParseISP outputs

The 2026 ISP build writes these outputs, which the 2024 ISP build does not:

| Output | Content |
| --- | --- |
| `Demand_load_modelling_poe<poe>_sched.csv` | AEMO's subregional `OPSO_MODELLING_PVLITE`, including `EVVPP` |
| `Demand_icl_poe<poe>_sched.csv` | AEMO's regional `ICL`, on each region's reference-node subregion |
| `EVVPP.csv`, `EVVPP_load_poe<poe>_sched.csv`, `EVVPP_energy_sched.csv`, and `EVVPP_lmax_sched.csv` | Coordinated EV charging, kept as AEMO's profile or as an energy and power limit to optimise |
| `Electrolyser.csv`, `Electrolyser_lmax_sched.csv`, `Electrolyser_load_sched.csv`, and `Electrolyser_energy_sched.csv` | Electrolysers: a fixed baseload, and flexible load within a power limit that meets monthly energy |
| `Demand_furnace_sched.csv` | Arc-furnace load for green steel |

[Demand components](isp2026-demand-schedules.md#Demand-components) gives the equations that relate these schedules to AEMO's traces.
The 2026 ISP build also reconstructs new-entrant thermal and storage buildouts from the Core outlook, with no buildout workbook.

## Reports

The 2026 ISP report set that ParseISP downloads adds `A9 Demand Side Factors Statement`, `A10 Gas Development Projections`, the 2026 ISP explainer, the 2026 ISP infographic, and AEMO's Electricity Demand Forecasting Methodology (July 2025).
It has no counterpart to the 2024 ISP overview, the consumer risk preferences reports, the Delphi panel overview, or the workforce projections.
`A2 Generation and Storage Development Opportunities` is renamed `A2 ISP Development Opportunities`.
The [2026 ISP source data](../generated/isp2026/reference/source-data.md#Reports) page lists every report.
