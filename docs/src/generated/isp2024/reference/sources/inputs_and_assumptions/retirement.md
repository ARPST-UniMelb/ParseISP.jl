```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/retirement.jl"
```

# 2024 ISP: Retirement

## What this is

`Retirement`. Expected closure years (calendar year; generator units used in ISP 2024 modelling).


## How it is read

### Workbook description

Text source ranges: title `Retirement!B2:I2`; notes `Retirement!B3:I4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
retirement_description_title = read_source_range("Retirement", "B2:I2");
retirement_description_notes =
    [read_source_range("Retirement", cell_range) for cell_range in ["B3:I4"]];
````

```@raw html
</details>
```

### Expected closure years

Table set ranges: title `Retirement!B5:E5`; notes `Retirement!B6:E7`, `Retirement!B461:E461`; table `Retirement!B9:E460`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
retirement_closure_years = parse_table_set(
    "Retirement",
    "expected closure years";
    title_range = "B5:E5",
    note_ranges = ["B6:E7", "B461:E461"],
    table_range = "B9:E460",
)
show_table(retirement_closure_years)
````

```@raw html
</details>
```

expected closure years: 451 rows × 4 columns [Retirement!B9:E460] (showing first 10 of 451 rows)

| Generator name | DUID | Expected Closure Year (Calendar year) | QEJP Expected Closure Year (Calendar year) - Phase 1 / Phase2 / Phase3 |
|:--|:--|--:|:--|
| Bayswater | BW01 | 2033 | missing |
| Bayswater | BW02 | 2033 | missing |
| Bayswater | BW03 | 2033 | missing |
| Bayswater | BW04 | 2033 | missing |
| Callide B | CALL_B_1 | 2028 | 2027 / 2028 / 2035 |
| Callide B | CALL_B_2 | 2028 | 2027 / 2028 / 2035 |
| Callide C | CPP_3 | 2051 | missing |
| Callide C | CPP_4 | 2051 | missing |
| Eraring\* | ER01 | 2025 | missing |
| Eraring | ER02 | 2025 | missing |


### Retirement costs

Table set ranges: title `Retirement!H5:I5`; notes `Retirement!H6:I6`; table `Retirement!H9:I16`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
retirement_costs = parse_table_set(
    "Retirement",
    "retirement costs";
    title_range = "H5:I5",
    note_ranges = ["H6:I6"],
    table_range = "H9:I16",
)
show_table(retirement_costs)
````

```@raw html
</details>
```

retirement costs: 7 rows × 2 columns [Retirement!H9:I16]

| Generator | Retirement / Rehabilitation cost (real 2023 \$/MW) |
|:--|--:|
| Black Coal | 191000 |
| Brown Coal | 191000 |
| CCGT | 155000 |
| OCGT | 54000 |
| Pumped hydro | 128000 |
| Single-axis tracking solar | 26000 |
| Wind | 13000 |


## How ParseISP uses it

`static`. Read by `generator_retirements`.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
