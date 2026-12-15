```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/overview.jl"
```

# 2026 ISP: 2025 IASR EV workbook

The 2025 IASR EV workbook (`aemo-2025-iasr-ev-workbook.xlsx`) is a separate release from the
inputs and assumptions workbook. The table below links the workbook sheets documented here.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames

SHEET_PAGE_SLUGS = [
    "BEV_Numbers" => "bev-numbers.md",
    "PHEV_Numbers" => "phev-numbers.md",
    "FCEV_Numbers" => "fcev-numbers.md",
    "Hybrid_Numbers" => "hybrid-numbers.md",
    "ICE_Numbers" => "ice-numbers.md",
    "BEV_PHEV_Consumption (GWh)" => "bev-phev-consumption.md",
    "BEV_PHEV_Charge_Type (%)" => "bev-phev-charge-type.md",
    "BEV_PHEV_Profile_kW (Weekday)" => "bev-phev-profile-weekday.md",
    "BEV_PHEV_Profile_kW (Weekend)" => "bev-phev-profile-weekend.md",
]

rows = DataFrame(sheet = ["[$(name)]($(slug))" for (name, slug) in SHEET_PAGE_SLUGS])
rename(rows, ["Sheet"])
````

```@raw html
</details>
```

| Sheet |
|:--|
| [BEV_Numbers](bev-numbers.md) |
| [PHEV_Numbers](phev-numbers.md) |
| [FCEV_Numbers](fcev-numbers.md) |
| [Hybrid_Numbers](hybrid-numbers.md) |
| [ICE_Numbers](ice-numbers.md) |
| [BEV_PHEV_Consumption (GWh)](bev-phev-consumption.md) |
| [BEV_PHEV_Charge_Type (%)](bev-phev-charge-type.md) |
| [BEV_PHEV_Profile_kW (Weekday)](bev-phev-profile-weekday.md) |
| [BEV_PHEV_Profile_kW (Weekend)](bev-phev-profile-weekend.md) |
