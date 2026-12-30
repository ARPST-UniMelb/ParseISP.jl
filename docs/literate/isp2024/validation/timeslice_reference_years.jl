#src # NOTE: Purpose: show from one 2024 ISP build that `reftrace` selects the regional Timeslice calendar. A Queensland generator's Hot Day rating and a transfer limit into Queensland follow the published calendar in `ref4006` and the repeated 2016–17 template in `ref2017`. Every schedule that follows neither the weather nor the calendar is the same file in both folders.
# # 2024 ISP: Timeslice calendars in the built schedules
#
# Changing `reftrace` changes both the weather traces and the calendar of Hot Day, Typical Summer, and Winter used for seasonal ratings.
# `4006` uses AEMO's rolling calendar, while `2017` [repeats one regional calendar template](../../../editions/seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) in each financial year.
# In most financial years of a build for a historical year, these Hot Days are on other dates than the hot weather of the traces ([Hot Days](../../../editions/isp2024.md#Hot-Days)).
# The generator and line examples use Step Change. The file comparison covers all scenarios in the two 2035 folders.
#
# - `ODP/ref4006/schedule-2035`
# - `ODP/ref2017/schedule-2035`

using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")

YEAR = 2035
SCENARIO =
    only(id for (id, name) in ParseISP.ISP24_SCENARIO_NAME_BY_ID if name == "Step Change")
ROLLING = "ref4006"
FIXED = "ref2017"
REFERENCES = (FIXED, ROLLING)
DAYS = collect(Date(YEAR, 1, 1):Day(1):Date(YEAR, 12, 31))

isdir(dataset_root) || error(
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_datasets(ISP24()).",
)

schedule_path(reference, file) =
    joinpath(dataset_root, "ODP", reference, "schedule-$(YEAR)", file)

function schedule_steps(reference, table, key, id)
    rows = ParseISP.read_table(schedule_path(reference, table))
    rows = rows[(rows.scenario .== SCENARIO) .& (rows[!, key] .== id), [:date, :value]]
    return sort!(rows, :date)
end

step_at(steps, date) = steps.value[findlast(<=(DateTime(date)), steps.date)]
daily_values(steps) = [step_at(steps, day) for day in DAYS]

function by_reference(steps, dates)
    table = DataFrame(date = Date.(dates))
    for reference in REFERENCES
        table[!, reference] = [step_at(steps[reference], date) for date in dates]
    end
    return table
end
format_days(days) = join(Dates.format.(days, "d u"), ", ")
nothing #hide

# ## Queensland's Hot Days in each calendar
#
# AEMO's `timeslice_RefYear4006.csv` gives the dates of each region's states throughout the rolling sequence.
# With `reftrace = [2017]`, each day in 2035 takes the state of the same month and day in FY2036–37, the period that Table 1 of the PLEXOS Model Instructions assigns to FY2016–17 weather.

released = ParseISP.normalize_timeslice_trace(
    ParseISP.read_timeslice_trace(joinpath(download_root, "Traces"), 2024),
)
queensland = ParseISP.timeslice_region_transitions(released)["QLD"]
state_on(day) = ParseISP.step_value_at(queensland, DateTime(day), :winter)

TEMPLATE_START = 2036
@assert ParseISP._isp_timeslice_source_year(ISP24(), 2017) == TEMPLATE_START #hide
template_day(day) = day - Year(ParseISP.financial_year_start_year(day) - TEMPLATE_START)

hot_days = Dict(
    ROLLING => filter(day -> state_on(day) == :peak, DAYS),
    FIXED => filter(day -> state_on(template_day(day)) == :peak, DAYS),
)
(frame -> rename(frame, Pair.(names(frame), ["Reference year", "Queensland Hot Days"])))(
    DataFrame(
        reftrace = collect(REFERENCES),
        hot_days = [format_days(hot_days[reference]) for reference in REFERENCES],
    ),
)

# ## Townsville Power Station's Summer Peak rating
#
# Townsville Power Station (`YABULU`) is a gas-fired generator in North Queensland, so its seasonal `pmax` follows Queensland's state.
# Hot Day selects its Summer Peak rating, the lowest of its three seasonal ratings.
# The table gives each schedule's `pmax` at the dates where either schedule starts or changes.

generator = ParseISP.read_table(dataset_root, "Generator")
townsville = only(filter(:alias => ==("YABULU"), generator)).id_gen
pmax_steps = Dict(
    reference => schedule_steps(reference, "Generator_pmax_sched", :id_gen, townsville)
    for reference in REFERENCES
)
summer_peak = minimum(pmax_steps[FIXED].value)
change_dates = sort!(union((pmax_steps[reference].date for reference in REFERENCES)...))
MW_LABELS = ["Date", ("$(reference) (MW)" for reference in REFERENCES)...]
(frame -> rename(frame, Pair.(names(frame), MW_LABELS)))(
    by_reference(pmax_steps, change_dates),
)

# In the two 2035 schedules, the Summer Peak rating applies exactly on the Hot Days of the corresponding calendar.

@assert DAYS[daily_values(pmax_steps[FIXED]) .== summer_peak] == hot_days[FIXED] #hide
@assert DAYS[daily_values(pmax_steps[ROLLING]) .== summer_peak] == hot_days[ROLLING] #hide
nothing #hide

# ## Terranora into Queensland
#
# The forward direction of the `Terranora` line goes from northern New South Wales into southern Queensland, so the limit follows Queensland's calendar.
# The IASR network sheet gives a 0 MW forward limit on Hot Days.
# The table gives both forward limits on the first date when each calendar selects Hot Day and the other calendar selects a different state.

line = ParseISP.read_table(dataset_root, "Line")
terranora = only(filter(:alias => ==("Terranora"), line)).id_lin
limit_steps = Dict(
    reference => schedule_steps(reference, "Line_fwcap_sched", :id_lin, terranora) for
    reference in REFERENCES
)
example_days = [
    first(setdiff(hot_days[FIXED], hot_days[ROLLING])),
    first(setdiff(hot_days[ROLLING], hot_days[FIXED])),
]
terranora_examples = by_reference(limit_steps, example_days)
@assert terranora_examples[1, FIXED] == 0 < terranora_examples[1, ROLLING] #hide
@assert terranora_examples[2, ROLLING] == 0 < terranora_examples[2, FIXED] #hide
rename(terranora_examples, MW_LABELS)

# ## Schedule files in both reference years
#
# Demand and hydro inflow follow the weather traces.
# Storage `pmax`, line limits, and line counts follow the Timeslice calendar.
# Generator `pmax` follows the weather traces and the calendar.
# A line count drops to 0 only when both directional limits are 0 MW.
# In 2035 the two folders have identical line and circuit counts, even though the transfer limits differ.
# In this build, the schedules independent of the weather traces and the calendar are identical in the two folders.

function follows(file)
    startswith(file, "Generator_pmax") && return "weather and Timeslice"
    occursin(r"^(ESS_pmax|Line_)", file) && return "Timeslice"
    weather = r"^(Demand_load|Generator_inflow|ESS_inflow)"
    occursin(weather, file) && return "weather"
    return "neither"
end
files = sort!(readdir(schedule_path(ROLLING, "")))
@assert sort!(readdir(schedule_path(FIXED, ""))) == files #hide
schedules = DataFrame(
    table = first.(splitext.(files)),
    follows = follows.(files),
    identical = [
        read(schedule_path(ROLLING, f)) == read(schedule_path(FIXED, f)) for f in files
    ],
)
@assert all(schedules.identical[schedules.follows .== "neither"]) #hide
@assert !any(schedules.identical[schedules.follows .== "weather"]) #hide
@assert !any(schedules.identical[schedules.follows .== "weather and Timeslice"]) #hide
@assert !any(schedules.identical[occursin.(r"^(ESS_pmax|Line_..cap)", schedules.table)]) #hide
@assert all(schedules.identical[startswith.(schedules.table, "Line_n_")]) #hide
rename(schedules, ["Schedule", "Follows", "Identical"])
