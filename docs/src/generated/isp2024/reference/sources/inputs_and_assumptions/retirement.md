```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/retirement.jl"
```

# 2024 ISP: Retirement

## What this is

The `Retirement` worksheet gives the calendar year in which each generating unit is expected to close, and the retirement cost of each type of generator in \$/MW.
For a unit without an announced closure, the year is the commissioning date plus the technical life of its technology (`Retirement!B3`).
AEMO's model can retire a unit earlier (`Retirement!B4`).
Eraring has 2025, because AEMO's modelling does not include the extension to August 2027 (`Retirement!B461`).
`QEJP` in the table header stands for the Queensland Energy and Jobs Plan.


## How it is read

### Expected closure years

The table is in `Retirement!B9:E460`, its title is in `B5:E5`, and its notes are in `B6:E7` and `B461:E461`.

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

The table is in `Retirement!H9:I16`, its title is in `H5:I5`, and its notes are in `H6:I6`.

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

The expected closure years show which thermal stations retire within the schedules, and AEMO's 2024 ISP PLEXOS models give the date of each unit in `Generator_n_sched` ([Retirements](../../../../../editions/isp2024-preprocessing.md#Retirements)).
The DUIDs match the wind and solar farms to their units in the PLEXOS models.
After a farm retires, `Generator_pmax_sched` no longer uses its trace, and `Generator_capacity_sched` still follows the Core outlook.

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
