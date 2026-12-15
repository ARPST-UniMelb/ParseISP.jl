```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/bev_phev_consumption.jl"
```

# 2026 ISP: BEV_PHEV_Consumption (GWh)

## What this is

`BEV_PHEV_Consumption (GWh)`. Annual energy consumption for battery and plug-in hybrid electric vehicles, in GWh, by scenario, region, and financial year.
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
    "BEV_PHEV_Consumption (GWh)",
)
````

```@raw html
</details>
```

| Source spec | Cell range | Columns or description | Consumer |
|:--|:--|:--|:--|
| isp2026_ev_consumption_gwh | B1:AY261 | 2025 IASR BEV/PHEV consumption source in GWh. | `_isp2026_evvpp_regional_energy` |


## Where to go next

- [2025 IASR EV workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
