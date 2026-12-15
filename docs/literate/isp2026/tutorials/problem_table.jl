#src # NOTE: Purpose: Select the scenarios and time blocks that a dataset build fills.
# # 2026 ISP: Building a problem table
#
# A problem table indexes a ParseISP build by scenario and time block. Each schedule carries the scenario and dates of its block.
# The examples run in memory and need no downloads.

using ParseISP
using Dates
using DataFrames
nothing #hide

# ## Problem-table schema
#
# Each row names a scenario and time block, and gives its start, end, problem type, and model time step.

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
#-

# The 2026 ISP scenario labels name the blocks.

SCENARIO_LABELS = Dict(id => ParseISP.isp2026_scenario_label(id) for id = 1:3)
DataFrame(
    scenario = sort(collect(keys(SCENARIO_LABELS))),
    label = [SCENARIO_LABELS[id] for id in sort(collect(keys(SCENARIO_LABELS)))],
)
#-

# ## Whole-year blocks
#
# `build_problem_rows_year` splits a planning year into January to June and July to December blocks, so three scenarios give six rows.

year_rows = ParseISP.build_problem_rows_year(2030, [1, 2, 3], SCENARIO_LABELS)
@assert nrow(year_rows) == 6 #hide
year_rows
#-

# ## Date ranges
#
# `build_problem_rows_range` takes explicit `DateTime` bounds.
# A range on one side of 1 July gives one block per scenario.

ParseISP.build_problem_rows_range(
    DateTime(2031, 7, 1, 0, 0, 0),
    DateTime(2031, 9, 30, 23, 30, 0),
    [1, 2, 3],
    SCENARIO_LABELS,
).name

# A range that crosses 1 July is split into two blocks per scenario, so each block matches the source inputs of one financial year.

split_rows = ParseISP.build_problem_rows_range(
    DateTime(2030, 4, 1, 0, 0, 0),
    DateTime(2030, 9, 30, 23, 30, 0),
    [1, 2, 3],
    SCENARIO_LABELS,
)
@assert nrow(split_rows) == 6 #hide
split_rows[:, [:name, :dstart, :dend]]
#-

# ## Selected scenarios
#
# Both functions take the scenario IDs to include, and the half-year split stays the same.

ParseISP.build_problem_rows_year(2030, [2], SCENARIO_LABELS).name

# `ParseISP.fill_problem_table_year` and `ParseISP.fill_problem_table_drange` append the same rows to the `problem` table of a `ParseISPtimeConfig`, named with the scenario labels of `edition`.

tc = ParseISP.ParseISPtimeConfig()
ParseISP.fill_problem_table_year(tc, 2030; edition = 2026, sce = [3])
tc.problem.name

# ## What to remember
#
# - A whole year gives two half-year blocks per scenario, and the first ends at 30 June 23:30 while the second starts at 1 July 00:00.
# - A date range gives one block per financial year it touches.
# - A block ends at the start of its last interval, 23:30 with the default `tstep = 30` and 23:00 with `tstep = 60`, when date-range bounds must be whole hours.
# - `build_ISP26_datasets` creates these blocks itself from its `years` or `drange` argument.
