# AEMO ISP source material

AEMO publishes each ISP as reports, workbooks, PLEXOS models, and traces.
The workbooks are the inputs and assumptions workbook, the electric-vehicle workbook of the Inputs, Assumptions and Scenarios Report (IASR), and the generation and storage outlook, which has one workbook for each scenario and each sensitivity.
The traces are time series, such as demand, solar, wind, and hydro inflow, and the timeslice trace gives the dates of hot days and seasons.
Each page below explains one subject, where AEMO publishes it, and how ParseISP uses it.
[2026 ISP: Source data](../generated/isp2026/reference/source-data.md) lists the 2026 ISP files, worksheets, and reports, and [2024 ISP: Source data](../generated/isp2024/reference/source-data.md) lists those of the 2024 ISP.
[New in 2026 ISP](isp2026-new.md) lists the worksheets and files that the 2026 ISP adds, removes, or renames.

| Subject | What it covers |
| --- | --- |
| [Scenarios and sensitivities](../generated/shared/source-material/scenarios-and-sensitivities.md) | The three scenarios, the sensitivities, and ParseISP's scenario IDs |
| [Existing generation and storage](../generated/shared/source-material/existing-generation-and-storage.md) | Existing, committed, and anticipated units, their capacity, and storage properties |
| [Generator operating assumptions](../generated/shared/source-material/generator-operation.md) | Minimum stable levels, minimum up and down times, and ramp rates |
| [Generator reliability and retirement](../generated/shared/source-material/generator-reliability-and-retirement.md) | Outage rates, repair times, and closure years |
| [Generation and storage outlook](../generated/shared/source-material/generation-and-storage-outlook.md) | The capacity outlook of each scenario and development path |
| [Network and transmission assumptions](../generated/shared/source-material/network-and-transmission.md) | Subregions, flow-path limits, transmission outages, and upgrade options |
| [Renewable energy zones](../generated/shared/source-material/renewable-energy-zones.md) | Zone identifiers, subregions, build limits, and network costs |
| [Demand and distributed resources](../generated/shared/source-material/demand-and-distributed-resources.md) | Demand traces, rooftop PV, PVNSG, and customer batteries |
| [Demand-side participation](../generated/shared/source-material/demand-side-participation.md) | Demand reduction by price band, scenario, region, and season |
| [Electric vehicles](../generated/shared/source-material/electric-vehicles.md) | Vehicle numbers, charging types, consumption, and charging profiles |
| [Hydro inflows and energy constraints](../generated/shared/source-material/hydro-inflows-and-energy-constraints.md) | Scheme inflows and annual energy limits |
| [2024 ISP: Sources, parameters, and mappings](../generated/shared/source-material/coverage-and-ownership.md) | The sources, parameters, and mappings of the 2024 ISP, and the pages on their subjects |

[Trace coverage](trace-coverage.md) describes the time-series traces, and [Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md) describes the seasonal calendars.
The [2026 ISP PLEXOS Model Instructions, pp. 5 and 7](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5) describe the scenario models and trace collections.
