#src # NOTE: Purpose: Select the scenarios and time blocks that a dataset build fills.
# # 2026 ISP: Building a problem table
#
# The problem table lists the scenarios and time blocks that ParseISP uses to build schedules.
# `build_datasets(ISP26())` creates the table automatically.
# You can also build the table on its own to see how ParseISP divides a year or a date range into blocks, without downloading any data.

using ParseISP
using Dates
using DataFrames
nothing #hide

# ## Problem-table schema
#
# Each row describes one scenario in one time block.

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
#-

# Each block name starts with a 2026 ISP scenario label.

SCENARIO_LABELS = Dict(id => ParseISP.isp2026_scenario_label(id) for id = 1:3)
DataFrame(
    scenario = sort(collect(keys(SCENARIO_LABELS))),
    label = [SCENARIO_LABELS[id] for id in sort(collect(keys(SCENARIO_LABELS)))],
)
#-

# ## Whole-year blocks
#
# `build_problem_rows_year` splits a planning year into January–June and July–December, so that each block uses the inputs of one financial year.
# Three scenarios therefore give six rows.

year_rows = ParseISP.build_problem_rows_year(2030, [1, 2, 3], SCENARIO_LABELS)
@assert nrow(year_rows) == 6 #hide
year_rows
#-

# ## Date ranges
#
# `build_problem_rows_range` takes the start of the first interval and the start of the last interval, so a range that includes all of 30 September ends at 23:30 with the default `tstep = 30`.
# A range that does not cross 1 July gives one block per scenario.

ParseISP.build_problem_rows_range(
    DateTime(2031, 7, 1, 0, 0, 0),
    DateTime(2031, 9, 30, 23, 30, 0),
    [1, 2, 3],
    SCENARIO_LABELS,
).name

# A range is split at each 1 July that it crosses, in the same way as a planning year.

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
# Both functions take the IDs of the scenarios to include.

ParseISP.build_problem_rows_year(2030, [2], SCENARIO_LABELS).name

# `ParseISP.fill_problem_table_year` and `ParseISP.fill_problem_table_drange` append the same rows to the `problem` table of a `ParseISPtimeConfig`.
# The `edition` argument sets the scenario labels.

tc = ParseISP.ParseISPtimeConfig()
ParseISP.fill_problem_table_year(tc, 2030; edition = ISP26(), sce = [3])
tc.problem.name

# ## What to remember
#
# - A block ends at the start of its last interval, 23:30 with the default `tstep = 30` and 23:00 with `tstep = 60`. With `tstep = 60`, date-range bounds must be whole hours.
# - `build_datasets(ISP26())` creates these blocks from its `years` or `drange` argument, within the [scheduled period](../../../api.md#Planning-years,-date-ranges,-scenarios,-and-POE) of 1 July 2026 to 30 June 2050. The years 2026 and 2050 therefore give one block per scenario instead of two.
