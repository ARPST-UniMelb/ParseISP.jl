```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/retirement.jl"
```

# 2026 ISP: Retirement

## What this is

The `Retirement` worksheet gives the calendar year in which each generating unit is expected to close, and the retirement cost of each type of generator in \$/MW.
For a unit without an announced closure, the year is the commissioning date plus the technical life of its technology (`Retirement!B4`).
AEMO's model can retire a unit earlier (`Retirement!B5`).
For coal units, the retirement costs do not include the cost of replacing the fault level contribution, which is in [`Power System Security`](power-system-security.md) (`Retirement!B6`).
[Generator reliability and retirement](../../../../shared/source-material/generator-reliability-and-retirement.md) explains the subject and how ParseISP uses it.


## How it is read

### Expected generator closure years

The table is in `Retirement!B12:F738`, its title is in `B8:F8`, and its notes are in `B9:F10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
retirement_expected_generator_closure_years = parse_table_set(
    "Retirement",
    "Expected generator closure years";
    title_range = "B8:F8",
    note_ranges = ["B9:F10"],
    table_range = "B12:F738",
)
show_table(retirement_expected_generator_closure_years)
````

```@raw html
</details>
```

Expected generator closure years: 726 rows × 5 columns [Retirement!B12:F738] (showing first 10 of 726 rows)

| IASR ID | Power Station | Technology Type | Status | Expected Closure Year (Calendar year) |
|:--|:--|:--|:--|--:|
| BW01 | Bayswater | Steam Sub Critical | Existing | 2033 |
| BW02 | Bayswater | Steam Sub Critical | Existing | 2033 |
| BW03 | Bayswater | Steam Sub Critical | Existing | 2033 |
| BW04 | Bayswater | Steam Sub Critical | Existing | 2033 |
| CALL_B_1 | Callide B | Steam Sub Critical | Existing | 2031 |
| CALL_B_2 | Callide B | Steam Sub Critical | Existing | 2031 |
| CPP_3 | Callide C | Steam Super Critical | Existing | 2051 |
| CPP_4 | Callide C | Steam Super Critical | Existing | 2051 |
| ER01 | Eraring | Steam Sub Critical | Existing | 2029 |
| ER02 | Eraring | Steam Sub Critical | Existing | 2029 |


### Generator retirement costs (\$/MW)

The table is in `Retirement!H12:I43`, its title is in `H8:I8`, and its notes are in `B6`, `H9:I9`, and `H44:H50`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
retirement_generator_retirement_costs = parse_table_set(
    "Retirement",
    "Generator retirement costs (\$/MW)";
    title_range = "H8:I8",
    note_ranges = ["B6:B6", "H9:I9", "H44:H50"],
    table_range = "H12:I43",
)
show_table(retirement_generator_retirement_costs)
````

```@raw html
</details>
```

Generator retirement costs (\$/MW): 31 rows × 2 columns [Retirement!H12:I43] (showing first 10 of 31 rows)

| Technology Type | Retirement (\$/MW) |
|:--|--:|
| Steam Sub Critical | 254000 |
| Steam Super Critical | 247000 |
| CCGT - Gas Turbine | 105500 |
| CCGT - Steam Turbine | 105500 |
| CCGT | 105500 |
| CCGT with CCS | 121000 |
| OCGT (large GT) | 37000 |
| OCGT (small GT) | 38000 |
| Large scale Solar PV | 110000 |
| Solar Thermal (16hrs storage) | 384000 |


## How ParseISP uses it

The expected closure years show which stations retire within the schedules when the Core outlook does not list them.
AEMO's 2026 ISP PLEXOS models give the date of each unit in `Generator_n_sched` ([Retirements](../../../../../editions/isp2026-preprocessing.md#Retirements)).
After a wind or solar farm retires, `Generator_pmax_sched` no longer uses its trace, and `Generator_capacity_sched` still follows the Core outlook.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
