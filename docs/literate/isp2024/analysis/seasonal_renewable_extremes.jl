#src # NOTE: Purpose: Measure the timing and duration of low renewable availability in historical summer traces.
# # 2024 ISP: Seasonal renewable extremes
#
# Mean capacity factors do not show how long low output lasts, when it happens, or its shape within the day.
# This page screens the 2024 ISP historical solar and wind traces for summer low-output events below a threshold.
#
# ## Data coverage
#
# | Item | Definition |
# |---|---|
# | Solar location | `Bannerton_SAT` in Victoria |
# | Wind location | `DUNDWF1` in Victoria |
# | Historical labels | 2011-2023 |
# | Summer window | December, January, and February rows within each trace |
# | Solar event threshold | Daily mean capacity factor below `0.10` for at least three consecutive calendar days |
# | Wind event threshold | Daily mean capacity factor below `0.15` for at least three consecutive calendar days |
# | Smoothing | Trailing 3-day mean for descriptive plots only |
#
# The hot and cool year lists are grouping labels, and the event definitions are trace screens, not an adequacy criterion.
# Each historical label names a weather pattern reused across the planning horizon, not one observed season.
# One `RefYear<label>.csv` spans about three decades of financial years (2021-2055 for the 2011 label), so a per-label summer statistic describes a reused shape rather than distinct weather each year. [2024 ISP: Reference trace 4006](@ref) gives the financial-year mapping.

using DataFrames
using Dates
using Statistics
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")

HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]
HH_COLS_WIND = [lpad(i, 2, '0') for i = 1:48]
nothing #hide

# Predefined hot and cool (La Nina) Australian historical-summer groups.
HOT_SUMMERS = [2019, 2013, 2017, 2015, 2023]
COOL_SUMMERS = [2011, 2016, 2020, 2022]

SOLAR_LOC = "Bannerton_SAT"
WIND_LOC = "DUNDWF1"

row_mean(df::DataFrame, cols) = [mean(row[col] for col in cols) for row in eachrow(df)]

function rolling_mean(values, window)
    result = Vector{Union{Missing,Float64}}(missing, length(values))
    for index = window:length(values)
        result[index] = mean(values[(index-window+1):index])
    end
    return result
end

trace_cache = Dict{Tuple{String,Int,String},Union{Nothing,DataFrame}}()

function load_trace(tech, yr, loc)
    return get!(trace_cache, (tech, yr, loc)) do
        file = joinpath(TRACES, "$(tech)_$(yr)", "$(loc)_RefYear$(yr).csv")
        ParseISP._source_trace_present(file) || return nothing
        df = ParseISP._read_source_trace(file)
        df.datetime = Date.(df.Year, df.Month, df.Day)
        return df
    end
end
nothing #hide

# An event needs `s_pos:e_pos` to span at least 3 consecutive below-threshold calendar days, counted by date rather than array position, so it cannot cross the non-summer gap.
function push_low_output_event!(rows, s_pos, e_pos, dates, daily, tech, yr)
    duration = (dates[e_pos] - dates[s_pos]).value + 1
    duration >= 3 || return nothing
    vals = view(daily, s_pos:e_pos)
    push!(
        rows,
        NamedTuple{(:year, :start, :end, :duration, :min_cf, :mean_cf, :tech)}((
            yr,
            Dates.format(dates[s_pos], "yyyy-mm-dd"),
            Dates.format(dates[e_pos], "yyyy-mm-dd"),
            duration,
            minimum(vals),
            mean(vals),
            tech,
        ),),
    )
    return nothing
end
nothing #hide

# Multi-day low-output events are found within one technology/location/year's December-February rows.
# A reference-year file places January-February near the start and December near the end, about 9 months apart, so a run only extends across dates exactly one day apart, and no event crosses the excluded March-November gap.
function low_output_events_for(tech, loc, hh_cols, threshold, yr)
    df = load_trace(tech, yr, loc)
    df === nothing && return NamedTuple[]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || return NamedTuple[]

    summer = df[summer_mask, :]
    dates = summer.datetime
    daily = row_mean(summer, hh_cols)
    below = daily .< threshold
    n = length(below)

    rows = NamedTuple[]
    run_start = below[1] ? 1 : nothing
    for i = 2:n
        contiguous = (dates[i] - dates[i-1]) == Day(1)
        if run_start !== nothing && (!below[i] || !contiguous)
            push_low_output_event!(rows, run_start, i - 1, dates, daily, tech, yr)
            run_start = nothing
        end
        if below[i] && run_start === nothing
            run_start = i
        end
    end
    run_start !== nothing &&
        push_low_output_event!(rows, run_start, n, dates, daily, tech, yr)
    return rows
end
nothing #hide

# ## Seasonal patterns
#
# The mean daily capacity factor of each hot or cool summer, with its spread and range.

rows = NamedTuple[]
for (season_type, year_list) in
    (("Hot Summers", HOT_SUMMERS), ("Cool Summers", COOL_SUMMERS))
    for yr in year_list
        df = load_trace("solar", yr, SOLAR_LOC)
        df === nothing && continue
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        any(summer_mask) || continue
        vals = row_mean(df[summer_mask, :], HH_COLS_SOL)
        push!(
            rows,
            (
                season_type = season_type,
                year = yr,
                n_days = length(vals),
                mean_daily_cf = mean(vals),
                std_daily_cf = std(vals),
                min_daily_cf = minimum(vals),
                max_daily_cf = maximum(vals),
            ),
        )
    end
end

hot_cool_summer_solar_summary = DataFrame(rows)
hot_cool_summer_solar_summary

# ## Persistent low-output periods
#
# An event is at least 3 consecutive summer days below the technology threshold.
# The summary gives event counts and durations by technology and year.

rows = NamedTuple[]
for (tech, loc, hh_cols, threshold) in
    (("solar", SOLAR_LOC, HH_COLS_SOL, 0.1), ("wind", WIND_LOC, HH_COLS_WIND, 0.15))
    for yr = 2011:2023
        append!(rows, low_output_events_for(tech, loc, hh_cols, threshold, yr))
    end
end

low_output_events = DataFrame(rows)

low_output_event_summary = if isempty(low_output_events)
    DataFrame()
else
    sort(
        combine(
            groupby(low_output_events, [:tech, :year]),
            nrow => :n_events,
            :duration => minimum => :min_duration,
            :duration => (x -> round(mean(x), digits = 1)) => :mean_duration,
            :duration => maximum => :max_duration,
        ),
        [:tech, :year],
    )
end
low_output_event_summary

# ## Extreme summer days
#
# For each historical year, the first table gives the summer day with the lowest daily mean solar capacity factor.
# The profile table gives the half-hourly shape of the lowest of these days, which shows whether the low output lasts all day or only a short interval.

worst_rows = NamedTuple[]
for yr = 2011:2023
    df = load_trace("solar", yr, SOLAR_LOC)
    df === nothing && continue
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || continue
    summer = df[summer_mask, :]
    daily = row_mean(summer, HH_COLS_SOL)
    worst_pos = argmin(daily)  # first occurrence on ties
    push!(
        worst_rows,
        (
            year = yr,
            date = Dates.format(summer.datetime[worst_pos], "yyyy-mm-dd"),
            cf = daily[worst_pos],
            is_hot_summer = yr in HOT_SUMMERS ? 1 : 0,
        ),
    )
end

worst_solar_day_summary = DataFrame(worst_rows)
worst_solar_day_summary

#-

rows = NamedTuple[]
if !isempty(worst_rows)
    best_idx = argmin([r.cf for r in worst_rows])
    worst = worst_rows[best_idx]
    yr = worst.year
    worst_date = Date(worst.date, "yyyy-mm-dd")
    df = load_trace("solar", yr, SOLAR_LOC)
    if df !== nothing
        mask = df.datetime .== worst_date
        if any(mask)
            row_idx = findfirst(mask)
            half_hours = collect(0.5:0.5:24.0)
            for (hh, col) in zip(half_hours, HH_COLS_SOL)
                push!(
                    rows,
                    (year = yr, date = worst.date, half_hour = hh, cf = df[row_idx, col]),
                )
            end
        end
    end
end

worst_solar_day_profile = DataFrame(rows)
worst_solar_day_profile

# The midday maximum is the highest capacity factor between 12:00 and 18:00.
# The day with the lowest midday maximum in each summer is a day on which solar never reached a normal midday peak.
# Ties resolve to the first occurrence.

MIDDAY_COLS = string.(24:35)  # hours 12-18

function worst_midday_summer_day(yr)
    df = load_trace("solar", yr, SOLAR_LOC)
    df === nothing && return nothing
    summer = df[in.(df.Month, Ref((12, 1, 2))), :]
    nrow(summer) == 0 && return nothing
    midday_max = [maximum(row[col] for col in MIDDAY_COLS) for row in eachrow(summer)]
    worst_pos = argmin(midday_max)  # first occurrence on ties
    return (
        year = yr,
        date = Dates.format(summer.datetime[worst_pos], "yyyy-mm-dd"),
        midday_max_cf = midday_max[worst_pos],
    )
end

worst_midday_summer_days =
    DataFrame(filter(!isnothing, worst_midday_summer_day.(2011:2023)))
worst_midday_summer_days

#-

p_worst = bar(
    string.(worst_midday_summer_days.year),
    worst_midday_summer_days.midday_max_cf,
    color = :darkorange,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC): worst summer day (midday maximum CF) by year",
    ylabel = "Midday maximum capacity factor",
    ylim = (0, 1),
    size = (1200, 600),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)
for (i, cf) in enumerate(worst_midday_summer_days.midday_max_cf)
    annotate!(p_worst, i, cf + 0.02, text(string(round(cf, digits = 2)), 8, :center))
end
p_worst

# ## 2019 reference-year context
#
# The monthly table puts the 2019 series in calendar context.
# Each half-hourly column is first summarised across the days of the month, and the 48 column summaries are then averaged into one monthly value.

df = load_trace("solar", 2019, SOLAR_LOC)
rows = NamedTuple[]
if df !== nothing
    for m = 1:12
        mask = df.Month .== m
        if any(mask)
            sub = df[mask, :]
            col_means = [mean(sub[!, col]) for col in HH_COLS_SOL]
            col_stds = [std(sub[!, col]) for col in HH_COLS_SOL]
            push!(rows, (month = m, mean_cf = mean(col_means), std_cf = mean(col_stds)))
        else
            push!(rows, (month = m, mean_cf = 0.0, std_cf = 0.0))
        end
    end
end

monthly_cf_2019_summary = DataFrame(rows)
monthly_cf_2019_summary

#-

# `RefYear2019` reuses the 2019 historical weather pattern across the planning horizon; it does not represent only one 2018-19 season.
# The historical label includes the 2019-20 Black Summer context, but this capacity-factor trace does not isolate effects from heat, smoke, cloud, or bushfire conditions.
# The table shows the first 15 rows.
# `rolling3_cf` is a trailing 3-day mean, so its first two values are `missing`.

df = load_trace("solar", 2019, SOLAR_LOC)
rows = NamedTuple[]
if df !== nothing
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    summer = df[summer_mask, :]
    daily = row_mean(summer, HH_COLS_SOL)
    rolling3 = rolling_mean(daily, 3)
    for (i, d) in enumerate(summer.datetime)
        push!(
            rows,
            (
                date = Dates.format(d, "yyyy-mm-dd"),
                daily_mean_cf = daily[i],
                rolling3_cf = rolling3[i],
            ),
        )
    end
end

black_summer_2019_daily_cf = DataFrame(rows)
first(black_summer_2019_daily_cf, 15)

# ## Predefined summer-group profiles
#
# Each panel overlays every year in the group as a thin line with its own 3-day rolling mean drawn on top, so persistent dips stand out from single-day noise.

plots_hot_cool = []
let
    for (season_type, year_list, color) in
        [("Hot Summers", HOT_SUMMERS, :darkred), ("Cool Summers", COOL_SUMMERS, :steelblue)]
        p = plot(legend = false, size = (1400, 400))
        for yr in year_list
            df = load_trace("solar", yr, SOLAR_LOC)
            df === nothing && continue
            summer_mask = in.(df.Month, Ref((12, 1, 2)))
            any(summer_mask) || continue
            summer = df[summer_mask, :]
            daily =
                [mean(skipmissing(Vector(summer[i, HH_COLS_SOL]))) for i = 1:nrow(summer)]
            rolling3 = rolling_mean(daily, 3)
            plot!(
                p,
                summer.datetime,
                daily,
                linewidth = 0.5,
                alpha = 0.6,
                color = color,
                label = "$yr",
            )
            plot!(
                p,
                summer.datetime,
                rolling3,
                linewidth = 1.5,
                color = :black,
                alpha = 0.8,
                label = "",
            )
        end
        plot!(
            p,
            title = "Solar $(SOLAR_LOC) — $(season_type) Daily Mean CF",
            ylabel = "Daily Mean CF",
            ylim = (0, 0.5),
            grid = true,
            gridalpha = 0.3,
        )
        push!(plots_hot_cool, p)
    end
end
plot(
    plots_hot_cool...,
    layout = (2, 1),
    size = (1400, 800),
    left_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)

# ## Low-output event overview
#
# The four panels show the durations of solar and wind low-output events, each year's worst solar day sorted by capacity factor, and the half-hourly profile of the worst solar day of all years.

solar_low_events = []
wind_low_events = []
worst_solar_days_data = Dict()

let
    for yr = 2011:2023
        df = load_trace("solar", yr, SOLAR_LOC)
        df === nothing && continue
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        any(summer_mask) || continue
        summer = df[summer_mask, :]
        daily = [mean(skipmissing(Vector(summer[i, HH_COLS_SOL]))) for i = 1:nrow(summer)]

        events = low_output_events_for("solar", SOLAR_LOC, HH_COLS_SOL, 0.1, yr)
        for row in events
            push!(solar_low_events, row.duration)
        end

        worst_pos = argmin(daily)
        worst_solar_days_data[yr] =
            (date = summer.datetime[worst_pos], cf = daily[worst_pos])
    end
end

let
    for yr = 2011:2023
        df = load_trace("wind", yr, WIND_LOC)
        df === nothing && continue
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        any(summer_mask) || continue
        summer = df[summer_mask, :]
        daily = [mean(skipmissing(Vector(summer[i, HH_COLS_WIND]))) for i = 1:nrow(summer)]

        events = low_output_events_for("wind", WIND_LOC, HH_COLS_WIND, 0.15, yr)
        for row in events
            push!(wind_low_events, row.duration)
        end
    end
end

p_sol_hist = histogram(
    solar_low_events,
    bins = 1:(maximum(solar_low_events)+1),
    color = :darkorange,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC) — Duration of Low-Output Events (≥3 days)",
    xlabel = "Consecutive Days Below Threshold",
    ylabel = "Count",
    grid = true,
    gridalpha = 0.3,
)

p_wind_hist = histogram(
    wind_low_events,
    bins = 1:(maximum(wind_low_events)+1),
    color = :steelblue,
    alpha = 0.7,
    legend = false,
    title = "Wind $(WIND_LOC) — Duration of Low-Output Events (≥3 days)",
    xlabel = "Consecutive Days Below Threshold",
    ylabel = "Count",
    grid = true,
    gridalpha = 0.3,
)
nothing #hide

worst_yrs = collect(keys(worst_solar_days_data))
sort!(worst_yrs, by = yr -> worst_solar_days_data[yr].cf)
worst_cfs = [worst_solar_days_data[yr].cf for yr in worst_yrs]
worst_colors = [yr in HOT_SUMMERS ? :darkred : :steelblue for yr in worst_yrs]
p_worst_days = bar(
    string.(worst_yrs),
    worst_cfs,
    color = worst_colors,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC) — Worst Summer Day by Year (sorted by CF)",
    ylabel = "Daily Mean CF",
    grid = true,
    gridalpha = 0.3,
)
nothing #hide

if !isempty(worst_rows)
    best_idx = argmin([r.cf for r in worst_rows])
    worst = worst_rows[best_idx]
    yr = worst.year
    worst_date = Date(worst.date, "yyyy-mm-dd")
    df = load_trace("solar", yr, SOLAR_LOC)
    if df !== nothing
        mask = df.datetime .== worst_date
        if any(mask)
            row_idx = findfirst(mask)
            half_hours = collect(0.5:0.5:24.0)
            hh_vals = Vector(df[row_idx, HH_COLS_SOL])
            p_worst_profile = plot(
                half_hours,
                hh_vals,
                linewidth = 2,
                marker = :circle,
                markersize = 3,
                color = :darkred,
                legend = false,
                title = "Worst Solar Day: $(worst.date) (CF=$(round(worst.cf, digits=3)))",
                xlabel = "Hour",
                ylabel = "Capacity Factor",
                ylim = (0, 1),
                grid = true,
                gridalpha = 0.3,
            )
        else
            p_worst_profile = plot(legend = false)
        end
    else
        p_worst_profile = plot(legend = false)
    end
else
    p_worst_profile = plot(legend = false)
end

plot(
    p_sol_hist,
    p_wind_hist,
    p_worst_days,
    p_worst_profile,
    layout = (2, 2),
    size = (1400, 1000),
    left_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)

# ## 2019 monthly solar capacity factor
#
# The bar chart plots the monthly table above.

if !isempty(monthly_cf_2019_summary)
    month_labels =
        ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    bar(
        month_labels,
        monthly_cf_2019_summary.mean_cf,
        yerror = monthly_cf_2019_summary.std_cf,
        color = :darkorange,
        alpha = 0.6,
        edgecolor = :black,
        legend = false,
        title = "Solar $(SOLAR_LOC) 2019 — Monthly Mean CF ± Std",
        xlabel = "Month",
        ylabel = "Mean Capacity Factor",
        grid = true,
        gridalpha = 0.3,
        size = (1200, 500),
        left_margin = 5Plots.mm,
        bottom_margin = 5Plots.mm,
    )
end

# ## 2019 reference-year summer profile
#
# The daily mean capacity factor of the summer days in `RefYear2019`, with a 3-day rolling mean.

df_2019 = load_trace("solar", 2019, SOLAR_LOC)
if df_2019 !== nothing
    summer_2019 = df_2019[in.(df_2019.Month, Ref((12, 1, 2))), :]
    daily =
        [mean(skipmissing(Vector(summer_2019[i, HH_COLS_SOL]))) for i = 1:nrow(summer_2019)]
    rolling3 = rolling_mean(daily, 3)
    p_black = plot(
        summer_2019.datetime,
        daily,
        linewidth = 0.5,
        color = :darkorange,
        alpha = 0.7,
        legend = false,
    )
    plot!(
        p_black,
        summer_2019.datetime,
        rolling3,
        linewidth = 2,
        color = :darkred,
        label = "",
    )
    plot!(
        p_black,
        title = "Solar $(SOLAR_LOC) — Summer 2019 (Black Summer)",
        ylabel = "Daily Mean CF",
        ylim = (0, 0.5),
        grid = true,
        gridalpha = 0.3,
        size = (1600, 500),
        left_margin = 5Plots.mm,
        bottom_margin = 5Plots.mm,
    )
    p_black
end

# ## Findings
#
# - Mean daily solar capacity factor ranges from about `0.382` to `0.426` in the hot-year group and from about `0.362` to `0.410` in the cool-year group, so the ranges overlap and the group label does not decide the solar outcome.
# - The threshold screen finds solar events only in 2011 and 2012, and wind events, with its higher `0.15` threshold, in more years.
# - The lowest summer-day solar capacity factor across the 13 years is about `0.0145`, and the highest of the yearly minima is about `0.1581`.
#
# The event counts depend on the location, threshold, summer window, and minimum duration, so they describe these traces, not a technology risk ranking.
# A system study tests other thresholds, sites, historical years, and operational constraints before it draws adequacy conclusions.
#
# ## Limitations
#
# - The hot and cool lists are grouping labels without a meteorological validation.
# - One solar and one wind location do not represent NEM-wide diversity.
# - Solar and wind use different thresholds, so their event counts are not comparable.
# - The analysis calculates no storage requirement, dispatch, or adequacy outcome.
