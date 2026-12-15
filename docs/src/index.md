# ParseISP.jl

AEMO publishes the Integrated System Plan (ISP) as reports, workbooks, model archives, outlooks, and time-series traces.
ParseISP.jl reads that material and builds connected power-system tables for downstream optimisation, simulation, reliability, and data-analysis workflows.
It reconciles scenarios, gives every asset one identifier, aligns schedules with Australian financial years, and links each time-varying schedule to its static asset.

ParseISP supports the 2026 ISP and the 2024 ISP.

## Choose an entry point

| Reader intent | Start here |
| --- | --- |
| Build a first dataset | [Quickstart](quickstart.md) |
| Run a tutorial or study | [Tutorials and data setup](editions/isp2026-tutorials.md) |
| Work with the 2026 ISP | [2026 ISP](editions/isp2026.md) |
| See what the 2026 ISP changes from the 2024 ISP | [New in 2026 ISP](editions/isp2026-new.md) |
| Understand what AEMO publishes | [AEMO ISP source material](editions/source-material.md) |
| Understand the output tables | [Output data model](editions/output-data-model.md) and [Domain concepts](concepts.md) |
| Work with the 2024 ISP | [2024 ISP](editions/isp2024.md), under Older editions |

## Output model

A ParseISP build produces three connected forms of information:

| Dataset layer | What it provides | Typical use |
| --- | --- | --- |
| Static asset tables | Buses, demand nodes, generators, storage, transmission corridors, and demand-side resources | Define the assets and their fixed parameters |
| Schedule tables | Scenario- and time-dependent demand, capacity, unit count, transfer limit, inflow, and DER values | Show how the system changes across a study period |
| Scenario and time metadata | Scenario identifiers, planning years or date ranges, reference trace, and financial-year blocks | Keep schedules comparable and reproducible |

A schedule is read together with its static table through the asset identifier, `scenario`, and `date`, not as an asset inventory of its own.

## Workflow

1. Select the scenarios, planning years or date ranges, reference trace, and demand probability of exceedance (POE).
2. Download and extract the source material, or point the build at an existing download.
3. Build the static and schedule tables with `build_ISP26_datasets`.
4. Review the [assumptions and scope](assumptions.md) and the mappings that affect the study.
5. Join schedules to static assets by identifier, `scenario`, and `date`.

`build_ISP26_datasets` and `build_ISP24_datasets` accept whole planning years through `years` or full-day windows through `drange`.
ParseISP splits a requested period at 1 July, so each block matches the financial years of the ISP inputs.
The [API reference](api.md) documents both builders, the static-only builders, the problem-table helpers, and the download helpers.

## Who the package is for

ParseISP is for researchers and model developers who need a structured ISP NEM planning dataset before running a downstream model.
It keeps the ISP scenario, planning period, reference trace, POE, and asset identity distinct.
Users still review the aggregated network, the package mappings, the source vintage, the reliability assumptions, and technology caveats before treating the data as study-ready.

## Source material

AEMO publishes the ISP material on its [2026 Integrated System Plan page](https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp), which ParseISP's downloader targets.
The PLEXOS model instructions describe the scenario models and traces ([2026 ISP PLEXOS Model Instructions, p. 5](../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)).
The [source-material guide](editions/source-material.md) organises the workbooks by subject and keeps reports, source workbooks, package mappings, and generated datasets distinct.
