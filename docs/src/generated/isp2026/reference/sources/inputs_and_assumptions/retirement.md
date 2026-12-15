```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/retirement.jl"
```

# 2026 ISP: Retirement

## What this is

`Retirement`. Announced and end-of-technical-life generator retirement.
[Generator reliability and retirement](../../../../shared/source-material/generator-reliability-and-retirement.md) explains the subject and how ParseISP uses it.


## How it is read

### Expected generator closure years

Table set ranges: title `Retirement!B8:F8`; notes `Retirement!B9:F10`; table `Retirement!B12:F738`.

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

Table set ranges: title `Retirement!H8:I8`; notes `Retirement!B6:B6`, `Retirement!H9:I9`, `Retirement!H44:H50`; table `Retirement!H12:I43`.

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


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
