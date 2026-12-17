# Seasonal ratings and timeslices

The Inputs, Assumptions and Scenarios (IASR) workbooks give seasonal asset ratings and network transfer limits. The released Timeslice trace gives the dates on which each regional state applies, and each PLEXOS property's tag selects its calendar.

## Names for the three regional states

`Hot Day` is a dated regional state. `Summer Peak` is the asset rating for that condition, and `Peak demand` is the flow-path transfer limit for it.
AEMO's [network methodology](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=15) calls the reference condition Summer 10% Probability of Exceedance (POE) Demand and applies its limit on selected hot days. Use the demand trace to find the date and MW of the highest modelled demand interval.

| Location | Hot day | Typical summer | Winter |
| --- | --- | --- | --- |
| Released Timeslice trace | `Hot Day` | `Typical Summer` | `Winter` |
| ParseISP state | `:peak` | `:summer` | `:winter` |
| Flow-path and interconnector limits | Peak demand | Summer Typical | Winter Reference |
| Initial renewable energy zone (REZ) transmission limits | Peak demand | Summer Typical | Winter Reference |
| REZ group, transmission, and secondary limits | Summer Peak | Summer Typical | Winter Reference |
| Named asset and technology seasonal ratings | Summer Peak | Summer Typical | Winter |

The table standardises workbook capitalisation. The 2026 network sheet spells the winter transfer-limit header `Winter refernce`. The reference-temperature tables use `Winter Typical` for the temperature condition.
The 2024 `Existing Gen Data Summary` calls the first rating `Summer rating (MW)`. The 2026 generator, new-entrant, and electrolyser summaries call it `Summer peak rating`, in MW for existing assets and as a percentage of nameplate for new entrants and electrolysers.

| Workbook references | 2024 ISP | 2026 ISP |
| --- | --- | --- |
| Flow-path and interconnector headers | [Network Capability](../generated/isp2024/reference/sources/inputs_and_assumptions/network-capability.md) `C7:H7`, `C40:H40` | [Network capability](../generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md) `C7:H7`, `C35:H35` |
| Network reference-temperature headers | `Network Capability!C77:E77` | `Network capability!C89:E89` |
| Initial REZ transmission headers | [Build limits](../generated/isp2024/reference/sources/inputs_and_assumptions/build-limits.md) `M7:O7` | [Build limits - REZs](../generated/isp2026/reference/sources/inputs_and_assumptions/build-limits-rezs.md) `E67:G67` |
| REZ constraint headers | `Build limits!E87:G87`, `E134:G134`, `E155:G155` | `Build limits - REZs!E139:G139`, `E270:G270`, `E322:G322` |
| Named asset headers | [Seasonal ratings](../generated/isp2024/reference/sources/inputs_and_assumptions/seasonal-ratings.md), columns `E`, `O`, and `Y` on rows `41`, `495`, `534`, `554`, and `612` | [Seasonal ratings](../generated/isp2026/reference/sources/inputs_and_assumptions/seasonal-ratings.md) `F43`, `P43`, and `Z43` |
| Technology headers and hot-day rule | `Seasonal ratings!C12:E12`, `B8` | `Seasonal ratings!C11:E11`, `B7` |
| Summary headers | `Existing Gen Data Summary!I10:K10`, `New Entrant Data Summary!H10:J10` | `Existing Gen Data Summary!N10:P10`, `New Entrant Data Summary!N10:P10`, `New Electrolyser Data Summary!N6:P6` |

## Workbook seasons and model calendars

The [2026 ISP Seasonal ratings](../generated/isp2026/reference/sources/inputs_and_assumptions/seasonal-ratings.md) worksheet defines Summer Peak and Summer Typical as November to March and Winter as June to August (cells `B6:B7`).
Summer Peak applies above the region's POE10 reference temperature, or on the five hottest days if fewer than five exceed that temperature.

The released Timeslice trace, `timeslice_RefYear5000` in the 2026 ISP, uses these regional boundaries:

| Calendar | Winter or Not Summer | Summer | Hot Day |
| --- | --- | --- | --- |
| IASR seasonal-rating notes | June to August | November to March | Summer Peak criterion in the workbook note |
| Regional Timeslice: NSW, QLD, SA, and VIC | 1 April to 31 October | 1 November to 31 March | Dated regional Hot Day state within summer |
| Regional Timeslice: TAS | 1 March to 30 November | 1 December to the last day of February | No activated Hot Day dates in the TAS mask |
| Fixed PLEXOS month timeslices | `Not Summer`: April to October (`M4-10`) | `Summer`: November to March (`M1-3,11,12`) | No separate Hot Day state in this pair |

Mainland trace Winter includes April, May, September, and October, outside the workbook's June to August interval, and TAS Winter also includes March and November.
The dated activation and deactivation rows of each regional Winter timeslice set these boundaries.
The [2025 ISP Methodology, p. 31, footnote 14](../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31) gives November to March summer and April to October winter for the capacity-outlook seasonal ratings, which matches the mainland model calendar.

### How the 2026 Timeslice repeats

AEMO supplies one `timeslice_RefYear5000.csv` for all three 2026 ISP scenarios. ParseISP uses its published dates for `reftrace = [5000]`, the default. The summer and winter boundaries recur each year. Mainland `Hot Day` dates vary between summers and recur on the same month and day after 16 years, matching the rolling reference-year period in the [2026 ISP PLEXOS Model Instructions, p. 6](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6).

| Queensland summer | Summer begins | Following winter begins | Hot Day dates |
| --- | --- | --- | --- |
| 2034–35 | 1 November | 1 April | 28 November, 21 December, 11–12 March, and 24 March |
| 2035–36 | 1 November | 1 April | 8 and 16 November, 5–7 and 16 December, and 3 February |
| 2051–52 | 1 November | 1 April | 8 and 16 November, 5–7 and 16 December, and 3 February |

## Which calendar each model property uses

The scenario PLEXOS models use these timeslice tags:

| PLEXOS property | Timeslice tags |
| --- | --- |
| Line `Max Flow` | Receiving region's Hot Day, Typical Summer, and Winter |
| Line `Min Flow` | Sending region's Hot Day, Typical Summer, and Winter |
| Battery `Max Power` | Regional Hot Day, Typical Summer, and Winter |
| Generator `Rating` | Regional Hot Day, Typical Summer, and Winter, with additional fixed `Summer` and `Not Summer` entries on Tasmanian hydro units |
| Generator `Firm Capacity` | Regional or fixed-month tags, selected by the tag on each record |
| Region `DSP Bid Quantity` | Fixed `Summer` and `Not Summer` in every region, including TAS |

The XML `Include` text defines the fixed timeslices.
In the 2026 models, the `t_text` records for `t_data.data_id` 4448 and 4449 define `Not Summer = M4-10` and `Summer = M1-3,11,12`.
`t_tag` links property records to timeslice objects, whose names identify regional or fixed-month calendars.

## ParseISP schedule dates and year labels

ParseISP reads the region's dated state from the selected Timeslice calendar. Each baseline line direction selects its workbook limit using the state of the region receiving that flow, so forward and reverse limits can change on different dates.
Seasonal `pmax` schedules for thermal generators, hydro generators, and storage use the asset's region. Winter selects the calendar-year rating. Typical Summer and Hot Day select the financial-year Summer Typical and Summer Peak ratings (2026 headers in `Seasonal ratings!F44:AI44`, with [2024 headers in the edition overview](isp2024.md#Output-conventions)).
For example, Summer in January 2030 reads the `2029-30` column and Winter in April 2030 reads `2030`.
If a named generator's selected seasonal rating is missing, ParseISP uses its nameplate `capacity`, as the `Seasonal ratings` notes direct, before applying dated operating limits.
Static `pmax` uses a fixed financial year, independent of the simulation years. ParseISP takes the highest published rating across Summer Peak, Summer Typical, and Winter. ISP 2024 uses FY2024-25 with Winter 2024. ISP 2026 uses FY2026-27 with Winter 2026. Unrated units and units awaiting commissioning (`n = 0`) keep their rated power.

### Ratings above nameplate

Both IASR workbooks report seasonal ratings above nameplate for some generators.
The `Maximum capacity` sheet (2024 ISP `B3`, 2026 ISP `B3:B4`) assigns nameplate power to operating costs and seasonal ratings to dispatch limits. It does not explain the discrepancy.
ParseISP preserves the published nameplate in `capacity` and uses the ratings for `pmax` and `Generator_pmax_sched`.
In the 2024 ISP, Kogan Creek (`KPP_1`) has a 744 MW nameplate and FY2024-25 ratings of 710, 730, and 750 MW.
In the 2026 ISP, Tallawarra (`TALWA1`) has a 420 MW nameplate and FY2026-27 ratings of 435, 440, and 456 MW.
The `pmin` fallback shares, `pfrmax`, and coal `start_up_cost` are derived from `capacity`, not from the rating.

In the 2026 Step Change build with `reftrace = [5000]`, Queensland has a Hot Day on 8 November 2035. Kogan Creek's `pmax` falls from 730 to 715 MW and Terranora's forward limit into Queensland falls from 50 to 0 MW. The reverse limit into New South Wales stays at 150 MW. Both Queensland limits return to their typical summer values the next day.

The named-asset table has ten rating years for each season, 2025-26 to 2034-35 and 2025 to 2034.
After the last year, ParseISP keeps the last rating of each season to the end of the horizon, so `pmax` continues to change with the season.
A retired generator or storage unit has `pmax` 0 from its retirement date, and a storage row that represents several IASR entries takes the sum of their ratings.

New-entrant thermal generators and new-entrant storage use the technology table above the named table (`Seasonal ratings!B11:E32`).
It gives one percentage of nameplate for each season and no year columns, and `pmax` is the unit size, or the installed storage MW, multiplied by the percentage for the current state.
For example, a 265 MW large OCGT has a rating of 86.38% on a Hot Day, 92.22% in Typical Summer, and 98.52% in Winter.
Batteries have 100% in summer and 99.84% to 99.95% in winter, and pumped hydro, wind, solar, and electrolysers have 100% in every season.
Wind and solar output therefore changes with the season only through the weather traces.

DSP uses the fixed month calendar.
Summer starts on 1 November of the first year in its financial-year label, and Winter or Not Summer starts on 1 April of its calendar-year label (headers in `DSP!F9:AI9` and `DSP!F89:AI89`).
In TAS, March and November are regional Winter for rating schedules but fixed Summer for DSP.

[2026 ISP: Reading schedules](../generated/isp2026/tutorials/reading-schedules.md#Line-transfer-limits) and [2026 ISP: Capacity, unit count, and seasonal pmax](../generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md) show the resulting dated line, generator, and storage limits.

## Repeat one Timeslice reference year

A historical `reftrace` repeats one regional calendar of Hot Day, Typical Summer, and Winter in every model financial year. The 2024 builder accepts `2011`–`2023`. The 2026 builder accepts `2011`–`2025`. Hydro follows the same `reftrace` through its own year mapping.

| ISP | `reftrace` | Regional Timeslice | Hydro inflow |
| --- | --- | --- | --- |
| 2024 | `4006` | Published rolling calendar | Rolling hydro sequence |
| 2026 | `5000` | Published rolling calendar | Published rolling hydro sequence |
| Both | `2017` | Repeats the FY2016–17 template | Repeats FY2016–17 hydrology |
| Both | `2015` | Repeats the FY2014–15 template | Repeats FY2006–07 dry-year hydrology |

ParseISP takes the last slot with the requested label in the first full cycle of the general reference-year sequence. For `2017`, it uses the 2036–37 Timeslice window in the 2024 ISP and 2032–33 in the 2026 ISP. See Table 1 in the [2024 ISP PLEXOS Model Instructions](../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6) and the [2026 ISP PLEXOS Model Instructions](../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6).

The released `timeslice_RefYear4006.csv` has matching regional states 28 years apart across the overlapping dates. The 2024 reference-year labels recur every 14 years. Slots with the same label can have different Hot Day dates. A fixed `2015` build uses the 2034–35 template. A rolling `4006` build keeps each window's published dates.
The projection keeps each region's state on the same month and day. It omits 29 February in non-leap target years and holds the 28 February state on 29 February when the template is non-leap.

Build rolling and historical calendars in one run for either edition.

```julia
using ParseISP

build_ISP24_datasets(; years = [2035], reftrace = [4006, 2017], remove_trace_formats = [:zip, :csv])
build_ISP26_datasets(; years = [2035], reftrace = [5000, 2017], remove_trace_formats = [:zip, :csv])
```

Both calls delete the downloaded trace `.zip` files and the `.csv` files extracted from them. [Quickstart](../quickstart.md) explains how to keep them and how much disk space that takes.
Pass `overwrite = true` to delete the output root and build it again. Request every reference year the root should hold in that call.

[2024 ISP: Timeslice calendars in the built schedules](../generated/isp2024/validation/timeslice-reference-years.md) and [2026 ISP: Timeslice calendars in the built schedules](../generated/isp2026/validation/timeslice-reference-years.md) compare the 2035 schedules of a rolling and a `2017` build.
