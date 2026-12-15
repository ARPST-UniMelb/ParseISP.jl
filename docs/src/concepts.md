# Domain concepts

A ParseISP dataset is a connected data model, not a set of independent CSV files.
Static tables hold **assets**, with stable identities and mostly fixed parameters, and **schedules** record how selected asset quantities change with scenario and time.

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
- Each schedule uses the corresponding asset identifier together with `scenario` and `date`.

## Modelling role of each static table

### `Bus`

A ParseISP bus is an aggregated ISP subregion, not a busbar in a nodal network model.
Demand, generators, storage, and lines all attach to buses.
Each bus has one representative coordinate for maps, not a network geometry.

### `Demand`

A demand row is a load node on a bus, with its identity and demand flags.
The demand schedules give its load for each scenario, trace, and POE, and [2026 ISP: Demand schedules](editions/isp2026-demand-schedules.md) explains which one a model reads.

### `DER`

The `DER` table holds demand-side participation and EV rows linked to demand nodes, and `DER_pred_sched` gives the predicted quantity of each row over time.
Rooftop PV is in `Generator`, and storage is in `ESS`.
[2026 ISP: Demand reductions in `DER`](editions/isp2026-der.md) explains each kind of row and how a model uses it.

### `Generator`

A generator row is an existing unit, an aggregated renewable resource, or a new-entrant build.
The static row records identity, technology, bus, capacity, costs, outage inputs, and unit-commitment parameters.
Schedules give [maximum output, unit count](generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md#When-n-and-pmax-both-change), hydro inflow, and other quantities that change with time or trace.

### `ESS`

An `ESS` row is a battery, pumped-hydro, or other storage asset on a bus.
The static row records discharge power, charging power, [energy capacity](generated/isp2026/analyses/winter-energy-limits.md#Storage:-enough-power,-not-enough-energy), efficiency, reliability, and services, and schedules change the power, energy, unit count, and inflow over time.

### `Line`

A line row is an aggregated transfer corridor, or an augmentation option, between two buses, not an AC branch model.
Forward and reverse capacity schedules change its transfer limits over the horizon.
[Seasonal ratings and timeslices](editions/seasonal-ratings-and-timeslices.md) gives the dates on which seasonal limits apply.

## Why static tables and schedules are separate

```text
static row     = asset identity + stable parameters
schedule row   = scenario + timestamp + changing value
complete state = static row + applicable schedule overlays
```

Stable fields are stored once, and schedules hold only the quantities that change, so the asset stays the same while its scheduled value changes.
The [output data model](editions/output-data-model.md) lists the tables and their relationships, and [2026 ISP: Joining schedules to static tables](generated/isp2026/tutorials/joining-schedules-to-static-tables.md) joins them.

A missing schedule row does not always mean that an asset is absent.
The static value may apply, no change may be scheduled in that period, or the build may have skipped trace-dependent schedules.

## `active` and `investment` are independent flags

`active` says only whether the model uses the row.

`investment` is the build role. `false` marks a named asset whose capacity and commissioning date the model takes as given, which is every named Generator and ESS row. `true` marks a generic buildout candidate, such as a reconstructed ODP thermal New Entrant row, whose amount or timing the optimisation may choose.

Neither flag changes at commissioning or retirement.

## Existing, committed, anticipated, and New Entrant assets

The IASR classifies named `Generator` and `ESS` assets by status. Existing assets are in service. Committed, anticipated, and additional assets enter service on their commissioning dates. The 2024 IASR calls the last category Additional projects and the 2026 IASR calls it Additional policy-supported projects.

A New Entrant represents a technology at a location. The development path determines how much capacity to build and when.

Named generators and storage have `active = true` and `investment = false`. Their static `n` counts the units the IASR lists as existing. This count is the same for every simulation year.
For a particular date, use the latest unit count on or before that date in the scenario's `Generator_n_sched` or `ESS_n_sched`. If no entry applies, use static `n`.

| Asset | Example | `investment` | Static `n` | Static `capacity` | What the schedules add |
| --- | --- | --- | --- | --- | --- |
| Existing named asset | `Bayswater` | `false` | Its unit count | Per unit | `n_sched` lowers the count as units retire |
| Committed, anticipated, or additional named asset | `Kurri Kurri OCGT` (2024 ISP), `Hunter Power Station` (2026 ISP) | `false` | 0 | Per unit | `n_sched` sets its unit count on its commissioning date |
| New Entrant thermal | `NQ OCGT Large` | `true` | 0 | Per unit | `Generator_n_sched` gives the units the development path builds |
| New Entrant storage | `CQ Battery - 4h` | `true` | 1 | 0 | The `ESS` power and energy schedules give the MW and MWh built |
| Wind or solar aggregate | `WIND_NQ`, `LSPV_NQ` | `false` | 1 | The existing farms in the subregion | `Generator_capacity_sched` adds committed, anticipated, additional, and New Entrant farms as they are built |

The 2024 IASR lists `Tallawarra B` as committed for February 2024, so its static `n` is 0. In the 2030 Step Change schedule, `Generator_n_sched` gives 1 on 1 January because the unit has already entered service.

An aggregate counts as one because its power and energy values already cover the whole row. For example, a New Entrant battery has `n = 1` even at 0 MW and 0 MWh. As storage is built, its MW and MWh change while `n` stays at 1.

For named generators, `capacity` is the nameplate power per unit in MW from the IASR `Maximum capacity` sheet. The IASR uses nameplate power for operating costs and seasonal ratings for dispatch. A unit's available power (`pmax`) can therefore exceed or fall below `capacity`.

For existing units, static `pmax` is the highest of three IASR ratings (Summer Peak, Summer Typical, and Winter) for a fixed financial year. ISP 2024 uses FY2024-25 with Winter 2024. ISP 2026 uses FY2026-27 with Winter 2026. An unrated unit uses its nameplate power.

In ISP 2026, Tallawarra has a 420 MW nameplate and ratings of 435, 440, and 456 MW, so its static `pmax` is 456 MW. Torrens Island B unit `TORRB1` has three zero ratings, so its static `pmax` is 0 MW and its `capacity` remains 200 MW.

!!! note "Static `pmax` before commissioning"
    An unbuilt named unit or thermal New Entrant keeps its rated power as the static `pmax` fallback. Its static `n` is 0, so it contributes 0 MW before commissioning.

For resource adequacy studies, use `Generator_pmax_sched` and `ESS_pmax_sched` for availability at each interval. They hold zero before commissioning. For capacity planning, `Generator_capacity_sched` and `ESS_capacity_sched` record changes in installed power, including partial retirements.

With `generator_grouping = :identical` (the default), identical thermal units at a site share one row. Multiply the available power per unit by the installed count at that interval (`pmax × n`). The scheduled count falls to zero when the last unit retires.

## Named BESS and generic new-entrant storage

Named BESS rows use the source `emax` directly, and their `emax_nom`, `emax_derating_ann`, and `emax_derating_const` fields stay null unless a source gives a nominal and effective energy split.

Generic New Entrant BESS rows have static `emax` and `emax_nom` of 0, as all New Entrant storage has static MW and MWh of 0. `ESS_emax_sched` holds AEMO's effective energy, and nominal energy on each date is `ESS_pmax_sched` × duration.
The [2026 ISP](generated/isp2026/reference/output-tables.md#Generic-BESS-energy-derating) and [2024 ISP](generated/isp2024/reference/output-tables.md#Generic-BESS-energy-derating) output tables give each edition's factors by duration and their sources.

`emax_derating_ann` stores the annual degradation and `emax_derating_const` the constant reduction.
`ESS_emax_sched` applies the effective fraction to the ODP stock, and no schedule applies the annual degradation, so a downstream model can build its own ageing trajectory from the nominal energy, `ESS_pmax_sched` × duration.

Apply the factor once, to the generic BESS candidates only, and not to named BESS, pumped hydro, VPP and CER aggregates, or Core residual inputs.
Other ESS rows leave the three fields missing.

## Rooftop-PV static `capacity` and `pmax`

Each `RTPV_<subregion>` row takes its static `capacity` and `pmax` from one Core capacity outlook cell, in the 2026 ISP "Rooftop and other small-scale solar" in Accelerated Transition for 2025-26, as [Rooftop PV in the Generator tables](generated/isp2026/tutorials/rooftop-pv-generators.md) shows.
The value is the same in every scenario and is not available output.
`Generator_capacity_sched` gives rooftop PV capacity for each scenario and financial year, and `Generator_pmax_sched` gives its output in MW for each interval.
Utility-scale wind and solar rows carry installed capacity in `pmax`.
Every VRE row needs its weather profile for the requested window, and a consumer must report a missing profile rather than use the static value.

## Scenarios

The `scenarios` keyword selects ParseISP's numeric scenario IDs.
Source files use different labels for the same scenario, so ParseISP reconciles them and writes the numeric ID in every schedule.
In the 2026 ISP, ID 1 is Slower Growth, ID 2 is Step Change, and ID 3 is Accelerated Transition.

## Candidate and optimal development paths

A **candidate development path (CDP)** groups development paths that share a set of potential actionable projects. AEMO evaluates a shortlist of CDPs across scenarios and sensitivities before selecting an **optimal development path (ODP)**. The ODP is therefore a selected development path for one ISP edition, not an identifier that can be carried unchanged into another edition. The 2026 ISP glossary defines CDP on [p. 165](../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=165) and ODP on [p. 166](../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=166).

For the 2026 ISP, AEMO identifies `CDP 4` as the ODP ([2026 ISP Cost-Benefit Analysis, p. 162](../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=162)), and ParseISP reads the outlook rows of `CDP4 (ODP)`.
Schedules are written under an `ODP` folder.

## Planning years, date ranges, and the 1 July split

A build writes schedules by planning year or by date range:

| Mode | Keyword | Schedule folder | Split |
|---|---|---|---|
| Planning year | `years = [year]` | `schedule-<year>` | January–June and July–December blocks, except that the first and last scheduled years have one block each |
| Date range | `drange = [(start, end)]` | `schedule-DDMMYYYY-DDMMYYYY` | Only where the range crosses 1 July |

The split matches each block with the source inputs of its Australian financial year.
The 2026 ISP schedules run from 1 July 2026 to 30 June 2050.
The planning year selects the schedule period only, not the reference trace, the POE, or the ISP edition.

## Reference traces

`reftrace` selects the reference-weather trace and the regional Timeslice calendar.
A historical selection such as `reftrace = [2017]` repeats that year's demand, solar, and wind weather and the selected [regional calendar template](editions/seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) in every planning year.
A rolling composite, `5000` in the 2026 ISP, gives each planning year the weather of one historical year, as [Creating RefYear5000](editions/isp2026-preprocessing.md#Creating-RefYear5000) shows.
The composite reuses historical years, but `2017` and `5000` stay different trace identifiers, and neither selects a development path.
Comparisons that ignore the paired weather year mix planning-year effects with weather-year effects.

## Demand probability of exceedance

`poe` selects the demand probability-of-exceedance series.
For annual peak demand, 10% POE means a 10% chance that the year's peak demand exceeds the stated level ([2024 ISP Consultation Summary Report, p. 60](../../data/ISP24/pisp-reports/2024-isp-consultation-summary-report.pdf#page=60)).
A `poe` value does not select weather conditions, a planning year, or a development path.
[Trace coverage](editions/trace-coverage.md#Probability-of-exceedance) gives AEMO's use of each POE.

## NEM bus and area model

ParseISP represents the NEM through ISP subregional buses and NEM market areas.
The 2026 ISP has 15 subregions in five areas.
This suits aggregated planning studies and data preparation.
It has no intra-subregion topology, bus voltages, detailed line impedances, or the constraints of a nodal AC network model.

## Solar and wind classification

Classify variable renewable rows by `Generator.tech`, not `Generator.fuel`, because `tech` separates rooftop PV from utility-scale solar.

## See also

- [Output data model](editions/output-data-model.md) lists the tables, join keys, and conventions.
- [Assumptions and scope](assumptions.md) explains the limits of the aggregated network and static reliability treatment.
- The [2024 ISP overview](editions/isp2024.md) gives the 2024 ISP scenarios, development path, and reference trace `4006`.
