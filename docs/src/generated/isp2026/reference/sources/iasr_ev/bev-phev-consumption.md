```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/bev_phev_consumption.jl"
```

# 2026 ISP: BEV_PHEV_Consumption (GWh)

## What this is

The `BEV_PHEV_Consumption (GWh)` worksheet gives the electricity that battery and plug-in hybrid electric vehicles use for driving, by vehicle type, scenario, region, and financial year.
In Step Change in FY2035–36, trucks and buses are 2% of these vehicles in the NEM but use 31% of the electricity, so the average electricity per vehicle is higher than the electricity that a car uses.
The electricity does not include network losses, which AEMO's half-hourly `EV` trace includes ([Network losses](../../demand-components.md#Network-losses)).
[`Battery & Plug-in EVs`](../inputs_and_assumptions/battery-plug-in-evs.md) gives the total for each subregion.
The `WEM` tables are for Western Australia, which is not in the NEM.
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

| Source spec | Cell range | Columns or description |
|:--|:--|:--|
| isp2026_ev_consumption_gwh | B1:AY261 | 2025 IASR BEV/PHEV consumption source in GWh. |


## How ParseISP uses it

ParseISP multiplies the electricity in this worksheet by the shares of TOU Dynamic charging in [`BEV_PHEV_Charge_Type (%)`](bev-phev-charge-type.md) to calculate `EVVPP_energy_sched`, the energy that coordinated EV charging needs in each financial year ([Coordinated EV charging (`EVVPP`) outputs](../../../../../editions/isp2026-demand-schedules.md#Coordinated-EV-charging-(EVVPP)-outputs)).

## Where to go next

- [2025 IASR EV workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
