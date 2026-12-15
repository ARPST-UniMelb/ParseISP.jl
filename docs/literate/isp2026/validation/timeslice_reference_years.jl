#src # NOTE: Purpose: show from one 2026 ISP build that `reftrace` selects the regional Timeslice calendar. A Queensland generator's Hot Day rating and a transfer limit into Queensland follow the published calendar in `ref5000` and the repeated 2016–17 template in `ref2017`. Every schedule that follows neither the weather nor the calendar is the same file in both folders.
# # 2026 ISP: Timeslice calendars in the built schedules
#
# `reftrace` selects both the weather traces and the regional Timeslice calendar of Hot Day, Typical Summer, and Winter.
# `5000` uses AEMO's published rolling calendar. `2017` [repeats one regional calendar template](../../../editions/seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) in every financial year.
# This page compares the 2035 Step Change schedules that one build wrote for both reference years:
#
# - `ODP/ref5000/schedule-2035`
# - `ODP/ref2017/schedule-2035`

using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

YEAR = 2035
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
ROLLING = "ref5000"
FIXED = "ref2017"
REFERENCES = (FIXED, ROLLING)
DAYS = collect(Date(YEAR, 1, 1):Day(1):Date(YEAR, 12, 31))

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_ISP26_datasets.",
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
# AEMO's `timeslice_RefYear5000.csv` dates each region's state for the whole rolling sequence.
# The `2017` template is the 2032–33 window of that file, the slot that Table 1 of the PLEXOS Model Instructions gives 2016–17 weather.
# A day in 2035 takes the state of the same month and day in that window.

released =
    ParseISP.normalize_timeslice_trace(ParseISP.read_timeslice_trace(download_root, 2026))
queensland = ParseISP.timeslice_region_transitions(released)["QLD"]
state_on(day) = ParseISP.step_value_at(queensland, DateTime(day), :winter)

TEMPLATE_START = 2032
@assert ParseISP._isp_timeslice_source_year(2026, 2017) == TEMPLATE_START #hide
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
# Each row is a date on which either schedule changes and shows the `pmax` that each schedule holds from that date.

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

# Each schedule holds the Summer Peak rating on exactly its own calendar's Hot Days.

@assert DAYS[daily_values(pmax_steps[FIXED]) .== summer_peak] == hot_days[FIXED] #hide
@assert DAYS[daily_values(pmax_steps[ROLLING]) .== summer_peak] == hot_days[ROLLING] #hide
nothing #hide

# ## Terranora into Queensland
#
# The forward direction of `NNSW-SQ (Terranora)` flows from northern New South Wales into southern Queensland, so its limit follows Queensland's state.
# The IASR network sheet gives this direction 0 MW on Hot Days.
# Each row is the first Hot Day of one calendar that is not a Hot Day in the other and shows each schedule's forward limit on that date.

line = ParseISP.read_table(dataset_root, "Line")
terranora = only(filter(:alias => ==("NNSW-SQ (Terranora)"), line)).id_lin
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
# Demand, EVVPP load and charging limits, and hydro inflow follow the weather traces.
# Storage `pmax`, line limits, and line counts follow the Timeslice calendar.
# Generator `pmax` follows both.
# A line count falls to 0 only on a day when both limits of the line are 0 MW. In 2035, the count files match although the limits differ.
# Every schedule that follows neither is the same file in both folders.

function follows(file)
    startswith(file, "Generator_pmax") && return "weather and Timeslice"
    occursin(r"^(ESS_pmax|Line_)", file) && return "Timeslice"
    weather = r"^(Demand_load|Demand_icl|EVVPP_load|EVVPP_lmax|Generator_inflow|ESS_inflow)"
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
