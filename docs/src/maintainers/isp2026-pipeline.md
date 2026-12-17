# 2026 ISP pipeline map

This page maps each source of the 2026 ISP build to the static tables and schedules it feeds.
The [preprocessing workflow](../editions/isp2026-preprocessing.md) gives the data flow and shows how the RefYear5000 traces are assembled.
Use [2026 ISP source data](../generated/isp2026/reference/source-data.md) for file, worksheet, range, key, field, and unit details, and the [output data model](../editions/output-data-model.md) and [2026 ISP output tables](../generated/isp2026/reference/output-tables.md) for the output tables.

## PLEXOS model reads

ParseISP downloads the 2026 ISP PLEXOS models from AEMO, but limits its dependence on them under three rules in case future model archives change or become unavailable:

1. Where a committed table can replace a model read, the build reads the table. `scripts/generate_vre_rating_traces.jl` writes one, `ISP26_VRE_RATING_TRACES`.
2. Where such a table would be too complex, the build reads the model. These reads add detail to data the other sources already give, such as PLEXOS retirement dates in place of IASR closure years.
3. A build that reads the model must still run without it, using what the IASR workbook, Core outlook, and traces give, such as the IASR closure years, with the smallest change in its results.

Rule 3 is not met: every step with an entry in the PLEXOS model column below needs the model.

## Source to table

[![Matrix of 2026 ISP sources against static tables and schedules. The IASR workbook feeds the Bus, Line, Generator, storage, and gas tables and every schedule except gas limits. The EV workbook feeds the coordinated EV charging and demand-response schedules. The 2019 and 2024 IASR workbooks feed thermal generators. The Core outlook feeds solar, wind, and storage rows and the thermal, solar and wind, storage, and line schedules. The PLEXOS model feeds the gas tables and the thermal, hydro, solar and wind, and storage schedules. ISP traces feed the demand, coordinated EV charging, thermal, hydro, solar and wind, storage, line, and gas-limit schedules. ParseISP conventions define the Bus, Demand, coordinated EV charging, and demand-response rows.](../assets/isp2026-workflow/source-to-table.svg)](../assets/isp2026-workflow/source-to-table.svg)

Each dot marks a source that contributes to that part of the dataset.
The table below says what each source contributes, step by step.

## What each source contributes

| Step | IASR workbook | Core outlook | PLEXOS model | Other sources | Result |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Existing units | List of existing generators and storage, with their parameters | – | Named thermal `Max Capacity` (when `Units` = 1) and pumped-hydro `Pump Load` | 2024 IASR workbook: minimum up and down times; 2019 IASR workbook: minimum up times | Generator and storage rows |
| Committed and anticipated units | Commissioning date for each thermal, hydro and storage unit | – | Named thermal `Max Capacity` (when `Units` = 1; sets Dubbo GT to 180 MW) and pumped-hydro `Pump Load` | – | Unit enters service on that date |
| Retirements | Confirms stations Core does not list | Confirms which stations retire | Each retiring unit and its date | – | Units leave service on those dates |
| New thermal generators | New-entrant technologies, costs and unit sizes | Total capacity by region and year | – | – | New capacity = Core total − IASR named units, in whole units |
| New storage | Candidate storage projects and their properties | Total storage power and energy by year | – | 2025 Inputs, Assumptions and Scenarios Report: battery degradation derating | New storage = Core total − IASR named storage, shared among candidates |
| Solar and wind farms | Named farms, built or not yet built, and renewable energy zones | Capacity by region and zone, by year | Each named farm's capacity by year; offshore wind build limits for fixed and floating turbines | ISP traces for solar and wind; `ISP26_VRE_RATING_TRACES`, the trace each named farm's PLEXOS `Rating` names | Capacity follows Core; each named farm takes its own trace and the rest the REZ traces; offshore wind fills the fixed limit before floating, because fixed costs less per MWh; output follows the weather traces |
| Rooftop solar and home batteries | Home battery properties | Rooftop solar and home battery capacity by year | – | ISP traces for rooftop solar | Capacity follows Core; output follows the weather traces |
| Network | Transfer limits, committed projects and upgrade options | When each upgrade is built | Regional timeslice tags for forward and reverse flow | ISP timeslice trace: regional state dates | Line limits change as projects and upgrades arrive |
| Demand response and EVs | Demand response by price band; EV energy and each subregion's EV energy share | – | Fixed Summer/Not Summer timeslice tags for DSP | EV workbook: charging profiles, vehicle numbers and the TOU Dynamic charging share | Demand response, EV charging available for reduction, and financial-year `EVVPP` energy |
| Demand | Regional reference nodes | – | – | ISP traces: subregional demand, and regional `EVVPP` and `ICL` | Two half-hourly demand schedules for each subregion, the `ICL` schedule on each region's reference-node bus, and the `EVVPP` load and charging-limit schedules |
| Hydrogen and arc furnaces | Hydrogen by subregion and its monthly profile, electrolyser electricity rate and balance of plant, and green-steel electricity | – | Electrolysers, their REZ, node, hydrogen demand and `Max Load` | – | `Electrolyser` rows, the electrolyser power-limit, baseload and monthly energy schedules, and arc-furnace load |
| Hydro | Existing hydro schemes | – | Storage memberships, volumes, efficiencies, and cascades | 2026 ISP hydro trace archive: water inflows and annual energy limits | Inflows for hydro generators and pumped hydro |
| Seasonal ratings | Summer and winter ratings of named assets, and technology percentages for new entrants | – | Regional timeslice tags | ISP timeslice trace: when each season applies | Thermal, hydro, and storage ratings switch with the season |

Core outlook values come from the selected development path, which is the optimal development path by default.
[Creating RefYear5000](../editions/isp2026-preprocessing.md#Creating-RefYear5000) describes the RefYear5000 selection for each trace family.
The [seasonal-rating calendars](../editions/seasonal-ratings-and-timeslices.md) explain the IASR, Timeslice, and PLEXOS definitions and their application to Line, generator, storage, and DSP schedules.

## Diagram source

The diagrams on this page and the preprocessing workflow are SVG files generated by `docs/src/assets/isp2026-workflow/render.py`.
Edit the script and run `python3 render.py` in that folder to regenerate them; it needs no third-party packages.
