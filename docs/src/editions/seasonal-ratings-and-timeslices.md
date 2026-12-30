# Seasonal ratings and timeslices

Many generators and lines, and some batteries, have a lower limit on a hot day than in winter.
AEMO publishes up to three seasonal limits for each asset (hot day, typical summer day, and winter) and a regional calendar showing which state applies on each date.
ParseISP combines the limits and the calendar in `Generator_pmax_sched`, `ESS_pmax_sched`, `Line_fwcap_sched`, and `Line_rvcap_sched`.

For example, these are the limits of the Kogan Creek power station in Queensland and of the Terranora line between New South Wales and Queensland from April to mid-November 2035, in Step Change with the default `reftrace = [5000]`:

| From | Calendar state in Queensland | Kogan Creek, `pmax` (MW) | Terranora into Queensland (MW) | Terranora into New South Wales (MW) |
| --- | --- | --- | --- | --- |
| 1 April | Winter | 760 | 50 | 200 |
| 1 November | Typical Summer | 730 | 50 | 150 |
| 8 November | Hot Day | 715 | 0 | 150 |
| 9 November | Typical Summer | 730 | 50 | 150 |

The limit into New South Wales does not change on 8 November, because it follows the calendar of New South Wales, which has no Hot Day on that date.

This page describes the 2026 ISP.
ParseISP treats the 2024 ISP in the same way, and the [2024 ISP overview](isp2024.md#Output-conventions) gives the differences of the 2024 ISP.

## Names for the three regional states

AEMO's files use different names for the same three states:

| Data | Hot day | Typical summer | Winter | Header cells |
| --- | --- | --- | --- | --- |
| Timeslice trace, the calendar | `Hot Day` | `Typical Summer` | `Winter` | `NAME` column |
| Limits of flow paths and interconnectors | Peak demand | Summer Typical | Winter Reference | [`Network capability`](../generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md) `C7:H7`, `C35:H35` |
| Initial transmission limits of renewable energy zones (REZs) | Peak demand | Summer Typical | Winter Reference | [`Build limits - REZs`](../generated/isp2026/reference/sources/inputs_and_assumptions/build-limits-rezs.md) `E67:G67` |
| Group, transmission, and secondary limits of REZs | Summer Peak | Summer Typical | Winter Reference | `Build limits - REZs!E139:G139`, `E270:G270`, `E322:G322` |
| Ratings of existing and planned assets | Summer Peak | Summer Typical | Winter | [`Seasonal ratings`](../generated/isp2026/reference/sources/inputs_and_assumptions/seasonal-ratings.md) `F43`, `P43`, `Z43` |
| Ratings of new technologies | Summer Peak | Summer Typical | Winter | `Seasonal ratings!C11:E11` |
| Ratings in the summary sheets | Summer peak rating | Summer typical rating | Winter rating | `Existing Gen Data Summary!N10:P10`, `New Entrant Data Summary!N10:P10`, `New Electrolyser Data Summary!N6:P6` |

In NSW, QLD, SA, and VIC, `Summer Peak` and `Peak demand` name a hot day, and not the time of the highest demand.
The limit of a line into Queensland, for example, is for a reference temperature of 37°C, and the limit of a line into South Australia is for 43°C (headers in `Network capability!C89:E89`).
Tasmania is different: its demand peaks in cold weather, so its reference temperature is 7.7°C, and its calendar has no Hot Day.

These limits depend on the calendar state of the day, and not on the temperature of each hour.
`Generator.derate` does not depend on temperature either: it is the fraction of the rating that a generator loses in a partial outage.
A study of hourly heat effects therefore needs two more inputs: the hourly temperature at the location of each asset, and the limit of the asset at each temperature.
For Murraylink, AEMO gives this limit: 220 MW up to 38°C, and zero from 46°C ([`Network capability!B100:D115`](../generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md#Murraylink-dynamic-temperature-dependent-transfer-capability)).

The [2025 ISP Methodology, p. 15](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=15) calls the `Peak demand` condition "Summer 10% Probability of Exceedance (POE) Demand".
It also says that AEMO's capacity outlook model uses the average of the typical summer and winter limits on the other summer days.
AEMO's published PLEXOS models use the typical summer limit of the workbook instead, and so does ParseISP.
On a typical summer day, for example, the limit from CQ to GG before any expansion is 700 MW, and not the average of 875 MW.

## Workbook seasons and model calendars

The workbook and the Timeslice trace [do not agree on the length of winter](../generated/isp2026/reference/known-issues-in-aemo-inputs.md#Length-of-winter).
ParseISP follows the trace for seasonal ratings and line limits:

| Calendar | Winter | Summer | Hot Day |
| --- | --- | --- | --- |
| Notes in `Seasonal ratings` | June to August | November to March | Days that meet the rule below |
| Timeslice trace: NSW, QLD, SA, and VIC | 1 April to 31 October | 1 November to 31 March | Dates within summer |
| Timeslice trace: TAS | 1 March to 30 November | 1 December to the last day of February | None |
| Fixed months in AEMO's PLEXOS models | `Not Summer`: April to October (`M4-10`) | `Summer`: November to March (`M1-3,11,12`) | None |

For NSW, QLD, SA, and VIC, the trace has the same months as AEMO's method for the capacity outlook models, in which "summer ratings are applied between November to March and winter ratings between April to October" ([2025 ISP Methodology, p. 31, footnote 14](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31)).
Tasmania has no Hot Day, so the schedules of its generators and storage never use the Summer Peak rating.

The workbook defines a hot day in this way:

> "Summer peak ratings are applied to 'hot days', which are defined as any day which exceeds the POE10 reference temperature in each region (varies by region but usually ~35-40 degrees), or one of the top five hottest days for that year if there aren't five days exceeding the reference temperature." (2026 inputs workbook, [`Seasonal ratings!B7`](../generated/isp2026/reference/sources/inputs_and_assumptions/seasonal-ratings.md))

In the trace, NSW, QLD, SA, and VIC each have between five and 12 Hot Days in every summer.

### How the 2026 Timeslice repeats

AEMO publishes one calendar for all three scenarios, `timeslice_RefYear5000.csv`, and ParseISP uses it by default (`reftrace = [5000]`).
Summer and winter start on the same dates every year.
The Hot Days of NSW, QLD, SA, and VIC differ from summer to summer, and repeat on the same dates after 16 years, as the reference years do ([2026 ISP PLEXOS Model Instructions, p. 6](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6)).
In Queensland, for example, the summers of 2035–36 and 2051–52 have the same Hot Days:

| Queensland summer | Summer begins | Following winter begins | Hot Day dates |
| --- | --- | --- | --- |
| 2034–35 | 1 November | 1 April | 28 November, 21 December, 11–12 March, and 24 March |
| 2035–36 | 1 November | 1 April | 8 and 16 November, 5–7 and 16 December, and 3 February |
| 2051–52 | 1 November | 1 April | 8 and 16 November, 5–7 and 16 December, and 3 February |

## Which calendar each model property uses

AEMO's PLEXOS models give each seasonal limit a timeslice tag, which says when the limit applies.
The limits of lines use the regional calendar, and DSP uses fixed months in every region:

| PLEXOS property | Timeslice tags |
| --- | --- |
| Line `Max Flow` | Receiving region's Hot Day, Typical Summer, and Winter |
| Line `Min Flow` | Sending region's Hot Day, Typical Summer, and Winter |
| Battery `Max Power` | Regional Hot Day, Typical Summer, and Winter |
| Generator `Rating` | Regional Hot Day, Typical Summer, and Winter, with additional fixed `Summer` and `Not Summer` entries on Tasmanian hydro units |
| Generator `Firm Capacity` | Regional or fixed-month tags, selected by the tag on each record |
| Region `DSP Bid Quantity` | Fixed `Summer` and `Not Summer` in every region, including TAS |

Each direction of a line uses the region that receives the flow, because AEMO's limits are for the reference temperatures of the importing region (note 1 of [`Network capability`](../generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md)).

`Summer` and `Not Summer` have fixed months in the models: `M1-3,11,12` and `M4-10` (the `t_text` records of `t_data.data_id` 4449 and 4448).
DSP uses these months in every region, so in Tasmania, March and November are summer for DSP and winter for ratings.
ParseISP uses the same months for DSP: the value for summer 2026–27 applies from 1 November 2026, and the value for winter 2027 applies from 1 April 2027 (headers in `DSP!F9:AI9` and `DSP!F89:AI89`).

## ParseISP schedule dates and year labels

**Lines:** each direction of an existing line uses the state of the region that receives the flow, so the two directions can change on different dates, as in the Terranora example above.
An expansion option has a limit of zero until it is built, and its limit then changes with the season only where AEMO gives a different increase for each season.

**Thermal generators, hydro generators, and storage:** `pmax` uses the state of the asset's own region.
The charging power of storage, in `ESS_lmax_sched`, does not change with the season.

The workbook labels its summer ratings by financial year and its winter ratings by calendar year (`Seasonal ratings!F44:AI44`).
January 2030 therefore uses the summer column `2029-30`, and April 2030 uses the winter column `2030`.

- **After the last column:** the ratings end with summer 2034–35 and winter 2034, and AEMO says that "Seasonal ratings are continued beyond this point until retirement" (`Seasonal ratings!B6`). ParseISP repeats the last rating of each season, and `pmax` is 0 from the retirement date.
- **Named generator without a rating:** ParseISP uses the nameplate `capacity`, because AEMO says "Where information is not available, nameplate capacity is used" (`Seasonal ratings!B5`).
- **Several workbook entries in one storage row:** ParseISP adds their ratings.

The static `pmax` of these generators and storage, in `Generator.pmax` and `ESS.pmax`, is the same in every build: the highest of the Summer Peak and Summer Typical ratings of FY2026–27 and the Winter rating of 2026.
For Kogan Creek, this is the winter rating of 760 MW, which is too high on every summer date, so a model needs the limits in `Generator_pmax_sched` and `ESS_pmax_sched`.
Units without a rating and units that are not yet in service (`n = 0`) have their rated power as static `pmax`.

### Ratings above nameplate

Some generators have a seasonal rating above their nameplate power, so their `pmax` is higher than their `capacity`.
Tallawarra (`TALWA1`), for example, has a nameplate of 420 MW and FY2026–27 ratings of 435 MW (Summer Peak), 440 MW (Summer Typical), and 456 MW (Winter).
AEMO does not explain the difference.
The workbook gives the nameplate "for the purpose of calculating operational costs" (`Maximum capacity!B3`), and the ratings for the dispatch:

> "The operation/dispatch generation limits for each power station are provided by the seasonal ratings, not the below nameplate capacities." (2026 inputs workbook, [`Maximum capacity!B4`](../generated/isp2026/reference/sources/inputs_and_assumptions/maximum-capacity.md))

ParseISP keeps the nameplate in `capacity`, and uses the ratings for `pmax` and `Generator_pmax_sched`.
ParseISP calculates `pfrmax` and coal `start_up_cost` from `capacity`, and not from the rating.
The workbook gives no minimum output for hydro generators, so ParseISP assumes 20% of `capacity` for their `pmin`.

### Ratings of new entrants

For new-entrant thermal generators and storage, AEMO publishes a percentage of nameplate for each season instead of MW, constant across all years (`Seasonal ratings!B11:E32`).
ParseISP multiplies the unit size, or the installed MW of storage, by this percentage.
A large OCGT of 265 MW can therefore produce 229 MW on a Hot Day (86.38%), 244 MW on a Typical Summer day (92.22%), and 261 MW in winter (98.52%).

Grid-scale batteries have 100% in summer and 99.84% to 99.95% in winter.
Pumped hydro, wind, solar, and electrolysers have 100% in every season, and the availability traces of wind and solar already include the effect of the weather.

[2026 ISP: Reading schedules](../generated/isp2026/tutorials/reading-schedules.md#Line-transfer-limits) and [2026 ISP: Capacity, unit count, and seasonal pmax](../generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md) show the resulting dated line, generator, and storage limits.

## Repeat one Timeslice reference year

With a historical reference year, such as `reftrace = [2017]`, the same Hot Days repeat in every financial year.
In the 2024 ISP, they are then on other dates than the hot weather of the traces in most financial years ([Hot Days](isp2024.md#Hot-Days)).
ParseISP takes them from the financial year of AEMO's calendar that has the same reference year, in Table 1 of the [2026 ISP PLEXOS Model Instructions](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6).
For the 2026 ISP, `reftrace` can be `5000` or a reference year from `2011` to `2025`, for example:

| `reftrace` | Calendar | Hydro inflow |
| --- | --- | --- |
| `5000` | AEMO's published calendar | AEMO's published sequence |
| `2017` | The Hot Days of 2032–33, in every financial year | FY2016–17, in every financial year |
| `2015` | The Hot Days of 2030–31, in every financial year | FY2006–07, a dry year, in every financial year |
| `2025` | The Hot Days of 2040–41, in every financial year | FY2019–20, in every financial year |

The inflow of `2015` and `2025` is from another year because AEMO pairs them in this way in Table 1.
AEMO uses FY2014–15 twice, with the inflow of the dry year FY2006–07 in 2025–26 and with its own inflow in 2030–31, and ParseISP uses the first inflow.
AEMO had no inflow data for FY2024–25 and used FY2019–20 instead.

A leap year needs a state for 29 February, and ParseISP repeats the state of 28 February when the source year has no such day.

One call can build both kinds of calendar, for the 2026 ISP or the 2024 ISP:

```julia
using ParseISP

build_datasets(ISP24(); years = [2035], reftrace = [4006, 2017], remove_trace_formats = [:zip, :csv])
build_datasets(ISP26(); years = [2035], reftrace = [5000, 2017], remove_trace_formats = [:zip, :csv])
```

Both calls delete the downloaded trace `.zip` files and the `.csv` files extracted from them. [Quickstart](../quickstart.md) explains how to keep them and how much disk space that takes.
`overwrite = true` deletes the whole output folder before the build, so one call must request every reference year that the folder should contain.

[2024 ISP: Timeslice calendars in the built schedules](../generated/isp2024/validation/timeslice-reference-years.md) and [2026 ISP: Timeslice calendars in the built schedules](../generated/isp2026/validation/timeslice-reference-years.md) compare the 2035 schedules of a rolling and a `2017` build.
