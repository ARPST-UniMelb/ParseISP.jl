#src # NOTE: Purpose: Explain how the rolling weather-year sequence shapes the 2024 solar and wind traces.
# # 2024 ISP: Reference trace 4006
#
# Reference trace `4006` maps each planning-horizon financial year to a historical weather year and reuses that year's solar and wind profiles.
# This page first shows the mapping and its effect on grouped renewable statistics, then examines the selected `4006` traces by location, day, season, and financial year.
#
# | Item | Definition |
# |---|---|
# | Runtime mapping | `ParseISP.ISP24_REFTRACE4006_SEQUENCE` |
# | Historical labels | 2011-2023 |
# | Spatial sample | One representative solar and one representative wind location for each NEM state |
# | Detailed Victorian sites | `Bannerton_SAT` for solar and `DUNDWF1` for wind |
# | Near-term group | Financial years ending 2025-2029 |
# | Far-term group | Financial years ending 2045-2049 |
# | Units | Capacity factor in per unit |
#
# Reference trace `4006` is not a climate projection.
# [2024 ISP: Parameters and mappings](@ref) lists the same mapping alongside the AEMO source table.

using DataFrames
using Dates
using Printf
using Statistics
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

TRACES = joinpath(download_root, "Traces")

SOLAR_LOCATIONS = [
    ("VIC", "Bannerton_SAT"),
    ("NSW", "Darlington_Point_SAT"),
    ("QLD", "Banksia_SAT"),
    ("SA", "Bungala_One_SAT"),
    ("TAS", "Derby_SAT"),
]

WIND_LOCATIONS = [
    ("VIC", "DUNDWF1"),
    ("NSW", "GULLRWF1"),
    ("QLD", "KABANWF1"),
    ("SA", "CLEMGPWF"),
    ("TAS", "MUSSELR1"),
]

SOLAR_LOC = "Bannerton_SAT"
WIND_LOC = "DUNDWF1"

HH_COLS_SOL = [lpad(i, 2, '0') for i = 1:48]
HH_COLS_WIND = [lpad(i, 2, '0') for i = 1:48]
HALF_HOURS = collect(0.5:0.5:24.0)

NEAR_YEARS = [2025, 2026, 2027, 2028, 2029]
FAR_YEARS = [2045, 2046, 2047, 2048, 2049]

SCHEDULE_START, SCHEDULE_END = ParseISP._isp_schedule_bounds(Val(2024))
FY_STARTS = year(SCHEDULE_START):(year(SCHEDULE_END)-1)
REFTRACE_4006_RANGES = [
    (
        Date(y, 7, 1),
        Date(y + 1, 6, 30),
        ParseISP._isp_reftrace_selector(2024, Date(y, 7, 1), :reference),
    ) for y in FY_STARTS
]

read_trace(path) = ParseISP._read_source_trace(path)

trace_path(tech, yr, loc) = joinpath(TRACES, "$(tech)_$(yr)", "$(loc)_RefYear$(yr).csv")

daily_cf(df::DataFrame, hh_cols) =
    [mean(row[col] for col in hh_cols) for row in eachrow(df)]

function rolling_mean(values, window)
    result = Vector{Union{Missing,Float64}}(missing, length(values))
    for index = window:length(values)
        result[index] = mean(values[(index-window+1):index])
    end
    return result
end
nothing #hide

# `ref_year_for_fy_end` takes a financial-year ending year such as 2025 and returns its mapped historical reference year.
# `load_year_cf` averages the daily capacity factor of the mapped traces day by day.

function ref_year_for_fy_end(yr::Int)
    idx = findfirst(t -> year(t[2]) == yr, REFTRACE_4006_RANGES)
    idx === nothing && return nothing
    return REFTRACE_4006_RANGES[idx][3]
end

function load_year_cf(years, tech, loc, hh_cols)
    all_cfs = Vector{Float64}[]
    for yr in years
        ref = ref_year_for_fy_end(yr)
        ref === nothing && continue
        path = trace_path(tech, ref, loc)
        ParseISP._source_trace_present(path) || continue
        push!(all_cfs, daily_cf(read_trace(path), hh_cols))
    end
    isempty(all_cfs) && return nothing
    n = length(all_cfs[1])
    return [mean(cfs[i] for cfs in all_cfs) for i = 1:n]
end

function load_4006_traces(tech, locations)
    table = ParseISP._read_isp2024_availability_traces(
        TRACES,
        Symbol(tech);
        reference_year = 4006,
        target_years = year(SCHEDULE_START):year(SCHEDULE_END),
    )
    absent = setdiff(locations, table.site_id)
    isempty(absent) || error(
        "curated $tech trace locations are absent from trace 4006: $(join(absent, ", ")); " *
        "update the curated location list or confirm the trace download",
    )
    dfs = Dict{String,DataFrame}()
    for loc in locations
        df = select(table[table.site_id .== loc, :], ParseISP._TRACE_PARQUET_COLUMNS)
        df.datetime = Date.(df.Year, df.Month, df.Day)
        dfs[loc] = df
    end
    return dfs
end

"""
    fy_year(date, n = 6)

Buckets a day into an Australian financial year (ending June), returned as the ending year. A date that already falls on the last day of its month
advances `n` month-ends forward; any other date first rolls forward to its
own month's end (consuming one step), then advances `n - 1` more
month-ends. The bucket year is the year of that final month-end.
"""
function fy_year(date::Date, n::Int = 6)
    absolute_month = year(date) * 12 + (month(date) - 1)
    on_offset = day(date) == daysinmonth(date)
    shifted = absolute_month + n - (on_offset ? 0 : 1)
    return fld(shifted, 12)
end

function daily_cf_row(tech, state, loc, df::DataFrame, hh_cols)
    daily = daily_cf(df, hh_cols)
    rolling7 = rolling_mean(daily, 7)
    return (
        tech = tech,
        state = state,
        location = loc,
        n_days = length(daily),
        mean_daily_cf = mean(daily),
        std_daily_cf = std(daily),
        min_daily_cf = minimum(daily),
        max_daily_cf = maximum(daily),
        mean_rolling7_cf = mean(skipmissing(rolling7)),
    )
end
nothing #hide

# ## Planning-year to weather-year mapping
#
# Each row assigns one planning-horizon financial year to the historical weather year whose trace it reuses.

mapping_table = DataFrame(
    fy_start = [t[1] for t in REFTRACE_4006_RANGES],
    fy_end = [t[2] for t in REFTRACE_4006_RANGES],
    ref_year = [t[3] for t in REFTRACE_4006_RANGES],
    fy_label = ["FY$(year(t[2]))" for t in REFTRACE_4006_RANGES],
    ref_label = string.([t[3] for t in REFTRACE_4006_RANGES]),
)
mapping_table

# ## How often each historical year is reused
#
# Some historical years appear more than once, so the planning horizon does not move through new weather conditions year by year.

println("Total years: ", nrow(mapping_table))
println("Unique historical years used: ", sort(unique(mapping_table.ref_year)))

ref_year_counts = combine(groupby(mapping_table, :ref_year), nrow => :count)
sort!(ref_year_counts, :ref_year)
ref_year_counts

# Each bar below is one financial year coloured by its source historical year, so repeated colours mark reused years.

unique_years = sort(unique(mapping_table.ref_year))
color_map = Dict(yr => palette(:tab20)[i%20+1] for (i, yr) in enumerate(unique_years))

p_timeline = plot(
    xlim = (0, nrow(mapping_table)),
    ylim = (0.5, 1.5),
    legend = :none,
    title = "4006 Reference Trace — Historical Year Mapping\n(Each bar = one financial year, color = source historical year)",
    xlabel = "Financial Year",
    ylabel = "",
    yticks = ([1], ["4006 Trace"]),
    size = (1400, 400),
    grid = false,
)

for (idx, row) in enumerate(eachrow(mapping_table))
    bar!(
        p_timeline,
        [idx],
        [1.0],
        color = color_map[row.ref_year],
        alpha = 0.8,
        legend = false,
        width = 1,
    )
    if idx % 2 == 1
        annotate!(p_timeline, idx, 1.1, text("$(row.ref_year)", 7, :center))
    end
end

plot!(
    p_timeline,
    xticks = (1:nrow(mapping_table), [string(year(d)) for d in mapping_table.fy_start]),
    xrotation = 90,
)

# ## Renewable statistics by historical year
#
# For each historical year in the mapping, the table gives the annual mean and the summer (December to February) mean, minimum, and 5th-percentile daily capacity factor at `Bannerton_SAT` and `DUNDWF1`.

historical_year_vre_stats_rows = NamedTuple[]
for yr in unique_years
    for (tech, loc, hh_cols) in
        (("solar", SOLAR_LOC, HH_COLS_SOL), ("wind", WIND_LOC, HH_COLS_WIND))
        path = trace_path(tech, yr, loc)
        ParseISP._source_trace_present(path) || continue
        df = read_trace(path)
        summer = df[in.(df.Month, Ref((12, 1, 2))), :]
        nrow(summer) == 0 && continue
        summer_cf = daily_cf(summer, hh_cols)
        push!(
            historical_year_vre_stats_rows,
            (
                ref_year = yr,
                tech = tech,
                annual_mean_cf = mean(daily_cf(df, hh_cols)),
                summer_mean_cf = mean(summer_cf),
                summer_min_cf = minimum(summer_cf),
                summer_p5_cf = quantile(summer_cf, 0.05),
            ),
        )
    end
end
historical_year_vre_stats = DataFrame(historical_year_vre_stats_rows)
historical_year_vre_stats

# The figure plots the summer mean for each historical year, with a downward error bar to the summer 5th percentile.

stats = historical_year_vre_stats

p_summer = plot(
    layout = (1, 2),
    size = (1400, 650),
    left_margin = 10Plots.mm,
    right_margin = 10Plots.mm,
    top_margin = 12Plots.mm,
    bottom_margin = 16Plots.mm,
)

for (idx, tech) in enumerate(("solar", "wind"))
    tech_df = sort(filter(row -> row.tech == tech, stats), :ref_year)
    for (i, (yr, cf)) in enumerate(zip(tech_df.ref_year, tech_df.summer_mean_cf))
        bar!(
            p_summer[idx],
            [i],
            [cf],
            color = color_map[yr],
            alpha = 0.8,
            legend = false,
            width = 0.8,
        )
    end

    errors = tech_df.summer_mean_cf .- tech_df.summer_p5_cf
    scatter!(
        p_summer[idx],
        1:nrow(tech_df),
        tech_df.summer_mean_cf,
        yerror = (errors, zeros(length(errors))),
        color = :black,
        markersize = 3,
        label = "",
    )

    loc = tech == "solar" ? SOLAR_LOC : WIND_LOC
    plot!(
        p_summer[idx],
        title = "$(uppercase(tech)) $(loc)\n— Summer CF by Historical Year",
        titlefont = font(12),
        xlabel = "Historical Year",
        ylabel = "Summer Daily Mean CF",
        xticks = (1:nrow(tech_df), string.(tech_df.ref_year)),
        xrotation = 45,
        xtickfont = font(8),
        ylim = (0, 0.5),
        grid = true,
        gridalpha = 0.3,
    )
end
p_summer

# The annual mean capacity factor by historical year and technology feeds the heatmap below.

vre_heatmap_rows = NamedTuple[]
for (tech, loc, hh_cols) in
    (("solar", SOLAR_LOC, HH_COLS_SOL), ("wind", WIND_LOC, HH_COLS_WIND))
    for yr in unique_years
        path = trace_path(tech, yr, loc)
        val =
            ParseISP._source_trace_present(path) ?
            mean(daily_cf(read_trace(path), hh_cols)) : missing
        push!(vre_heatmap_rows, (tech = tech, ref_year = yr, annual_mean_cf = val))
    end
end
vre_heatmap = DataFrame(vre_heatmap_rows)
vre_heatmap

#-

heatmap_df = vre_heatmap

years_unique = sort(unique(heatmap_df.ref_year))
solar_vals = sort(filter(row -> row.tech == "solar", heatmap_df), :ref_year).annual_mean_cf
wind_vals = sort(filter(row -> row.tech == "wind", heatmap_df), :ref_year).annual_mean_cf
heatmap_matrix = [solar_vals'; wind_vals']
clim_vals = skipmissing(heatmap_matrix)

p_heatmap = heatmap(
    years_unique,
    ["Solar", "Wind"],
    heatmap_matrix,
    c = :YlOrRd,
    title = "Annual Mean CF by Historical Year and Technology",
    xlabel = "Historical Year",
    ylabel = "",
    size = (1200, 400),
    clim = (minimum(clim_vals), maximum(clim_vals)),
    colorbar_title = "Annual Mean CF",
    xticks = (years_unique, string.(years_unique)),
    xrotation = 45,
)

for (i, tech) in enumerate(["Solar", "Wind"])
    for (j, yr) in enumerate(years_unique)
        val = heatmap_matrix[i, j]
        if !ismissing(val) && !isnan(val)
            text_color = val > 0.25 ? :black : :white
            annotate!(
                p_heatmap,
                years_unique[j],
                i,
                text(@sprintf("%.3f", val), 7, text_color),
                legend = false,
            )
        end
    end
end
p_heatmap

# ## Near-term and far-term composition
#
# The near-term (financial years ending 2025-2029) and far-term (2045-2049) groups are translated to their historical reference years and averaged day by day.
# The `near_vs_far_term_daily_cf` table holds the full daily series, and the summary groups it by technology and term.

near_vs_far_term_rows = NamedTuple[]
for (tech, loc, hh_cols) in
    (("solar", SOLAR_LOC, HH_COLS_SOL), ("wind", WIND_LOC, HH_COLS_WIND))
    for (term, years) in (("near", NEAR_YEARS), ("far", FAR_YEARS))
        cf = load_year_cf(years, tech, loc, hh_cols)
        cf === nothing && continue
        for (day, value) in enumerate(cf)
            push!(
                near_vs_far_term_rows,
                (tech = tech, term = term, day_of_year = day, daily_cf = value),
            )
        end
    end
end
near_vs_far_term_daily_cf = DataFrame(near_vs_far_term_rows)

near_vs_far_term_summary = combine(
    groupby(near_vs_far_term_daily_cf, [:tech, :term]),
    :daily_cf => mean => :mean_cf,
    :daily_cf => minimum => :min_cf,
    :daily_cf => maximum => :max_cf,
    nrow => :n_days,
)
sort!(near_vs_far_term_summary, [:tech, :term])
near_vs_far_term_summary

# The figure overlays each group's daily capacity factor with its 30-day rolling average.

p_terms = plot(
    layout = (2, 1),
    size = (1200, 800),
    left_margin = 8Plots.mm,
    bottom_margin = 8Plots.mm,
)

for (idx, (tech, loc, hh_cols, color)) in enumerate([
    ("solar", SOLAR_LOC, HH_COLS_SOL, :orange),
    ("wind", WIND_LOC, HH_COLS_WIND, :steelblue),
])
    near_cf = load_year_cf(NEAR_YEARS, tech, loc, hh_cols)
    far_cf = load_year_cf(FAR_YEARS, tech, loc, hh_cols)

    if near_cf !== nothing
        plot!(
            p_terms[idx],
            near_cf,
            color = color,
            linewidth = 0.5,
            alpha = 0.5,
            label = "Near-term 2025-2029",
        )
        near_rolling =
            [i < 30 ? NaN : mean(near_cf[max(1, i-29):i]) for i = 1:length(near_cf)]
        plot!(
            p_terms[idx],
            near_rolling,
            color = color,
            linewidth = 2,
            label = "Near-term 30d avg",
        )
    end

    if far_cf !== nothing
        plot!(
            p_terms[idx],
            far_cf,
            color = :grey,
            linewidth = 0.5,
            alpha = 0.5,
            label = "Far-term 2045-2049",
        )
        far_rolling = [i < 30 ? NaN : mean(far_cf[max(1, i-29):i]) for i = 1:length(far_cf)]
        plot!(
            p_terms[idx],
            far_rolling,
            color = :black,
            linewidth = 2,
            linestyle = :dash,
            label = "Far-term 30d avg",
        )
    end

    plot!(
        p_terms[idx],
        title = "$(uppercase(tech)) $(loc) — Near-term vs Far-term Daily CF",
        xlabel = "Day of Year",
        ylabel = "Daily Mean CF",
        ylim = (0, 0.6),
        legend = :topright,
        grid = true,
        gridalpha = 0.3,
    )
end
p_terms

# ## Trace 4006 files
#
# One representative solar and one representative wind location per state are loaded from trace `4006`.

sol_4006 = load_4006_traces("solar", last.(SOLAR_LOCATIONS))
wind_4006 = load_4006_traces("wind", last.(WIND_LOCATIONS))

loaded_location_rows = NamedTuple[]
for (tech, locations, loaded) in
    (("solar", SOLAR_LOCATIONS, sol_4006), ("wind", WIND_LOCATIONS, wind_4006))
    for (state, loc) in locations
        df = get(loaded, loc, nothing)
        push!(
            loaded_location_rows,
            (
                tech = tech,
                state = state,
                location = loc,
                file_name = "$(loc)_RefYear4006.csv",
                loaded = df === nothing ? 0 : 1,
                rows = df === nothing ? missing : nrow(df),
                columns = df === nothing ? missing : ncol(df),
            ),
        )
    end
end

loaded_locations = DataFrame(loaded_location_rows)
loaded_locations

# ## Daily capacity factor by location
#
# The summary gives descriptive statistics of daily mean capacity factor for each loaded location, including the mean of a 7-day rolling average.

daily_cf_summary_rows = NamedTuple[]
for (tech, locations, loaded, hh_cols) in (
    ("solar", SOLAR_LOCATIONS, sol_4006, HH_COLS_SOL),
    ("wind", WIND_LOCATIONS, wind_4006, HH_COLS_WIND),
)
    for (state, loc) in locations
        df = get(loaded, loc, nothing)
        df === nothing && continue
        push!(daily_cf_summary_rows, daily_cf_row(tech, state, loc, df, hh_cols))
    end
end

daily_cf_summary = DataFrame(daily_cf_summary_rows)
daily_cf_summary

#-

state_names = Dict(v => k for (k, v) in SOLAR_LOCATIONS)
plots_sol = []
for (loc, df) in sort(collect(sol_4006); by = first)
    state = get(state_names, loc, loc)
    daily = daily_cf(df, HH_COLS_SOL)
    rolling7 = rolling_mean(daily, 7)
    p = plot(
        df.datetime,
        daily,
        linewidth = 0.3,
        alpha = 0.7,
        color = :darkorange,
        label = "",
        legend = :topright,
        legendfontsize = 8,
    )
    plot!(p, df.datetime, rolling7, linewidth = 1.5, color = :darkred, label = "7-day avg")
    plot!(p, ylabel = "$(state)\nCF", ylim = (0, 1), grid = true, gridalpha = 0.3)
    push!(plots_sol, p)
end
p_sol = plot(
    plots_sol...,
    layout = (length(plots_sol), 1),
    size = (1800, 300*length(plots_sol)),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(p_sol, plot_title = "Solar 4006 — Daily Mean Capacity Factor by State")
#-

state_names_w = Dict(v => k for (k, v) in WIND_LOCATIONS)
plots_wind = []
for (loc, df) in sort(collect(wind_4006); by = first)
    state = get(state_names_w, loc, loc)
    daily = daily_cf(df, HH_COLS_WIND)
    rolling7 = rolling_mean(daily, 7)
    p = plot(
        df.datetime,
        daily,
        linewidth = 0.3,
        alpha = 0.7,
        color = :steelblue,
        label = "",
        legend = :topright,
        legendfontsize = 8,
    )
    plot!(p, df.datetime, rolling7, linewidth = 1.5, color = :darkblue, label = "7-day avg")
    plot!(p, ylabel = "$(state)\nCF", ylim = (0, 1), grid = true, gridalpha = 0.3)
    push!(plots_wind, p)
end
p_wind = plot(
    plots_wind...,
    layout = (length(plots_wind), 1),
    size = (1800, 300*length(plots_wind)),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(p_wind, plot_title = "Wind 4006 — Daily Mean Capacity Factor by State")

# ## Victorian solar diurnal profile
#
# Summer (December to February) and winter (June to August) days at `Bannerton_SAT` give the mean, 10th, and 90th percentile capacity factor for each half hour.

df_prof = sol_4006["Bannerton_SAT"]
summer_mask = in.(df_prof.Month, Ref((12, 1, 2)))
winter_mask = in.(df_prof.Month, Ref((6, 7, 8)))

solar_diurnal_profile_rows = NamedTuple[]
for (season, mask) in (("Summer", summer_mask), ("Winter", winter_mask))
    df_season = df_prof[mask, :]
    n_days_season = nrow(df_season)
    for (hh, hh_col) in zip(HALF_HOURS, HH_COLS_SOL)
        vals = df_season[!, hh_col]
        push!(
            solar_diurnal_profile_rows,
            (
                location = "Bannerton_SAT",
                season = season,
                half_hour = hh,
                n_days = n_days_season,
                mean_cf = mean(vals),
                p10_cf = quantile(vals, 0.1),
                p90_cf = quantile(vals, 0.9),
            ),
        )
    end
end

solar_diurnal_profile = DataFrame(solar_diurnal_profile_rows)
solar_diurnal_profile

# The figure draws up to 200 individual days per season with the mean profile and the P10-P90 band.

plots_diurnal = []
for (season, mask, color) in
    [("Summer", summer_mask, :darkorange), ("Winter", winter_mask, :steelblue)]
    df_season = df_prof[mask, :]
    hh_vals = Matrix(df_season[!, HH_COLS_SOL])

    p = plot(legend = :topright, legendfontsize = 8)
    for i = 1:min(200, size(hh_vals, 1))
        plot!(
            p,
            HALF_HOURS,
            hh_vals[i, :],
            linewidth = 0.3,
            alpha = 0.15,
            color = color,
            label = "",
        )
    end

    mean_profile = vec(mean(hh_vals, dims = 1))
    plot!(p, HALF_HOURS, mean_profile, linewidth = 2.5, color = :black, label = "Mean")

    p10 = [quantile(hh_vals[:, j], 0.1) for j = 1:size(hh_vals, 2)]
    p90 = [quantile(hh_vals[:, j], 0.9) for j = 1:size(hh_vals, 2)]
    plot!(
        p,
        HALF_HOURS,
        p10,
        fillrange = p90,
        alpha = 0.3,
        color = color,
        label = "P10-P90",
        linewidth = 0,
    )

    plot!(
        p,
        title = "Bannerton_SAT $(season) ($(count(mask)) days)",
        ylabel = "Capacity Factor",
        ylim = (0, 1.05),
        xlabel = "Hour of day",
        grid = true,
        gridalpha = 0.3,
    )
    push!(plots_diurnal, p)
end
p_diu = plot(
    plots_diurnal...,
    layout = (2, 1),
    size = (1600, 1000),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)
plot!(p_diu, plot_title = "Solar 4006 — Diurnal Profiles: Summer vs Winter")

# ## Victorian wind by month
#
# The `wind_monthly_diurnal_profile` table gives the mean half-hourly profile at `DUNDWF1` for each calendar month, and the preview shows January.

df_wind_prof = wind_4006["DUNDWF1"]

wind_monthly_diurnal_profile_rows = NamedTuple[]
for m = 1:12
    mask = df_wind_prof.Month .== m
    any(mask) || continue
    df_month = df_wind_prof[mask, :]
    for (hh, hh_col) in zip(HALF_HOURS, HH_COLS_WIND)
        push!(
            wind_monthly_diurnal_profile_rows,
            (
                location = "DUNDWF1",
                month = m,
                half_hour = hh,
                mean_cf = mean(df_month[!, hh_col]),
            ),
        )
    end
end

wind_monthly_diurnal_profile = DataFrame(wind_monthly_diurnal_profile_rows)
first(wind_monthly_diurnal_profile, 48)

# The `wind_monthly_mean_cf` table averages daily capacity factor by calendar month across the full trace, and the preview shows the first two years.

daily_wind = daily_cf(df_wind_prof, HH_COLS_WIND)
wind_month_starts = [Date(year(d), month(d), 1) for d in df_wind_prof.datetime]
wind_month_summary = combine(
    groupby(DataFrame(month_start = wind_month_starts, cf = daily_wind), :month_start),
    :cf => mean => :mean_cf,
)

wind_monthly_mean_cf = DataFrame([
    (
        location = "DUNDWF1",
        month_start = Dates.format(row.month_start, "yyyy-mm-dd"),
        mean_cf = row.mean_cf,
    ) for row in eachrow(wind_month_summary)
])
first(wind_monthly_mean_cf, 24)

# The top panel shows the mean diurnal profile for each month, and the bottom panel shows daily capacity factor with the monthly mean.

monthly_cf =
    combine(groupby(df_wind_prof, :Month), [col => mean => col for col in HH_COLS_WIND])

p_wind_month = plot(legend = false)
for m = 1:12
    if m in monthly_cf.Month
        row_idx = findfirst(==(m), monthly_cf.Month)
        vals = Vector(monthly_cf[row_idx, 2:49])
        plot!(
            p_wind_month,
            HALF_HOURS,
            vals,
            linewidth = 1,
            alpha = 0.8,
            label = "Month $m",
        )
    end
end
plot!(
    p_wind_month,
    title = "Wind 4006 — Mean Diurnal Profile by Month: DUNDWF1",
    ylabel = "Capacity Factor",
    ylim = (0, 1),
    grid = true,
    gridalpha = 0.3,
    legend = :topright,
    legendfontsize = 7,
    ncol = 4,
)

p_wind_daily = plot(
    df_wind_prof.datetime,
    daily_wind,
    linewidth = 0.3,
    alpha = 0.5,
    color = :steelblue,
    label = "",
    legend = false,
)
plot!(
    p_wind_daily,
    wind_month_summary.month_start,
    wind_month_summary.mean_cf,
    linewidth = 1.5,
    color = :darkblue,
    label = "",
)
plot!(
    p_wind_daily,
    title = "Wind 4006 — Daily & Monthly Mean CF: DUNDWF1",
    ylabel = "Capacity Factor",
    ylim = (0, 1),
    grid = true,
    gridalpha = 0.3,
)

plot(
    p_wind_month,
    p_wind_daily,
    layout = (2, 1),
    size = (1600, 900),
    left_margin = 6Plots.mm,
    right_margin = 3Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 4Plots.mm,
)

# ## Annual capacity factor by financial year
#
# Daily capacity factor at `Bannerton_SAT` and `DUNDWF1` is grouped into Australian financial years ending in June.

annual_cf_by_fy_rows = NamedTuple[]
for (tech, loc, loaded, hh_cols) in (
    ("solar", "Bannerton_SAT", sol_4006, HH_COLS_SOL),
    ("wind", "DUNDWF1", wind_4006, HH_COLS_WIND),
)
    df = get(loaded, loc, nothing)
    df === nothing && continue
    grouped = DataFrame(fy = fy_year.(df.datetime), cf = daily_cf(df, hh_cols))
    for row in eachrow(combine(groupby(grouped, :fy), :cf => mean => :mean_cf))
        push!(
            annual_cf_by_fy_rows,
            (tech = tech, location = loc, financial_year = row.fy, mean_cf = row.mean_cf),
        )
    end
end

annual_cf_by_fy = DataFrame(annual_cf_by_fy_rows)
annual_cf_by_fy

#-

p_annual = plot(
    legend = true,
    size = (1800, 700),
    left_margin = 12Plots.mm,
    right_margin = 4Plots.mm,
    top_margin = 5Plots.mm,
    bottom_margin = 5Plots.mm,
)
for (tech, marker, color, label) in (
    ("solar", :circle, :darkorange, "Solar CF (Bannerton VIC)"),
    ("wind", :square, :darkblue, "Wind CF (DUNDWF1 VIC)"),
)
    tech_df = filter(row -> row.tech == tech, annual_cf_by_fy)
    nrow(tech_df) == 0 && continue
    plot!(
        p_annual,
        tech_df.financial_year,
        tech_df.mean_cf,
        marker = marker,
        color = color,
        linewidth = 2,
        markersize = 6,
        label = label,
    )
end
plot!(
    p_annual,
    xlabel = "Financial Year (ending)",
    ylabel = "Annual Mean Capacity Factor",
    title = "Trace 4006 — Annual Mean Capacity Factor by Financial Year",
    ylim = (0, 0.5),
    grid = true,
    gridalpha = 0.3,
)

# ## Findings
#
# - The mapping covers `28` financial years drawn from `13` historical labels.
# - Historical year `2015` is used four times, and every other label is used twice.
# - All five representative solar files and all five representative wind files load, and each holds `10,227` daily rows.
# - Mean daily solar capacity factor across the five sites ranges from about `0.257` to `0.295`, and wind ranges from about `0.326` to `0.386`.
# - The diurnal and monthly profiles show time structure that one annual mean does not capture.
#
# A difference between the near-term and far-term groups reflects which historical years each group reuses.
# It is not a climate trend, and planning year is not an independent weather dimension.
#
# ## Limitations
#
# - One site per state is a sample, not a state-wide renewable portfolio, and the page does not quantify spatial smoothing.
# - Group averages can hide adverse days and differences between the historical years in each group.
# - Capacity-factor traces describe availability, not realised generation, dispatch, or adequacy.
#
# ## Using trace 4006
#
# Report the selected location, the planning year, and its mapped historical year whenever trace `4006` is used.
# Studies that depend on spatial diversity or adverse renewable conditions should test additional sites and the constituent historical years directly.
