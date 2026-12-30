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

[![Matrix of 2026 ISP sources against static tables and schedules. The IASR workbook feeds the Bus, Line, Generator, storage, and gas tables and every schedule except gas limits. The EV workbook feeds the coordinated EV charging schedules. The 2019 and 2024 IASR workbooks feed thermal generators. The Core outlook feeds solar, wind, and storage rows and the thermal, solar and wind, storage, and line schedules. The PLEXOS model feeds the gas tables and the thermal, hydro, solar and wind, and storage schedules. ISP traces feed the demand, coordinated EV charging, demand-response, thermal, hydro, solar and wind, storage, line, and gas-limit schedules. ParseISP conventions define the Bus, Demand, coordinated EV charging, and demand-response rows.](../assets/isp2026-workflow/source-to-table.svg)](../assets/isp2026-workflow/source-to-table.svg)

Each dot marks a source that contributes to that part of the dataset.
The table below says what each source contributes, step by step.

## What each source contributes

| Step | IASR workbook | Core outlook | PLEXOS model | Other sources | Result |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Existing units | List of existing generators and storage, with their parameters | – | Named thermal `Max Capacity` (when `Units` = 1) and pumped-hydro `Pump Load` | 2024 IASR workbook: minimum up and down times; 2019 IASR workbook: minimum up times | Generator and storage rows |
| Committed and anticipated units | Commissioning date for each thermal, hydro and storage unit | – | Named thermal `Max Capacity` (when `Units` = 1; sets Dubbo GT to 180 MW) and pumped-hydro `Pump Load` | – | Unit enters service on that date |
| Retirements | Closure years, which show the retiring stations that the Core outlook does not list | Capacity that each station retires in each financial year | Date on which each generating unit and battery retires | – | Units leave service on those dates |
| New thermal generators | New-entrant technologies, costs and unit sizes | Total capacity by region and year | – | – | New capacity = Core total − IASR named units, in whole units |
| New storage | Candidate storage projects and their properties | Total storage power and energy by year | – | 2025 Inputs, Assumptions and Scenarios Report: battery degradation derating; `ISP26_NEW_ENTRANT_STORAGE_OPTIONS`, the storage options that the PLEXOS models allow in each subregion | New storage = Core total − IASR named storage, shared among these options |
| Solar and wind farms | Named farms, built or not yet built, and renewable energy zones | Capacity by region and zone, by year | Each named farm's capacity by year; offshore wind build limits for fixed and floating turbines | ISP traces for solar and wind; `ISP26_VRE_RATING_TRACES`, the trace of each named farm in the PLEXOS models (`Rating`) | Capacity follows Core; each named farm takes its own trace and the rest the REZ traces; offshore wind fills the fixed limit before floating, because fixed costs less per MWh; output follows the weather traces |
| Rooftop solar and coordinated customer storage | Home battery properties | Rooftop solar and coordinated customer storage capacity by year | – | ISP traces for rooftop solar | Capacity follows Core; output follows the weather traces |
| Network | Transfer limits, committed projects and upgrade options | Financial year in which each upgrade is built | Date in that financial year on which the limit of the corridor changes | ISP timeslice trace: regional state dates | Line limits change as projects and upgrades arrive |
| Demand response and EVs | Demand response by price band; EV energy and each subregion's EV energy share | – | – | ISP traces: regional `EV`; EV workbook: BEV and PHEV consumption and the TOU Dynamic charging share | Demand response, EV charging available for reduction, and financial-year `EVVPP` energy |
| Demand | Regional reference nodes | – | – | ISP traces: subregional demand, and regional `EVVPP` and `ICL` | Two half-hourly demand schedules for each subregion, the `ICL` schedule on each region's reference-node bus, and the `EVVPP` load and charging-limit schedules |
| Hydrogen and arc furnaces | Hydrogen by subregion, the monthly profile of green-commodities hydrogen, electrolyser electricity rate and balance of plant, and green-steel electricity | – | Electrolysers, their REZ, node, hydrogen demand and `Max Load` | – | `Electrolyser` rows, the electrolyser power-limit, baseload and monthly energy schedules, and arc-furnace load |
| Gas | Pipelines, processing plants, storage, and basins | – | – | ISP traces: daily gas limits, in the `Traces/gas` folder of each scenario's model; `GAS2026_OFFTAKE_GENERATORS`, the generators of each gas zone in the PLEXOS models | Gas tables and the daily gas limit of each zone |
| Data centres | Forecast of the electricity use of data centres in each region | – | – | – | Annual energy of data centres in each region |
| Hydro | Existing hydro schemes | – | Volume, efficiency, and generators of each storage | 2026 ISP hydro trace archive: water inflows and annual energy limits; `HYDRO2026_CASCADE_DOWNSTREAM`, the storages that receive water from another storage in the PLEXOS models | Inflows and storage energy for hydro generators, and inflows for pumped hydro |
| Seasonal ratings | Summer and winter ratings of named assets, and technology percentages for new entrants | – | – | ISP timeslice trace: when each season applies | Thermal, hydro, and storage ratings switch with the season |

Core outlook values come from the selected development path, which is the optimal development path by default.
[Creating RefYear5000](../editions/isp2026-preprocessing.md#Creating-RefYear5000) describes the RefYear5000 selection for each trace family.
The [seasonal-rating calendars](../editions/seasonal-ratings-and-timeslices.md) explain the IASR, Timeslice, and PLEXOS definitions and their application to Line, generator, storage, and DSP schedules.

## Hydrogen compared with AEMO's other sources

ParseISP groups hydrogen demand as the PLEXOS models do, so the totals differ slightly from the IASR and the Core outlook:

- Green commodities in South Australia are split 10:30:50:10 between REZs S1, S3, S5, and S7, as in PLEXOS. The IASR gives no split.
- Domestic hydrogen energy in PLEXOS differs from the IASR by −0.89% to +1.14% in a financial year.
- The monthly energy plus the constant load is 0.007% to 1.41% below the Core outlook's `Electrolyzer Load`.
- The maximum load of each subregion and use is at least the Core outlook's `Electrolyzer Capacity`. The largest difference is 0.74 MW, for domestic hydrogen in Slower Growth from FY2029–30 to FY2031–32.

## Diagram source

The diagrams on this page and the preprocessing workflow are SVG files generated by `docs/src/assets/isp2026-workflow/render.py`.
Edit the script and run `python3 render.py` in that folder to regenerate them; it needs no third-party packages.
