```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/coal_min_stable_level.jl"
```

# 2026 ISP: Coal Min Stable Level

## What this is

The `Coal Min Stable Level` worksheet gives three minimum stable levels for each coal unit (`Coal Min Stable Level!B4:B6`):

- `IASR 2023 (Backcasting)`: the level in the previous report, for models of past years.
- `Typical Lowest Band`: the power that a unit typically offers at its lowest price, when the risk of negative prices is not material.
- `Minimum Continuous Operating Level`: the lowest power that a unit could offer continuously as the risk of negative prices grows.

The levels do not cover two-shifting, in which a unit goes offline and comes back within 12 hours (`Coal Min Stable Level!B8` and `B61`).
The output of a coal unit can therefore also be zero for some hours.


## How it is read

### Coal generator minimum stable levels

The table is in `Coal Min Stable Level!B12:G57`, its title is in `B2:G2`, and its notes are in `B3:G8`, `B10:G10`, and `B58:G63`.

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

ParseISP writes the `Minimum Continuous Operating Level`, the lowest of the three, to `Generator.pmin`.
[Generator operating assumptions](../../../../shared/source-material/generator-operation.md) compares it with the `Typical Lowest Band`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
