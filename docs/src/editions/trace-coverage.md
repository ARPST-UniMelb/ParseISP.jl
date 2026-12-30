# Trace coverage

AEMO's ISP traces are the time series that the PLEXOS models read.
Each edition publishes them in its model archive and in separate trace archives.

## Trace families

[2026 ISP: Source data](../generated/isp2026/reference/source-data.md#Model-and-trace-files) gives the archive names and full file patterns (see [Edition files](#Edition-files) for the 2024 ISP).

| Family | AEMO folder or file name | Content | Time step |
| --- | --- | --- | --- |
| Demand | `Traces/demand/` in the model archive; `demand_<subregion>_<scenario>/` in the demand trace archives, and the archive root of the 2026 ISP regional demand archives; files end in `_POE<poe>_<component>.csv` | Operational demand and its components, by region and subregion, in MW | Half-hourly |
| Rooftop PV | Files ending in `_PV_TOT.csv`, in the demand trace archives, and in `Traces/rooftop PV/` in the 2026 ISP model archive | `PV_TOT`, rooftop PV plus small non-scheduled PV (PVNSG), by subregion, and by PV area in the 2026 ISP | Half-hourly |
| Solar and wind | `solar_<year>/` and `wind_<year>/` folders in the per-reference-year solar and wind trace archives; one `<name>_RefYear<year>.csv` file per project or REZ | Availability of each project, as a fraction of capacity | Half-hourly |
| Hydro | `Traces/hydro/` in the 2024 ISP model archive, and `hydro/` in the 2026 ISP hydro trace archive, which the three scenarios share; files start with `MonthlyNaturalInflow`, `MaxEnergyYear`, and, in the 2026 ISP, `HalfHourlyNaturalInflow` | Inflows and energy limits of each scheme | Half-hourly, monthly, or yearly, as the file name says; a monthly file repeats its value on every day of the month |
| Gas | `Traces/gas/` in the model archive (2026 ISP) | Gas available in each gas zone, in TJ per day | Daily |
| DNSP | `Traces/dnsp/` in the model archive (2026 ISP) | Consumer energy resource (CER) generation limits and coefficients for each distribution network | Half-hourly |
| Load subtractor | `Traces/load_subtractor/` in the model archive | Traces that AEMO uses "to improve the accuracy of the approximation of load and VRE output" ([2026 ISP PLEXOS Model Instructions, p. 7](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)) | Half-hourly |
| Timeslice | `timeslice/timeslice_RefYear<year>.csv` in the timeslice trace archive | Dates of each region's Hot Day, Summer, and Winter states | One row for each date on which a state starts or ends |

Half-hourly traces have the columns `Year`, `Month`, `Day`, and `01` to `48`, one per half-hour, and `01` is the half-hour that starts at 00:00.
The solar, rooftop PV, demand, and EV charging traces use Australian Eastern Standard Time (UTC+10) in every region and all year, without daylight saving.
AEMO's reports do not state this time, but the traces show it.
In NSW, the middle of the rooftop PV output is near 12:00 in both January and July, and daylight saving would move it to 13:00 in January.
In the regional traces of the 2026 ISP, demand with and without rooftop PV differs by the rooftop PV trace of the same half-hour, and [2026 ISP: Known issues in AEMO inputs](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#EV-charging-trace) compares the hours of EV charging.
Neither the reports nor these comparisons show the time of the wind traces.
ParseISP's schedules use the same time as the traces, and the `date` of a half-hourly value in a schedule is the start of its half-hour.
Daily gas traces use a `Value` column, and monthly hydro traces use `1` for Snowy storages and `Inflows` for Tasmania.
[2026 ISP: Hydro inflow by financial year](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) compares the 2026 ISP `RefYear5000` hydro traces across financial years.
[2026 ISP: Source files](../generated/isp2026/validation/source-files.md#Trace-start-dates) gives the first date of each trace archive, the reference years of every trace family, and the [span and coverage of every historical reference-year demand trace](../generated/isp2026/validation/source-files.md#Demand-trace-coverage).
[Seasonal ratings and timeslices](seasonal-ratings-and-timeslices.md) explains the timeslice calendars.

## Reference years

A reference year is the historical weather year that a trace repeats.
Demand, rooftop PV, solar, and wind traces are published for every historical reference year.
The model archive uses a rolling composite that gives each financial year the weather of one reference year.
The 2026 ISP traces cover reference years 2011 to 2025, and its regional demand components cover 2003 to 2025.
The rolling `RefYear5000` repeats a sequence of 16 historical weather years ([2026 ISP PLEXOS Model Instructions, p. 5](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)), described in [Creating RefYear5000](isp2026-preprocessing.md#Creating-RefYear5000).
In the 2026 ISP, rooftop PV, solar, and wind keep the weather of the same date in the reference year, and AEMO calculates demand for the day of the week of the forecast date ([Weather and day of the week in each trace](../generated/isp2026/analyses/demand-trace-calendar.md#Weather-and-day-of-the-week-in-each-trace)).
The `reftrace` argument selects one or more reference years.

## Probability of exceedance

AEMO prepares separate demand traces for each probability of exceedance (POE) ([Electricity Demand Forecasting Methodology, p. 61](../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=61)).
Its time-sequential reliability modelling weights 10%, 50%, and sometimes 90% POE simulations, but its capacity outlook model takes a single demand trace:

> "To balance the need to ensure that capacity is sufficient to meet high peak demands against the simpler representation of firm capacity due to the derating approach to forced outages, 10% POE demand profiles are used." ([2023 ISP Methodology, p. 39](../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=39) and [2025 ISP Methodology, p. 40](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40))

The `poe` argument selects one or more POE levels.
AEMO's published PLEXOS models contain only POE10 demand traces.
[2026 ISP: ParseISP demand schedules](isp2026-demand-schedules.md) lists the POEs of each demand schedule.

## Edition files

The [2026 ISP source data](../generated/isp2026/reference/source-data.md#Model-and-trace-files) and [2024 ISP source data](../generated/isp2024/reference/source-data.md#Model-and-trace-files) pages list each edition's trace folders, file patterns, keys, and fields.
