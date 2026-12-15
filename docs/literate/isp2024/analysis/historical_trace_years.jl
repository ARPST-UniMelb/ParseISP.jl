#src # NOTE: Purpose: Compare historical solar and wind availability by reference year.
# # 2024 ISP: Historical trace-year comparison
#
# A single reference year can conceal interannual variation in renewable availability.
# The analysis compares the 2024 ISP historical solar and wind trace archive across 2011-2023.
#
# ## Trace-year coverage
#
# | Item | Definition |
# |---|---|
# | Solar location | `Bannerton_SAT` in Victoria |
# | Wind location | `DUNDWF1` in Victoria |
# | Historical years | 2011-2023 |
# | Seasonal summaries | Summer (Dec-Feb) and winter (Jun-Aug) daily mean capacity factor |
# | Solar low-output metric | Summer-day midday maximum capacity factor below `0.05` |
# | Wind low-output metric | Summer daily mean capacity factor below `0.05` |
# | Units | Capacity factor in per unit |
#
# The results describe these two locations, not every Victorian renewable resource.

using DataFrames
using Dates
using Statistics
using ParseISP
using Plots
using StatsPlots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")
YEARS = 2011:2023
HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]
HH_COLS_WIND = [lpad(i, 2, '0') for i = 1:48]
MIDDAY_COLS = string.(24:35)  # hours 12-18
SOLAR_LOC = "Bannerton_SAT"  # VIC solar
WIND_LOC = "DUNDWF1"         # VIC wind

function load_location_all_years(tech, location, years)
    dfs = Dict{Int,DataFrame}()
    for yr in years
        file = joinpath(TRACES, "$(tech)_$(yr)", "$(location)_RefYear$(yr).csv")
        if ParseISP._source_trace_present(file)
            df = ParseISP._read_source_trace(file)
            df.datetime = Date.(df.Year, df.Month, df.Day)
            dfs[yr] = df
        end
    end
    return dfs
end

row_mean(df::DataFrame, cols) = [mean(row[col] for col in cols) for row in eachrow(df)]
row_max(df::DataFrame, cols) = [maximum(row[col] for col in cols) for row in eachrow(df)]
nothing #hide

# ## Historical trace ensemble
#
# `Bannerton_SAT` (solar) and `DUNDWF1` (wind) are loaded for every historical reference year in `YEARS`.
# AEMO describes a rolling reference-year approach in which a 14-year historical sequence repeats across the planning horizon ([2024 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5)).

sol_years = load_location_all_years("solar", SOLAR_LOC, YEARS)
wind_years = load_location_all_years("wind", WIND_LOC, YEARS)

@assert Set(keys(sol_years)) == Set(keys(wind_years)) == Set(YEARS) #hide
@assert all(t -> all(x -> 0 <= x < Inf, Matrix(t[!, HH_COLS_SOL])), values(sol_years)) #hide
@assert all(all(x -> 0 <= x <= 1, Matrix(t[!, HH_COLS_WIND])) for t in values(wind_years)) #hide
nothing #hide

# ## Annual and seasonal variability
#
# Summer (Dec-Feb) and winter (Jun-Aug) daily mean capacity factors are summarised separately for each year, so season-to-season and year-to-year variation stay apart.

seasonal_cf_rows = NamedTuple[]
for (tech, loc, hh_cols, data) in (
    ("solar", SOLAR_LOC, HH_COLS_SOL, sol_years),
    ("wind", WIND_LOC, HH_COLS_WIND, wind_years),
)
    for yr in sort(collect(keys(data)))
        df = data[yr]
        summer_mask = in.(df.Month, Ref((12, 1, 2)))
        if any(summer_mask)
            vals = row_mean(df[summer_mask, :], hh_cols)
            push!(
                seasonal_cf_rows,
                (
                    tech = tech,
                    location = loc,
                    season = "Summer",
                    year = yr,
                    n_days = length(vals),
                    mean_cf = mean(vals),
                    std_cf = std(vals),
                    min_cf = minimum(vals),
                    max_cf = maximum(vals),
                ),
            )
        end
        winter_mask = in.(df.Month, Ref((6, 7, 8)))
        if any(winter_mask)
            vals = row_mean(df[winter_mask, :], hh_cols)
            push!(
                seasonal_cf_rows,
                (
                    tech = tech,
                    location = loc,
                    season = "Winter",
                    year = yr,
                    n_days = length(vals),
                    mean_cf = mean(vals),
                    std_cf = std(vals),
                    min_cf = minimum(vals),
                    max_cf = maximum(vals),
                ),
            )
        end
    end
end
seasonal_cf_by_year = DataFrame(seasonal_cf_rows)
seasonal_cf_by_year

# ## How annual capacity factor varies by year
#
# The annual mean shows the size of the year-to-year variation.

annual_cf_rows = NamedTuple[]
for (tech, loc, hh_cols, data) in (
    ("solar", SOLAR_LOC, HH_COLS_SOL, sol_years),
    ("wind", WIND_LOC, HH_COLS_WIND, wind_years),
)
    for yr in sort(collect(keys(data)))
        vals = row_mean(data[yr], hh_cols)
        push!(
            annual_cf_rows,
            (tech = tech, location = loc, year = yr, mean_cf = mean(vals)),
        )
    end
end
annual_cf_by_year = DataFrame(annual_cf_rows)
annual_cf_by_year

# ## Near-zero-output frequency
#
# Solar counts summer days whose midday maximum is below the threshold, and wind counts summer days whose daily mean is below it, so the two percentages measure different events.

low_output_days_rows = NamedTuple[]
for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || continue
    summer = df[summer_mask, :]
    midday_max = row_max(summer, MIDDAY_COLS)
    n_low = count(<(0.05), midday_max)
    n_total = length(midday_max)
    push!(
        low_output_days_rows,
        (
            tech = "solar",
            location = SOLAR_LOC,
            year = yr,
            metric = "midday_max_cf",
            threshold = 0.05,
            n_low = n_low,
            n_total = n_total,
            low_percent = 100 * n_low / n_total,
        ),
    )
end
for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    any(summer_mask) || continue
    summer = df[summer_mask, :]
    daily = row_mean(summer, HH_COLS_WIND)
    n_low = count(<(0.05), daily)
    n_total = length(daily)
    push!(
        low_output_days_rows,
        (
            tech = "wind",
            location = WIND_LOC,
            year = yr,
            metric = "daily_mean_cf",
            threshold = 0.05,
            n_low = n_low,
            n_total = n_total,
            low_percent = 100 * n_low / n_total,
        ),
    )
end
low_output_days_by_year = DataFrame(low_output_days_rows)
low_output_days_by_year

# ## How wide is the annual capacity-factor range?
#
# The spread of annual mean capacity factor across the years uses the population standard deviation (dividing by `n`), and `std_cf` in the seasonal table uses the sample standard deviation (`n-1`).

variability_rows = NamedTuple[]
for (tech, loc, hh_cols, data) in (
    ("solar", SOLAR_LOC, HH_COLS_SOL, sol_years),
    ("wind", WIND_LOC, HH_COLS_WIND, wind_years),
)
    vals = [mean(row_mean(data[yr], hh_cols)) for yr in sort(collect(keys(data)))]
    push!(
        variability_rows,
        (
            tech = tech,
            location = loc,
            mean_annual_cf = mean(vals),
            std_annual_cf = std(vals; corrected = false),
            min_annual_cf = minimum(vals),
            max_annual_cf = maximum(vals),
        ),
    )
end
annual_cf_variability_summary = DataFrame(variability_rows)
annual_cf_variability_summary

# ## Seasonal distributions by historical year
#
# Each panel shows the daily mean capacity factor of one season and technology, one box per historical year.

summer_cfs_sol = Dict()
summer_cfs_wind = Dict()
winter_cfs_sol = Dict()
winter_cfs_wind = Dict()

for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    winter_mask = in.(df.Month, Ref((6, 7, 8)))
    if any(summer_mask)
        summer_cfs_sol[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_SOL]))) for i in findall(summer_mask)]
    end
    if any(winter_mask)
        winter_cfs_sol[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_SOL]))) for i in findall(winter_mask)]
    end
end

for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    winter_mask = in.(df.Month, Ref((6, 7, 8)))
    if any(summer_mask)
        summer_cfs_wind[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_WIND]))) for i in findall(summer_mask)]
    end
    if any(winter_mask)
        winter_cfs_wind[yr] =
            [mean(skipmissing(Vector(df[i, HH_COLS_WIND]))) for i in findall(winter_mask)]
    end
end

yrs_sol_summer = sort(collect(keys(summer_cfs_sol)))
yrs_wind_summer = sort(collect(keys(summer_cfs_wind)))
yrs_sol_winter = sort(collect(keys(winter_cfs_sol)))
yrs_wind_winter = sort(collect(keys(winter_cfs_wind)))

function long_form(cf_dict, years)
    labels = String[]
    values = Float64[]
    for yr in years
        for v in cf_dict[yr]
            push!(labels, string(yr))
            push!(values, v)
        end
    end
    return DataFrame(labels = labels, values = values)
end

p1 = @df long_form(summer_cfs_sol, yrs_sol_summer) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :darkorange,
    title = "Solar $(SOLAR_LOC) — Summer Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)
p2 = @df long_form(summer_cfs_wind, yrs_wind_summer) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :steelblue,
    title = "Wind $(WIND_LOC) — Summer Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)
p3 = @df long_form(winter_cfs_sol, yrs_sol_winter) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :darkorange,
    title = "Solar $(SOLAR_LOC) — Winter Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)
p4 = @df long_form(winter_cfs_wind, yrs_wind_winter) boxplot(
    :labels,
    :values,
    legend = false,
    fillalpha = 0.3,
    color = :steelblue,
    title = "Wind $(WIND_LOC) — Winter Daily Mean CF by Year",
    ylabel = "Daily Mean Capacity Factor",
    ylim = (0, 1),
)

plot(
    p1,
    p2,
    p3,
    p4,
    layout = (2, 2),
    size = (1400, 1000),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)

# ## Annual capacity factor across historical years
#
# One point per historical year and technology.

p_trend = plot(
    legend = true,
    size = (1200, 600),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)

annual_means_sol = []
yrs_list_sol = []
for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    daily = [mean(skipmissing(Vector(df[i, HH_COLS_SOL]))) for i = 1:nrow(df)]
    push!(annual_means_sol, mean(daily))
    push!(yrs_list_sol, yr)
end
plot!(
    p_trend,
    yrs_list_sol,
    annual_means_sol,
    marker = :circle,
    color = :darkorange,
    linewidth = 2,
    markersize = 8,
    label = "Solar $(SOLAR_LOC)",
)

annual_means_wind = []
yrs_list_wind = []
for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    daily = [mean(skipmissing(Vector(df[i, HH_COLS_WIND]))) for i = 1:nrow(df)]
    push!(annual_means_wind, mean(daily))
    push!(yrs_list_wind, yr)
end
plot!(
    p_trend,
    yrs_list_wind,
    annual_means_wind,
    marker = :square,
    color = :steelblue,
    linewidth = 2,
    markersize = 8,
    label = "Wind $(WIND_LOC)",
)

plot!(
    p_trend,
    xlabel = "Reference Year",
    ylabel = "Annual Mean Capacity Factor",
    title = "Annual Mean CF: Solar ($(SOLAR_LOC)) vs Wind ($(WIND_LOC))",
    grid = true,
    gridalpha = 0.3,
)

# ## Near-zero-output frequency by historical year
#
# The low-output days above as a share of each year's summer days, labelled with the day count.

sol_low = Dict()
wind_low = Dict()
sol_low_counts = Dict()
wind_low_counts = Dict()

for yr in sort(collect(keys(sol_years)))
    df = sol_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    if any(summer_mask)
        summer = df[summer_mask, :]
        midday_max =
            [maximum(skipmissing(Vector(summer[i, MIDDAY_COLS]))) for i = 1:nrow(summer)]
        n_low = count(<(0.05), midday_max)
        n_total = length(midday_max)
        sol_low[yr] = 100 * n_low / n_total
        sol_low_counts[yr] = n_low
    end
end

for yr in sort(collect(keys(wind_years)))
    df = wind_years[yr]
    summer_mask = in.(df.Month, Ref((12, 1, 2)))
    if any(summer_mask)
        summer = df[summer_mask, :]
        daily = [mean(skipmissing(Vector(summer[i, HH_COLS_WIND]))) for i = 1:nrow(summer)]
        n_low = count(<(0.05), daily)
        n_total = length(daily)
        wind_low[yr] = 100 * n_low / n_total
        wind_low_counts[yr] = n_low
    end
end

yrs_sol_low = sort(collect(keys(sol_low)))
yrs_wind_low = sort(collect(keys(wind_low)))
sol_low_values = [sol_low[yr] for yr in yrs_sol_low]
wind_low_values = [wind_low[yr] for yr in yrs_wind_low]
sol_label_offset = max(0.15, 0.025 * maximum(sol_low_values))
wind_label_offset = max(0.15, 0.025 * maximum(wind_low_values))

p_low1 = bar(
    string.(yrs_sol_low),
    sol_low_values,
    color = :darkorange,
    alpha = 0.7,
    legend = false,
    title = "Solar $(SOLAR_LOC) — % Summer Days with Midday Max CF < 0.05",
    ylabel = "% of Summer Days",
    ylim = (0, maximum(sol_low_values) + 2 * sol_label_offset),
)
p_low2 = bar(
    string.(yrs_wind_low),
    wind_low_values,
    color = :steelblue,
    alpha = 0.7,
    legend = false,
    title = "Wind $(WIND_LOC) — % Summer Days with Daily Mean CF < 0.05",
    ylabel = "% of Summer Days",
    ylim = (0, maximum(wind_low_values) + 2 * wind_label_offset),
)

for (idx, yr) in enumerate(yrs_sol_low)
    annotate!(
        p_low1,
        idx,
        sol_low_values[idx] + sol_label_offset,
        text(string(sol_low_counts[yr]), 8, :center),
    )
end
for (idx, yr) in enumerate(yrs_wind_low)
    annotate!(
        p_low2,
        idx,
        wind_low_values[idx] + wind_label_offset,
        text(string(wind_low_counts[yr]), 8, :center),
    )
end

plot(
    p_low1,
    p_low2,
    layout = (1, 2),
    size = (1800, 600),
    left_margin = 10Plots.mm,
    bottom_margin = 10Plots.mm,
    top_margin = 20Plots.mm,
)

# ## Findings
#
# - Both locations have traces for all thirteen historical years.
# - Annual mean solar capacity factor ranges from `0.257362` to `0.297859`, a spread of about `4.05` percentage points.
# - Annual mean wind capacity factor ranges from `0.361648` to `0.421323`, a spread of about `5.97` percentage points.
# - The low-output tables show adverse years that an all-year average hides, and [2024 ISP: Seasonal renewable extremes](@ref) gives the worst summer day of each year.
#
# The choice of historical year changes a study's renewable availability.
# A study sensitive to renewable droughts or extremes tests several historical years and reports the location and metric, and reference trace `4006` does not replace that test.
#
# ## Limitations
#
# - Each technology has one Victorian location, so the results do not show geographic smoothing.
# - The traces say nothing about dispatch, energy shortfall, or adequacy risk.
