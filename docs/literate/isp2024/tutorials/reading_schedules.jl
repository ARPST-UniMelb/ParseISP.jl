#src # NOTE: Purpose: teach how to read ParseISP step schedules: fill one onto a time grid, read Line limits as they change, sum a flow-path corridor over its Line rows, and read one schedule year on its own. Examples use the main datasets and hidden asserts; source quirks belong on reference pages.
# # 2024 ISP: Reading schedules
#
# Every ParseISP schedule is a step schedule: each value applies from its date until the next row of the same asset and scenario, with no interpolation.
# The `Demand_load` schedules have a row for every half-hour.
# The schedules of line limits and unit counts have rows only on some dates, so a model has to fill in the time steps between them.
#
# ## What this needs
#
# | File | Role |
# |---|---|
# | `Line.csv` | Static line identity and default limits `fwcap` and `rvcap` (MW) |
# | `Line_fwcap_sched.csv` | Forward transfer limit from each date (MW) |
# | `Line_rvcap_sched.csv` | Reverse transfer limit from each date (MW) |
# | `Line_n_tl_sched.csv` | Parallel lines crossing the flow-path boundary from each date |
# | `Line_n_cir_sched.csv` | Parallel circuits on those lines from each date |
# | `Generator.csv` | Static generator identity, shared by every schedule year |
# | `Generator_n_sched.csv` | Installed unit count from each date |
#
# A build writes one schedule folder for each requested year, such as `ODP/ref4006/schedule-2035`, where `ODP` is the development path and `ref4006` is the reference trace.
# The static tables are in the folder that contains `ODP`.
# `ParseISP.read_table(dir, name)` takes the table name without its extension, and reads CSV or Arrow outputs into a `DataFrame`.

using DataFrames
using Dates
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")
reftrace_tag = "ref4006"
development_path = "ODP"

isdir(dataset_root) || error(
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP24()).",
)

schedule_table(year, table) = ParseISP.read_table(
    joinpath(dataset_root, development_path, reftrace_tag, "schedule-$(year)"),
    table,
)

line_static = ParseISP.read_table(dataset_root, "Line")
generator_static = ParseISP.read_table(dataset_root, "Generator")
nothing #hide

# ## Filling a step schedule onto a time grid
#
# A model needs a value for every time step, not only for the dates in the schedule.
# `ParseISP.filterSortTimeseriesData` fills in each time step with the value of the latest row of the same asset.
#
# Every step schedule, such as `Generator_pmax_sched.csv`, `Line_fwcap_sched.csv`, or `ESS_emax_sched.csv`, has the columns `id`, an asset identifier, `scenario`, `date`, and `value`.
# The identifier column is named for the asset type, for example `id_gen`, `id_lin`, or `id_ess`.
# The small schedule below uses `id_asset` for two assets in scenario 2, and its last row belongs to scenario 1.

toy_schedule = DataFrame(
    id = [1, 2, 3, 4, 5, 6, 7],
    id_asset = [1, 1, 1, 2, 2, 1, 1],
    scenario = [2, 2, 2, 2, 2, 2, 1],
    date = DateTime.([
        "2029-07-01T00:00",
        "2030-01-01T00:00",
        "2030-01-01T03:00",
        "2029-10-01T00:00",
        "2030-01-01T02:00",
        "2030-01-01T05:00",
        "2030-01-01T01:00",
    ]),
    value = [999.0, 100.0, 80.0, 60.0, 40.0, 90.0, 0.0],
)
toy_schedule
#-

# The static table gives each asset a default value, like the `pmax` column of `Generator.csv` or the `fwcap` column of `Line.csv`.

toy_static = DataFrame(id_asset = [1, 2], default = [120.0, 70.0])
toy_static
#-

# The first four arguments of the call are the schedule, the time step, and the first and last time of the grid.
# The next two are the static table and its column with the default value.
# The last three select the scenario, the identifier column, and the assets.
# The step is a named tuple of a `Dates` period type `T` and a length `L`, so `(T = Minute, L = 30)` gives a 30-minute grid.

start_dt = DateTime(2030, 1, 1, 0, 0)
end_dt = DateTime(2030, 1, 1, 6, 0)

filled = ParseISP.filterSortTimeseriesData(
    toy_schedule,
    (T = Minute, L = 30),
    start_dt,
    end_dt,
    toy_static,
    "default",
    2,
    "id_asset",
    [1, 2],
)
@assert filled.date == collect(start_dt:Minute(30):end_dt) #hide
filled
#-

# The result has a `date` column and one column for each asset, with the identifier as its name.
# Asset 1 has the value 100 until 03:00, 80 until 05:00, and 90 after that.
# The row at 01:00 belongs to scenario 1, so it has no effect on the result.

@assert filled[filled.date .== DateTime(2030, 1, 1, 2, 30), "1"] == [100.0] #hide
@assert filled[filled.date .== DateTime(2030, 1, 1, 3, 0), "1"] == [80.0] #hide
@assert filled[filled.date .== end_dt, "1"] == [90.0] #hide
nothing #hide

# ### The value at the first time step
#
# The value at `start_dt` comes from the latest row at or before `start_dt` for each asset.
# Asset 1 has a row at exactly 00:00 on 1 January 2030, so its first value is 100, and the older 999 row is never used.
# Asset 2 has no row at 00:00, so its first value is 60, from its row in October 2029.

@assert filled[1, "1"] == 100.0 #hide
@assert filled[1, "2"] == 60.0 #hide
nothing #hide

# When an asset has no row at or before `start_dt`, the first value comes from the static table.
# A grid that starts in May 2029 has no earlier row for either asset, so both start at their static values.

early = ParseISP.filterSortTimeseriesData(
    toy_schedule,
    (T = Month, L = 1),
    DateTime(2029, 5, 1),
    DateTime(2029, 12, 1),
    toy_static,
    "default",
    2,
    "id_asset",
    [1, 2],
)
@assert early[1, "1"] == 120.0 #hide
@assert early[1, "2"] == 70.0 #hide
early
#-

# Without a static table, the same call fails because asset 1 has no first value.

no_static_error = try
    ParseISP.filterSortTimeseriesData(
        toy_schedule,
        (T = Month, L = 1),
        DateTime(2029, 5, 1),
        DateTime(2029, 12, 1),
        DataFrame(),
        "",
        2,
        "id_asset",
        [1],
    )
    nothing
catch err
    sprint(showerror, err)
end
@assert startswith(no_static_error, "No static/initial value found") #hide
println(no_static_error)
#-

# ### Rows must fall on the grid
#
# Every row between `start_dt` and `end_dt` must fall on a grid time.
# A row at 02:15 does not fit a 30-minute grid, and the call fails.

offgrid = vcat(
    toy_schedule,
    DataFrame(
        id = 8,
        id_asset = 1,
        scenario = 2,
        date = DateTime(2030, 1, 1, 2, 15),
        value = 70.0,
    ),
)
offgrid_error = try
    ParseISP.filterSortTimeseriesData(
        offgrid,
        (T = Minute, L = 30),
        start_dt,
        end_dt,
        toy_static,
        "default",
        2,
        "id_asset",
        [1],
    )
    nothing
catch err
    sprint(showerror, err)
end
@assert startswith(offgrid_error, "Could not find date 2030-01-01T02:15:00") #hide
println(offgrid_error)
#-

# ### Assets with no schedule rows
#
# An asset with no schedule row at or before `end_dt` has no column in the result, even when the static table has a row.
# When the static table has a column for the same quantity, the static value applies: `Generator_n_sched` has no rows for hydro stations, because their number of units does not change.
# When the static table has no such column, as for hydro inflow, the value is 0.
# `ESS_capacity_sched` is an exception, because it has no rows for coordinated customer storage (`VPP_CER_<subregion>`), and `ESS_pmax_sched` gives the power of this storage on each date.

toy_static_3 = vcat(toy_static, DataFrame(id_asset = 3, default = 50.0))
three = ParseISP.filterSortTimeseriesData(
    toy_schedule,
    (T = Minute, L = 30),
    start_dt,
    end_dt,
    toy_static_3,
    "default",
    2,
    "id_asset",
    [1, 2, 3],
)
@assert names(three) == ["date", "1", "2"] #hide
names(three)
#-

# ## Line transfer limits
#
# The transfer limit of a line can be lower in summer than in winter, and lower again on a hot day, so its schedule can have many rows in one year.
# `fwcap` is the limit from `id_bus_from` to `id_bus_to`, and `rvcap` is the limit in the other direction.
# The Terranora line connects northern New South Wales (NNSW) and southern Queensland (SQ), and its forward direction is into Queensland.
# The tables below show its limits for 2035 in Step Change.

STEP_CHANGE = 2
LINE_YEAR = 2035

terranora = only(filter(:alias => ==("Terranora"), line_static))
select(DataFrame(terranora), [:id_lin, :name, :id_bus_from, :id_bus_to, :fwcap, :rvcap])
#-

# The static `fwcap` and `rvcap` are Terranora's winter limits, and the schedules give the limit that applies on each date.
# A model that uses only the static values allows 200 MW into New South Wales in summer, when the limit is 150 MW or less.

function line_steps(year, id)
    fw = filter(
        r -> r.id_lin == id && r.scenario == STEP_CHANGE,
        schedule_table(year, "Line_fwcap_sched"),
    )
    rv = filter(
        r -> r.id_lin == id && r.scenario == STEP_CHANGE,
        schedule_table(year, "Line_rvcap_sched"),
    )
    steps = outerjoin(
        select(fw, :date, :value => :fwcap),
        select(rv, :date, :value => :rvcap);
        on = :date,
    )
    return sort!(steps, :date)
end

terranora_steps = line_steps(LINE_YEAR, terranora.id_lin)
terranora_steps
#-

# Each row applies from its date until the next row.
# The first row gives the limits at the start of the file, and does not mean that a limit changed on 1 January.
#
# - From 1 April to 31 October, both limits have their winter values.
# - In summer, the reverse limit is 150 MW, and 130 MW on a few days.
# - On some summer days, the forward limit is 0 MW.
#
# These changes follow AEMO's timeslice trace, a calendar that marks each date in each region as winter, typical summer, or a hot day ([Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md)).
# Each direction uses the calendar of the region that receives the flow, because AEMO's limits are for reference temperatures "in the importing region" (2024 inputs workbook, [`Network Capability!B23`](../reference/sources/inputs_and_assumptions/network-capability.md)).
# The forward limit therefore depends on Queensland, and is 0 MW on a hot day there.
# The reverse limit depends on New South Wales, and is 130 MW on a hot day there.
#
# Some rows repeat the previous value for one direction, because both schedules share the same dates and a change in either direction adds a row to both files.
#
# ### Hourly values
#
# A model that needs a limit for every hour expands both schedules onto an hourly grid.

year_start = DateTime(LINE_YEAR, 1, 1)
year_end = DateTime(LINE_YEAR, 12, 31, 23)

function hourly_limit(table, column, id)
    hourly = ParseISP.filterSortTimeseriesData(
        schedule_table(LINE_YEAR, table),
        (T = Hour, L = 1),
        year_start,
        year_end,
        line_static,
        column,
        STEP_CHANGE,
        "id_lin",
        [id],
    )
    return hourly[!, string(id)]
end

hours = collect(year_start:Hour(1):year_end)
fw_hourly = hourly_limit("Line_fwcap_sched", "fwcap", terranora.id_lin)
rv_hourly = hourly_limit("Line_rvcap_sched", "rvcap", terranora.id_lin)
@assert length(fw_hourly) == length(hours) == 8760 #hide
nothing #hide

# The hours on either side of one step show the value switching at midnight.

step_date = DateTime(LINE_YEAR, 3, 8)
at = findfirst(==(step_date), hours)
DataFrame(
    date = hours[(at-2):(at+1)],
    fwcap = fw_hourly[(at-2):(at+1)],
    rvcap = rv_hourly[(at-2):(at+1)],
)
#-

fig = plot(
    hours,
    [fw_hourly rv_hourly];
    label = ["fwcap (into SQ)" "rvcap (into NNSW)"],
    linetype = :steppost,
    linewidth = 1.2,
    color = [:steelblue :darkorange],
    legend = :outerright,
    size = (900, 320),
    margin = 5Plots.mm,
)
xlabel!(fig, "Date")
ylabel!(fig, "MW")
title!(fig, "Terranora hourly transfer limits, $(LINE_YEAR), Step Change")
fig

# ### A step from a network upgrade
#
# In the schedules, the `Line` row of an upgrade option has a limit of 0 MW until the option is built.
# TAS-VIC Option 1 is built in Step Change during 2030.

option = only(filter(:name => ==("TAS-VIC Option 1"), line_static))
select(DataFrame(option), [:id_lin, :name, :fwcap, :rvcap])
#-

line_steps(2030, option.id_lin)
#-

# Both limits are 0 MW until 1 December 2030.
# AEMO's Core outlook builds the option in FY2030–31, and its PLEXOS model gives the day.
# The static `fwcap` and `rvcap` are the limits that the option adds once it is built, and only the schedules show when that is.
#
# ### Corridor totals
#
# A corridor is all the `Line` rows between the same two buses: the flow-path row and the rows of its upgrade options.
# The transfer limit of a corridor on a date is the sum of the limits of these rows.
# `n_tl` and `n_cir` are the numbers of parallel lines and circuits that cross the boundary between the two subregions, and they add up in the same way.
# `Line_n_tl_sched.csv` and `Line_n_cir_sched.csv` give them for each date, and an option adds no lines or circuits until it is built.
#
# Two corridors have two flow-path rows with the same name:
#
# - **`NNSW->SQ`:** the rows are separate lines, QNI North and Terranora, so their counts add up.
# - **`CNSW->SNW`:** the rows are two limits on the same lines, and each row gives the full counts. Add the two limits, but count the lines and circuits only once.
#
# The function below fills the four schedules of every row on a corridor onto a daily grid, sums them, and keeps the days on which a total changes.
# It adds the counts of every row, so its line and circuit counts are too high for the corridor from CNSW to SNW.

function corridor_rows(flow_path)
    base = only(filter(:name => ==(flow_path), line_static))
    return filter(
        row -> (row.id_bus_from, row.id_bus_to) == (base.id_bus_from, base.id_bus_to),
        line_static,
    )
end

function corridor_totals(year, rows)
    grid_start = DateTime(year, 1, 1)
    grid_end = DateTime(year, 12, 31)
    totals = DataFrame(date = collect(grid_start:Day(1):grid_end))
    for field in ("fwcap", "rvcap", "n_tl", "n_cir")
        daily = ParseISP.filterSortTimeseriesData(
            schedule_table(year, "Line_$(field)_sched"),
            (T = Day, L = 1),
            grid_start,
            grid_end,
            line_static,
            field,
            STEP_CHANGE,
            "id_lin",
            rows.id_lin,
        )
        totals[!, field] =
            sum(eachcol(daily[!, intersect(string.(rows.id_lin), names(daily))]))
    end
    changed = [
        true;
        [Tuple(totals[i, 2:end]) != Tuple(totals[i-1, 2:end]) for i = 2:nrow(totals)]
    ]
    return totals[changed, :]
end

corridor_columns = [:id_lin, :name, :fwcap, :rvcap, :n_tl, :n_cir]
flow_path_rows = filter(r -> !r.investment && !contains(r.name, "Option"), line_static) #hide
shared_pairs = groupby(flow_path_rows, [:id_bus_from, :id_bus_to]) #hide
@assert sort([sort(g.name) for g in shared_pairs if nrow(g) > 1]) == [["CNSW->SNW", "CNSW->SNW"], ["NNSW->SQ", "NNSW->SQ"]] #hide
shared_lines = filter(:name => ==("CNSW->SNW"), flow_path_rows) #hide
@assert nrow(shared_lines) == 2 #hide
@assert allequal(shared_lines.n_tl) #hide
@assert allequal(shared_lines.n_cir) #hide
option_build_date = first(filter(:fwcap => >(0), line_steps(2030, option.id_lin)).date) #hide
@assert option_build_date == DateTime(2030, 12, 1) #hide
function around(totals, date) #hide
    i = only(findall(==(date), totals.date)) #hide
    return totals[i-1, :], totals[i, :] #hide
end #hide
nothing #hide

# Basslink is the existing HVDC link between Tasmania and Victoria, and TAS-VIC Option 1, Project Marinus Stage 1, adds a second one.
# Each HVDC link counts as one line with one circuit.

tas_vic = corridor_rows("TAS->VIC")
@assert option.id_lin in tas_vic.id_lin #hide
@assert all(!ismissing, tas_vic.n_tl) && all(!ismissing, tas_vic.n_cir) #hide
select(tas_vic, corridor_columns)
#-

tas_vic_totals = corridor_totals(2030, tas_vic)
tas_vic_totals
#-

# On 1 December 2030 both limits rise by 750 MW, and the corridor goes from one line with one circuit to two lines with two circuits.

before, after = around(tas_vic_totals, option_build_date) #hide
tas_vic_base = only(filter(:name => ==("TAS->VIC"), tas_vic)) #hide
@assert (after.fwcap - before.fwcap, after.rvcap - before.rvcap) == (750, 750) #hide
@assert (option.fwcap, option.rvcap) == (750, 750) #hide
@assert (before.n_tl, before.n_cir) == (tas_vic_base.n_tl, tas_vic_base.n_cir) == (1, 1) #hide
@assert (after.n_tl, after.n_cir) == (2, 2) #hide
@assert (option.n_tl, option.n_cir) == (1, 1) #hide
nothing #hide

# ## One schedule year on its own
#
# One schedule folder and the static tables contain every value for that year.
# No earlier folder is needed, because each file starts with the values at the start of its period (1 January in a full-year schedule).
# An asset without a row on the first date has its static value until its first row.
# This section reads `Generator_n_sched` in Progressive Change.

PROGRESSIVE_CHANGE = 1

featured_names = ("Mt Piper", "Loy Yang A Power Station", "Eraring", "Gladstone")
featured = filter(:name => in(featured_names), generator_static)
select(featured, [:id_gen, :name, :alias, :capacity, :n])
#-

station_ids(name) = filter(:name => ==(name), generator_static).id_gen
unit_counts(year, ids) = filter(
    row -> row.id_gen in ids && row.scenario == PROGRESSIVE_CHANGE,
    schedule_table(year, "Generator_n_sched"),
)
nothing #hide

# The next three tables come from `schedule-2040` alone.

unit_counts(2040, station_ids("Mt Piper"))
#-

# Both Mt Piper units are in service at the start of 2040 and retire on 1 July 2040, so this file contains their retirement.

unit_counts(2040, station_ids("Loy Yang A Power Station"))
#-

unit_counts(2040, station_ids("Eraring"))
#-

# The units of Loy Yang A and Eraring retired before 2040, so each of them has one row with the value 0.
# The file shows that they are not in service, but not when they retired.
# `schedule-2030` shows a station that loses units during the year: Gladstone goes from three units to one on 1 July 2030.

unit_counts(2030, station_ids("Gladstone"))
#-

# ## What to remember
#
# - Each value applies from its date until the next row of the same asset and scenario.
# - Each schedule file starts with the values at the start of its period (1 January in a full-year schedule), so one schedule year can be read without the others.
# - `ParseISP.filterSortTimeseriesData` fills in the time steps between rows. It takes the first value from the static table when an asset has no earlier row, and leaves out assets with no rows.
# - Line limits change with the season and the hot days of the region that receives the flow, and with network upgrades.
# - The limit, lines, and circuits of a corridor are the sums over its `Line` rows. The exception is that the two `CNSW->SNW` rows are limits on the same lines, which count once.
# - [Capacity, unit count, and seasonal pmax](capacity-unit-count-and-seasonal-pmax.md) combines two step schedules into one generator limit.
