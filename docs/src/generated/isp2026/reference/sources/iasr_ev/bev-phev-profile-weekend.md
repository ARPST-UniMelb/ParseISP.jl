```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/bev_phev_profile_weekend.jl"
```

# 2026 ISP: BEV_PHEV_Profile_kW (Weekend)

## What this is

`BEV_PHEV_Profile_kW (Weekend)`. The weekend charging profile for battery and plug-in hybrid electric vehicles, in kW, by scenario, region, vehicle type, charge type, and interval.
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
    "BEV_PHEV_Profile_kW (Weekend)",
)
````

```@raw html
</details>
```

| Source spec | Cell range | Columns or description | Consumer |
|:--|:--|:--|:--|
| isp2026_ev_profile_weekend | B1:AY296 | 2025 IASR indicative weekend charging profiles in kW/vehicle. | `_isp2026_ev_profiles` |


## How ParseISP uses it

`schedule`. Read by `_isp2026_ev_profiles` when `build_ISP26_datasets` builds EV schedules.

## Where to go next

- [2025 IASR EV workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
