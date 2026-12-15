```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/coal_min_stable_level.jl"
```

# 2026 ISP: Coal Min Stable Level

## What this is

`Coal Min Stable Level`. Coal generator minimum stable levels.
[Generator operating assumptions](../../../../shared/source-material/generator-operation.md) explains the subject and how ParseISP uses it.


## How it is read

### Coal generator minimum stable levels

Table set ranges: title `Coal Min Stable Level!B2:G2`; notes `Coal Min Stable Level!B3:G8`, `Coal Min Stable Level!B10:G10`, `Coal Min Stable Level!B58:G63`; table `Coal Min Stable Level!B12:G57`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_min_stable_level_coal_generator_minimum_stable_levels = parse_table_set(
    "Coal Min Stable Level",
    "Coal generator minimum stable levels";
    title_range = "B2:G2",
    note_ranges = ["B3:G8", "B10:G10", "B58:G63"],
    table_range = "B12:G57",
    header_rows = 2,
)
show_table(coal_min_stable_level_coal_generator_minimum_stable_levels)
````

```@raw html
</details>
```

Coal generator minimum stable levels: 44 rows × 6 columns [Coal Min Stable Level!B12:G57] (showing first 10 of 44 rows)

| IASR ID | Power Station | Technology Type | Minimum Stable Level (MW) — IASR 2023 (Backcasting) | Minimum Stable Level (MW) — Typical Lowest Band | Minimum Stable Level (MW) — Minimum Continuous Operating Level |
|:--|:--|:--|--:|--:|--:|
| BW01 | Bayswater | Steam Sub Critical | 250 | 260 | 170 |
| BW02 | Bayswater | Steam Sub Critical | 250 | 200 | 170 |
| BW03 | Bayswater | Steam Sub Critical | 250 | 200 | 170 |
| BW04 | Bayswater | Steam Sub Critical | 250 | 200 | 170 |
| ER01 | Eraring | Steam Sub Critical | 210 | 182 | 180 |
| ER02 | Eraring | Steam Sub Critical | 210 | 182 | 180 |
| ER03 | Eraring | Steam Sub Critical | 210 | 182 | 180 |
| ER04 | Eraring | Steam Sub Critical | 210 | 182 | 180 |
| MP1 | Mt Piper | Steam Sub Critical | 270 | 220 | 150 |
| MP2 | Mt Piper | Steam Sub Critical | 270 | 220 | 150 |


## How ParseISP uses it

`static`. Read by `read_isp2026_coal_minimum_stable_level`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
