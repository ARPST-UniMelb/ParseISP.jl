# ParseISP.jl

AEMO publishes the Integrated System Plan (ISP) as reports, workbooks, PLEXOS models, capacity outlooks, and time-series traces.
ParseISP.jl turns AEMO's data into tables of generators, storage, lines, and demand for the National Electricity Market (NEM).
ParseISP gives each asset and scenario one ID that is the same in every table, even when the names differ between AEMO's files.

ParseISP supports the 2026 ISP and the 2024 ISP.

## Where to start

| Goal | Start here |
| --- | --- |
| Build a first dataset | [Quickstart](quickstart.md) |
| Run a tutorial or study | [Tutorials and data setup](editions/isp2026-tutorials.md) |
| Work with the 2026 ISP | [2026 ISP](editions/isp2026.md) |
| See what the 2026 ISP changes from the 2024 ISP | [New in 2026 ISP](editions/isp2026-new.md) |
| Understand what AEMO publishes | [AEMO ISP source material](editions/source-material.md) |
| Understand the output tables | [Output data model](editions/output-data-model.md) and [Domain concepts](concepts.md) |
| Work with the 2024 ISP | [2024 ISP](editions/isp2024.md), under Older editions |

## What a build writes

A build writes three kinds of output:

| Output | Content | Examples |
| --- | --- | --- |
| Static tables | One row for each asset, with its fixed parameters | Buses, demand nodes, generators, storage, lines between subregions, and demand-side resources |
| Schedules | The values that change with the scenario and the date | Demand, capacity, number of units, transfer limits, hydro inflow, and demand reductions |
| `Dataset.toml` | The settings of the build | Scenarios, reference years, and planning years or date ranges |

In `Generator_pmax_sched`, `id` identifies the schedule row and `id_gen` identifies the generator.
Joining the schedule to `Generator` on `id_gen` gives the generator's name and bus ID.
[Domain concepts](concepts.md#Dataset-relationships) shows which IDs connect the tables.

## Workflow

1. Choose the scenarios, the planning years or dates, the reference year for the weather, and the demand probability of exceedance (POE).
2. Choose a folder for AEMO's files. The build downloads any required files missing from that folder.
3. Build the static and schedule tables with `build_datasets(ISP26())`.
4. Read [Assumptions and scope](assumptions.md) for the limits of the tables.
5. Select schedule values by `scenario` and `date`. Use the asset or group ID to join the tables.

`years` selects calendar years, and `drange` selects a range of full days.
AEMO gives inputs such as capacity for each financial year, so ParseISP divides the period at each 1 July ([Planning years, date ranges, and the 1 July split](concepts.md#Planning-years,-date-ranges,-and-the-1-July-split)).
The [API reference](api.md) describes `build_datasets`, `build_static_datasets`, and the functions that download AEMO's files.

## Who the package is for

Researchers and model developers can use the tables for optimisation, simulation, reliability studies, and data analysis.
The network represents each subregion as one bus, so a model cannot show congestion within a subregion.
[Assumptions and scope](assumptions.md) explains this limit and the others.

## Source material

AEMO publishes the 2026 ISP files on its [2026 Integrated System Plan page](https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp), and its PLEXOS Model Instructions describe the models and traces ([2026 ISP PLEXOS Model Instructions, p. 5](../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)).
[AEMO ISP source material](editions/source-material.md) explains the data by subject, such as demand, hydro inflow, and outage rates, and says how ParseISP uses it.
