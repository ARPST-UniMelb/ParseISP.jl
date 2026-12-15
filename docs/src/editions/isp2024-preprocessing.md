# 2024 ISP preprocessing workflow

ParseISP builds a 2024 ISP dataset from four groups of AEMO material.
The Inputs, Assumptions and Scenarios Report (IASR) workbooks list the existing and planned assets and their parameters.
The Core outlook, published for each scenario, gives the capacity that AEMO's optimal development path, `CDP14`, builds and retires each year.
The PLEXOS model of each scenario, published as the 2024 ISP Model archive, gives hydro inflows and energy limits.
The ISP traces give [demand and renewable output](../generated/isp2024/analyses/demand-stress-low-solar.md) for each historical reference year.
Package parameter files in `src/parameters/` supply mappings and schedules that no AEMO table gives in ready form, and minimum up times also come from the 2019 IASR workbook.
The build produces static tables, which list the assets and their fixed attributes, and schedules, which record how those assets change over time.

The [2024 ISP source-data reference](../generated/isp2024/reference/source-data.md) identifies the source files and selections, the [parameters and mappings reference](../generated/isp2024/reference/parameters-and-mappings.md) defines the package conventions, and the [output-tables reference](../generated/isp2024/reference/output-tables.md) defines the resulting tables.
Maintainers can follow the same workflow at function level in the [2024 ISP pipeline map](../maintainers/isp2024-pipeline.md).
[AEMO ISP source coverage and ownership](../generated/shared/source-material/coverage-and-ownership.md) lists every parameter file and mapping.

## Data flow

### Existing and planned projects

The [`Existing Gen Data Summary`](../generated/isp2024/reference/sources/inputs_and_assumptions/existing-gen-data-summary.md) worksheet has one row per station, and [`Summary Mapping`](../generated/isp2024/reference/sources/inputs_and_assumptions/summary-mapping.md) gives the identifiers, locations, and technologies that align it with the other worksheets.
Each thermal station becomes one `Generator` row per DUID on [`Seasonal ratings`](../generated/isp2024/reference/sources/inputs_and_assumptions/seasonal-ratings.md), sized from [`CCGT Unit Max Capacity`](../generated/isp2024/reference/sources/inputs_and_assumptions/ccgt-unit-max-capacity.md) for combined-cycle units and from 2024 PLEXOS `Max Capacity` × `Units` otherwise; identical units at a station share one row under the default grouping.
Hydro stations keep one `Generator` row whose `n` counts their units from `ParseISP.PROPERTIES_BY_STATION`, which also supplies station coordinates; `ParseISP.databess` and `ParseISP.PARAMETERS_BY_PUMPED_STORAGE` supply the battery and pumped-hydro values that the workbook does not give.
Named solar and wind farms, including Committed, Anticipated, and Additional projects, take their PLEXOS capacity in each financial year and the trace their PLEXOS `Rating` names. The rest of the Core outlook's solar and wind capacity takes the REZ traces.

Minimum up and down times come from `Min Up&Down Times!B8:E25` of the [2024 workbook](../generated/isp2024/reference/sources/inputs_and_assumptions/min-up-down-times.md), with `Generation limits!O9:Q69` of the 2019 IASR workbook for units it does not list.
The build writes the same value to `up_time` and `down_time`.
The 2024 table gives one shared `Min Up/Down Time (h)` per unit, while the 2019 table gives only `Min Up Time (hours)`. Using the 2019 up time as the down time is a ParseISP decision based on that shared 2024 column.

### Network

The package mappings `ParseISP.BUS_NAMES` and `ParseISP.AREA_BY_BUS` give the 12 subregions and their NEM regions.
[`Network capability`](../generated/isp2024/reference/sources/inputs_and_assumptions/network-capability.md) gives the transfer limits of each flow path, and the `Timings` worksheet of the Core outlook gives when each upgrade option is built.

### New entrants

New thermal capacity is the Core outlook's built capacity, in whole units.
New storage is reconstructed from the Core outlook's storage capacity and energy, by duration.
An optional build-out workbook can add further generator or storage rows after the base tables are built, and [2024 ISP build-out defaults](../generated/isp2024/reference/buildout-defaults.md) gives the field values it fills.

### Retirements

The [`Retirement`](../generated/isp2024/reference/sources/inputs_and_assumptions/retirement.md) worksheet gives each unit's expected closure year.
Exact scenario dates come from the effective-dated `Units` records in each released PLEXOS model.
Each thermal unit's count falls to 0 on its own date, so a station retires unit by unit; surviving units keep their own nameplate MW and seasonal ratings.
The Core retirement outlook gives annual station totals for coal generation; the PLEXOS model supplies dates within each financial year.

### Demand response and EVs

IASR gives demand response by price band, scenario, region, and season, which the [`DSP`](../generated/isp2024/reference/sources/inputs_and_assumptions/dsp.md) worksheet page describes.
The 2023 IASR EV workbook gives vehicle numbers, charging-type shares, and charging profiles, and `ParseISP.EV_2024_VEHICLE_NUMBER_VALUE_COLUMN_BY_SHEET` maps its four vehicle-number worksheets.
The [`Sub-regional demand allocation`](../generated/isp2024/reference/sources/inputs_and_assumptions/sub-regional-demand-allocation.md) worksheet splits each region's BEV and PHEV energy among its subregions.

### Weather and seasons

The `RefYear4006` traces give each planning year the weather of one historical year, as [Creating RefYear4006](#Creating-RefYear4006) shows.
ParseISP assembles demand, rooftop PV, solar, and wind from the ISP reference-year traces.

Hydro inflows come from the PLEXOS model's `Traces/hydro` folder.
A `MonthlyNaturalInflow_*` file has one row per day, and every day of a month carries the same value.
The Snowy scheme comes from the workbook `Hydro Scheme Inflows` block, by Table 1's hydrological year. The block has no 2022-23 row, so that year reads the `Natural Inflow` of the `Murray Pondage` and `Tumut Pondage` storages in the PLEXOS model file.
A single-reference-year build reads the hydrological year Table 1 pairs with that year, as [Hydro parameters and constants](../generated/isp2024/reference/hydro-parameters-and-constants.md) shows.
The package mappings `ParseISP.TRACE_FILE_BY_HYDRO_STATION`, `ParseISP.CONSTRAINT_BY_HYDRO_STATION`, `ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO`, and `ParseISP.SNOWY_HYDRO_GROUPS` assign the inflow files and energy constraints to generators, map the scenarios, and group the Snowy scheme, with dam shares from published dam data.
The [2024 ISP overview](isp2024.md#Output-conventions) gives the inflow conversions.

The ISP Timeslice trace says when each region is in its hot-day, summer, or winter state, which switches thermal generators, hydro generators, and storage between their seasonal ratings and sets line limits, as [Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md) describes.

### Static tables, then schedules

`downloadpath` is the root that holds the workbooks, extracted model material, outlook workbooks, and traces.
With `download_from_AEMO = true`, ParseISP downloads the configured sources first, and with `false` it starts from the files already there.
Either way the build extracts the archives and writes the Core outlook tables it reads to condensed files under `Auxiliary/`.

Static tables are built once for each call to `ParseISP.build_ISP24_datasets`.
Schedules are built for each requested planning year or date range, split at 1 July as [Building a problem table](../generated/isp2024/tutorials/building-problem-table.md) shows, and refer to static assets by identifier.
[2024 ISP: Reading schedules](../generated/isp2024/tutorials/reading-schedules.md) shows how to read them.

| Control | Stage | Behaviour |
| --- | --- | --- |
| `download_from_AEMO` | Source acquisition | Downloads configured sources when enabled; extraction and preprocessing continue in either mode. |
| `write_traces` | Dataset construction | Controls heavy schedule calculation and writing, not source preparation. `false` omits whole trace-dependent tables and retains selected independent schedules; `request.effective_tables` lists the tables written. |

The [Quickstart](../quickstart.md) shows the public controls in a small build, and the [API reference](../api.md) defines their call signatures.

## Creating RefYear4006

Each planning year runs from 1 July to 30 June and takes the traces of one historical financial year.
The sequence follows [2024 ISP PLEXOS Model Instructions, page 6, Table 1](../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6): from 1 July 2029 it repeats every 14 planning years, and the five planning years before it take the last five years of that cycle.
A calendar year therefore switches source on 1 July: in 2030, January–June uses `RefYear2015` (FY2014–15), and July–December uses `RefYear2011` (FY2010–11).
[Parameters and mappings](../generated/isp2024/reference/parameters-and-mappings.md) lists the year for each planning year, and [2024 ISP: Reference trace 4006](../generated/isp2024/analyses/reference-trace-4006.md) explains its planning-horizon composition.

| Family | Source for `reftrace = 4006` |
| --- | --- |
| Operational demand | Historical demand traces, selected with the reference-year clock; scenario, POE, and subregion stay separate |
| Utility solar and wind | [Historical availability traces](../generated/isp2024/analyses/seasonal-renewable-extremes.md), selected with the same clock |
| Rooftop PV | Historical `PV_TOT` traces in the demand archives, selected with the same clock |
| Hydro | AEMO's published `4006` traces; the Snowy scheme from the workbook block by Table 1's hydrological year |
| Timeslice | AEMO's published `4006` calendar. A [historical `reftrace`](seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) repeats the selected regional calendar template. |

Composition selects existing model dates without interpolation or resampling.
The sequence runs from 1 July 2024 to 30 June 2052, so a 2024 request returns July–December only and a 2052 request January–June only.

CSV and Parquet sources use the same selection plan.
ParseISP prepares only the required historical years, composes the traces when a build reads them, and caches each composed year under `Traces/refyear4006/`, partitioned by family and target year, demand also by scenario and POE, and rooftop PV by scenario.
Existing caches are reused, so delete the relevant cache files after replacing a constituent source.
Rows keep `source_file`, `source_row`, and `source_reference_year`, while the requested identity and output paths stay `4006`.
