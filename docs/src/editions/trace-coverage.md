# Trace coverage

AEMO's ISP traces are the time series that the PLEXOS models read.
Each edition publishes them in its model archive and in separate trace archives.

## Trace families

The second column gives AEMO's folder and file names.
Each edition's source data page, such as [2026 ISP: Source data](../generated/isp2026/reference/source-data.md#Model-and-trace-files), gives the archive names and full file patterns.

| Family | AEMO folder or file name | Content | Time step |
| --- | --- | --- | --- |
| Demand | `Traces/demand/` in the model archive; `demand_<subregion>_<scenario>/` in the demand trace archives; files end in `_POE<poe>_<component>.csv` | Operational demand and its components, by region and subregion, in MW | Half-hourly |
| Rooftop PV | Files ending in `_PV_TOT.csv`, in the demand trace archives | `PV_TOT`, rooftop PV plus small non-scheduled PV (PVNSG), by subregion, and by PV area in the 2026 ISP | Half-hourly |
| Solar and wind | `solar_<year>/` and `wind_<year>/` folders in the per-reference-year solar and wind trace archives; one `<name>_RefYear<year>.csv` file per project or REZ | Availability of each project, as a fraction of capacity | Half-hourly |
| Hydro | `Traces/hydro/` in the 2024 ISP model archive, and `hydro/` in the 2026 ISP hydro trace archive, which the three scenarios share; files start with `MonthlyNaturalInflow`, `MaxEnergyYear`, and, in the 2026 ISP, `HalfHourlyNaturalInflow` | Inflows and energy limits of each scheme | Given by the file name prefix |
| Gas | `Traces/gas/` in the model archive (2026 ISP) | Gas supply values | Daily |
| DNSP | `Traces/dnsp/` in the model archive (2026 ISP) | Consumer energy resource (CER) generation limits and coefficients for each distribution network | Half-hourly |
| Load subtractor | `Traces/load_subtractor/` in the model archive | Load subtracter traces that improve the load and renewable approximation | Half-hourly |
| Timeslice | `timeslice/timeslice_RefYear<year>.csv` in the timeslice trace archive | Dates of each region's Hot Day, Summer, and Winter states | Dated switches |

Half-hourly traces have the columns `Year`, `Month`, `Day`, and `01` to `48`, one per half-hour.
Daily gas traces use a `Value` column, and monthly hydro traces use `1` for Snowy storages and `Inflows` for Tasmania.
[2026 ISP: Hydro inflow by financial year](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) compares the 2026 ISP `RefYear5000` hydro traces across financial years.
Each edition's Source files page, such as [2026 ISP: Source files](../generated/isp2026/validation/source-files.md#Trace-start-dates), gives the first date of each trace archive, and [Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md) explains the timeslice calendars.

## Reference years

A reference year is the historical weather year that a trace repeats.
Demand, rooftop PV, solar, and wind traces are published for every historical reference year.
The model archive uses a rolling composite that gives each planning year the weather of one reference year.
The 2026 ISP traces cover reference years 2011 to 2025, and the rolling `RefYear5000` repeats a sequence of 16 historical weather years ([2026 ISP PLEXOS Model Instructions, p. 5](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)), described in [Creating RefYear5000](isp2026-preprocessing.md#Creating-RefYear5000).
Each edition's Source files page lists the reference years of every trace family.
ParseISP selects one with the `reftrace` argument.

## Probability of exceedance

Demand traces come in probability-of-exceedance (POE) variants ([2025 Inputs, Assumptions and Scenarios Report, p. 234](../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=234)).
AEMO's time-sequential reliability modelling weights 10%, 50%, and sometimes 90% POE simulations, and its capacity outlook uses 10% POE demand ([2025 ISP Methodology, p. 40](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40)).
ParseISP selects one with the `poe` argument.
[2026 ISP: Demand schedules](isp2026-demand-schedules.md) lists the POEs of each demand schedule.

## Edition files

The [2026 ISP source data](../generated/isp2026/reference/source-data.md#Model-and-trace-files) and [2024 ISP source data](../generated/isp2024/reference/source-data.md#Model-and-trace-files) pages list each edition's trace folders, file patterns, keys, and fields.
