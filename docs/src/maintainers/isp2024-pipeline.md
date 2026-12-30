# 2024 ISP pipeline map

This page maps each source of the 2024 ISP build to the static tables and schedules it feeds.
The [preprocessing workflow](../editions/isp2024-preprocessing.md) gives the data flow and shows how the RefYear4006 traces are assembled.
Use [2024 ISP source data](../generated/isp2024/reference/source-data.md) for file, worksheet, range, key, field, and unit details, and the [output data model](../editions/output-data-model.md) and [2024 ISP output tables](../generated/isp2024/reference/output-tables.md) for the output tables.

## PLEXOS model reads

Every 2024 ISP build reads the `2024 ISP Model` folder, extracted from `2024-isp-model.zip`.
Each scenario has its own model, `2024 ISP <scenario> Model.xml`, beside its `Traces/hydro` folder.
`scripts/generate_vre_rating_traces.jl` writes the trace that each named solar or wind farm uses into the committed table `ISP24_VRE_RATING_TRACES`, so a build reads the table for these names.

## What each source contributes

| Step | IASR workbook | Core outlook | PLEXOS model | Other sources | Result |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Existing units | List of existing generators and storage, with their parameters; `CCGT Unit Max Capacity` for the combined-cycle stations with separate gas and steam turbines | – | `Max Capacity` × `Units` of the other thermal units, with dated changes such as Mt Piper `MP2` rising to 690 MW on 1 July 2027; pumped-hydro `Pump Load` of Wivenhoe and Shoalhaven | 2019 IASR workbook: minimum up times | Generator and storage rows, with one row for each thermal DUID and each hydro station before identical units share a row |
| Committed and anticipated units | Generators that commission after 2020 or have no date, and the commissioning date of each battery | – | `Units` start date of these generators; pumped-hydro `Pump Load` of Snowy 2.0 | – | Unit enters service on that date |
| Retirements | Closure years, and the unit IDs of each solar and wind farm | – | `Units` retirement date of each thermal, solar, wind, and battery unit | – | Units leave service on those dates; a solar or wind farm leaves on its last unit's date |
| New thermal generators | New-entrant technologies, costs and unit sizes | Total capacity by region and year | – | – | New capacity = Core built capacity − `Kogan Gas` and `SA Hydrogen Turbine`, in whole units |
| New storage | Candidate storage projects and their properties | Total storage power and energy by year | Average energy of a New Entrant battery over its life | – | New storage = Core total − IASR named storage, for each storage class |
| Solar and wind farms | Named farms, built or not yet built, and renewable energy zones | Capacity by region and zone, by year | Each named farm's capacity by year; offshore wind build limits | ISP traces for solar and wind; `ISP24_VRE_RATING_TRACES` | Capacity follows Core; each named farm takes its own trace and the rest the REZ traces; offshore wind uses only the fixed (`WFX`) traces, because the model allows no floating capacity |
| Rooftop solar and coordinated customer storage | Home battery properties | Rooftop solar and coordinated customer storage capacity by year | – | ISP traces for rooftop solar | Capacity follows Core; output follows the weather traces |
| Network | Transfer limits, committed projects and upgrade options | Financial year in which each upgrade is built (`Timings`) | Date in that financial year on which the limit of the corridor changes | ISP timeslice trace: regional state dates | Line limits change as projects and upgrades arrive |
| Demand response and EVs | Demand response by price band; each subregion's share of EV energy | – | – | 2023 IASR EV workbook: vehicle numbers, charging-type shares, and charging profiles | Demand response in one subregion of each region (SQ, SNW, VIC, TAS, and CSA), and EV charging available for reduction |
| Demand | – | – | – | ISP traces: subregional demand | One half-hourly demand schedule for each subregion and POE |
| Hydro | Hydro schemes, Snowy inflow, and the hydro climate factor | – | Monthly natural inflow and annual energy limit traces in `Traces/hydro`; the Snowy inflow of 2022–23 | – | Inflows for hydro generators and pumped hydro |
| Seasonal ratings | Summer and winter ratings of named assets, and technology percentages for new entrants | – | – | ISP timeslice trace: when each season applies | Thermal, hydro, and storage ratings switch with the season |

Core outlook values come from the optimal development path, `CDP14`.
[Creating RefYear4006](../editions/isp2024-preprocessing.md#Creating-RefYear4006) describes the RefYear4006 selection for each trace family.
The [seasonal-rating calendars](../editions/seasonal-ratings-and-timeslices.md) explain the IASR, Timeslice, and PLEXOS definitions and their application to Line, generator, storage, and DSP schedules.

## Differences between the IASR and the PLEXOS model

- **Darling Downs:** the IASR gives the gas turbine `DDPS1_GT1` 121.5 MW and the steam turbine `DDPS1_ST` 280 MW, and the PLEXOS models give the two values the other way round. ParseISP uses the IASR values.
- **Floating offshore wind:** the `Build limits` worksheet gives limits for floating turbines, such as 5,000 MW in V7 and 3,330 MW in V8, and the PLEXOS models set `Max Units Built` to 0 for all of them. ParseISP follows the models.
- **Solar and wind capacity:** the Core totals count existing farms at their PLEXOS capacity, so ParseISP uses the PLEXOS capacity of each named farm. Step Change wind in SNSW, for example, is 1,850.1 MW in FY2024–25 in the Core outlook, compared with 1,873.8 MW in the IASR.
