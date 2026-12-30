```@meta
EditURL = "../../../../literate/isp2026/tutorials/problem_table.jl"
```

# 2026 ISP: Building a problem table

The problem table lists the scenarios and time blocks that ParseISP uses to build schedules.
`build_datasets(ISP26())` creates the table automatically.
You can also build the table on its own to see how ParseISP divides a year or a date range into blocks, without downloading any data.

````julia
using ParseISP
using Dates
using DataFrames
````

## Problem-table schema

Each row describes one scenario in one time block.

````julia
problem_schema = DataFrame(
    Field = names(ParseISP.ParseISPtimeConfig().problem),
    Meaning = [
        "Problem-row identifier",
        "Scenario and time-block name",
        "ISP scenario identifier",
        "Weight of the problem, always 1.0",
        "Study type, always UC (unit commitment)",
        "Start of the first interval",
        "Start of the last interval",
        "Model time step in minutes",
    ],
)
problem_schema
````

| Field | Meaning |
|:--|:--|
| id | Problem-row identifier |
| name | Scenario and time-block name |
| scenario | ISP scenario identifier |
| weight | Weight of the problem, always 1.0 |
| problem_type | Study type, always UC (unit commitment) |
| dstart | Start of the first interval |
| dend | Start of the last interval |
| tstep | Model time step in minutes |


Each block name starts with a 2026 ISP scenario label.

````julia
SCENARIO_LABELS = Dict(id => ParseISP.isp2026_scenario_label(id) for id = 1:3)
DataFrame(
    scenario = sort(collect(keys(SCENARIO_LABELS))),
    label = [SCENARIO_LABELS[id] for id in sort(collect(keys(SCENARIO_LABELS)))],
)
````

| scenario | label |
|--:|:--|
| 1 | Slower Growth |
| 2 | Step Change |
| 3 | Accelerated Transition |


## Whole-year blocks

`build_problem_rows_year` splits a planning year into January–June and July–December, so that each block uses the inputs of one financial year.
Three scenarios therefore give six rows.

````julia
year_rows = ParseISP.build_problem_rows_year(2030, [1, 2, 3], SCENARIO_LABELS)
year_rows
````

| id | name | scenario | weight | problem_type | dstart | dend | tstep |
|--:|:--|--:|--:|:--|:--|:--|--:|
| 1 | Slower_Growth_2030_H1 | 1 | 1.0 | UC | 2030-01-01T00:00:00 | 2030-06-30T23:30:00 | 30 |
| 2 | Step_Change_2030_H1 | 2 | 1.0 | UC | 2030-01-01T00:00:00 | 2030-06-30T23:30:00 | 30 |
| 3 | Accelerated_Transition_2030_H1 | 3 | 1.0 | UC | 2030-01-01T00:00:00 | 2030-06-30T23:30:00 | 30 |
| 4 | Slower_Growth_2030_H2 | 1 | 1.0 | UC | 2030-07-01T00:00:00 | 2030-12-31T23:30:00 | 30 |
| 5 | Step_Change_2030_H2 | 2 | 1.0 | UC | 2030-07-01T00:00:00 | 2030-12-31T23:30:00 | 30 |
| 6 | Accelerated_Transition_2030_H2 | 3 | 1.0 | UC | 2030-07-01T00:00:00 | 2030-12-31T23:30:00 | 30 |


## Date ranges

`build_problem_rows_range` takes the start of the first interval and the start of the last interval, so a range that includes all of 30 September ends at 23:30 with the default `tstep = 30`.
A range that does not cross 1 July gives one block per scenario.

````julia
ParseISP.build_problem_rows_range(
    DateTime(2031, 7, 1, 0, 0, 0),
    DateTime(2031, 9, 30, 23, 30, 0),
    [1, 2, 3],
    SCENARIO_LABELS,
).name
````

````
3-element Vector{String}:
 "Slower_Growth_01072031-30092031"
 "Step_Change_01072031-30092031"
 "Accelerated_Transition_01072031-30092031"
````

A range is split at each 1 July that it crosses, in the same way as a planning year.

````julia
split_rows = ParseISP.build_problem_rows_range(
    DateTime(2030, 4, 1, 0, 0, 0),
    DateTime(2030, 9, 30, 23, 30, 0),
    [1, 2, 3],
    SCENARIO_LABELS,
)
split_rows[:, [:name, :dstart, :dend]]
````

| name | dstart | dend |
|:--|:--|:--|
| Slower_Growth_01042030-30062030 | 2030-04-01T00:00:00 | 2030-06-30T23:30:00 |
| Step_Change_01042030-30062030 | 2030-04-01T00:00:00 | 2030-06-30T23:30:00 |
| Accelerated_Transition_01042030-30062030 | 2030-04-01T00:00:00 | 2030-06-30T23:30:00 |
| Slower_Growth_01072030-30092030 | 2030-07-01T00:00:00 | 2030-09-30T23:30:00 |
| Step_Change_01072030-30092030 | 2030-07-01T00:00:00 | 2030-09-30T23:30:00 |
| Accelerated_Transition_01072030-30092030 | 2030-07-01T00:00:00 | 2030-09-30T23:30:00 |


## Selected scenarios

Both functions take the IDs of the scenarios to include.

````julia
ParseISP.build_problem_rows_year(2030, [2], SCENARIO_LABELS).name
````

````
2-element Vector{String}:
 "Step_Change_2030_H1"
 "Step_Change_2030_H2"
````

`ParseISP.fill_problem_table_year` and `ParseISP.fill_problem_table_drange` append the same rows to the `problem` table of a `ParseISPtimeConfig`.
The `edition` argument sets the scenario labels.

````julia
tc = ParseISP.ParseISPtimeConfig()
ParseISP.fill_problem_table_year(tc, 2030; edition = ISP26(), sce = [3])
tc.problem.name
````

````
2-element Vector{String}:
 "Accelerated_Transition_2030_H1"
 "Accelerated_Transition_2030_H2"
````

## What to remember

- A block ends at the start of its last interval, 23:30 with the default `tstep = 30` and 23:00 with `tstep = 60`. With `tstep = 60`, date-range bounds must be whole hours.
- `build_datasets(ISP26())` creates these blocks from its `years` or `drange` argument, within the [scheduled period](../../../api.md#Planning-years,-date-ranges,-scenarios,-and-POE) of 1 July 2026 to 30 June 2050. The years 2026 and 2050 therefore give one block per scenario instead of two.
