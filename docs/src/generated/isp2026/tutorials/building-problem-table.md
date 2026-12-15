```@meta
EditURL = "../../../../literate/isp2026/tutorials/problem_table.jl"
```

# 2026 ISP: Building a problem table

A problem table indexes a ParseISP build by scenario and time block. Each schedule carries the scenario and dates of its block.
The examples run in memory and need no downloads.

````julia
using ParseISP
using Dates
using DataFrames
````

## Problem-table schema

Each row names a scenario and time block, and gives its start, end, problem type, and model time step.

````julia
problem_schema = DataFrame(
    Field = names(ParseISP.ParseISPtimeConfig().problem),
    Meaning = [
        "Problem-row identifier",
        "Scenario and time-block name",
        "ISP scenario identifier",
        "Problem weight",
        "Downstream problem type",
        "Inclusive block start",
        "Inclusive block end",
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
| weight | Problem weight |
| problem_type | Downstream problem type |
| dstart | Inclusive block start |
| dend | Inclusive block end |
| tstep | Model time step in minutes |


The 2026 ISP scenario labels name the blocks.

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

`build_problem_rows_year` splits a planning year into January to June and July to December blocks, so three scenarios give six rows.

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

`build_problem_rows_range` takes explicit `DateTime` bounds.
A range on one side of 1 July gives one block per scenario.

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

A range that crosses 1 July is split into two blocks per scenario, so each block matches the source inputs of one financial year.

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

Both functions take the scenario IDs to include, and the half-year split stays the same.

````julia
ParseISP.build_problem_rows_year(2030, [2], SCENARIO_LABELS).name
````

````
2-element Vector{String}:
 "Step_Change_2030_H1"
 "Step_Change_2030_H2"
````

`ParseISP.fill_problem_table_year` and `ParseISP.fill_problem_table_drange` append the same rows to the `problem` table of a `ParseISPtimeConfig`, named with the scenario labels of `edition`.

````julia
tc = ParseISP.ParseISPtimeConfig()
ParseISP.fill_problem_table_year(tc, 2030; edition = 2026, sce = [3])
tc.problem.name
````

````
2-element Vector{String}:
 "Accelerated_Transition_2030_H1"
 "Accelerated_Transition_2030_H2"
````

## What to remember

- A whole year gives two half-year blocks per scenario, and the first ends at 30 June 23:30 while the second starts at 1 July 00:00.
- A date range gives one block per financial year it touches.
- A block ends at the start of its last interval, 23:30 with the default `tstep = 30` and 23:00 with `tstep = 60`, when date-range bounds must be whole hours.
- `build_ISP26_datasets` creates these blocks itself from its `years` or `drange` argument.
