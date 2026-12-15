```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/hybrid_site_limits.jl"
```

# 2026 ISP: Hybrid site limits

## What this is

`Hybrid site limits`. Interval-level charging/dispatch limits for sites with a combination of VRE and battery storage at one connection point.
[Demand and distributed resources](../../../../shared/source-material/demand-and-distributed-resources.md) explains the subject and how ParseISP uses it.


## How it is read

### Hybrid-site limits

Contains the verified hybrid-site limit source table.

Table set ranges: title `Hybrid site limits!B8:G8`; notes none; table `Hybrid site limits!B9:G67`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hybrid_site_limits_hybrid_site_limits = parse_table_set(
    "Hybrid site limits",
    "Hybrid-site limits";
    title_range = "B8:G8",
    note_ranges = String[],
    table_range = "B9:G67",
)
show_table(hybrid_site_limits_hybrid_site_limits)
````

```@raw html
</details>
```

Hybrid-site limits: 58 rows × 6 columns [Hybrid site limits!B9:G67] (showing first 10 of 58 rows)

| IASR ID | Status | Technology | Region | Site Name | Connection Capacity (MW) |
|:--|:--|:--|:--|:--|--:|
| Barnawartha Solar Farm | Additional policy-supported project | Large scale Solar PV | VIC | Barnawartha Solar | 64 |
| Barnawartha Solar Farm BESS | Additional policy-supported project | Battery storage (2hrs storage) | VIC | missing | 64 |
| Barwon Solar Farm | Anticipated | Large scale Solar PV | VIC | Barwon Solar | 250 |
| Barwon Solar Farm BESS | Additional policy-supported project | Battery storage (2hrs storage) | VIC | Barwon Solar | 250 |
| Bendemeer Energy Hub Solar Farm | Additional policy-supported project | Large scale Solar PV | NSW | Bendemeer Solar | 200 |
| Bendemeer Energy Hub BESS | Additional policy-supported project | Battery storage (2hrs storage) | NSW | Bendemeer Solar | 200 |
| Blind Creek Solar Farm | Committed | Large scale Solar PV | NSW | Blind Creek Solar | 300 |
| Blind Creek Solar Farm BESS | Committed | Battery storage (2hrs storage) | NSW | Blind Creek Solar | 300 |
| Bundey Solar Farm | Additional policy-supported project | Large scale Solar PV | SA | Bundey Solar | 1200 |
| Bundey Solar Farm BESS 1 | Additional policy-supported project | Battery storage (4hrs storage) | SA | missing | 1200 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
