```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/generation_limits.jl"
```

# 2024 ISP: Generation limits

## What this is

`Generation limits`. Generator operating limits — Coal minimum stable level (MW, existing generators).


## How it is read

### Generator operating limits

Text source ranges: title `Generation limits!B2:B2`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generation_limits_text_01_title = read_source_range("Generation limits", "B2:B2");
````

```@raw html
</details>
```

### Source notes 2

Text source ranges: title `Generation limits!B4:B4`; notes `Generation limits!B5:I5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generation_limits_text_02_title = read_source_range("Generation limits", "B4:B4");
generation_limits_text_02_notes =
    [read_source_range("Generation limits", cell_range) for cell_range in ["B5:I5"]];
````

```@raw html
</details>
```

### Coal minimum stable level

Table set ranges: title `Generation limits!B7:B7`; notes none; table `Generation limits!B8:D52`.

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

`static`. Read by `coal_minimum_stable_generation`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
