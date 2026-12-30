# 2026 ISP preprocessing workflow

ParseISP builds a 2026 ISP dataset from four groups of AEMO material.
The Inputs, Assumptions and Scenarios Report (IASR) workbooks list the existing and planned assets and their parameters.
The Core outlook, published for each scenario, gives the capacity that AEMO's optimal development path builds and retires each year.
The PLEXOS model of each scenario, published as the 2026 ISP Model archive, gives exact retirement dates and the capacity of named solar and wind farms, and the 2026 ISP Hydro traces archive gives hydro inflows.
The ISP traces give demand and renewable output for each historical reference year, and the seasonal timeslice.
The build produces static tables, which list the assets and their fixed attributes, and schedules, which record how those assets change over time.

The [2026 ISP source-data reference](../generated/isp2026/reference/source-data.md) identifies the source files and selections, the [parameters and mappings reference](../generated/isp2026/reference/parameters-and-mappings.md) defines the package conventions, and the [output data model](output-data-model.md) and the [output-tables reference](../generated/isp2026/reference/output-tables.md) describe the resulting tables.
Maintainers can see which source feeds each output table in the [2026 ISP pipeline map](../maintainers/isp2026-pipeline.md).

## Data flow

[![2026 ISP data flow. Five sources, the IASR workbook, Core outlook, PLEXOS model, EV workbook, and ISP traces, feed eleven steps: existing and planned project, network, new entrant, retirement, demand response and EV, data centre, gas, hydrogen, arc furnace, weather, and season. The steps feed the time-static tables and the time-varying schedules.](../assets/isp2026-workflow/data-flow.svg)](../assets/isp2026-workflow/data-flow.svg)

### Existing and planned projects

Existing units are in service from the start of the study.
Committed and anticipated thermal, hydro, and storage projects start on their IASR commissioning date.
A latitude and longitude of 0 in `Generator` mean that ParseISP has no location for the generator, as for Bayswater and most other coal stations.
Every storage row has the coordinates of its bus.
For each named solar or wind farm, built or not yet built, AEMO's PLEXOS model gives the capacity in each financial year and the availability trace (`Rating`).
The rest of the solar and wind capacity in the Core outlook uses the traces of the renewable energy zones (REZs).

The 2026 workbook has no minimum up and down times, so ParseISP takes them from two earlier workbooks:

- **2024 ISP workbook:** `Min Up&Down Times!B8:E25` gives one value for both times (`Min Up/Down Time (h)`).
- **2019 workbook:** `Generation limits!O9:Q69` gives only a minimum up time. ParseISP uses it for stations that the 2024 workbook does not list. Because the 2024 workbook has one value for both times, ParseISP also uses the 2019 up time as the down time.

A station in neither workbook has 0 h for both times, and so does every New Entrant generator.

### Network

IASR gives today's transfer limits, the committed network projects with their service dates, and the upgrade options with the capacity each adds.
The Core outlook gives the financial year in which each upgrade is built on the development path, and the PLEXOS model gives the date in that year.
ParseISP uses 1 July when the model gives no date.

### New entrants

New capacity is the Core outlook's capacity minus the capacity of the units IASR names.
IASR gives the technology, cost, and unit size of each new unit, so new thermal capacity comes in whole units.
New storage is divided between the storage options that AEMO's PLEXOS model allows in that subregion and scenario.
AEMO reduces the storage capacity of new batteries to the average over their life, and ParseISP does the same ([Named BESS and generic new-entrant storage](../concepts.md#Named-BESS-and-generic-new-entrant-storage)).
[2026 ISP build-out defaults](../generated/isp2026/reference/buildout-defaults.md) gives the sources and rules for new thermal generators and storage.
New solar and wind capacity follows the Core outlook, and its output follows the weather traces.
The capacities of rooftop PV and coordinated customer storage also come from the Core outlook.
[Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md) shows how the rooftop PV rows follow the Core outlook and the `PV_TOT` traces.

### Retirements

The Core outlook gives the capacity that each station retires in each financial year, and the IASR closure years show which other stations retire.
The PLEXOS model of each scenario gives the date on which each generating unit and battery retires.

### Demand response and EVs

IASR gives demand response by price band and electric-vehicle (EV) energy by subregion.
The ISP traces give the half-hourly EV charging of each region, and the IASR EV workbook gives the yearly energy of coordinated EV charging.
ParseISP subtracts coordinated EV charging (`EVVPP`, TOU Dynamic in the EV workbook) from `Demand_load`, but not from `Demand_load_modelling`, and writes it to its own [`EVVPP` tables](isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs).

### Weather and seasons

With `reftrace = [5000]`, the default, each financial year has the weather of one historical year, in the sequence that [Creating RefYear5000](#Creating-RefYear5000) shows.
ParseISP combines AEMO's traces of these historical years for demand, coordinated EV charging (`EVVPP`), rooftop PV, solar, and wind.
AEMO publishes the hydro inflow only as RefYear5000, so ParseISP reads this trace for every build.

With a historical year, such as `reftrace = [2017]`, the inflow of one hydrological year repeats in every financial year.
[Table 1 of the 2026 ISP PLEXOS Model Instructions](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6) gives the hydrological year of each reference year, and ParseISP takes its first copy in the trace, starting from FY2025–26.
The hydrological year is the same as the reference year, except that `2015` has the dry year FY2006–07 and `2025` has FY2019–20 ([examples](seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year)).

By default, the inflow differs from AEMO's traces in two ways:

- **Negative inflow:** AEMO's natural inflow traces for Tasmania and Tumut [contain negative values](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Negative-hydro-inflow). ParseISP offsets the negative values with the positive inflow around them, so the total volume stays the same. `net_negative_hydro_inflow = false` keeps AEMO's values.
- **Cascades:** each trace gives only the natural inflow of its own storage, and AEMO's PLEXOS model passes the water released from a storage to the storage below. ParseISP instead gives the lower storage the natural inflow of the storages above it as well, at the efficiency of the lower storage, and adds their volumes to `Generator.emax` of its units. A model that passes water from one station to the next needs `cascade_hydro_inflow = false`, so that it does not count the water twice ([details](../generated/isp2026/reference/hydro-storage-and-cascades.md#How-ParseISP-represents-cascades)).

AEMO applied a climate factor to the hydro inflow of the 2024 ISP and removed it for the 2026 ISP.
`climate_factor_hydro_inflow = true` multiplies the 2026 inflow by the 2024 factor ([details](../api.md#Hydro-climate-factor), [effect](../generated/isp2026/validation/hydro-climate-factor.md)).
ParseISP applies the cascades and the climate factor before it offsets the negative values.

AEMO's Timeslice trace gives the state of each region on each date: hot day, typical summer, or winter.
The state selects the seasonal rating of thermal generators, hydro generators, and storage, and the limits of lines ([Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md)).

### Static tables, then schedules

A build writes the static tables once, and a set of schedules for each reference year and each planning year or date range.
The schedules refer to the assets by ID ([Joining schedules to static tables](../generated/isp2026/tutorials/joining-schedules-to-static-tables.md)).
Only the two demand schedules and the `EVVPP` load schedule change with the probability of exceedance (POE).
`Demand_icl` also has a file for POE10 and a file for POE50, but their values are the same, because AEMO's `ICL` traces are the same for both levels.

## Creating RefYear5000

> "AEMO optimises expansion decisions across multiple historical weather years known as reference years to account for short- and medium-term weather diversity." ([2026 ISP PLEXOS Model Instructions, p. 5](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5))

[![RefYear5000 source weather year for each financial year from 2025–26 to 2050–51, in rows for demand, rooftop PV, solar and wind, and hydro inflow. The sequence repeats every 16 years. Rooftop PV uses 2019 and 2018 in 2039–40 and 2040–41, and hydro uses the 2007 dry year in 2025–26 and 2020 in 2040–41.](../assets/isp2026-workflow/refyear5000.svg)](../assets/isp2026-workflow/refyear5000.svg)

Each financial year takes the traces of one historical financial year.
The sequence follows [2026 ISP PLEXOS Model Instructions, page 6, Table 1](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6) and repeats every 16 financial years from 1 July 2025.
A calendar year therefore switches source on 1 July: in 2030, January–June uses `RefYear2014` (FY2013–14), and July–December uses `RefYear2015` (FY2014–15).
`build_datasets(ISP26(); reftrace = [5000], years = [2030, 2035, 2040])` builds three planning years with this sequence.
[2026 ISP: Solar and wind by reference year](../generated/isp2026/analyses/solar-and-wind-by-reference-year.md) compares the solar and wind output of these years.

| Traces | Source with `reftrace = [5000]` |
| --- | --- |
| Demand, `EVVPP`, and `ICL` | AEMO's traces of each historical year, in the order of Table 1 |
| Utility-scale solar and wind | AEMO's traces of each historical year, in the order of Table 1. [Three wind sites](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Wind-availability-at-three-sites) use AEMO's published `5000` traces, for every `reftrace`. |
| Rooftop PV | AEMO's `PV_TOT` traces of each historical year, in the order of AEMO's published `5000` rooftop PV traces |
| Hydro | AEMO's published `5000` traces. A historical `reftrace` repeats the inflow of one hydrological year from these traces. |
| Gas | AEMO's published `5000` traces, for every `reftrace` |
| Timeslice | AEMO's published `5000` calendar. A [historical `reftrace`](seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) repeats the calendar of one financial year. |

Hydro inflow and rooftop PV use a different historical year from demand in these financial years:

- **Hydro inflow:** FY2025–26 has the inflow of the dry year FY2006–07, which the sequence repeats in FY2041–42. FY2040–41 has the inflow of FY2019–20, because AEMO had no hydrological data for FY2024–25 when it built the model. [Hydro inflow by financial year](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) shows how dry the dry year is.
- **Rooftop PV:** AEMO's published `5000` traces differ from Table 1 in two financial years, and ParseISP follows the traces. FY2039–40 uses FY2018–19 instead of FY2023–24, and FY2040–41 uses FY2017–18 instead of FY2024–25.

AEMO publishes `5000` traces of demand and rooftop PV only for POE10, and no `5000` trace of `EVVPP` or `ICL`, so ParseISP combines the historical traces instead.
They give demand, `EVVPP`, and `ICL` for POE10 and POE50, and `Demand_load_modelling` also for POE90.

For POE10, ParseISP's combined traces are close to AEMO's `5000` traces from FY2026–27 to FY2050–51.
In every half-hour, demand differs by no more than 0.5 MW in each subregion and scenario, and rooftop PV by no more than 1 MW in each area and scenario.
Solar and the other 203 wind sites are the same, apart from rounding.

The 2026 ISP schedules run from 1 July 2026 to 30 June 2050, so 2026 has only July–December, and 2050 has only January–June.

ParseISP keeps each combined year in `Traces/refyear5000/`, for example `demand_scenario2_poe10_2030.parquet`, and later builds use this file again.
A build does not check whether AEMO has replaced a trace on its website.
A build uses the new version only after the older ZIP, CSV, and Parquet files of that trace, and the combined files of the affected years, are deleted.
With a historical reference year, such as `reftrace = [2017]`, demand, `EVVPP`, `ICL`, rooftop PV, solar, and wind come directly from the traces of that year, except for the three wind sites.
Hydro inflow, gas, and the Timeslice calendar still come from the `5000` traces.
