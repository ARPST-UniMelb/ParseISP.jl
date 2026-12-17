```@meta
EditURL = "../../../../literate/isp2026/reference/known_issues_in_aemo_inputs.jl"
```

# 2026 ISP: Known issues in AEMO inputs

This page lists the issues found in the 2026 ISP inputs as AEMO publishes them.
They include values that look wrong, AEMO sources that disagree with each other, values the sources leave out, and assets that ParseISP represents differently from the source.
ParseISP keeps a value that an official project source shows to be wrong as published, and lists it under "Wrong values kept as published".
The one older correction based on a non-AEMO source, Meadowbank's turbine type, is listed under "External facts".
The other sections say how ParseISP handles each issue, and the constant or source file named in each row carries a comment with the full evidence.
[Assumptions and scope](../../../assumptions.md#Where-values-come-from) describes the other places output values come from.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using ParseISP
using DataFrames

sorted_entries(constant) = sort(collect(constant); by = first)
````

```@raw html
</details>
```

## Wrong values kept as published

### Battery energy

These batteries' `Maximum capacity` power and energy disagree with their technology label, and for most of them with an official project source.
ParseISP keeps the published values in `ESS.pmax`, `ESS.emax`, `ESS_emax_sched` and `ESS.type`, and in the Core storage accounting that sets new-entrant storage.

| IASR ID | Station | Label | AEMO publishes | Other source | Source |
| --- | --- | --- | --- | --- | --- |
| `WALGRV1` | Wallgrove Grid Battery | 2 h | 61.2 MW / 2,700 MWh | 50 MW / 75 MWh; the 2024 IASR also gives 75 MWh | [Transgrid](https://www.transgrid.com.au/wallgrovebattery) |
| `Middlebrook Solar Farm BESS` | Middlebrook Solar Farm BESS | 2 h | 320 MW / 1,280.2 MWh | 320 MW / 780 MWh | [NSW IPC consent SSD-10455, 11 Nov 2024](https://www.ipcn.nsw.gov.au/news/2024/11/middlebrook-solar-farm-approved-subject-to-conditions) |
| `Kingswood BESS` | Kingswood BESS | 8 h | 250 MW / 500 MWh | Consent of 19 Mar 2026: 270 MW / 1,080 MWh; modification SSD-63207219-Mod-1, not yet determined: 270 MW / 1,224 MWh | [NSW Planning Portal](https://www.planningportal.nsw.gov.au/major-projects/projects/kingswood-bess-modification-1) |
| `DALNTH1` | Dalrymple (ESCRI-SA) | 1 h | 30 MW / 9 MWh | 30 MW / 8 MWh; the energy agrees, the 1 h label does not | [ARENA final report](https://arena.gov.au/knowledge-bank/escri-sa-battery-energy-storage-final-report) |
| `LGAPBS1` | Lincoln Gap | 1 h | 10.8 MW / 60 MWh | ESCOSA, Ratch and CEFC give 10 MW; only trade press gives 10 MWh; no source found for 60 MWh | No clear official source |
| `Barnawartha Solar Farm BESS` | Barnawartha Solar Farm BESS | 2 h | 64 MW / 6.4 MWh | The developer gives 64 MW / 2 h (about 128 MWh); no planning source with MWh found | No clear official source |

The Core outlook books Wallgrove's published 2,700 MWh: its FY2026-27 SNW shallow storage total equals the named batteries only with that value.

## Source errors ParseISP corrects

These corrections use other AEMO data only.

| Change | AEMO publishes | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Glanmire Solar Farm subregion | `CSNW` (no such subregion) | `CNSW` | `ParseISP-2026core.jl` |
| Guthries Gap Solar Power Station subregion | `SQ` on the Q6 REZ row | `CQ`, the subregion of Q6 | `ParseISP-2026vre-accounting.jl` |
| Newport and Torrens Island B technology | `CCGT - Steam Turbine` | gas steam turbine | `_ISP26_STANDALONE_GAS_STEAM_IDS` |
| OsborneGT ramp down | 0.0 MW/min | its ramp-up rate | `ParseISP-2026generation.jl` |

## Where AEMO sources disagree

### Wind availability at three sites

For Bell Bay, Carmodys Hill, and Hexham, no ordering of the site's 15 published single-year traces, `RefYear2011` to `RefYear2025`, reproduces its published `RefYear5000` trace.
The `RefYear5000` trace follows the [Table 1 weather-year sequence](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6), but its half-hour values differ from the corresponding single-year traces in all 25 released years.
For the other 203 wind sites, Table 1 composition reproduces the published `RefYear5000` traces within publication rounding.
The `RefYear5000` trace is the PLEXOS Generator `Rating` input, so ParseISP reads the three sites from it for every `reftrace`.
Each weather year takes its first Table 1 block of the trace, by calendar date.
The trace repeats each weather year's block with identical values, so a `reftrace = [5000]` build reproduces the trace from 1 July 2026 to 30 June 2051.
On 29 February of a leap model year, a weather year without one repeats 28 February.

### Seasonal ratings above nameplate

Tallawarra (`TALWA1`) has a 420 MW nameplate in `Maximum capacity`. Its FY2026-27 `Seasonal ratings` are 435, 440, and 456 MW.
ParseISP retains 420 MW in `capacity`, sets static `pmax` to 456 MW, and uses `Generator_pmax_sched` for seasonal availability.
[Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md#Ratings-above-nameplate) describes both editions.

### Commissioning inside a season rated 0

`Maximum capacity!I607` gives 1 September 2030 as the commissioning date for Lockyer Valley GT (117 MW). Its Winter 2030 rating is 0 MW (`Seasonal ratings!AE641`). Both FY2030-31 summer ratings are 116 MW (`K641`, `U641`).
`Generator_n_sched` adds the unit on 1 September 2030. `Generator_pmax_sched` stays at 0 MW until summer starts on 1 November 2030.

### Dubbo Firming Power Station

Dubbo GT has four capacity measures.

- `Maximum capacity!G651` gives 57 MW from 1 July 2025 (`I651`).
- The 2026 PLEXOS models give `Max Capacity` 180 MW and `Units` 1 from 1 July 2025.
- `Seasonal ratings` row 685 gives 0 MW through FY2027-28, 60 MW from FY2028-29, 120 MW in FY2031-32, and 180 MW from FY2032-33.
- The Core outlook counts 180 MW of CNSW `Flexible gas` from FY2026-27 (`Capacity` row 685 for CDP4).

ParseISP takes 180 MW from the PLEXOS models as `capacity` and the ratings in `Generator_pmax_sched`.
It is the only named thermal unit whose PLEXOS installed MW differs from `Maximum capacity`.
To size new thermal entrants, ParseISP subtracts the larger of installed power and the highest seasonal rating for each committed or anticipated unit, which for Dubbo GT is the Core value of 180 MW.

### Core storage accounting

These constants change how named storage is subtracted from the Core storage outlook.
They leave the named assets' own `ESS` rows unchanged, but they change the residual that becomes new-entrant storage.
`_ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH` uses Core's Kidston energy where `Maximum capacity` (1,800 MWh) and Storage properties (6 h × 250 MW) disagree.
`_ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS` uses Storage properties' Wivenhoe duration where the IASR lists 3,000 MWh on each 285 MW unit.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
scheme_energy = ParseISP._ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH
scheme_duration = ParseISP._ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS
DataFrame(
    vcat(
        [
            (station = station, value = string(energy), unit = "MWh") for
            (station, energy) in sorted_entries(scheme_energy)
        ],
        [
            (station = station, value = string(hours), unit = "h") for
            (station, hours) in sorted_entries(scheme_duration)
        ],
    ),
)
````

```@raw html
</details>
```

| station | value | unit |
|:--|:--|:--|
| Kidston | 2000.0 | MWh |
| Wivenhoe | 10.0 | h |


`_ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET` places these assets in the Core depth bucket that matches the Core totals instead of their IASR duration class.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (asset = asset, core_depth = string(depth)) for
    (asset, depth) in sorted_entries(ParseISP._ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET)
])
````

```@raw html
</details>
```

| asset | core_depth |
|:--|:--|
| Baranduda BESS | shallow |
| Eraring Big Battery 2 | shallow |
| Kiamal BESS | shallow |
| Liddell BESS | medium |
| Mortlake Energy Hub BESS | shallow |
| Noblevale BESS | shallow |
| Phoenix Pumped Hydro Project | deep |
| Punchs Creek Solar Farm BESS | medium |
| Stanwell BESS | shallow |
| Summerfield BESS 1 | shallow |
| Summerfield BESS 2 | shallow |


`_ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET` counts these assets in the Core totals only from the given financial year, as Core does, although the IASR commissions them earlier.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (iasr_id = key, first_financial_year = fy) for
    (key, fy) in sorted_entries(ParseISP._ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET)
])
````

```@raw html
</details>
```

| iasr_id | first_financial_year |
|:--|:--|
| WTAHB1 | 2027-28 |


`_ISP26_REZ_EMBEDDED_SOLAR_PROJECTS` names SQ solar projects that the IASR places in no REZ but Core already counts in its REZ totals, so they are not subtracted again.

### Emitted values

| Change | AEMO sources | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Pumped-hydro efficiency | Workbook pumping efficiency; PLEXOS uses 75%/99% for Borumba and Phoenix and 79%/99% for Cethana | Workbook round trip, split evenly into charge and discharge | `normalize_isp2026_ess_sources` |
| Pumped-hydro pump load | IASR: Kidston 250 MW, Snowy 2.0 up to 2,200 MW, silent on Wivenhoe and Shoalhaven | PLEXOS `Pump Load` of each unit | `_ISP_PHES_PLEXOS_PUMP_UNITS` |
| SQ-CQ Option 7 in winter | IASR +685 MW in every season | +250 MW in winter, as PLEXOS | `_ISP26_OPTION_SEASONAL_INCREASES` |
| Latrobe SEV-MEL augmentation | IASR note: 1,175 / 1,560 / 2,000 MW by season | 1,775 MW in every season, as PLEXOS | `_ISP26_LINE_CAPACITY_REVISIONS` |
| Waratah Super Battery SIPS | A workbook cell could read as an extra 250 MW | Not added; dates from PLEXOS | `_ISP26_LINE_CAPACITY_REVISIONS` |
| Named VRE capacity | IASR `Maximum capacity` (Bald Hills 106.6 MW) | PLEXOS units × max capacity (106.0 MW), as Core | `ParseISP-2026vre.jl` |
| Hydrogen GG and MEL domestic load | IASR GG and MEL | CQ and WNV, as PLEXOS | `_ISP26_HYDROGEN_DOMESTIC_MERGE` |
| Hydrogen SA REZ split | IASR per subregion | PLEXOS REZ shares | `_ISP26_HYDROGEN_SA_REZ_SHARES` |
| Hydrogen monthly shape | PLEXOS splits by days in month | IASR monthly profile | `ParseISP-2026hydrogen.jl` |
| Hydrogen baseload | PLEXOS rounds up to 0.1 MW | IASR value, unrounded | `ParseISP-2026hydrogen.jl` |
| Arc-furnace load in leap years | PLEXOS divides by 8,784 h in the wrong years | IASR value over the true hours | `ParseISP-2026hydrogen.jl` |
| Hydrogen Slower Growth `lmax` | Core totals | PLEXOS `Max Load` | `ParseISP-2026hydrogen.jl` |
| S2 to NSA flexible electrolyser | PLEXOS object in no hydrogen demand, `Max Load` 0 | Left out; not an IASR candidate | `ParseISP-2026hydrogen.jl` |
| Hydro Tas NS flexibility | PLEXOS `Hydro TAS` head generator (50 MW from Dec 2030, `Mark-up` 1,000, Step Change and Accelerated Transition) with no IASR row | Left out; `Hydro TAS` storage energy stays with the 45 built units | `HYDRO2026_UNBUILT_HEAD_GENERATORS` |

## Values missing from the sources

| Change | Gap in the sources | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Lower Tumut energy | No 2026 storage duration | 2024 ISP Tumut 3 energy ÷ 2026 capacity | `_ISP26_LOWER_TUMUT_2024_EMAX_MWH` |
| Tumut 3 pump capacity | Table cell blank | 600 MW from the table's footnote 2 | `_ISP26_TUMUT3_PUMP_CAPACITY_MW` |
| Pumped-hydro `ESS.type` | Not published | 2024 ISP pumped-storage table | `_ISP26_PHES_2024_TYPE_KEYS` |
| Hydro category and turbine | Workbook says only `Hydro` | 2024 ISP station table | `ISP24_STATION_BY_ISP26_HYDRO_STATION` |
| Minimum up and down times | Not in the 2026 workbook | 2024 and 2019 workbooks | `ParseISP-2026generation.jl` |
| DSP band costs | No price per band | PLEXOS `DSP Bid Price`, each band's upper price (500, 7,500, and 7,501 \$/MWh); reliability response at the AER 2025 NEM residential value of customer reliability (43,060 \$/MWh), where PLEXOS gives its generator a 20,300 \$/MWh `VO&M Charge` | `ISP26_DSP_PRICE_BANDS` |
| EV charging limit (`EVVPP.lmax`) | No charging limit | Financial-year maximum of the POE10/50 trace | `ParseISP-2026demand.jl` |
| Line reliability | Some flow paths have no row | 0% outage, 1 h repair | `ParseISP-2026network.jl` |
| Augmentation circuit counts | Counts missing or ambiguous | Set per option | `_ISP26_OPTION_CIRCUIT_COUNTS` |
| Tasmanian deep storage durations | 20/24/48 h split not identified | 20 h stock is zero; 24 h and 48 h solved from the totals | `ParseISP-2026odp-storage.jl` |
| Hydrogen monthly excess | No rule given | Moved to adjacent months | `ParseISP-2026hydrogen.jl` |
| Hydro trace gaps | Kuranda 2041-07-01 to 2041-08-03 missing | Previous value held | `ParseISP-2026hydroschedule.jl` |
| Trevallyn seasonal columns | Relation to the unsuffixed column not stated | Not used | `HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES` |

## Representation choices

| Change | Source representation | ParseISP representation | Where in ParseISP |
| --- | --- | --- | --- |
| Tumut 3 | Six `Hydro` generators | One pumped-hydro `ESS` | `_ISP26_TUMUT3_STATION` |
| Tantangara releases | PLEXOS also has an unlimited waterway to Tumut | Snowy 2.0 route at every date | `HYDRO2026_CASCADE_DOWNSTREAM` |
| Negative hydro inflows | Negative m³/s values | Netted against nearby positive inflow | `ParseISP-2026hydroschedule.jl` |
| SESA negative demand | Negative trace values | Reallocated | `ParseISP-2026core.jl` |
| Hydro trace and annual limit | Both published for some stations | Trace only | `ParseISP-2026hydroschedule.jl` |
| Seasonal gas pipeline capacity (EGP) | Two seasonal values | Larger value in both directions | `ParseISP-2026gas.jl` |
| New-entrant gas CO₂ | Factor varies by scenario and year | Static Step Change 2033-34 value | `ParseISP-2026generation.jl` |
| Aggregate VRE auxiliary load | Existing units lower than new entrants | New-entrant value | `ParseISP-2026generation.jl` |
| New England REZ | Anticipated and also a Core ODP option | Built once, on the timing date | `_ISP26_COMMITTED_LINE_BUILDS` |
| Static rooftop PV capacity | Varies by scenario | One scenario and year | `_ISP26_RTPV_STATIC_SCENARIO` |
| QNI and VSA outage rates | A credible contingency rate and a reclassification rate for each | Credible contingency rate only; `Line` holds one rate | `_ISP26_LINE_RELIABILITY_EXCLUSIONS` |
| VSA outage rate after PEC stage 2 | Set to 0% after PEC stage 2 | Static rate in every year | `_ISP26_LINE_RELIABILITY_EXCLUSIONS` |

## External facts

| Change | Source value | ParseISP uses | Where in ParseISP |
| --- | --- | --- | --- |
| Meadowbank turbine | 2024 ISP station table type | Kaplan, after the 2015 refit | `HYDRO2026_TURBINE_OVERRIDES` |
| Demand value of lost load | Not published | AEMC market price cap | `_ISP26_DEMAND_VOLL_PER_MWH` |
