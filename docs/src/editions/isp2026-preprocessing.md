# 2026 ISP preprocessing workflow

ParseISP builds a 2026 ISP dataset from four groups of AEMO material.
The Inputs, Assumptions and Scenarios Report (IASR) workbooks list the existing and planned assets and their parameters.
The Core outlook, published for each scenario, gives the capacity that AEMO's optimal development path builds and retires each year.
The PLEXOS model of each scenario, published as the 2026 ISP Model archive, gives exact retirement dates and hydro inflows.
The ISP traces give demand and renewable output for each historical reference year, and the seasonal timeslice.
Minimum up and down times for thermal generators come from the 2024 IASR workbook, and minimum up times also come from the 2019 IASR workbook.
A few rules follow AEMO's published reports rather than a workbook.
The build produces static tables, which list the assets and their fixed attributes, and schedules, which record how those assets change over time.

The [2026 ISP source-data reference](../generated/isp2026/reference/source-data.md) identifies the source files and selections, the [parameters and mappings reference](../generated/isp2026/reference/parameters-and-mappings.md) defines the package conventions, and the [output data model](output-data-model.md) and the [output-tables reference](../generated/isp2026/reference/output-tables.md) describe the resulting tables.
Maintainers can see which source feeds each output table in the [2026 ISP pipeline map](../maintainers/isp2026-pipeline.md).

## Data flow

[![2026 ISP data flow. Five sources, the IASR workbook, Core outlook, PLEXOS model, EV workbook, and ISP traces, feed eleven steps: existing and planned project, network, new entrant, retirement, demand response and EV, data centre, gas, hydrogen, arc furnace, weather, and season. The steps feed the time-static tables and the time-varying schedules.](../assets/isp2026-workflow/data-flow.svg)](../assets/isp2026-workflow/data-flow.svg)

### Existing and planned projects

Existing units are in service from the start of the study.
Committed and anticipated thermal, hydro and storage projects start on their IASR commissioning date.
Named solar and wind farms, built or not yet built, take their PLEXOS capacity in each financial year and the trace their PLEXOS `Rating` names. The rest of the Core outlook's solar and wind capacity takes the REZ traces.

The 2026 workbook has no `Min Up&Down Times` worksheet, so ParseISP reuses the 2024 parser logic. It takes the 2024 ISP station values, falls back to the 2019 IASR values, and follows renamed stations through a legacy mapping.
The 2024 ISP gives one shared `Min Up/Down Time (h)` in `Min Up&Down Times!B8:E25`, so its value is both the up and the down time. The 2019 workbook gives only minimum up times, and using the 2019 up time as the down time is a ParseISP decision based on that shared 2024 column.
With that mapping, a station with no value gets 0 h; without it, both fields stay missing.

### Network

IASR gives today's transfer limits, the committed network projects with their service dates, and the upgrade options with the capacity each adds.
The Core outlook says when each upgrade is built on the development path.

### New entrants

New capacity is the Core outlook's capacity minus the capacity of the units IASR names.
IASR gives the technology, cost and unit size of each new unit, so new thermal capacity comes in whole units.
New storage is shared among the storage options ParseISP allows in that region.
New battery storage counts at its average capacity over its technical life, a derating for degradation that follows the 2025 Inputs, Assumptions and Scenarios Report.
[2026 ISP build-out defaults](../generated/isp2026/reference/buildout-defaults.md) gives the sources and rules of these new-entrant reconstructions.
New solar and wind capacity follows the Core outlook, and its output follows the weather traces.
Rooftop solar and home battery capacity also come from the Core outlook.
[Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md) shows how the rooftop PV rows follow the Core outlook and the `PV_TOT` traces.

### Retirements

The PLEXOS model gives each retiring unit and its date.
The Core outlook and IASR confirm the list.
The Core outlook gives the capacity each station retires each year, and IASR gives closure years for stations the Core outlook does not list.

### Demand response and EVs

IASR gives demand response by price band and electric-vehicle (EV) energy by subregion.
The IASR EV workbook adds charging profiles, vehicle numbers and charging-type shares.
Coordinated EV charging (`EVVPP`, TOU Dynamic in the EV workbook) is taken out of demand and published in its own `EVVPP` tables; the [output data model](output-data-model.md#Demand-and-coordinated-EV-charging) lists them.

### Weather and seasons

The RefYear5000 traces give each planning year the weather of one historical year.
ParseISP assembles demand, coordinated EV charging (`EVVPP`), rooftop solar, solar and wind from the ISP reference-year traces, and reads hydro inflow from the PLEXOS model archive, where AEMO publishes it only as RefYear5000.
A build with another reference year reads the hydrological year that Table 1 of the 2026 ISP PLEXOS Model Instructions pairs with it from the RefYear5000 traces, and places it in every planning year.

Some released natural inflow traces contain negative rates, for Poatina, Gordon, John Butters, Trevallyn, Mersey-Forth and Tumut.
The released model sets no storage loss rate, and no 2026 ISP document explains them.
By default ParseISP nets each negative run against nearby positive inflow, conserving volume.
`net_negative_hydro_inflow = false` keeps the source rates.

The traces are each storage's local inflow, while PLEXOS passes the water released from a storage on to the storage below.
By default ParseISP gives a storage below others their natural inflow as well, at its own efficiency, and adds their volumes to its units' `Generator.emax`, before any netting.
`cascade_hydro_inflow = false` keeps each storage's own trace ([details](../generated/isp2026/reference/hydro-storage-and-cascades.md#How-ParseISP-represents-cascades)).

The ISP timeslice trace says when each region is in its hot-day, summer or winter state.
That state switches thermal generators, hydro generators, and storage between their seasonal ratings and sets line limits.

### Static tables, then schedules

Static tables are built once for each build.
Bus, Demand and `EVVPP` rows follow ParseISP's list of 2026 ISP subregions.
`Bus.ref` marks each region's reference-node bus from the IASR regional reference nodes table.
Schedules are built for each requested year or full-day date range, reference weather trace and scenario, and refer to static assets by identifier.
Only the two demand schedules and the `EVVPP` load schedule vary with the probability of exceedance (POE).

## Creating RefYear5000

[![RefYear5000 source weather year for each planning year from 2025–26 to 2050–51, in rows for demand, rooftop PV, solar and wind, and hydro inflow. The sequence repeats every 16 years. Rooftop PV uses 2019 and 2018 in 2039–40 and 2040–41, and hydro uses the 2007 dry year in 2025–26 and 2020 in 2040–41.](../assets/isp2026-workflow/refyear5000.svg)](../assets/isp2026-workflow/refyear5000.svg)

Each planning year runs from 1 July to 30 June and takes the traces of one historical financial year.
The sequence follows [2026 ISP PLEXOS Model Instructions, page 6, Table 1](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6) and repeats every 16 planning years from 1 July 2025.
A calendar year therefore switches source on 1 July: in 2030, January–June uses `RefYear2014` (FY2013–14), and July–December uses `RefYear2015` (FY2014–15).
`build_ISP26_datasets(reftrace = [5000], years = [2030, 2035, 2040])` selects this rolling trace by model date.

| Family | Source for `reftrace = 5000` |
| --- | --- |
| Operational demand, `EVVPP`, and `ICL` | Historical demand traces, selected with the general reference-year clock; scenario, POE, and subregion stay separate |
| Utility solar and wind | Historical availability traces, selected with the same clock. [Three wind sites](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Wind-availability-at-three-sites) read AEMO's published `5000` traces for every reference year. |
| Rooftop PV | Historical `PV_TOT` traces in the demand archives, selected with the rooftop PV clock |
| Hydro | AEMO's published `5000` traces at their original cadence |
| DNSP, gas, and load subtractor | AEMO's published `5000` traces |
| Timeslice | AEMO's published `5000` calendar. A [historical `reftrace`](seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) repeats the selected regional calendar template. |

Hydro uses the 2006–07 dry year for 2025–26 and 2019–20 for 2040–41; ParseISP reads the published hydro traces without reconstructing inflows.
[Hydro inflow by financial year](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) compares the inflow of every financial year in these traces and shows how dry the dry year is.
Rooftop PV has its own clock, because AEMO's published `5000` rooftop PV traces differ from Table 1 in two planning years: 2039–40 uses 2018–19 instead of 2023–24, and 2040–41 uses 2017–18 instead of 2024–25.
ParseISP uses those published rooftop PV weather years.

In the POE10 comparison from FY2026–27 to FY2050–51, the historical compositions match AEMO's published `5000` traces to within 0.5 MW per half-hour for operational demand across all subregions and scenarios, and 1 MW per half-hour for rooftop PV across all areas and scenarios.
Utility solar and the other 203 wind sites match within publication rounding, 0.000501 capacity factor per half-hour.
The [rooftop PV year-by-year comparison](../generated/isp2026/validation/reftrace5000-rooftop-year-by-year.md) shows the rooftop PV evidence.

Composition selects existing model dates without interpolation or resampling.
A calendar-year 2025 request returns July–December only, because January–June precedes the sequence, and rolling reader requests need `target_years`.

CSV and Parquet sources use the same selection plan.
ParseISP prepares the required historical years, and the published wind archive for the three wind sites.
It composes the traces when a build reads them and caches each year under `Traces/refyear5000/`, partitioned by family and target year, demand also by scenario and POE, and rooftop PV by scenario.
ParseISP reuses existing caches. Remove the relevant cache files after replacing a constituent source or changing source selection.
Rows retain the original `source_file` and `source_row`. The mapped weather year is `source_reference_year`, and the requested identity and output paths stay `5000`.
AEMO's published `5000` profiles provide a reference for checking the historical compositions.
A historical reference year, such as `reftrace = [2017]`, reads that year's source directly, except for the three wind sites, and a low-level reader called without a reference year reads AEMO's published model files.
