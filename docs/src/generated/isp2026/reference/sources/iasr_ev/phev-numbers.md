```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/phev_numbers.jl"
```

# 2026 ISP: PHEV_Numbers

## What this is

`PHEV_Numbers`. Vehicle counts for plug-in hybrid electric vehicles, by scenario, region, and financial year.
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
ParseISPDocUtils.sheet_spec_table(2026, "aemo-2025-iasr-ev-workbook.xlsx", "PHEV_Numbers")
````

```@raw html
</details>
```

| Source spec | Cell range | Columns or description | Consumer |
|:--|:--|:--|:--|
| phev_numbers | B1:AG303 | 2025 IASR EV vehicle-number source sheet PHEV_Numbers. | `_isp2026_ev_vehicle_numbers` |


## How ParseISP uses it

`schedule`. Read by `_isp2026_ev_vehicle_numbers` when `build_ISP26_datasets` builds EV schedules.

## Where to go next

- [2025 IASR EV workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
