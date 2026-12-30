```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/fcev_numbers.jl"
```

# 2026 ISP: FCEV_Numbers

## What this is

The `FCEV_Numbers` worksheet gives the number of fuel cell electric vehicles (FCEVs) by vehicle type, scenario, region, and financial year.
In Slower Growth and Step Change, only trucks and buses use fuel cells, because AEMO "has removed FCEV residential and commercial cars" from these scenarios ([2025 IASR, p. 91](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=91)).
These vehicles run on hydrogen, so [`BEV_PHEV_Consumption (GWh)`](bev-phev-consumption.md) does not include them.
[`Fuel cell EVs`](../inputs_and_assumptions/fuel-cell-evs.md) gives the total for each subregion.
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
ParseISPDocUtils.sheet_spec_table(2026, "aemo-2025-iasr-ev-workbook.xlsx", "FCEV_Numbers")
````

```@raw html
</details>
```

| Source spec | Cell range | Columns or description |
|:--|:--|:--|
| fcev_numbers | B1:AG303 | 2025 IASR EV vehicle-number source sheet FCEV_Numbers. |


## Where to go next

- [2025 IASR EV workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
