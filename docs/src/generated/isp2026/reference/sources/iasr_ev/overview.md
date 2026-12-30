```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/iasr_ev/overview.jl"
```

# 2026 ISP: 2025 IASR EV workbook

The 2025 IASR EV workbook (`aemo-2025-iasr-ev-workbook.xlsx`) gives AEMO's electric vehicle (EV) forecast for the 2026 ISP by vehicle type, with the charging types and the half-hourly charging profiles.
The inputs and assumptions workbook, a separate file, gives the numbers and electricity of the same forecast for each subregion ([`Battery & Plug-in EVs`](../inputs_and_assumptions/battery-plug-in-evs.md) and [`Fuel cell EVs`](../inputs_and_assumptions/fuel-cell-evs.md)).
The table links to the page of each worksheet.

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
rename(rows, ["Worksheet"])
````

```@raw html
</details>
```

| Worksheet |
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
