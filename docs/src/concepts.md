# Domain concepts

A ParseISP dataset has two kinds of table: static tables list the assets (such as buses, generators, and lines) with their fixed parameters, and schedules give the values that change with scenario and date.
Models join the tables on shared IDs.
This page describes the 2026 ISP.
The [2024 ISP overview](editions/isp2024.md#Output-conventions) gives the differences of the 2024 ISP.

## Dataset relationships

```text
                         +----------------+
                         |      Bus       |
                         +----------------+
                           ^      ^      ^
                           |      |      |
             +-------------+      |      +-------------+
             |                    |                    |
        +---------+          +-----------+         +-------+
        | Demand  |          | Generator |         |  ESS  |
        +---------+          +-----------+         +-------+
             ^                    ^                    ^
             |                    |                    |
          +-----+          schedule tables      schedule tables
          | DER |                 |
          +-----+                 v
             ^              scenario and time
             |
       schedule tables

Bus <---------------------- Line ----------------------> Bus
                               ^
                               |
                         schedule tables
```

The identifiers in the static tables provide the joins:

- `Demand.id_bus`, `Generator.id_bus`, and `ESS.id_bus` attach assets to a bus.
- `DER.id_dem` attaches a demand-side resource to a demand node, which then identifies its bus.
- `Line.id_bus_from` and `Line.id_bus_to` connect two buses.
- `EVVPP.id_bus` attaches a 2026 ISP coordinated EV charging row to its bus.
- Each schedule uses the ID of its asset together with `scenario` and `date`. Three schedules use the ID of a group instead: the gas offtake site (`id_goft`) in `GasOfftake_limit_sched`, the hydrogen demand (`id_hdem`) in `Electrolyser_energy_sched`, and the region (`id_area`) in `DataCentre_energy_sched`.

## Modelling role of each static table

### `Bus`

A ParseISP bus is an aggregated ISP subregion, not a busbar in a nodal network model.
The latitude and longitude of a bus are one point for drawing maps, and do not show where the network of the subregion is.

### `Demand`

A `Demand` row is the load node of one bus, and its static column `load_` is always zero.
The demand schedules give the load for each scenario, reference year, and probability of exceedance (POE), and [2026 ISP: ParseISP demand schedules](editions/isp2026-demand-schedules.md) explains which one a model reads.

### `DER`

The `DER` table contains demand-side participation and the EV charging that can be reduced, and each row belongs to one `Demand` row.
`DER_pred_sched` gives how much the row can reduce that demand at each time.
Rooftop PV is in `Generator`, and storage is in `ESS`.
[2026 ISP: Demand reductions in `DER`](editions/isp2026-der.md) explains each kind of row and how a model uses it.

### `Generator`

A generator row is a unit of a power station or several identical units, the total wind, utility-scale solar, or rooftop PV of one subregion, or a thermal New Entrant.
The units of a power station can be existing, committed, anticipated, or additional.
The static row records identity, technology, bus, capacity, costs, outage inputs, and unit-commitment parameters.
Schedules give [maximum output, unit count](generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md#When-n-and-pmax-both-change), hydro inflow, and other quantities that change with time or trace.

### `ESS`

An `ESS` row is a battery, pumped hydro, or the coordinated customer batteries and vehicle-to-grid EVs of one subregion.
`pmax` is the discharging power, `lmax` is the charging power, and `emax` is the [energy capacity](generated/isp2026/analyses/winter-energy-limits.md#Storage:-enough-power,-not-enough-energy).
Schedules give the power, energy, number of units, and inflow on each date.

### `Line`

A `Line` row is a corridor between two buses, or an option to expand one, and not a branch of an AC network model.
`Line_fwcap_sched` and `Line_rvcap_sched` give the transfer limit in each direction on each date.
An option has a limit of 0 MW until it is built, but its static `fwcap` and `rvcap` already give its full rating, so a model that reads only the static table counts every option as built.
The columns `r`, `x`, and `voltage` contain the same default in every row, so they cannot describe the lines in a power-flow study.
[Seasonal ratings and timeslices](editions/seasonal-ratings-and-timeslices.md) gives the dates on which seasonal limits apply.

## How schedules change static values

An asset has one static row, and a schedule such as `Generator_n_sched` replaces a value in that row from a given date.
Other schedules, such as `Generator_inflow_sched`, give a quantity that has no static column.
For example, `MP1`, a unit of Mt Piper, retires on 1 July 2035 in Step Change.
`Generator_n_sched` gives 0 units from that date, while the row in `Generator` still has `n = 1`.

An asset can be in service and have no rows in a schedule.
`Generator_n_sched` has no rows for hydro stations such as Murray 1, because their number of units does not change, and the static `n` applies.
A build that leaves an asset type out of `assets` writes no schedules for that type, but still writes its static rows.

[2026 ISP: Joining schedules to static tables](generated/isp2026/tutorials/joining-schedules-to-static-tables.md) shows how to combine the two kinds of table, and the [2026 ISP](generated/isp2026/reference/output-tables.md) and [2024 ISP](generated/isp2024/reference/output-tables.md) output tables list every table and column.

## `active` and `investment` are independent flags

`active` says whether a model uses the row, and it is `true` in every 2026 ISP row that has this column.

`investment` says whether a study may choose to build the asset.
`false` marks a row whose capacity and commissioning dates a model takes as given: every named Generator and ESS row, and the aggregate rows for subregional wind, utility-scale solar, rooftop PV, and coordinated customer storage.
The wind and utility-scale solar rows include New Entrant farms, so those farms are not marked as candidates.
`true` marks a candidate, such as the New Entrant `NQ OCGT Large`, whose size and timing an investment model may choose.
In `Line`, `true` marks an optional augmentation, and `false` marks the existing corridors and the committed or anticipated projects.

Both flags stay the same when an asset enters service or retires, because the schedules show those changes.

## Existing, committed, anticipated, and New Entrant assets

The workbook of AEMO's Inputs, Assumptions and Scenarios Report (IASR) gives each named `Generator` and `ESS` asset a status.
Existing assets are in service, and committed, anticipated, and additional policy-supported projects enter service on their commissioning dates.
A New Entrant is a technology at a location, and AEMO's development path determines how much of it is built and when.

For named generators and storage, static `n` counts the units that the IASR lists as existing, whichever years a build covers.
The number of units on a date is the latest value of `Generator_n_sched` or `ESS_n_sched` on or before that date, in the same scenario.
Where there is no such value, static `n` applies.

| Asset | Example | `investment` | Static `n` | Static `capacity` | What the schedules add |
| --- | --- | --- | --- | --- | --- |
| Existing named asset | `Bayswater` | `false` | Its unit count | Per unit | `n_sched` lowers the count as units retire |
| Committed, anticipated, or additional named asset | `Hunter Power Station` | `false` | 0 | Per unit | `n_sched` sets its unit count on its commissioning date |
| New Entrant thermal | `NQ OCGT Large` | `true` | 0 | Per unit | `Generator_n_sched` gives the units the development path builds |
| New Entrant storage | `CQ Battery - 4h` | `true` | 1 | 0 | The `ESS` power and energy schedules give the MW and MWh built |
| Wind or solar aggregate | `WIND_NQ`, `LSPV_NQ` | `false` | 1 | The existing farms in the subregion | `Generator_capacity_sched` adds committed, anticipated, additional, and New Entrant farms as they are built |
| Rooftop PV aggregate | `RTPV_NQ` | `false` | 1 | AEMO's value for FY2025–26 in Accelerated Transition | `Generator_capacity_sched` gives the capacity of each scenario and financial year |
| Coordinated customer batteries and vehicle-to-grid EVs | `VPP_CER_NQ` | `false` | 1 | AEMO's value for FY2026–27 in Step Change | `ESS_pmax_sched`, `ESS_lmax_sched`, and `ESS_emax_sched` give the MW and MWh of each scenario and financial year |

`Hunter Power Station` shows why the schedule matters.
The IASR lists its two units as committed, so their static `n` is 0, and a model that reads only the static table leaves the station out.
`Generator_n_sched` gives 1 for each unit on 1 January 2030 in every scenario.

An aggregate has `n = 1` because its power and energy already cover the whole row.
A New Entrant battery also has `n = 1`, even at 0 MW and 0 MWh, and its MW and MWh grow as storage is built.

For named generators, `capacity` is the nameplate power of one unit in MW, from the IASR [`Maximum capacity`](generated/isp2026/reference/sources/inputs_and_assumptions/maximum-capacity.md) sheet.
AEMO uses this value for operating costs, and not for dispatch:

> "The operation/dispatch generation limits for each power station are provided by the seasonal ratings, not the below nameplate capacities." (`Maximum capacity!B4`)

The available power of a unit (`pmax`) can therefore be higher or lower than `capacity`.

For existing units, static `pmax` is the highest of AEMO's three ratings for FY2026–27: Summer Peak, Summer Typical, and Winter 2026.
Static `pmax` uses these three ratings whichever years a build covers.
A unit without ratings uses its nameplate power.

Tallawarra has a nameplate of 420 MW and ratings of 435, 440, and 456 MW, so its static `pmax` is 456 MW.
AEMO rates `TORRB1`, a unit of Torrens Island B, at 0 MW in all three seasons, so its static `pmax` is 0 MW, while its `capacity` is still 200 MW.

!!! note "Static `pmax` before commissioning"
    A named unit that is not built yet, or a thermal New Entrant, has its nameplate power as static `pmax`.
    Its static `n` is 0, so it adds 0 MW before commissioning.

A resource adequacy study needs `Generator_pmax_sched` and `ESS_pmax_sched`, which give the available power in each interval and are zero before commissioning.
For capacity planning, `Generator_capacity_sched` and `ESS_capacity_sched` give the installed power of one unit on each date, so the installed power of a row is this value × its number of units.
When only some of the units in a thermal row retire, `Generator_n_sched` falls and the capacity of one unit stays the same.
A wind or solar row has one unit, so its capacity changes instead.
Coordinated customer storage has no rows in `ESS_capacity_sched`, and its power is in `ESS_pmax_sched`.

By default (`generator_grouping = :identical`), thermal units at a site with the same size, ratings, and parameters share one row, and `pmax` is the power of one unit.
The available power of the row is the scheduled `pmax × n`.
For example, the row of Bayswater units 2 to 4 has `n = 3`.
In Accelerated Transition, its scheduled count is 1 at the start of 2030 and 0 from 1 July 2030, when the last unit retires.

## Named BESS and generic new-entrant storage

Batteries lose energy capacity as they age, and AEMO allows for this loss in New Entrant batteries:

> "Battery storage degradation has been factored in by reducing the storage capacity of all new entrant battery storages based on an estimate of the average storage capacity over a battery's 20-year technical life, after considering annual degradation rates and estimated operating levels." ([2025 Inputs, Assumptions and Scenarios Report, p. 143](../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=143))

`ESS_emax_sched` already gives this average energy for New Entrant batteries, so a model that reduces it again counts the ageing twice.
For example, `CSA Battery - 4h` has 506.4 MW at the start of 2030 in Step Change, which is 506.4 MW × 4 h = 2,026 MWh when new.
`ESS_emax_sched` gives 1,742 MWh, which is 86% of the nominal energy.

Static `emax` and `emax_nom` are 0 for these batteries, as all New Entrant storage has static MW and MWh of 0.
`emax_derating_const` gives the reduction to the average, and `emax_derating_ann` gives the loss in each year.
The [2026 ISP](generated/isp2026/reference/output-tables.md#Generic-BESS-energy-derating) and [2024 ISP](generated/isp2024/reference/output-tables.md#Generic-BESS-energy-derating) output tables list both factors for each duration, with their sources.
No schedule applies the annual loss, so a model can calculate ageing itself, starting from the nominal energy, `ESS_capacity_sched` × duration.

Named batteries have the energy that AEMO publishes for them, without this reduction.
For them, and for pumped hydro and coordinated customer storage, the three columns `emax_nom`, `emax_derating_ann`, and `emax_derating_const` are empty.

## Rooftop-PV static `capacity` and `pmax`

AEMO's capacity outlook gives rooftop PV for each scenario and year, but a static row has only one value.
ParseISP uses the "Rooftop and other small-scale solar" of the subregion in Accelerated Transition for FY2025–26 as the static `capacity` and `pmax` of `RTPV_<subregion>` ([Rooftop PV in the Generator tables](generated/isp2026/tutorials/rooftop-pv-generators.md)).
Neither column is the output that is available at a given time.
`Generator_capacity_sched` gives the rooftop PV capacity for each scenario and financial year, and `Generator_pmax_sched` gives the output in MW for each interval.

The static `pmax` of wind and utility-scale solar is also an installed capacity, and only `Generator_pmax_sched` follows the weather.

## Scenarios

AEMO's files use different labels for the same scenario, so ParseISP gives each scenario an ID.
The `scenarios` keyword and the `scenario` column of every schedule use this ID, and [Parameters and mappings](generated/isp2026/reference/parameters-and-mappings.md) lists the labels of each scenario.
In the 2026 ISP, ID 1 is Slower Growth, ID 2 is Step Change, and ID 3 is Accelerated Transition.

## Candidate and optimal development paths

The New Entrants and the optional network upgrades in the schedules are the ones that AEMO's **optimal development path (ODP)** builds in each scenario.
AEMO first makes a shortlist of **candidate development paths (CDPs)**.
A CDP is a "collection of development paths which share a set of potential actionable projects" ([2026 ISP Cost-Benefit Analysis, p. 165](../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=165)).
AEMO compares the CDPs across scenarios and sensitivities, and selects the one that is "optimal and robust to future states of the world" ([p. 166](../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=166)).

In the 2026 ISP, the ODP is `CDP 4` ([p. 162](../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=162)).
ParseISP reads the outlook rows of `CDP4 (ODP)`, and writes the schedules under an `ODP` folder.

## Planning years, date ranges, and the 1 July split

A planning year is a calendar year, so `years = [2030]` gives 1 January to 31 December 2030.
A build writes schedules by planning year or by date range:

| Mode | Keyword | Schedule folder | Split |
|---|---|---|---|
| Planning year | `years = [year]` | `schedule-<year>` | January–June and July–December blocks, except that the first and last scheduled years have one block each |
| Date range | `drange = [(start, end)]` | `schedule-DDMMYYYY-DDMMYYYY` | Only where the range crosses 1 July |

AEMO gives inputs such as demand and capacity for each financial year, so no block crosses 1 July.
The 2026 ISP schedules run from 1 July 2026 to 30 June 2050, so 2026 has only July–December, and 2050 has only January–June.
The planning year sets only the dates.
`reftrace` selects the weather, and `poe` selects the demand level.

## Reference traces

`reftrace` selects the historical weather of a build, including the hot days on which the summer peak ratings apply.
A historical year, such as `reftrace = [2017]`, uses the weather of FY2016–17 for demand, solar, wind, and hydro in every planning year, and its hot days repeat on the same dates ([Repeat one Timeslice reference year](editions/seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year)).
A rolling composite, `5000` in the 2026 ISP, gives each financial year the weather of one historical year, as [Creating RefYear5000](editions/isp2026-preprocessing.md#Creating-RefYear5000) shows.
In 2030, for example, January–June has the weather of FY2013–14, and July–December has the weather of FY2014–15.
In certain financial years, such as FY2040–41, rooftop PV or hydro inflow uses a different historical year from demand, solar, and wind.
With `5000`, a difference between two years can therefore come from the weather as well as from the change in demand and capacity.
A single historical year removes the difference in weather.

## Demand probability of exceedance

`poe` selects how high the peaks of the demand traces are.

> "A 10% POE maximum demand forecast, for example, is expected to be exceeded, on average, one year in 10, while a 90% POE maximum demand forecast is expected to be exceeded nine years in 10." ([Electricity Demand Forecasting Methodology, p. 13](../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=13))

`poe` does not change the weather, which comes from `reftrace`.
AEMO prepares a separate trace for each reference year and POE level:

> "The trace development process is conducted in three passes for each combination of region (or sub-region), historical reference year, forecast year, scenario and POE level" ([p. 61](../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=61))

[Trace coverage](editions/trace-coverage.md#Probability-of-exceedance) shows where AEMO uses each level.

## NEM bus and area model

The 15 subregion buses belong to the five NEM regions, and `Bus.id_area` gives the region of each bus.
This level of detail suits planning studies and data preparation.
The tables have no network inside a subregion, no bus voltages, and no detailed line impedances, so a study of a nodal AC network needs another model ([Assumptions and scope](assumptions.md#Network)).

## Solar and wind classification

Rooftop PV and utility-scale solar both have `Solar` in `Generator.fuel`.
`Generator.tech` separates them, with `RoofPV` and `Utility-scale solar`, and wind has `Wind` in both columns.

## See also

- [Output data model](editions/output-data-model.md) explains the conventions of the output tables.
- The [2026 ISP](generated/isp2026/reference/output-tables.md) and [2024 ISP](generated/isp2024/reference/output-tables.md) output tables list the tables and join keys.
- [Assumptions and scope](assumptions.md) explains what the network, the outage rates, and the prices leave out.
- The [2024 ISP overview](editions/isp2024.md) gives the 2024 ISP scenarios, development path, and reference trace `4006`.
