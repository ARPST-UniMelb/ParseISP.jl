#src # NOTE: Purpose: AEMO's PLEXOS model RTPV `RefYear5000` files use different reference years from Table 1 (p. 6) in FY2039–40 and FY2040–41. ParseISP follows the files, and this page shows that its composed trace equals AEMO's file. Keep the Table 1 line on the sample-day plot, because that contrast is the point.
# # 2026 ISP: Rooftop PV `RefYear5000` check against AEMO
#
# `RefYear5000` is AEMO's rolling rooftop-PV (RTPV) trace: each planning year reuses the weather of one historical reference year.
# ParseISP composes this trace from AEMO's historical reference-year traces, and AEMO also ships it in its PLEXOS model files.
# For CNSW/Area1, POE10, Step Change, this page answers two questions:
#
# 1. Which reference year does each planning year use?
# 2. Does ParseISP's composed trace equal AEMO's file?
#
# It then plots the trace day by day from 2026 to 2050 and measures the change across each 1 July boundary.
# [Rooftop PV in the Generator tables](../tutorials/rooftop-pv-generators.md) shows how these `PV_TOT` traces become the `RTPV` pmax schedule.
#
# ## What the year labels mean
#
# A planning year is a financial year. For example, planning year **2040–41** runs from 1 July 2040 to 30 June 2041:
#
# | Window | Calendar dates | Table 1 reference token | RTPV token |
# |---|---|---:|---:|
# | First half of FY2040–41 | July–December 2040 | `RefYear2025` | `RefYear2018` |
# | Second half of FY2040–41 | January–June 2041 | `RefYear2025` | `RefYear2018` |
#
# The 2026 ISP model instructions list the reference, hydrological, and VRE columns separately in [Table 1, p. 6](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=6).
# AEMO's PLEXOS model RTPV `RefYear5000` files differ from Table 1 in two planning years: FY2039–40 uses `RefYear2019` instead of `RefYear2024`, and FY2040–41 uses `RefYear2018` instead of `RefYear2025`.
# ParseISP follows the PLEXOS model files, so its RTPV clock uses those two tokens. Neither is the FY2040–41 hydrological substitution (`RefYear2020`).
#
# ParseISP records the reference year of each composed slice in `source_reference_year`.


using DataFrames
using Dates
using Plots
using ParseISP
using Printf
using Statistics

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

isdir(download_root) || error(
    "2026 ISP download root does not exist: $(download_root). Run " *
    "download_isp2026_assets(; outdir = download_root) and " *
    "download_ISP26_model(; downloadpath = download_root) first.",
)

TARGET_YEARS = collect(2026:2050)
SCENARIO = 2
POE = 10
SUBREGION = "CNSW"
AREA = "Area1"
ASSET_IDENTITY = "$(SUBREGION)/$(AREA)/POE$(POE)"
HALF_HOUR_COLUMNS = Symbol.(lpad.(string.(1:48), 2, '0'))

trace_date(row) = Date(Int(row.Year), Int(row.Month), Int(row.Day))

trace_identity(row) = "$(row.subregion)/$(row.area)/POE$(row.poe)"

function read_selected_public(reference_year, target_years, identity)
    selected_tables = DataFrame[]
    for target_year in target_years
        table = ParseISP.read_isp2026_distributed_pv_demand_traces(
            download_root,
            SCENARIO;
            reference_year,
            poe = POE,
            target_years = [target_year],
        )
        selected = filter(row -> trace_identity(row) == identity, table)
        isempty(selected) && error(
            "no RTPV rows found for $(identity), reference_year=$(reference_year), " *
            "target_year=$(target_year)",
        )
        push!(selected_tables, selected)
    end
    return vcat(selected_tables...)
end

## Without `reference_year`, the reader returns AEMO's PLEXOS model `RefYear5000` files.
read_official_all(scenario) =
    ParseISP.read_isp2026_distributed_pv_demand_traces(download_root, scenario; poe = POE)

function read_official_rooftop(scenario, identity)
    selected = filter(row -> trace_identity(row) == identity, read_official_all(scenario))
    isempty(selected) && error("official RTPV identity $(identity) was not found")
    return selected
end

function read_selected_cache(target_years, identity)
    return read_selected_public(5000, target_years, identity)
end

function find_asset_identity(table)
    matches = filter(
        row -> row.subregion == SUBREGION && row.area == AREA && row.poe == POE,
        table,
    )
    isempty(matches) &&
        error("no RTPV trace found for subregion=$(SUBREGION), area=$(AREA), POE=$(POE)")
    identities = sort!(unique(trace_identity(row) for row in eachrow(matches)))
    length(identities) == 1 || error("asset selection is not unique: $(identities)")
    return only(identities)
end

function select_asset(table, identity; start_date = nothing, end_date = nothing)
    selected = filter(row -> trace_identity(row) == identity, table)
    start_date === nothing || filter!(row -> trace_date(row) >= start_date, selected)
    end_date === nothing || filter!(row -> trace_date(row) <= end_date, selected)
    isempty(selected) &&
        error("selected RTPV asset has no rows in the requested date range")
    return selected
end

function source_year_summary(table)
    if hasproperty(table, :source_reference_year)
        return join(
            sort!(unique(Int(row.source_reference_year) for row in eachrow(table))),
            ",",
        )
    end
    return "official/direct: " *
           join(sort!(unique(Int(row.reference_year) for row in eachrow(table))), ",")
end

function daily_mean(table, identity)
    selected = select_asset(table, identity)
    rows = NamedTuple[]
    for group in groupby(selected, [:Year, :Month, :Day])
        values = [group[1, column] for column in HALF_HOUR_COLUMNS]
        available = collect(skipmissing(values))
        isempty(available) && continue
        push!(rows, (date = trace_date(group[1, :]), daily_mean = mean(available)))
    end
    return sort!(DataFrame(rows), :date)
end

function daily_comparison(generated, official)
    generated_named =
        rename(select(generated, [:date, :daily_mean]), :daily_mean => :parseisp_daily_mean)
    official_named =
        rename(select(official, [:date, :daily_mean]), :daily_mean => :aemo_daily_mean)
    compared = innerjoin(generated_named, official_named; on = :date)
    compared.absolute_difference =
        abs.(compared.parseisp_daily_mean .- compared.aemo_daily_mean)
    compared.calendar_year = Dates.year.(compared.date)
    compared.financial_year =
        [month(date) >= 7 ? year(date) : year(date) - 1 for date in compared.date]
    return sort!(compared, :date)
end

function boundary_changes(daily, value_column)
    rows = NamedTuple[]
    for boundary_year = 2027:2050
        before_date = Date(boundary_year, 6, 30)
        after_date = Date(boundary_year, 7, 1)
        before = daily[daily.date .== before_date, value_column]
        after = daily[daily.date .== after_date, value_column]
        if isempty(before) || isempty(after)
            continue
        end
        change = after[1] - before[1]
        push!(
            rows,
            (
                boundary_year = boundary_year,
                boundary_date = after_date,
                signed_change = change,
                absolute_change = abs(change),
            ),
        )
    end
    return DataFrame(rows)
end

function period_rows(table, identity, label)
    periods = (
        ("Jul-Dec 2040", Date(2040, 7, 1), Date(2040, 12, 31)),
        ("Jan-Jun 2041", Date(2041, 1, 1), Date(2041, 6, 30)),
    )
    rows = NamedTuple[]
    for (period, start_date, end_date) in periods
        selected = select_asset(table, identity; start_date, end_date)
        push!(
            rows,
            (
                trace = label,
                planning_year = "FY2040-41",
                period,
                date_start = start_date,
                date_end = end_date,
                read_reference_year = join(
                    sort!(unique(Int(row.reference_year) for row in eachrow(selected))),
                    ",",
                ),
                source_reference_year = source_year_summary(selected),
                rows = nrow(selected),
            ),
        )
    end
    return rows
end
nothing #hide

# ## Demand, solar, and wind examples
#
# The comparison pairs ParseISP's composed traces with AEMO's released `RefYear5000` files by date and half-hour. It uses CNSW demand in Step Change at POE10, Adelaide Desalination Plant solar, and Ararat Wind Farm.
# The last column gives the source file, date, interval, and the change from the composed value to the AEMO value.
# Rooftop PV is compared for every area in [All rooftop PV areas and Core scenarios](#All-rooftop-PV-areas-and-Core-scenarios).

ORACLE_YEARS = [2026, 2030, 2040, 2041, 2050]
DEMAND_KEY = [:subregion, :poe, :Year, :Month, :Day]

read_demand(; kwargs...) = filter(
    row -> row.subregion == SUBREGION,
    ParseISP.read_isp2026_operational_demand_traces(
        download_root,
        SCENARIO;
        poe = POE,
        kwargs...,
    ),
)

official_demand = read_demand()

function demand_pairs(target_year)
    composed = read_demand(; reference_year = 5000, target_years = [target_year])
    pairs = innerjoin(
        select(composed, DEMAND_KEY, :source_file, HALF_HOUR_COLUMNS),
        select(official_demand, DEMAND_KEY, HALF_HOUR_COLUMNS);
        on = DEMAND_KEY,
        renamecols = "" => "_aemo",
    )
    return sort!(pairs, [:Year, :Month, :Day])
end

#src # NOTE: AEMO publishes demand in whole MW, giving a half-MW rounding bound.
function demand_oracle_row(pairs, target_year)
    parseisp = Matrix(pairs[:, HALF_HOUR_COLUMNS])
    aemo = Matrix(pairs[:, Symbol.(HALF_HOUR_COLUMNS, "_aemo")])
    @assert !any(ismissing, aemo) && all(isinteger, aemo) #hide
    gap = abs.(parseisp .- aemo)
    @assert all(gap .<= 0.5) #hide
    first_index = findfirst(>(0), permutedims(gap))
    row, interval = first_index[2], first_index[1]
    reference = match(r"RefYear_\d+", pairs.source_file[row]).match
    first_date = Date(pairs.Year[row], pairs.Month[row], pairs.Day[row])
    return (
        family = "Demand",
        target_year,
        maximum_absolute_difference = "$(round(maximum(gap); digits = 9)) MW",
        mean_absolute_difference = "$(round(mean(gap); digits = 9)) MW",
        first_difference = "...$(reference)...PVLITE.csv; $(first_date); $(interval); " *
                           "$(@sprintf("%.6f", parseisp[row, interval])) → $(Int(aemo[row, interval]))",
    )
end

demand_pairs_by_year = Dict(year => demand_pairs(year) for year in ORACLE_YEARS)

function availability_oracle_rows(family, read_traces, discover_files, site)
    matches_site(path) = startswith(basename(path), site * "_RefYear")
    reference_years = unique(row.vre for row in ParseISP.ISP26_REFTRACE5000_SEQUENCE)
    source_files = [
        only(filter(matches_site, discover_files(download_root; reference_year))) for
        reference_year in reference_years
    ]
    model_file =
        only(filter(matches_site, discover_files(download_root; reference_year = 5000)))
    official = read_traces(download_root; files = [model_file])
    composed = read_traces(
        download_root;
        reference_year = 5000,
        target_years = ORACLE_YEARS,
        files = source_files,
    )
    date_key = [:Year, :Month, :Day]
    comparison = innerjoin(
        select(composed, date_key, :source_file, HALF_HOUR_COLUMNS),
        select(filter(:Year => in(ORACLE_YEARS), official), date_key, HALF_HOUR_COLUMNS);
        on = date_key,
        renamecols = "" => "_aemo",
        validate = (true, true),
    )
    @assert nrow(comparison) == count(in(ORACLE_YEARS), official.Year) #hide
    sort!(comparison, date_key)
    return map(ORACLE_YEARS) do target_year
        rows = filter(:Year => ==(target_year), comparison)
        parseisp = Matrix(rows[:, HALF_HOUR_COLUMNS])
        aemo = Matrix(rows[:, Symbol.(HALF_HOUR_COLUMNS, "_aemo")])
        @assert !any(ismissing, aemo) && !any(ismissing, parseisp) #hide
        @assert all(x -> 0 <= x <= 1, aemo) && all(x -> 0 <= x <= 1, parseisp) #hide
        gap = abs.(Float64.(parseisp) .- Float64.(aemo))
        @assert maximum(gap) <= 0.0005 + eps(Float32) #hide
        first_index = findfirst(>(0), permutedims(gap))
        first_difference = if first_index === nothing
            "—"
        else
            interval, row = Tuple(first_index)
            date = Date(rows.Year[row], rows.Month[row], rows.Day[row])
            "$(rows.source_file[row]); $(date); $(interval); " *
            "$(@sprintf("%.9f", parseisp[row, interval])) → $(@sprintf("%.3f", aemo[row, interval]))"
        end
        return (
            family,
            target_year,
            maximum_absolute_difference = string(round(maximum(gap); digits = 9)),
            mean_absolute_difference = string(round(mean(gap); digits = 9)),
            first_difference,
        )
    end
end

solar_oracle = availability_oracle_rows(
    "Utility solar",
    ParseISP.read_isp2026_solar_availability_traces,
    ParseISP.discover_isp2026_solar_trace_files,
    "Adelaide_Desal_FFP",
)
wind_oracle = availability_oracle_rows(
    "Utility wind",
    ParseISP.read_isp2026_wind_availability_traces,
    ParseISP.discover_isp2026_wind_trace_files,
    "ARWF1",
)
representative_oracle_results = DataFrame(
    vcat(
        [demand_oracle_row(demand_pairs_by_year[year], year) for year in ORACLE_YEARS],
        solar_oracle,
        wind_oracle,
    ),
)
rename(
    representative_oracle_results,
    [
        "Family",
        "Target year",
        "Maximum absolute difference",
        "Mean absolute difference",
        "First difference",
    ],
)

# AEMO's files round demand to whole MW and solar and wind availability to three decimal places, which causes the differences above.

# ## Read the three products for FY2040–41
#
# The three products are the Table 1 reference year (`RefYear2025`), ParseISP's composed `RefYear5000`, and AEMO's `RefYear5000` file.

table1_2025 = read_selected_public(2025, [2040, 2041], ASSET_IDENTITY)
asset_identity = find_asset_identity(table1_2025)
generated_5000 = read_selected_public(5000, [2040, 2041], asset_identity)
official_5000 = read_official_rooftop(SCENARIO, asset_identity)
table1_2025_asset = select_asset(
    table1_2025,
    asset_identity;
    start_date = Date(2040, 7, 1),
    end_date = Date(2041, 6, 30),
)
generated_5000_asset = select_asset(
    generated_5000,
    asset_identity;
    start_date = Date(2040, 7, 1),
    end_date = Date(2041, 6, 30),
)
official_5000_asset = select_asset(
    official_5000,
    asset_identity;
    start_date = Date(2040, 7, 1),
    end_date = Date(2041, 6, 30),
)

reading_table = DataFrame(
    vcat(
        period_rows(table1_2025, asset_identity, "Table 1 RefYear2025"),
        period_rows(generated_5000, asset_identity, "ParseISP composed RefYear5000"),
        period_rows(official_5000, asset_identity, "AEMO RefYear5000 file"),
    ),
)
reading_table
#-

# Table 1 and the released rooftop PV file use different reference years in January–June 2040, July–December 2040, and January–June 2041.

table1_2024 = read_selected_public(2024, [2040], asset_identity)
table1_periods = [
    (table1_2024, Date(2040, 1, 1), Date(2040, 6, 30)),
    (table1_2025, Date(2040, 7, 1), Date(2040, 12, 31)),
    (table1_2025, Date(2041, 1, 1), Date(2041, 6, 30)),
]
table1_gaps = map(table1_periods) do (table, start_date, end_date)
    historical = select_asset(table, asset_identity; start_date, end_date)
    released = select_asset(official_5000, asset_identity; start_date, end_date)
    @assert trace_date.(eachrow(historical)) == trace_date.(eachrow(released)) #hide
    gap =
        Matrix(historical[:, HALF_HOUR_COLUMNS]) .- Matrix(released[:, HALF_HOUR_COLUMNS])
    return (calendar_year = year(start_date), largest_difference_mw = maximum(abs, gap))
end
(
    frame -> rename(
        frame,
        Pair.(names(frame), ["Calendar year", "Largest half-hourly difference (MW)"]),
    )
)(
    combine(
        groupby(DataFrame(table1_gaps), :calendar_year),
        :largest_difference_mw => maximum => :largest_difference_mw,
    ),
)

# ## Plot one day from each product
#
# The plotted day is the FY2040–41 day where Table 1's `RefYear2025` differs most from AEMO's file, which uses `RefYear2018`.

common_dates = intersect(
    Set(trace_date(row) for row in eachrow(table1_2025_asset)),
    Set(trace_date(row) for row in eachrow(generated_5000_asset)),
    Set(trace_date(row) for row in eachrow(official_5000_asset)),
)

function halfhour_values(table, identity, date)
    rows = filter(row -> trace_identity(row) == identity && trace_date(row) == date, table)
    nrow(rows) == 1 ||
        error("expected one row for $(identity) on $(date), found $(nrow(rows))")
    return [rows[1, column] for column in HALF_HOUR_COLUMNS]
end

largest_gap(date) = maximum(
    abs.(
        halfhour_values(table1_2025_asset, asset_identity, date) .-
        halfhour_values(official_5000_asset, asset_identity, date),
    ),
)
sample_date = argmax(largest_gap, sort!(collect(common_dates)))

hours = collect(0.5:0.5:24.0)
fig_sample = plot(
    hours,
    halfhour_values(table1_2025, asset_identity, sample_date);
    label = "Table 1 RefYear2025",
    color = :gray,
    linewidth = 2,
    linestyle = :dot,
    xlabel = "Hour of day (NEM standard time)",
    ylabel = "RTPV trace value",
    title = "$(SUBREGION)/$(AREA) RTPV — $(sample_date)",
    legend = :outerbottom,
)
plot!(
    fig_sample,
    hours,
    halfhour_values(official_5000, asset_identity, sample_date);
    label = "AEMO RefYear5000 file",
    linewidth = 4,
)
plot!(
    fig_sample,
    hours,
    halfhour_values(generated_5000, asset_identity, sample_date);
    label = "ParseISP composed RefYear5000",
    linewidth = 2,
    linestyle = :dash,
)
fig_sample

# ## Plot the `RefYear5000` trace year by year
#
# Each point is a daily mean. Vertical rules mark 1 July, where the reference year can change.

generated_5000_year_by_year = read_selected_cache(TARGET_YEARS, asset_identity)
daily_generated = daily_mean(generated_5000_year_by_year, asset_identity)
daily_official = daily_mean(official_5000, asset_identity)
daily = daily_comparison(daily_generated, daily_official)

first(daily, 8)
#-

fig_year = plot(
    daily.date,
    daily.parseisp_daily_mean;
    label = "ParseISP generated RefYear5000",
    linewidth = 1.5,
    xlabel = "Calendar date",
    ylabel = "Daily mean RTPV trace value",
    title = "$(SUBREGION)/$(AREA) RTPV RefYear5000 — 2026–2050",
)
plot!(
    fig_year,
    daily.date,
    daily.aemo_daily_mean;
    label = "AEMO official RefYear5000",
    linewidth = 1.5,
    linestyle = :dash,
)
vline!(
    fig_year,
    [Date(year, 7, 1) for year = 2027:2050];
    label = "1 July boundary",
    color = :grey,
    alpha = 0.25,
)
fig_year

# ## Measure the 1 July jump
#
# A jump here means a change in the daily mean from 30 June to 1 July. It is not, by itself, evidence of an error: a rolling reference trace is allowed to switch source year at the financial-year boundary. The important comparison is whether ParseISP and AEMO show the same boundary behaviour.

parseisp_boundaries = rename(
    boundary_changes(daily, :parseisp_daily_mean),
    :signed_change => :parseisp_signed_change,
    :absolute_change => :parseisp_absolute_change,
)
aemo_boundaries = rename(
    boundary_changes(daily, :aemo_daily_mean),
    :signed_change => :aemo_signed_change,
    :absolute_change => :aemo_absolute_change,
)
boundary_table =
    innerjoin(parseisp_boundaries, aemo_boundaries; on = [:boundary_year, :boundary_date])
first(boundary_table, 8)
#-

fig_boundary = plot(
    boundary_table.boundary_year,
    boundary_table.parseisp_absolute_change;
    seriestype = :scatter,
    label = "ParseISP generated 5000",
    xlabel = "1 July boundary year",
    ylabel = "Absolute 30 June → 1 July change",
    title = "RTPV RefYear5000 boundary changes",
)
scatter!(
    fig_boundary,
    boundary_table.boundary_year,
    boundary_table.aemo_absolute_change;
    label = "AEMO official 5000",
    marker = :square,
)
fig_boundary

# ## Half-hours paired with the AEMO file
#
# AEMO's official file starts on 1 July 2026, and ParseISP's year-by-year read ends on 31 December 2050.
# For CNSW/Area1, POE10, Step Change, the table compares all 48 half-hours of every day between those dates.

function half_hour_values(table, suffix)
    rows =
        select(select_asset(table, asset_identity), :Year, :Month, :Day, HALF_HOUR_COLUMNS)
    return rename(
        rows,
        (column => Symbol(column, suffix) for column in HALF_HOUR_COLUMNS)...,
    )
end

paired = innerjoin(
    half_hour_values(generated_5000_year_by_year, "_parseisp"),
    half_hour_values(official_5000, "_aemo");
    on = [:Year, :Month, :Day],
)
parseisp_values = Matrix(paired[:, Symbol.(HALF_HOUR_COLUMNS, "_parseisp")])
aemo_values = Matrix(paired[:, Symbol.(HALF_HOUR_COLUMNS, "_aemo")])

aemo_dates = trace_date.(eachrow(select_asset(official_5000, asset_identity))) #hide
@assert nrow(paired) == count(<=(Date(last(TARGET_YEARS), 12, 31)), aemo_dates) #hide
@assert !any(ismissing, aemo_values) #hide
@assert isequal(parseisp_values, aemo_values) #hide
@assert all(>=(0), parseisp_values) #hide

DataFrame(
    first_day = Date(paired.Year[1], paired.Month[1], paired.Day[1]),
    last_day = Date(paired.Year[end], paired.Month[end], paired.Day[end]),
    days = nrow(paired),
    half_hours = length(parseisp_values),
    half_hours_not_equal = count(.!isequal.(parseisp_values, aemo_values)),
)

# ## Year-by-year summary
#
# The table compares daily means by calendar year.

calendar_summary = combine(
    groupby(daily, :calendar_year),
    :parseisp_daily_mean => mean => :parseisp_mean,
    :aemo_daily_mean => mean => :aemo_mean,
    :absolute_difference => maximum => :maximum_daily_mean_difference,
)
calendar_summary
#-

# ## All rooftop PV areas and Core scenarios
#
# The same comparison runs for every RTPV area, POE10, in each Core scenario, from 1 July 2026 to 31 December 2050.
# Every area follows the reference years shown above for CNSW/Area1, including `RefYear2019` in FY2039–40 and `RefYear2018` in FY2040–41.
# The table gives the largest difference in MW for each scenario and the share of half-hours that differ across the three scenarios.
# The areas that differ are the eight areas of MEL, SNSW, SNW, and WNV, the four subregions AEMO splits into two areas.

AREA_KEY = [:subregion, :area, :Year, :Month, :Day]

function area_gaps(scenario)
    composed = ParseISP.read_isp2026_distributed_pv_demand_traces(
        download_root,
        scenario;
        reference_year = 5000,
        poe = POE,
        target_years = TARGET_YEARS,
    )
    official = filter(row -> row.Year <= last(TARGET_YEARS), read_official_all(scenario))
    pairs = innerjoin(
        select(composed, AREA_KEY, HALF_HOUR_COLUMNS),
        select(official, AREA_KEY, HALF_HOUR_COLUMNS);
        on = AREA_KEY,
        renamecols = "" => "_aemo",
    )
    gaps = combine(groupby(pairs, [:subregion, :area])) do area
        parseisp = Matrix(area[:, HALF_HOUR_COLUMNS])
        aemo = Matrix(area[:, Symbol.(HALF_HOUR_COLUMNS, "_aemo")])
        gap = abs.(parseisp .- aemo)
        return (
            days = nrow(area),
            aemo_missing = count(ismissing, aemo),
            largest_gap = maximum(gap),
            half_hours_differ = count(>(0), gap),
            half_hours = length(gap),
        )
    end
    aemo_days = combine(groupby(official, [:subregion, :area]), nrow => :aemo_days)
    gaps = leftjoin(aemo_days, gaps; on = [:subregion, :area])
    gaps.scenario .= ParseISP.isp2026_scenario_label(scenario)
    return gaps
end

all_area_gaps = reduce(vcat, area_gaps.(1:3))
two_area_subregions = ["MEL", "SNSW", "SNW", "WNV"] #hide
split_area = in(two_area_subregions).(all_area_gaps.subregion) #hide
@assert isequal(all_area_gaps.days, all_area_gaps.aemo_days) #hide
@assert all(==(0), all_area_gaps.aemo_missing) #hide
@assert all(==(0), all_area_gaps.largest_gap[.!split_area]) #hide
@assert all(<=(1), all_area_gaps.largest_gap[split_area]) #hide

area_table = unstack(
    select(all_area_gaps, :subregion, :area, :scenario, :largest_gap),
    :scenario,
    :largest_gap,
)
area_share = combine(
    groupby(all_area_gaps, [:subregion, :area]),
    [:half_hours_differ, :half_hours] =>
        ((differ, total) -> round(100 * sum(differ) / sum(total); digits = 1)) =>
            :percent_differ,
)
area_table =
    sort!(innerjoin(area_table, area_share; on = [:subregion, :area]), [:subregion, :area])
rename(
    area_table,
    [
        "Subregion",
        "Area",
        "Largest gap, $(ParseISP.isp2026_scenario_label(1)) (MW)",
        "Largest gap, $(ParseISP.isp2026_scenario_label(2)) (MW)",
        "Largest gap, $(ParseISP.isp2026_scenario_label(3)) (MW)",
        "Half-hours that differ (%)",
    ],
)
