# 2024 ISP preprocessing workflow

ParseISP builds a 2024 ISP dataset from four groups of AEMO material.
The Inputs, Assumptions and Scenarios Report (IASR) workbooks list the existing and planned assets and their parameters.
The Core outlook, published for each scenario, gives the capacity that AEMO's optimal development path, `CDP14`, builds and retires each year.
The PLEXOS model of each scenario, published as the 2024 ISP Model archive, gives hydro inflows and energy limits, the capacity of thermal units and of named solar and wind farms, and the dates on which generators start or retire.
The ISP traces give demand and renewable output for each historical reference year.
Package parameter tables supply values that AEMO's files do not give in ready form, such as hydro station coordinates and scenario mappings, and some minimum up times come from the 2019 IASR workbook.
The build produces static tables, which list the assets and their fixed attributes, and schedules, which record how those assets change over time.

The [2024 ISP source-data reference](../generated/isp2024/reference/source-data.md) identifies the source files and selections, the [parameters and mappings reference](../generated/isp2024/reference/parameters-and-mappings.md) defines the package conventions, and the [output-tables reference](../generated/isp2024/reference/output-tables.md) defines the resulting tables.
Maintainers can see which source feeds each output table in the [2024 ISP pipeline map](../maintainers/isp2024-pipeline.md).
[2024 ISP: Sources, parameters, and mappings](../generated/shared/source-material/coverage-and-ownership.md) lists ParseISP's 2024 ISP parameter files and mappings.

## Data flow

### Existing and planned projects

The [`Existing Gen Data Summary`](../generated/isp2024/reference/sources/inputs_and_assumptions/existing-gen-data-summary.md) worksheet lists the stations, and [`Summary Mapping`](../generated/isp2024/reference/sources/inputs_and_assumptions/summary-mapping.md) gives the identifiers, location, and technology of each one.
`Generator` has one row for each thermal unit (DUID) in [`Seasonal ratings`](../generated/isp2024/reference/sources/inputs_and_assumptions/seasonal-ratings.md), and by default the [identical units of a station share one row](../api.md#Identical-thermal-units-in-one-row).
The capacity of each DUID comes from [`CCGT Unit Max Capacity`](../generated/isp2024/reference/sources/inputs_and_assumptions/ccgt-unit-max-capacity.md) for the combined-cycle stations that AEMO models as separate gas and steam turbines, and from `Max Capacity` × `Units` in AEMO's PLEXOS model for the other thermal units.

Each hydro station is one row, and ParseISP sets its number of units, `n`, such as 8 for Upper Tumut.
The `Storage properties` worksheet gives no capacity or storage for Tumut 3, which it calls `Lower Tumut`, so ParseISP sets both.

The latitude and longitude of thermal stations, hydro stations, pumped hydro, and batteries come from ParseISP.
A latitude and longitude of 0 mean that ParseISP has no location for the asset, as for Bayswater and most other coal stations.

For each named solar or wind farm, including Committed, Anticipated, and Additional projects, AEMO's PLEXOS model gives the capacity in each financial year and the availability trace (`Rating`).
The rest of the solar and wind capacity in the Core outlook uses the traces of the renewable energy zones (REZs).

Minimum up and down times come from two workbooks:

- **2024 ISP workbook:** [`Min Up&Down Times!B8:E25`](../generated/isp2024/reference/sources/inputs_and_assumptions/min-up-down-times.md) gives one value for both times (`Min Up/Down Time (h)`).
- **2019 workbook:** `Generation limits!O9:Q69` gives only a minimum up time (`Min Up Time (hours)`). ParseISP uses it for stations that the 2024 workbook does not list. Because the 2024 workbook has one value for both times, ParseISP also uses the 2019 up time as the down time.

A station in neither workbook has 0 h for both times, and so does every New Entrant generator.

### Network

The 2024 ISP has 12 subregions, and [Parameters and mappings](../generated/isp2024/reference/parameters-and-mappings.md) lists the bus and the NEM region of each one.
[`Network capability`](../generated/isp2024/reference/sources/inputs_and_assumptions/network-capability.md) gives the transfer limits of each flow path, and the `Timings` worksheet of the Core outlook gives the financial year in which each upgrade option is built.
The PLEXOS model gives the date in that year, and ParseISP uses 1 July when the model gives no date.

### New entrants

New thermal capacity is the Core outlook's built capacity minus the two named projects, `Kogan Gas` and `SA Hydrogen Turbine`, in whole units.
New storage is the Core outlook's storage capacity and energy minus the named storage, for each storage class (shallow, medium, and deep).
In Progressive Change, AEMO's PLEXOS model can also build 8-hour pumped hydro in NNSW and CQ from 1 July 2030, and the Core outlook does not say whether new 8-hour storage there is pumped hydro or batteries.
ParseISP treats all of it as batteries.
An optional build-out workbook can add further generator or storage rows after the base tables are built, and [2024 ISP build-out defaults](../generated/isp2024/reference/buildout-defaults.md) gives the field values it fills.

### Retirements

The [`Retirement`](../generated/isp2024/reference/sources/inputs_and_assumptions/retirement.md) worksheet gives the expected closure year of each unit.
AEMO's PLEXOS model of each scenario gives the exact date (`Units`), and ParseISP uses this date.
A station therefore retires unit by unit, and the units that remain keep their own capacity and seasonal ratings.

### Demand response and EVs

The [`DSP`](../generated/isp2024/reference/sources/inputs_and_assumptions/dsp.md) worksheet gives demand response by price band, scenario, region, and season.
The 2023 IASR EV workbook gives vehicle numbers, charging-type shares, and charging profiles.
The [`Sub-regional demand allocation`](../generated/isp2024/reference/sources/inputs_and_assumptions/sub-regional-demand-allocation.md) worksheet splits each region's BEV and PHEV energy among its subregions.

### Weather and seasons

With `reftrace = [4006]`, the default, each financial year has the weather of one historical year, in the sequence that [Creating RefYear4006](#Creating-RefYear4006) shows.
ParseISP combines AEMO's traces of these historical years for demand, rooftop PV, solar, and wind.

AEMO's PLEXOS model gives hydro inflows and annual energy limits in its `Traces/hydro` folder.
A `MonthlyNaturalInflow_*` file has one row per day, and every day of a month has the same value.
The inflow of the Snowy scheme comes from the [`Hydro Scheme Inflows`](../generated/isp2024/reference/sources/inputs_and_assumptions/hydro-scheme-inflows.md) worksheet, for the hydrological year that [Table 1 of the 2024 ISP PLEXOS Model Instructions](../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6) gives for each financial year.
The worksheet has no row for 2022–23, so ParseISP takes this year from the `Natural Inflow` of the `Murray Pondage` and `Tumut Pondage` storages in the PLEXOS model.

With a historical year, such as `reftrace = [2017]`, the inflow of one hydrological year repeats in every financial year.
Table 1 gives the hydrological year of each reference year, and ParseISP takes its first copy in the traces, starting from FY2024–25 ([Hydrological reference years](../generated/isp2024/reference/hydro-parameters-and-constants.md#Hydrological-reference-years)).
The hydrological year is the same as the reference year, except that `2015` has the dry year FY2006–07.

AEMO's traces include its climate factor, and the Snowy values in the worksheet do not, so ParseISP applies the factor to them.
A `4006` build keeps the values of AEMO's traces.
With a historical year, the hydrology stays the same, and only the factor changes between financial years.
`climate_factor_hydro_inflow = false` leaves the factor out ([details](../api.md#Hydro-climate-factor)).

[Hydro parameters and constants](../generated/isp2024/reference/hydro-parameters-and-constants.md) shows how ParseISP divides the Snowy inflow between the stations, with shares from the published size of the dams, and the [2024 ISP overview](isp2024.md#Output-conventions) gives the conversion of inflow to MW.

AEMO's Timeslice trace gives the state of each region on each date: hot day, typical summer, or winter.
The state selects the seasonal rating of thermal generators, hydro generators, and storage, and the limits of lines ([Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md)).

### Static tables, then schedules

The folder `downloadpath` contains AEMO's workbooks, PLEXOS model, and traces.
With `download_from_AEMO = true`, the default, a build first downloads the files that are missing, and with `false` it uses only the files in this folder.

A build writes the static tables once, and a set of schedules for each reference year and each planning year or date range.
The schedules refer to the assets by ID ([Joining schedules to static tables](../generated/isp2024/tutorials/joining-schedules-to-static-tables.md)).
[Building a problem table](../generated/isp2024/tutorials/building-problem-table.md) shows how a year is divided at 1 July, and [2024 ISP: Reading schedules](../generated/isp2024/tutorials/reading-schedules.md) shows how to fill in the dates between rows.

The [Quickstart](../quickstart.md) runs a small build, and the [API reference](../api.md) describes the options.

## Creating RefYear4006

> "AEMO optimises expansion decisions across multiple historical weather years known as “reference years” to account for short- and medium-term weather diversity." ([2024 ISP PLEXOS Model Instructions, p. 5](../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5))

Each financial year takes the traces of one historical financial year.
The sequence follows [2024 ISP PLEXOS Model Instructions, page 6, Table 1](../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6): from 1 July 2029 it repeats every 14 financial years, and the five financial years before it take the last five years of that cycle.
A calendar year therefore switches source on 1 July: in 2030, January–June uses `RefYear2015` (FY2014–15), and July–December uses `RefYear2011` (FY2010–11).
[Parameters and mappings](../generated/isp2024/reference/parameters-and-mappings.md) lists the historical year of each financial year, and [2024 ISP: Solar and wind by reference year](../generated/isp2024/analyses/solar-and-wind-by-reference-year.md) compares the solar and wind output of these years.

| Traces | Source with `reftrace = [4006]` |
| --- | --- |
| Demand | AEMO's traces of each historical year, in the order of Table 1 |
| Utility-scale solar and wind | AEMO's traces of each historical year, in the order of Table 1 |
| Rooftop PV | AEMO's `PV_TOT` traces of each historical year, in the order of Table 1 |
| Hydro | AEMO's published `4006` traces. The Snowy scheme uses the worksheet values for the hydrological years of Table 1, times the climate factor. A historical `reftrace` repeats the inflow of one hydrological year. |
| Timeslice | AEMO's published `4006` calendar. A [historical `reftrace`](seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) repeats the calendar of one financial year. |

AEMO publishes `4006` traces of demand only for POE10 and after the reduction for rooftop PV (`OPSO_MODELLING`), so ParseISP combines the historical traces instead.
They give demand before this reduction, for POE10 and POE50, and rooftop PV separately.

The sequence runs from 1 July 2024 to 30 June 2052, so 2024 has only July–December, and 2052 has only January–June.

ParseISP keeps each combined year in `Traces/refyear4006/`, for example `demand_scenario2_poe10_2030.parquet`, and later builds use this file again.
A build does not check whether AEMO has replaced a trace on its website.
A build uses the new version only after the older ZIP, CSV, and Parquet files of that trace, and the combined files of the affected years, are deleted.
