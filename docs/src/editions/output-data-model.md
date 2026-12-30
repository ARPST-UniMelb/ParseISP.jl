# Output data model

ParseISP writes two kinds of table:

- **A static table** has one row for each asset, such as a generator or a line.
- **A schedule** gives the values that change over time, by scenario and date.

In every schedule, a value applies until the next row of the same asset and scenario.
Each file starts with the values at the start of its period, so it can be read without the earlier files.
An asset without a row on the first date has its static value until its first row.
[Reading schedules](../generated/isp2026/tutorials/reading-schedules.md) shows how to fill in the dates between rows.

[Output tables](../generated/isp2026/reference/output-tables.md) lists every table and column, and the sections below cover the ones that are easy to misread.
This page describes the 2026 ISP. The [2024 ISP overview](isp2024.md#Output-conventions) gives the differences of the 2024 ISP.

## Energy for a day, month, or year

Most schedules give a load, a limit, an inflow, or a number of units, which applies at every time step.
Four schedules give the energy for a whole period instead:

| Schedule | Each value is the energy for | Unit |
| --- | --- | --- |
| `GasOfftake_limit_sched` | One day | GJ |
| `Electrolyser_energy_sched` | One calendar month | MWh |
| `EVVPP_energy_sched` | One financial year | MWh |
| `DataCentre_energy_sched` | One financial year | TWh |

These values also apply until the next row, but fill them forward by day, month, or financial year, and not by half-hour.
For example, domestic hydrogen in Tasmania needs 8,891 MWh in July 2030 in Step Change.
The schedule has no row for August, so August needs another 8,891 MWh.

Each value is for the whole period, even when the file covers only part of it.
The row on 1 January 2042 gives the energy for all of FY2041–42, not for the six months that remain.

## Value of lost load

`Demand.voll` is the cost of load shedding in \$/MWh.
ParseISP sets it to the value of customer reliability (VCR) that AEMO uses for the NEM region of each demand row, because AEMO values load shedding with the VCR:

> "VCRs are used in cost benefit analysis to quantify market benefits arising from changes in involuntary load shedding when comparing investment options." ([2025 Inputs, Assumptions and Scenarios Report, p. 158](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=158))

The inputs workbook gives the VCR of each region in real 2025 dollars, from \$19,296/MWh in TAS to \$36,356/MWh in VIC ([`Financial parameters`](../generated/isp2026/reference/sources/inputs_and_assumptions/financial-parameters.md)).
AEMO's 2026 ISP PLEXOS models use the same values, rounded to 1 \$/MWh, as the `VoLL` of each region.

`Demand.price_cap` is the NEM market price cap for FY2026–27, [\$23,200/MWh](https://www.aemc.gov.au/sites/default/files/2026-02/Schedule%20of%20reliability%20settings%20-%202026-27%20financial%20year.pdf), which is the same in every region.
The AEMC once called this cap VoLL ([reliability terminology](https://www.aemc.gov.au/media/60555)).
The cap is lower than the VCR of every region except TAS, so a model that uses the cap as the cost of load shedding sheds load at a lower price than AEMO's models do in the other four regions.
AEMO's PLEXOS models leave the `Price Cap` of each region at the PLEXOS default, 1E+30 \$/MWh, which is no cap in practice.

## Reference nodes

AEMO gives demand-side participation and interconnector losses for each region, and not for each subregion.
ParseISP places both on the bus that contains the region's reference node, which is SQ, SNW, MEL, CSA, or TAS ([Regional reference nodes](isp2026-demand-schedules.md#Regional-reference-nodes)).
`Bus.ref` is `true` for these five buses, and `Demand.icl` is `true` for their demand rows.

## Line transfer limits

On a Hot Day in 2030, up to 5,325 MW can flow from South East Victoria (SEV) to Greater Melbourne and Geelong (MEL), and up to 7,100 MW can flow the other way.
The −1,775 MW in [`Network capability!M60`](../generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md#Committed-project-transfer-capability-uplift) is the [reduction in the limit towards Melbourne](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Network) from 7,100 to 5,325 MW.

The workbook and [ParseISP's line schedules](../generated/isp2026/tutorials/reading-schedules.md#Line-transfer-limits) give both limits as non-negative values in MW.
If flow is positive from `id_bus_from` to `id_bus_to`, the bounds are ``-\mathrm{rvcap} \leq \mathrm{flow} \leq \mathrm{fwcap}``, or −7,100 to +5,325 MW in this example.

## Demand

[ParseISP demand schedules](isp2026-demand-schedules.md#Choosing-demand-schedules) shows which schedules each kind of model reads.
The static columns `Demand.load_`, `EVVPP.lmax`, and `EVVPP.energy` are always zero, because the values are in the schedules.

## Annual data-centre energy

`DataCentre_energy_sched` gives AEMO's forecast of the electricity use of data centres in each NEM region, in TWh per financial year ([`Data Centre Forecasts`](../generated/isp2026/reference/sources/inputs_and_assumptions/data-centre-forecasts.md)).
AEMO forecasts data centres as part of business demand ([Electricity Demand Forecasting Methodology, p. 9](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=9)), so the demand schedules already contain this energy.
The forecast shows how much of the demand comes from data centres.
[What the remainder contains](../generated/isp2026/reference/demand-components.md#What-the-remainder-contains) lists the other loads in the same part of AEMO's demand, and [Other demand-side outputs](isp2026-demand-schedules.md#Other-demand-side-outputs) shows which ParseISP outputs are already in the demand schedules.

## Electrolysers and arc furnaces

Electrolysers in the 2026 ISP have two loads:

- **The flexible load** makes the hydrogen. AEMO models it as "additional flexible demand that has to meet energy consumption targets over a specified time period" ([2025 ISP Methodology, p. 14](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=14)), and the period is a calendar month.
- **The baseload** runs the rest of the plant. The inputs workbook describes it as "assumed continuous load in addition to the hydrogen electricity demand" ([`Other hydrogen assumptions!B33`](../generated/isp2026/reference/sources/inputs_and_assumptions/other-hydrogen-assumptions.md)).

`Electrolyser.type` is `DOMESTIC` or `COMMODITIES` for the flexible rows, and `BASELOAD` for the baseload rows.

| Schedule | Value | Use |
| --- | --- | --- |
| `Electrolyser_energy_sched` | Electricity for each hydrogen demand (`id_hdem`) in a calendar month, in MWh: hydrogen (Mt) × electricity rate (kWh/kg) | The flexible electrolysers with the same `id_hdem` use this energy together, at times that the model chooses |
| `Electrolyser_lmax_sched` | Maximum load of each flexible electrolyser, in MW: `Max Load` in AEMO's PLEXOS models | Power limit of each flexible electrolyser |
| `Electrolyser_load_sched` | Baseload of each renewable energy zone (REZ), in MW: 5.4% of the maximum load of its flexible electrolysers | Add it to demand in every half-hour, as in [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md) |

!!! note "Baseload is not part of the monthly energy"
    `Electrolyser_load_sched` does not count toward `Electrolyser_energy_sched`.
    Only the flexible electrolysers, within `Electrolyser_lmax_sched`, deliver the monthly energy; the baseload is an additional load.
    Do not also add the 5% auxiliary load that the [`Auxiliary`](../generated/isp2026/reference/sources/inputs_and_assumptions/auxiliary.md#New-entrant-auxiliary-load) sheet gives for `Alkaline Electrolyser`; the 2026 ISP PLEXOS models give electrolysers no auxiliary load.

The hydrogen demands follow the subregions and REZs of the PLEXOS models, which differ from the inputs workbook in two places ([Known issues in AEMO inputs](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Demand)).

Arc furnaces that make green steel are a separate, constant load.
`Demand_furnace_sched` gives it in MW for each subregion, and no demand schedule contains it.

### Monthly hydrogen energy

> "Domestic hydrogen is not assumed to be seasonal, as there is minimal use in residential and commercial sectors." (2026 inputs workbook, [`Hydrogen monthly profiles`](../generated/isp2026/reference/sources/inputs_and_assumptions/hydrogen-monthly-profiles.md))

`Electrolyser_energy_sched` therefore divides the hydrogen of each financial year between the months in two ways:

| Hydrogen | Share of the financial year in each month |
| --- | --- |
| Domestic | Days in the month ÷ days in the financial year |
| Green commodities | The monthly profile in the same sheet |

## Gas and steam generators

For each row of `Generator`, `tech` names the machine, and `type` names the kind of plant.

| Plant | Row | `tech` | `type` |
| --- | --- | --- | --- |
| Combined cycle, listed by turbine | Gas turbine | `GT` | `CCGT-GT` |
| | Steam turbine | `ST` | `CCGT-ST` |
| Combined cycle, listed as one plant | Whole plant | `CCGT` | `CCGT` or `CCGT with CCS` |
| Open-cycle gas turbine | Gas turbine | `OCGT` | `OCGT (small GT)` or `OCGT (large GT)` |
| Gas-fired steam turbine | Steam turbine | `ST` | `GPST` |

AEMO lists six combined-cycle stations by turbine: Condamine A, Darling Downs, Osborne, Pelican Point, Tamar Valley, and Townsville.
The rows of each station have the same `Generator.name`.

Newport and Torrens Island B are the gas-fired steam turbines.
The `Technology Type` column of the 2026 [`Summary Mapping`](../generated/isp2026/reference/sources/inputs_and_assumptions/summary-mapping.md) sheet calls them `CCGT - Steam Turbine`, but neither station has a gas turbine, and other columns of the same sheet call them `Gas-powered steam turbine`.

## Installed and available capacity

`Generator_capacity_sched` and `ESS_capacity_sched` give installed capacity.
`ESS_capacity_sched` has no rows for coordinated customer storage (`VPP_CER_<subregion>`), and `ESS_pmax_sched` gives the power of this storage on each date.
`Generator_pmax_sched` and `ESS_pmax_sched` give the power that is available on each date, after seasonal ratings and weather.
`ESS_lmax_sched` gives the charging power of storage, which does not change with the season.

A `Generator` row can contain several identical units, and its schedules give the MW of one unit.
For the power of the whole row, multiply by the number of units in `Generator_n_sched`, as [Capacity, unit count, and seasonal pmax](../generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md) shows.

The columns for battery degradation, `ESS.emax_nom`, `ESS.emax_derating_ann`, and `ESS.emax_derating_const`, have values only for [new batteries that are not named projects](../concepts.md#Named-BESS-and-generic-new-entrant-storage).
For all other storage, the three columns are empty, not zero.

## Hydro inflow schedules

`Generator_inflow_sched` and `ESS_inflow_sched` give water as power, in MW for one unit.
Multiply by the number of units and the hours to get [energy](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md).

AEMO models hydro generators with one of two methods ([2025 ISP Methodology, p. 32](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=32)), so the MW have two meanings:

| AEMO's method | AEMO's input | Value (MW) |
| --- | --- | --- |
| "Storage management": the model decides when to use the water in each storage | Natural inflow trace, in m³/s | Water flowing into the storage: flow × `Efficiency Incr` in AEMO's PLEXOS model (MW per m³/s), divided between the units of the storage by capacity, or by `emax` in `ESS` |
| "Energy constraints", which "place maximum annual, monthly or seasonal energy limits on individual generators" | Annual energy limit (`MaxEnergyYear`), in GWh | Average power that uses the whole limit: limit × 1,000 ÷ hours in the financial year |

[Hydro storage and cascades](../generated/isp2026/reference/hydro-storage-and-cascades.md) gives the method of each station.

- **Stations with both inputs:** AEMO publishes an inflow trace and an annual limit for some stations, and ParseISP uses only the trace.
- **Annual limits:** treat the limit as an energy budget for the financial year, and not as a limit on the power in each hour. A calendar year overlaps two financial years, so its schedule contains two limits.
- **Gaps:** a gap in an inflow trace takes the previous value.
- **Historical reference years:** with a historical `reftrace`, the same [hydrological year](isp2026-preprocessing.md#Weather-and-seasons) repeats in every financial year.

By default, the 2026 ISP inflow differs from AEMO's traces in two ways:

- **Negative inflow:** ParseISP offsets negative values with the positive inflow around them ([Negative hydro inflow](../api.md#Negative-hydro-inflow)).
- **Cascades:** Murray 2, Upper Tumut 2, and Tumut 3 also receive the inflow of the stations above them ([Hydro cascades](../api.md#Hydro-cascades)). A model that passes water from one station to the next needs `cascade_hydro_inflow = false`, so that it does not count the water twice.

AEMO applied a climate factor to the hydro inflow of the 2024 ISP and removed it for the 2026 ISP, and ParseISP follows each edition by default ([Hydro climate factor](../api.md#Hydro-climate-factor)).
