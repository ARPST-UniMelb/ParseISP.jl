```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/bev_phev_profile_weekday.jl"
```

# 2026 ISP: BEV_PHEV_Profile_kW (Weekday)

## What this is

The `BEV_PHEV_Profile_kW (Weekday)` worksheet gives the average half-hourly charging of battery and plug-in hybrid electric vehicles on a weekday, in kW per vehicle, by region, vehicle type, and charging type.
The averages include the vehicles that do not charge on that day, so they are much lower than the power of a charger ([2025 IASR, p. 96](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=96)).
The worksheet has one set of profiles for all scenarios and years, and AEMO describes them as indicative and for a weekday in January 2040 in Step Change (`BEV_PHEV_Profile_kW (Weekday)!B3`).
The Vehicle to Grid and Vehicle to Home profiles contain only the charging for driving, not the energy that the vehicles later discharge (`BEV_PHEV_Profile_kW (Weekday)!B4`).
TOU Dynamic charging has no profile here, because AEMO places it in periods of low demand when it creates the demand traces (`BEV_PHEV_Profile_kW (Weekday)!B5`).
Vehicle to Grid charging also has no fixed hours (`BEV_PHEV_Profile_kW (Weekday)!B5`), so it can be at other hours than its profiles show.
[EV charging trace](../../known-issues-in-aemo-inputs.md#EV-charging-trace) compares these profiles with AEMO's half-hourly `EV` trace.
[Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

````

```@raw html
</details>
```

## How it is read

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
ParseISPDocUtils.sheet_spec_table(
    2026,
    "aemo-2025-iasr-ev-workbook.xlsx",
    "BEV_PHEV_Profile_kW (Weekday)",
)
````

```@raw html
</details>
```

| Source spec | Cell range | Columns or description |
|:--|:--|:--|
| isp2026_ev_profile_weekday | B1:AY296 | 2025 IASR indicative weekday charging profiles in kW/vehicle. |


## Where to go next

- [2025 IASR EV workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
