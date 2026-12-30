```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/generation_limits.jl"
```

# 2024 ISP: Generation limits

## What this is

The `Generation limits` worksheet gives the minimum stable level of each existing coal unit, from AEMO's analysis of past generation and operation (`Generation limits!B4`).
[`GPG Min Stable Level`](gpg-min-stable-level.md) gives the levels of gas units (`Generation limits!B5`).


## How it is read

### Coal minimum stable level

The table is in `Generation limits!B8:D52`, and its title is in `B7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generation_limits_table_01 = parse_table_set(
    "Generation limits",
    "Coal minimum stable level";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:D52",
)
show_table(generation_limits_table_01)
````

```@raw html
</details>
```

Coal minimum stable level: 44 rows × 3 columns [Generation limits!B8:D52] (showing first 10 of 44 rows)

| Generator Station | Generating unit | Minimum Stable Level (MW) |
|:--|:--|--:|
| Bayswater | BW01 | 250 |
| Bayswater | BW02 | 250 |
| Bayswater | BW03 | 250 |
| Bayswater | BW04 | 250 |
| Eraring | ER01 | 210 |
| Eraring | ER02 | 210 |
| Eraring | ER03 | 210 |
| Eraring | ER04 | 210 |
| Mt Piper | MP1 | 270 |
| Mt Piper | MP2 | 270 |


## How ParseISP uses it

ParseISP writes the levels to `Generator.pmin`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
