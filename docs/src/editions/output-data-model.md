# Output data model

A ParseISP build writes static asset tables and time-varying schedule tables, as CSV, Arrow, or both.

Static tables give the identity and fixed attributes of buses, demand nodes, distributed energy resources, generators, storage, and lines.
Schedule tables give the quantities that change with scenario and time, keyed by the asset identifier, `scenario`, and `date`.
[Domain concepts](../concepts.md) explains how the two relate.
The [2026 ISP preprocessing workflow](isp2026-preprocessing.md) and the [2026 ISP pipeline map](../maintainers/isp2026-pipeline.md) show which source feeds each table.
This page describes the 2026 ISP build; the [2024 ISP overview](isp2024.md#Output-conventions) lists where the 2024 ISP build differs.

## Demand VOLL convention

`Demand.voll` is the NEM market price cap (MPC) in the first year of the edition's schedules, a package convention that no ISP workbook gives.
The AEMC uses MPC for the cap once called VoLL ([reliability terminology](https://www.aemc.gov.au/media/60555)), and for 1 July 2026 to 30 June 2027 it is [\$23,200/MWh](https://www.aemc.gov.au/sites/default/files/2026-02/Schedule%20of%20reliability%20settings%20-%202026-27%20financial%20year.pdf).

## Reference-node buses and interconnector losses

`Bus.ref` is true on each region's reference-node bus, SQ, SNW, MEL, CSA, and TAS, from the regional reference nodes table on the inputs workbook's `Network representation` sheet.
Each region's demand-side participation (DSP) `DER` rows sit on this bus.

AEMO publishes the inter-regional loss estimate (`ICL`) per region only, so `Demand_icl_poe<poe>_sched` covers the demand rows on the `ref` buses, and `Demand.icl` is true on those rows.

## Demand and coordinated EV charging

The build writes `Demand_load_poe<poe>_sched`, `Demand_load_modelling_poe<poe>_sched`, and `Demand_icl_poe<poe>_sched`, and the coordinated EV charging (`EVVPP`) table with its load, energy, and power schedules.
`EVVPP.lmax` and `EVVPP.energy` are nominal zeros, like `Demand.load_`, and the schedules give the values.
[2026 ISP: Demand schedules](isp2026-demand-schedules.md) defines each schedule and lists which combination a model reads.

## Annual data-centre energy

With `assets = [:Demand]` (also selected by default), the 2026 ISP build writes `DataCentre_energy_sched.csv` and/or `.arrow` alongside the other schedules in `ODP/ref<reftrace>/schedule-<tag>/`.
The source is the Inputs and Assumptions workbook's [`Data Centre Forecasts`](../generated/isp2026/reference/sources/inputs_and_assumptions/data-centre-forecasts.md) sheet.
The columns are `id,id_area,scenario,date,value`; `id_area` uses the same NEM region IDs as `Bus.id_area`.
No static DataCentre table is required.
`value` retains the source's **TWh per financial year**, unlike the MWh used by storage and EV energy schedules.
The forecast is independent of weather reference year and demand POE and has no POE filename suffix.
The [Electricity Demand Forecasting Methodology, p. 9](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=9) lists data centres as a business segment of the consumption forecast, so the 2026 demand schedules already include this load.
This schedule reports it separately and is not added to or subtracted from demand; adding it to the demand schedules would count it twice.

Each output window is independently usable: its first row for each area/scenario is at the resolved window start, carrying the annual budget already in force.
The date may therefore be in any month.
Subsequent rows contain only changed values at financial-year boundaries inside the window; equal consecutive values are coalesced.
A boundary exactly at the window start determines the seed once, and an internal `Problem` boundary does not require another seed when the value is unchanged.
Historical events before the window are not included, and separate windows each receive their own initial seed.

For a slice from 15 March to 10 September 2027, the March seed carries the full FY 2026–27 budget, followed by the FY 2027–28 budget at 1 July if its value differs.
An August–September slice needs only an August seed carrying the applicable budget.
Partial-year slices do not prorate annual totals.
When consecutive financial years have the same budget, the absence of a July change row does not combine their budgets: determine the financial year from the query timestamp.
Forward-filled values remain annual-budget parameters; summing them across time steps does not give consumed energy.
Deriving interval consumption or average MW requires an additional load-shape assumption.

The reader retains FY 2025–26 to 2054–55, while ordinary model exports follow the 2026 ISP horizon, 1 July 2026 to 30 June 2050, and the requested scenarios/windows.
Missing required budgets fail with source context rather than using zero or a static default.

## Electrolysers and arc furnaces

With `assets = [:Electrolyser]` (also selected by default), the 2026 ISP build writes the static `Electrolyser` table and three schedules.
`Electrolyser` has one row per electrolyser in the 2026 ISP PLEXOS models: 26 `BASELOAD`, 27 `DOMESTIC`, and 24 `COMMODITIES`.
`id_rez` gives the electrolyser's renewable energy zone (REZ), `id_bus` the node it draws from, and `id_hdem` the hydrogen demand a flexible electrolyser serves.
Each REZ with electrolysers has exactly one `BASELOAD` row, so for baseload `id_ely` and `id_rez` map one to one.
Several REZs share one bus; [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md#Electrolyser-baseload-by-REZ) sums the baseload per bus and shows the REZs on each bus.
Several flexible electrolysers can serve one hydrogen demand, and one demand can span several buses.

| Schedule | Key | Value | Source |
| --- | --- | --- | --- |
| `Electrolyser_lmax_sched` | `id_ely`, flexible rows | Maximum load, MW per financial year | PLEXOS `Max Load`. Summed per subregion and use, it is at least the Core `Electrolyzer Capacity`, and up to 0.74 MW larger in Slower Growth domestic FY2029-30 to FY2031-32. Core has no REZ split |
| `Electrolyser_load_sched` | `id_ely`, baseload rows | Fixed load, MW per financial year | IASR balance of plant, 5.4% of the REZ's flexible `lmax` |
| `Electrolyser_energy_sched` | `id_hdem` | Electricity to consume in the calendar month, MWh | IASR hydrogen (Mt) × Alkaline electrolyser rate (kWh/kg) × IASR monthly profile, then fitted within `lmax` (below) |

!!! note "Baseload is not part of the monthly energy"
    `Electrolyser_load_sched` does not count toward `Electrolyser_energy_sched`.
    Only the flexible electrolysers, within `Electrolyser_lmax_sched`, deliver the monthly energy; the baseload is an extra load on top.

`Electrolyser_load_sched` is only the fixed (baseload) part of electrolyser load.
It is a constant demand: each MW value holds until the next row of the same `id_ely`, and [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md) expands it to half-hours and adds it to the demand schedules.
The flexible part is not a fixed series: a model dispatches each flexible electrolyser within its `Electrolyser_lmax_sched`, so that the electrolysers sharing an `id_hdem` together consume that month's `Electrolyser_energy_sched`.
The 2026 ISP PLEXOS models apply the same split, with baseload as a `Fixed Load` and each hydrogen demand as a monthly energy constraint.

The hydrogen demands follow the PLEXOS models, which differ from the IASR in three places:

- The IASR gives domestic hydrogen for GG and MEL, but no electrolyser serves them. Their hydrogen is in the CQ and WNV domestic demands, as in PLEXOS.
- SA green-commodities hydrogen is consumed in REZs S1, S3, S5, and S7, split 10:30:50:10 as in PLEXOS. The IASR gives no REZ split.
- The monthly values follow the IASR monthly profile, [fitted within `lmax`](#Fitting-monthly-energy-within-lmax). PLEXOS instead splits each financial year by the days in each month, so its monthly domestic energy differs by −10.2% to +7.7% per month and −0.89% to +1.14% per financial year.

IASR export hydrogen is zero in every 2026 scenario, so no hydrogen demand serves export.
Per financial year, `Electrolyser_energy_sched` plus the baseload energy is 0.007% to 1.41% below the Core `Electrolyzer Load` in all three scenarios.

With `assets = [:Demand]`, the build also writes `Demand_furnace_sched`: the IASR electricity of arc furnaces for green steel as MW per financial year, keyed on the `id_dem` of each subregion with green-steel electricity.
The 2026 ISP PLEXOS models represent each arc furnace as a fixed load at its subregion's node; it is not an electrolyser and has no hydrogen demand.
No POE applies.

Like `DataCentre_energy_sched`, each window's first row carries the value in force at the window start, and later rows give changes only.

### Fitting monthly energy within `lmax`

With the IASR monthly profile, some months need more energy than the hydrogen demand's electrolysers can supply.
In 635 of the 12,408 non-zero demand-months across the three scenarios from FY2026-27 to FY2049-50, a month's energy divided by its hours exceeds the summed `lmax` of the demand's electrolysers, by up to 10%, mostly in February, November, and September.
No financial year's energy exceeds the summed `lmax` × the year's hours.
PLEXOS's own monthly values never exceed its `Max Load`, because they are almost flat across the year.

After applying the IASR profile, ParseISP fits each hydrogen demand's months within its `lmax`, one month at a time from July to June:

1. A month above the summed `lmax` × its hours is capped at that value.
2. The excess moves to the months 1, 2, … away within the same financial year, split evenly between the earlier and later month, each capped at its spare `lmax` × hours; whatever one side cannot take goes to the other.

Each financial year's energy is unchanged, and months that already fit keep their IASR value unless they receive excess.
No AEMO source gives this rule, and it assumes hydrogen can move between months, which the PLEXOS monthly equality constraint does not allow.

## Gas and steam generator labels

`Generator.fuel` is `Gas` for natural gas, from the `Fuel type` column of the inputs workbook's Summary Mapping sheet.

A gas turbine (GT) burns gas and drives its generator directly, and a steam turbine (ST) runs on steam from a boiler or a heat-recovery steam generator.
A combined-cycle gas turbine (CCGT) plant raises that steam from the exhaust of its gas turbines, so it always has a gas-turbine stage and a steam-turbine stage.
`Generator.tech` names the technology of the equipment in a row, and `Generator.type` names its plant configuration.

| Generator row | Equipment in the row | `tech` | `type` |
|---|---|---|---|
| Gas-powered steam turbine, such as Newport and Torrens Island B | Gas-fired boiler driving a steam turbine | `ST` | `GPST` |
| Gas-turbine stage of a combined cycle | Gas turbine whose exhaust raises steam for the steam stage | `GT` | `CCGT-GT` |
| Steam-turbine stage of a combined cycle | Steam turbine driven by gas-turbine exhaust heat | `ST` | `CCGT-ST` |
| Whole combined-cycle plant | Both stages | `CCGT` | Plant type, such as `CCGT` or `CCGT with CCS` |
| Other generators, such as OCGT and coal | As published | Edition technology label | Edition type label |

### Combined-cycle stages

The inputs workbook publishes six combined-cycle stations as separate gas-turbine and steam-turbine stages.

| Station | Gas-turbine stages | Steam-turbine stage |
|---|---|---|
| Condamine A | `CPSA_GT1`, `CPSA_GT2` | `CPSA_ST` |
| Darling Downs | `DDPS1_GT1`, `DDPS1_GT2`, `DDPS1_GT3` | `DDPS1_ST` |
| Osborne | `OsborneGT` | `OsborneST` |
| Pelican Point | `PPCCGTGT1`, `PPCCGTGT2` | `PPCCGTST` |
| Tamar Valley Combined Cycle | `TVCC201_GT` | `TVCC201_ST` |
| Townsville Power Station | `YABULU` | `YABULU2` |

Each stage is its own row with its own capacity, outage, and operating values, and no `Generator` field links a steam-turbine stage to its gas turbines.
Swanbank E, Tallawarra, Yarwun Cogen, and new-entrant CCGT candidates are published as whole plants and written as `CCGT` rows.

### Newport and Torrens Island B

The 2026 workbook's Summary Mapping sheet labels Newport (`NPS`) and Torrens Island B (`TORRB1` to `TORRB4`) `CCGT - Steam Turbine`.
These units have no gas turbine, and the same workbook's maintenance category names them `Gas-powered steam turbine`, so ParseISP writes them as `tech = ST` and `type = GPST`.

## Capacity schedules and nullable ESS fields

`Generator_capacity_sched` and `ESS_capacity_sched` give installed power capability in MW, never null.
`Generator_pmax_sched`, `ESS_pmax_sched`, and `ESS_lmax_sched` give the operating limit after any weather conditioning.

The `ESS` columns `emax_nom`, `emax_derating_ann` (fraction per year), and `emax_derating_const` (lifetime-average fraction) are filled only for generic New Entrant BESS rows, as [Domain concepts](../concepts.md#Named-BESS-and-generic-new-entrant-storage) explains.
Other rows write an empty CSV field or an Arrow null, not zero.
Booleans are `true` and `false` in CSV and Arrow.

## Hydro inflow schedules

`Generator_inflow_sched` and `ESS_inflow_sched` are step schedules.
Each row gives a value and the date it takes effect, and that value holds until the next row for the same asset and scenario.
A source row is written at its own timestamp, every half-hour or hour for a half-hourly trace, every day for a daily trace, the 1st of each month for a monthly trace, and 1 July for an annual energy limit.
A gap in a source trace holds the previous value.
Each problem window, such as 1 January to 30 June or 1 July to 31 December, starts with a row carrying the value in force at its first timestamp, so one schedule file can be read without earlier files.

`value` is a rate in MW for one unit of the asset (`Generator.n` or `ESS.n`), not an energy.
The [energy over an interval](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) is `value` times the interval's duration in hours, in MWh.

Several ISP input types are converted into this one MW-equivalent rate:

| ISP input | Source unit | Conversion to `value` (MW) |
|---|---|---|
| Natural inflow trace (half-hourly, daily, or monthly) | m³/s | flow × released `Efficiency Incr` (MW per m³/s), split across the storage's units by capacity (ESS: by `emax`) |
| Annual energy limit (`MaxEnergyYear`) | GWh per financial year | GWh × 1000 ÷ hours in that financial year: the average power that uses exactly the limit |

The second row is an average power standing in for an energy budget, not a physical inflow.
A financial year runs from 1 July to 30 June and has 8,760 hours, or 8,784 when it contains 29 February, so a whole year of the row's value adds up to the published limit.
A calendar-year schedule overlaps two financial years and so carries two limits, each written as its own row; a consumer that budgets energy by calendar year has to apportion them itself.

By default, 2026 builds net negative natural inflow rates against nearby positive inflow, conserving volume, and `net_negative_hydro_inflow = false` keeps them ([details](../api.md#negative-hydro-inflow)).
By default, a 2026 storage below others also receives their natural inflow, and `cascade_hydro_inflow = false` keeps each storage's own trace ([details](../api.md#hydro-cascades)).
At a 60-minute schedule timestep, a half-hourly trace takes the mean of each adjacent pair of half-hours, at the start of the hour.
