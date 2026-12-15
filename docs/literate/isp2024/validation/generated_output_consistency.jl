#src # NOTE: Purpose: Validate identifiers and time coverage in a generated dataset and relate daily demand to renewable output.
# # 2024 ISP: Generated-output consistency
#
# The generated dataset pairs static asset identifiers with annual generator and demand schedules. The tables show which assets and timestamps the selected schedules cover. The figures compare daily demand with solar and wind availability.

using DataFrames
using Dates
using ParseISP
using Printf
using Statistics
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")

OUT = normpath(dataset_root)
reftrace_tag = "ref4006"
schedule_tag = "schedule-2030"
SCHEDULE_DIR = joinpath(OUT, "ODP", reftrace_tag, schedule_tag)
DEMAND_LOAD_TABLE = "Demand_load_poe10_sched"

AREA_NAMES = Dict(1 => "QLD", 2 => "NSW", 3 => "VIC", 4 => "TAS", 5 => "SA")
nothing #hide

# Schedule dates use forms such as `2030-01-01T00:00:00.0`; this fallback parses text when CSV.jl has not already inferred `DateTime`.
parse_schedule_datetime(s::AbstractString) = DateTime(replace(s, r"\.\d+$" => ""))
parse_schedule_datetime(d::DateTime) = d

is_solar_tech(tech) = occursin(r"PV|SOLAR"i, tech)
is_wind_tech(tech) = occursin(r"WIND"i, tech)

function append_relationship_diagnostics!(
    summary_rows,
    detail_rows,
    relationship,
    left_label,
    right_label,
    left_ids,
    right_ids,
)
    left_set = Set(skipmissing(left_ids))
    right_set = Set(skipmissing(right_ids))
    left_unmatched = sort(collect(setdiff(left_set, right_set)))
    right_unmatched = sort(collect(setdiff(right_set, left_set)))

    push!(
        summary_rows,
        (
            relationship = relationship,
            left_label = left_label,
            right_label = right_label,
            checked_unique_ids = length(left_set) + length(right_set),
            matched_unique_ids = length(intersect(left_set, right_set)),
            unmatched_unique_ids = length(left_unmatched) + length(right_unmatched),
            unmatched_pct = isempty(left_set) && isempty(right_set) ? 0.0 :
                            100 * (length(left_unmatched) + length(right_unmatched)) /
                            (length(left_set) + length(right_set)),
            left_unique_ids = length(left_set),
            right_unique_ids = length(right_set),
            left_unmatched_ids = length(left_unmatched),
            right_unmatched_ids = length(right_unmatched),
        ),
    )

    for id in left_unmatched
        push!(
            detail_rows,
            (relationship = relationship, unmatched_side = left_label, id = string(id)),
        )
    end
    for id in right_unmatched
        push!(
            detail_rows,
            (relationship = relationship, unmatched_side = right_label, id = string(id)),
        )
    end
end
nothing #hide

# Solar and wind capacity factor divides each generator's scheduled mean output by its own scheduled maximum, not the static `pmax` recorded in `Generator.csv`.
# Static `pmax` is not a reliable capacity reference here: rooftop PV uses the shared nominal 100 MW value in `build_rooftop_generator_rows` (`src/parsers/ParseISP-output-generator.jl`), while utility-scale solar/wind static rows use existing source capacity and later schedules can increase through the outlook-driven targets prepared in `src/parsers/ParseISP-2024traces.jl` and applied by `populate_utility_vre_pmax_schedule!`.
# [SiennaNEM.jl](https://github.com/ARPST-UniMelb/SiennaNEM.jl), which builds unit-commitment models from this same ParseISP output, uses the same convention ([`src/read_data.jl`](https://github.com/ARPST-UniMelb/SiennaNEM.jl/blob/main/src/read_data.jl):214-229, `update_system_data_bound!`) and describes static pmax as "dummy" for these generators ([`src/create_system.jl`](https://github.com/ARPST-UniMelb/SiennaNEM.jl/blob/main/src/create_system.jl):342,368).
# See the generated Parameters and mappings page and `docs/src/assumptions.md` for the full caveat.
function capacity_factor_duration_frame(
    gen_pmax::DataFrame,
    gens::DataFrame,
    tech::AbstractString,
)
    ids = Set(gens.id_gen)

    sched = gen_pmax[in.(gen_pmax.id_gen, Ref(ids)), :]
    grouped = combine(
        groupby(sched, :id_gen),
        :value => mean => :mean_value,
        :value => maximum => :max_value,
    )

    cf_values = Float64[]
    for row in eachrow(grouped)
        cf = row.mean_value / row.max_value
        isnan(cf) && continue
        push!(cf_values, cf)
    end
    sorted_desc = sort(cf_values; rev = true)
    return DataFrame(
        tech = tech,
        rank = 1:length(sorted_desc),
        capacity_factor = sorted_desc,
    )
end

function build_dem_load_full(dem_load::DataFrame, dem_df::DataFrame, bus_df::DataFrame)
    area_map = Dict(row.id_bus => row.id_area for row in eachrow(bus_df))
    dem_load_full = innerjoin(dem_load, dem_df[:, [:id_dem, :id_bus]], on = :id_dem)
    dem_load_full.datetime = parse_schedule_datetime.(dem_load_full.date)
    dem_load_full.area = [area_map[b] for b in dem_load_full.id_bus]
    dem_load_full.area_name = [AREA_NAMES[a] for a in dem_load_full.area]
    return dem_load_full
end

function build_gen_pmax_ts(gen_pmax::DataFrame, gen_df::DataFrame)
    gen_pmax_ts = innerjoin(gen_pmax, gen_df[:, [:id_gen, :tech]], on = :id_gen)
    gen_pmax_ts.datetime = parse_schedule_datetime.(gen_pmax_ts.date)
    return gen_pmax_ts
end

"""Total `values` across rows, then average that total over the day's distinct timestamps."""
daily_mean_total(values, times) = sum(values) / length(unique(times))

function daily_tech_sum(gen_pmax_ts::DataFrame, tech_predicate)
    subset = gen_pmax_ts[tech_predicate.(gen_pmax_ts.tech), :]
    subset = transform(subset, :datetime => ByRow(Date) => :date_only)
    return combine(
        groupby(subset, :date_only),
        [:value, :datetime] => daily_mean_total => :total,
    )
end
nothing #hide

# ## Selected dataset and inputs
#
# `Generator.csv`, `Demand.csv`, and `Bus.csv` describe the static network, shared across every reference trace and POE; `Generator_pmax_sched.csv` (POE-independent) and `Demand_load_poe10_sched.csv` (POE-dependent) under the `schedule-2030` tag describe the time-varying build for this generated dataset.

gen_df = ParseISP.read_table(OUT, "Generator")
dem_df = ParseISP.read_table(OUT, "Demand")
bus_df = ParseISP.read_table(OUT, "Bus")

gen_pmax = ParseISP.read_table(SCHEDULE_DIR, "Generator_pmax_sched")
dem_load = ParseISP.read_table(SCHEDULE_DIR, DEMAND_LOAD_TABLE)
nothing #hide

# ## Dataset identity
#
# The reference-trace directory identifies `reftrace`; the demand schedule's filename
# identifies `poe`, and the schedule tag identifies the planning year.

build_metadata =
    DataFrame([(reftrace = reftrace_tag, poe = 10, schedule_tag = schedule_tag)])
build_metadata

# ## Generator coverage
#
# `Generator.csv` classifies each generator by `fuel` and by `tech`; these counts show which classifications are available for later technology-specific filtering.

generator_fuel_counts = combine(groupby(gen_df, :fuel), nrow => :count)
generator_fuel_counts

#-

generator_tech_counts = combine(groupby(gen_df, :tech), nrow => :count)
generator_tech_counts

# ## Schedule coverage
#
# The two schedule tables share the same long-format layout (one row per identifier per timestamp); their row/column shapes and represented time interval describe the extent of this generated build.

schedule_shapes = DataFrame([
    (schedule = "Generator_pmax_sched", n_rows = nrow(gen_pmax), n_cols = ncol(gen_pmax)),
    (schedule = DEMAND_LOAD_TABLE, n_rows = nrow(dem_load), n_cols = ncol(dem_load)),
])
schedule_shapes

#-

schedule_time_coverage_rows = NamedTuple[]
for (schedule_name, schedule) in
    [("Generator_pmax_sched", gen_pmax), (DEMAND_LOAD_TABLE, dem_load)]
    timestamps = parse_schedule_datetime.(schedule.date)
    @assert minimum(timestamps) == DateTime(year(minimum(timestamps))) #hide
    @assert maximum(timestamps) < DateTime(year(minimum(timestamps)) + 1) #hide
    @assert length(unique(timestamps)) == 48 * daysinyear(minimum(timestamps)) #hide
    push!(
        schedule_time_coverage_rows,
        (
            schedule = schedule_name,
            first_timestamp = minimum(timestamps),
            last_timestamp = maximum(timestamps),
            unique_timestamps = length(unique(timestamps)),
            unique_days = length(unique(Date.(timestamps))),
        ),
    )
end
schedule_time_coverage = DataFrame(schedule_time_coverage_rows)
schedule_time_coverage

# ## Static-to-schedule join coverage
#
# Each relationship below compares one schedule or static identifier column against the identifier column it should join against, recording how many identifiers are unmatched on either side.

join_summary_rows = NamedTuple[]
join_detail_rows = NamedTuple[]

append_relationship_diagnostics!(
    join_summary_rows,
    join_detail_rows,
    "generator schedule to static generator",
    "Generator_pmax_sched.id_gen",
    "Generator.id_gen",
    gen_pmax.id_gen,
    gen_df.id_gen,
)
@assert last(join_summary_rows).unmatched_unique_ids == 0 #hide
append_relationship_diagnostics!(
    join_summary_rows,
    join_detail_rows,
    "demand schedule to static demand",
    "$(DEMAND_LOAD_TABLE).id_dem",
    "Demand.id_dem",
    dem_load.id_dem,
    dem_df.id_dem,
)
@assert last(join_summary_rows).unmatched_unique_ids == 0 #hide
append_relationship_diagnostics!(
    join_summary_rows,
    join_detail_rows,
    "generator bus to bus table",
    "Generator.id_bus",
    "Bus.id_bus",
    gen_df.id_bus,
    bus_df.id_bus,
)
append_relationship_diagnostics!(
    join_summary_rows,
    join_detail_rows,
    "demand bus to bus table",
    "Demand.id_bus",
    "Bus.id_bus",
    dem_df.id_bus,
    bus_df.id_bus,
)

join_coverage = DataFrame(join_summary_rows)
@assert all(==(0), join_coverage.left_unmatched_ids) #hide
join_coverage_display = select(
    join_coverage,
    :relationship => Symbol("Relationship"),
    :checked_unique_ids => Symbol("Unique IDs checked"),
    :matched_unique_ids => Symbol("Matched IDs"),
    :unmatched_unique_ids => Symbol("Unmatched IDs"),
    :unmatched_pct => Symbol("Unmatched (%)"),
)
join_coverage_display

#-

unmatched_ids =
    isempty(join_detail_rows) ?
    DataFrame(relationship = String[], unmatched_side = String[], id = String[]) :
    DataFrame(join_detail_rows)
if isempty(unmatched_ids)
    DataFrame(Metric = ["Unmatched identifiers"], Value = [0])
else
    unmatched_examples = vcat(
        [
            first(group, min(5, nrow(group))) for
            group in groupby(unmatched_ids, :relationship)
        ]...;
        cols = :union,
    )
    rename(unmatched_examples, ["Relationship", "Unmatched side", "Identifier"])
end

# ## Utility-scale solar and wind capacity
#
# `Generator_capacity_sched.csv` gives installed capacity for each financial year. The comparison uses the optimal development path (`CDP14`) in `Capacity!A3:AG5000` of the [Core workbooks](../reference/source-data.md). Wind combines onshore and offshore capacity in each subregion.

spec = ParseISP.source_spec(:core_capacity_outlook, 2024)
capacity = ParseISP.read_table(SCHEDULE_DIR, "Generator_capacity_sched")
vre =
    filter(:name => name -> startswith(name, "LSPV_") || startswith(name, "WIND_"), gen_df)
installed = innerjoin(capacity, select(vre, :id_gen, :name); on = :id_gen)
@assert Set(installed.id_gen) == Set(vre.id_gen) #hide
@assert allunique(select(installed, :id_gen, :scenario, :date)) #hide
comparisons = NamedTuple[]
for group in groupby(installed, :scenario)
    scenario = ParseISP.ISP24_SCENARIO_NAME_BY_ID[first(group.scenario)]
    path = ParseISP.source_path(
        download_root,
        spec;
        core_workbook = "2024 ISP - $(scenario) - Core.xlsx",
    )
    raw = dropmissing(ParseISP.read_xlsx_with_header(path, spec), [:CDP, :Technology])
    outlook = filter(
        row ->
            row.CDP == "CDP14" &&
            row.Technology in ("Utility solar", "Wind", "Offshore wind"),
        raw,
    )
    outlook.asset = [
        (row.Technology == "Utility solar" ? "LSPV_" : "WIND_") * row.Subregion for
        row in eachrow(outlook)
    ]
    by_asset = groupby(outlook, :asset)
    gaps = map(eachrow(group)) do row
        fy = ParseISP.financial_year_start_year(parse_schedule_datetime(row.date))
        column = "$(fy)-$(lpad(string((fy + 1) % 100), 2, '0'))"
        return abs(row.value - sum(by_asset[(row.name,)][!, column]))
    end
    @assert all(iszero, gaps) scenario #hide
    push!(
        comparisons,
        (scenario, compared_steps = length(gaps), maximum_difference_mw = maximum(gaps)),
    )
end
(
    frame -> rename(
        frame,
        Pair.(names(frame), ["Core scenario", "Capacity steps", "Largest difference (MW)"]),
    )
)(
    DataFrame(comparisons),
)

# ## Renewable classification
#
# Solar and wind generators are identified from `Generator.tech` with one case-insensitive pattern match used consistently throughout the validation.

solar_gens = gen_df[is_solar_tech.(gen_df.tech), :]
wind_gens = gen_df[is_wind_tech.(gen_df.tech), :]

solar_wind_generator_counts = DataFrame([
    (category = "solar", n_generators = nrow(solar_gens)),
    (category = "wind", n_generators = nrow(wind_gens)),
])
solar_wind_generator_counts

#-

solar_wind_tech_counts_solar = combine(groupby(solar_gens, :tech), nrow => :count)
solar_wind_tech_counts_solar.category .= "solar"
solar_wind_tech_counts_wind = combine(groupby(wind_gens, :tech), nrow => :count)
solar_wind_tech_counts_wind.category .= "wind"
solar_wind_tech_counts = vcat(solar_wind_tech_counts_solar, solar_wind_tech_counts_wind)[
    :,
    [:category, :tech, :count],
]
solar_wind_tech_counts

# ## Scenario selection
#
# Both schedules hold one series per scenario. The coverage checks above use every scenario; the sections below use Step Change (scenario 2) only, so every total and mean is for one scenario.

SCENARIO = 2 # Step Change
gen_pmax = filter(:scenario => ==(SCENARIO), gen_pmax)
dem_load = filter(:scenario => ==(SCENARIO), dem_load)
nothing #hide

# ## Annual mean available output
#
# This is a plain per-generator annual mean of the scheduled pmax series, unrelated to the capacity-factor denominator question addressed next.

solar_ids = Set(solar_gens.id_gen)
wind_ids = Set(wind_gens.id_gen)

sol_sched = gen_pmax[in.(gen_pmax.id_gen, Ref(solar_ids)), :]
wind_sched = gen_pmax[in.(gen_pmax.id_gen, Ref(wind_ids)), :]

sol_annual = combine(groupby(sol_sched, :id_gen), :value => mean => :mean_pmax)
sol_annual.tech .= "solar"
wind_annual = combine(groupby(wind_sched, :id_gen), :value => mean => :mean_pmax)
wind_annual.tech .= "wind"

annual_mean_pmax = vcat(sol_annual, wind_annual)[:, [:tech, :id_gen, :mean_pmax]]
annual_mean_pmax

# ## Capacity-factor duration
#
# Each generator's capacity factor is its scheduled mean output divided by its own scheduled maximum (see the caveat documented on `capacity_factor_duration_frame` above); generators are then ranked in descending capacity-factor order within each technology.

capacity_factor_duration = vcat(
    capacity_factor_duration_frame(gen_pmax, solar_gens, "solar"),
    capacity_factor_duration_frame(gen_pmax, wind_gens, "wind"),
)
capacity_factor_duration

# ## Demand by area
#
# The demand schedule is joined to `Demand` for each node's bus, then to `Bus` for its NEM area, before each area's total demand is averaged over each day.
# The full series has 1825 rows (5 NEM areas x 365 days) in `demand_by_area_daily`; the table below summarises each area.

dem_load_full = build_dem_load_full(dem_load, dem_df, bus_df)

dem_load_full.date_only = Date.(dem_load_full.datetime)
demand_by_area_daily = combine(
    groupby(dem_load_full, [:date_only, :area_name]),
    [:value, :datetime] => daily_mean_total => :total_demand_mw,
)
rename!(demand_by_area_daily, :date_only => :date)

demand_by_area_summary = combine(
    groupby(demand_by_area_daily, :area_name),
    :total_demand_mw => mean => :mean_daily_mw,
    :total_demand_mw => minimum => :min_daily_mw,
    :total_demand_mw => maximum => :max_daily_mw,
)
demand_by_area_summary

# ## Daily aggregate profiles
#
# Generator schedules are joined to generator technology before solar and wind pmax are each totalled across generators and averaged over each day; daily demand is averaged the same way, and all three are converted from MW to GW. The table below shows the first 10 dates of `daily_gw`.

gen_pmax_ts = build_gen_pmax_ts(gen_pmax, gen_df)

sol_daily = daily_tech_sum(gen_pmax_ts, is_solar_tech)
wind_daily = daily_tech_sum(gen_pmax_ts, is_wind_tech)
dem_daily_ts = combine(
    groupby(dem_load_full, :date_only),
    [:value, :datetime] => daily_mean_total => :total_demand,
)

daily_joined = innerjoin(
    innerjoin(
        sol_daily,
        wind_daily,
        on = :date_only,
        makeunique = true,
        renamecols = "_solar" => "_wind",
    ),
    dem_daily_ts,
    on = :date_only,
)
sort!(daily_joined, :date_only)
daily_gw = DataFrame(
    date = daily_joined.date_only,
    solar_gw = daily_joined.total_solar ./ 1000,
    wind_gw = daily_joined.total_wind ./ 1000,
    demand_gw = daily_joined.total_demand ./ 1000,
)
first(daily_gw, 10)

# ## Hourly available-output profile
#
# Restricting to the first 30 scheduled days and grouping scheduled pmax by hour gives representative solar and wind diurnal profiles.
# The full per-generator profile has 792 rows in `hourly_pmax_profile`; the table averages generators within each technology, and the detailed diagnostics below plot up to 5 generators per technology.

cutoff30 = minimum(Date.(gen_pmax_ts.datetime)) + Day(29)
subset30 = gen_pmax_ts[Date.(gen_pmax_ts.datetime) .<= cutoff30, :]

sol_subset = subset30[is_solar_tech.(subset30.tech), :]
sol_subset = transform(sol_subset, :datetime => ByRow(hour) => :hour)
sol_profile = combine(groupby(sol_subset, [:id_gen, :hour]), :value => mean => :mean_pmax)
sol_profile.tech .= "solar"

wind_subset = subset30[is_wind_tech.(subset30.tech), :]
wind_subset = transform(wind_subset, :datetime => ByRow(hour) => :hour)
wind_profile = combine(groupby(wind_subset, [:id_gen, :hour]), :value => mean => :mean_pmax)
wind_profile.tech .= "wind"

hourly_pmax_profile =
    vcat(sol_profile, wind_profile)[:, [:tech, :id_gen, :hour, :mean_pmax]]

hourly_pmax_profile_fleet_mean = combine(
    groupby(hourly_pmax_profile, [:tech, :hour]),
    :mean_pmax => mean => :fleet_mean_pmax,
)
hourly_pmax_profile_fleet_mean

# ## Renewable availability and demand summaries
#
# The first summary describes the scale and correlation of daily VRE (solar + wind) generation against daily demand; the second describes the distribution of daily demand alone.

vre_daily = daily_gw.solar_gw .+ daily_gw.wind_gw
demand_daily = daily_gw.demand_gw
vre_vs_demand_summary = DataFrame([(
    n_days = nrow(daily_gw),
    mean_demand_gw = mean(demand_daily),
    mean_vre_gw = mean(vre_daily),
    min_demand_gw = minimum(demand_daily),
    max_demand_gw = maximum(demand_daily),
    min_vre_gw = minimum(vre_daily),
    max_vre_gw = maximum(vre_daily),
    corr_demand_vre = cor(demand_daily, vre_daily),
)])
DataFrame(
    Metric = [
        "Days",
        "Mean demand (GW)",
        "Mean VRE (GW)",
        "Minimum demand (GW)",
        "Maximum demand (GW)",
        "Minimum VRE (GW)",
        "Maximum VRE (GW)",
        "Demand-VRE correlation",
    ],
    Value = Any[
        vre_vs_demand_summary.n_days[1],
        vre_vs_demand_summary.mean_demand_gw[1],
        vre_vs_demand_summary.mean_vre_gw[1],
        vre_vs_demand_summary.min_demand_gw[1],
        vre_vs_demand_summary.max_demand_gw[1],
        vre_vs_demand_summary.min_vre_gw[1],
        vre_vs_demand_summary.max_vre_gw[1],
        vre_vs_demand_summary.corr_demand_vre[1],
    ],
)

#-

demand_distribution_summary = DataFrame([(
    n = length(dem_daily_ts.total_demand),
    mean_mw = mean(dem_daily_ts.total_demand),
    std_mw = std(dem_daily_ts.total_demand),
    min_mw = minimum(dem_daily_ts.total_demand),
    max_mw = maximum(dem_daily_ts.total_demand),
    median_mw = median(dem_daily_ts.total_demand),
)])
DataFrame(
    Metric = [
        "Days",
        "Mean demand (MW)",
        "Demand standard deviation (MW)",
        "Minimum demand (MW)",
        "Maximum demand (MW)",
        "Median demand (MW)",
    ],
    Value = Any[
        demand_distribution_summary.n[1],
        demand_distribution_summary.mean_mw[1],
        demand_distribution_summary.std_mw[1],
        demand_distribution_summary.min_mw[1],
        demand_distribution_summary.max_mw[1],
        demand_distribution_summary.median_mw[1],
    ],
)

# ## Output overview
#
# The 2x2 overview shows annual mean pmax for solar and wind generators, daily demand by NEM area, and the solar/wind capacity-factor duration curve.
# The pmax panels use horizontal-line scatter plots instead of `Plots.jl` bar charts; this presentation workaround does not change the values.

sol_annual_sorted =
    sort(combine(groupby(sol_sched, :id_gen), :value => mean => :mean_pmax), :mean_pmax)
wind_annual_sorted =
    sort(combine(groupby(wind_sched, :id_gen), :value => mean => :mean_pmax), :mean_pmax)

p_sol_bar = scatter(
    sol_annual_sorted.mean_pmax,
    1:nrow(sol_annual_sorted),
    title = "Solar Generators — Annual Mean pmax (MW)",
    xlabel = "PMax (MW)",
    ylabel = "",
    legend = false,
    grid = true,
    gridalpha = 0.3,
    markersize = 0,
    yticks = (1:nrow(sol_annual_sorted), string.(sol_annual_sorted.id_gen)),
)
for i = 1:nrow(sol_annual_sorted)
    plot!(
        p_sol_bar,
        [0, sol_annual_sorted.mean_pmax[i]],
        [i, i],
        color = :orange,
        alpha = 0.7,
        label = "",
    )
end

p_wind_bar = scatter(
    wind_annual_sorted.mean_pmax,
    1:nrow(wind_annual_sorted),
    title = "Wind Generators — Annual Mean pmax (MW)",
    xlabel = "PMax (MW)",
    ylabel = "",
    legend = false,
    grid = true,
    gridalpha = 0.3,
    markersize = 0,
    yticks = (1:nrow(wind_annual_sorted), string.(wind_annual_sorted.id_gen)),
)
for i = 1:nrow(wind_annual_sorted)
    plot!(
        p_wind_bar,
        [0, wind_annual_sorted.mean_pmax[i]],
        [i, i],
        color = :steelblue,
        alpha = 0.7,
        label = "",
    )
end

area_map_plot = Dict(row.id_bus => row.id_area for row in eachrow(bus_df))
dem_load_full_plot = innerjoin(dem_load, dem_df[:, [:id_dem, :id_bus]], on = :id_dem)
dem_load_full_plot.datetime = parse_schedule_datetime.(dem_load_full_plot.date)
dem_load_full_plot.area = [area_map_plot[b] for b in dem_load_full_plot.id_bus]
dem_load_full_plot.area_name = [AREA_NAMES[a] for a in dem_load_full_plot.area]
dem_load_full_plot.date_only = Date.(dem_load_full_plot.datetime)
dem_daily_area = combine(
    groupby(dem_load_full_plot, [:date_only, :area_name]),
    [:value, :datetime] => daily_mean_total => :total_demand_mw,
)

p_demand = plot(
    title = "Daily Mean Demand (MW) by NEM Area",
    xlabel = "Date",
    ylabel = "Demand (MW)",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)
for area in sort(unique(dem_daily_area.area_name))
    area_data = filter(row -> row.area_name == area, dem_daily_area)
    plot!(
        p_demand,
        area_data.date_only,
        area_data.total_demand_mw,
        label = area,
        linewidth = 1,
        alpha = 0.7,
    )
end

sol_cf_grouped = combine(
    groupby(sol_sched, :id_gen),
    :value => mean => :mean_val,
    :value => maximum => :max_val,
)
wind_cf_grouped = combine(
    groupby(wind_sched, :id_gen),
    :value => mean => :mean_val,
    :value => maximum => :max_val,
)

sol_cf_vals = Float64[]
for row in eachrow(sol_cf_grouped)
    cf = row.mean_val / row.max_val
    isnan(cf) || push!(sol_cf_vals, cf)
end
sol_cf_sorted = sort(sol_cf_vals; rev = true)

wind_cf_vals = Float64[]
for row in eachrow(wind_cf_grouped)
    cf = row.mean_val / row.max_val
    isnan(cf) || push!(wind_cf_vals, cf)
end
wind_cf_sorted = sort(wind_cf_vals; rev = true)

p_cf = plot(
    sol_cf_sorted,
    label = "Solar CF",
    color = :orange,
    linewidth = 1.5,
    alpha = 0.7,
    title = "Capacity Factor Duration Curve (2030)",
    xlabel = "Generator Rank",
    ylabel = "Capacity Factor",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)
plot!(
    p_cf,
    wind_cf_sorted,
    label = "Wind CF",
    color = :steelblue,
    linewidth = 1.5,
    alpha = 0.7,
)

plot(
    p_sol_bar,
    p_wind_bar,
    p_demand,
    p_cf,
    layout = (2, 2),
    size = (1200, 1000),
    left_margin = 8Plots.mm,
    top_margin = 8Plots.mm,
)

# ## Renewable availability and demand over time
#
# Daily solar PMax, wind PMax, and total demand, each totalled across generators or nodes, averaged over the day, and expressed in GW, plotted over the full scheduled horizon.

gen_pmax_ts_plot = innerjoin(gen_pmax, gen_df[:, [:id_gen, :tech]], on = :id_gen)
gen_pmax_ts_plot.datetime = parse_schedule_datetime.(gen_pmax_ts_plot.date)
gen_pmax_ts_plot.date_only = Date.(gen_pmax_ts_plot.datetime)

sol_daily_ts = combine(
    groupby(gen_pmax_ts_plot[is_solar_tech.(gen_pmax_ts_plot.tech), :], :date_only),
    [:value, :datetime] => daily_mean_total => :total,
)
wind_daily_ts = combine(
    groupby(gen_pmax_ts_plot[is_wind_tech.(gen_pmax_ts_plot.tech), :], :date_only),
    [:value, :datetime] => daily_mean_total => :total,
)
dem_daily_ts_plot = combine(
    groupby(dem_load_full_plot, :date_only),
    [:value, :datetime] => daily_mean_total => :total_demand,
)

p_ts = plot(
    size = (1200, 600),
    title = "2030 — Daily Aggregate: Solar PMax, Wind PMax, Total Demand",
    xlabel = "Date",
    ylabel = "GW",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
    left_margin = 8Plots.mm,
)
plot!(
    p_ts,
    sol_daily_ts.date_only,
    sol_daily_ts.total ./ 1000,
    label = "Solar PMax (GW)",
    color = :orange,
    linewidth = 1,
    alpha = 0.7,
)
plot!(
    p_ts,
    wind_daily_ts.date_only,
    wind_daily_ts.total ./ 1000,
    label = "Wind PMax (GW)",
    color = :steelblue,
    linewidth = 1,
    alpha = 0.7,
)
plot!(
    p_ts,
    dem_daily_ts_plot.date_only,
    dem_daily_ts_plot.total_demand ./ 1000,
    label = "Total Demand (GW)",
    color = :grey,
    linewidth = 1,
    alpha = 0.7,
)

# ## Detailed output diagnostics
#
# A second 2x2 detail view: hourly pmax profile (first 30 days) for up to 5 solar generators, the same for up to 5 wind generators, a VRE-vs-demand scatter with a 1:1 reference line, and the daily demand distribution histogram.

cutoff = minimum(Date.(gen_pmax_ts_plot.datetime)) + Day(29)
subset30_plot = filter(row -> Date(row.datetime) <= cutoff, gen_pmax_ts_plot)

sol_subset_plot = subset30_plot[is_solar_tech.(subset30_plot.tech), :]
sol_subset_plot = transform(sol_subset_plot, :datetime => ByRow(hour) => :hour)
sol_profile_plot =
    combine(groupby(sol_subset_plot, [:id_gen, :hour]), :value => mean => :mean_pmax)
sort!(sol_profile_plot, :id_gen)

wind_subset_plot = subset30_plot[is_wind_tech.(subset30_plot.tech), :]
wind_subset_plot = transform(wind_subset_plot, :datetime => ByRow(hour) => :hour)
wind_profile_plot =
    combine(groupby(wind_subset_plot, [:id_gen, :hour]), :value => mean => :mean_pmax)
sort!(wind_profile_plot, :id_gen)

p_detailed = plot(
    layout = (2, 2),
    size = (1200, 1000),
    left_margin = 8Plots.mm,
    top_margin = 8Plots.mm,
)

top_sol_gens =
    unique(sol_profile_plot.id_gen)[1:min(5, length(unique(sol_profile_plot.id_gen)))]
for gid in top_sol_gens
    gdata = filter(row -> row.id_gen == gid, sol_profile_plot)
    plot!(
        p_detailed[1],
        gdata.hour,
        gdata.mean_pmax,
        label = "Solar Gen $gid",
        linewidth = 1.5,
    )
end
plot!(
    p_detailed[1],
    title = "Solar PMax: Hourly Profile (mean of first 30 days)",
    xlabel = "Hour",
    ylabel = "PMax (MW)",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)

top_wind_gens =
    unique(wind_profile_plot.id_gen)[1:min(5, length(unique(wind_profile_plot.id_gen)))]
for gid in top_wind_gens
    gdata = filter(row -> row.id_gen == gid, wind_profile_plot)
    plot!(
        p_detailed[2],
        gdata.hour,
        gdata.mean_pmax,
        label = "Wind Gen $gid",
        linewidth = 1.5,
    )
end
plot!(
    p_detailed[2],
    title = "Wind PMax: Hourly Profile (mean of first 30 days)",
    xlabel = "Hour",
    ylabel = "PMax (MW)",
    legend = :topright,
    grid = true,
    gridalpha = 0.3,
)

vre_scatter = daily_gw.solar_gw .+ daily_gw.wind_gw
scatter!(
    p_detailed[3],
    daily_gw.demand_gw,
    vre_scatter,
    markersize = 2,
    alpha = 0.3,
    color = :purple,
    label = "",
    legend = false,
)
plot!(
    p_detailed[3],
    [0, maximum(daily_gw.demand_gw)],
    [0, maximum(daily_gw.demand_gw)],
    label = "1:1",
    color = :black,
    linestyle = :dash,
    alpha = 0.3,
    linewidth = 1,
)
plot!(
    p_detailed[3],
    title = "VRE Generation vs Total Demand (2030)",
    xlabel = "Demand (GW)",
    ylabel = "VRE Solar+Wind (GW)",
    grid = true,
    gridalpha = 0.3,
    legend = false,
)

histogram!(
    p_detailed[4],
    dem_daily_ts_plot.total_demand,
    bins = 50,
    alpha = 0.6,
    color = :grey,
    legend = false,
)
plot!(
    p_detailed[4],
    title = "Daily Total Demand Distribution (2030)",
    xlabel = "Demand (MW)",
    ylabel = "",
    grid = true,
    gridalpha = 0.3,
    legend = false,
)
p_detailed

# ## Summary
#
# - Static asset tables and 2030 schedule outputs join cleanly for this generated build, with identifier coverage and schedule time coverage recorded above and any unmatched identifiers listed in `unmatched_ids`.
# - Solar and wind classification, annual mean available output, and capacity-factor duration follow the denominator convention documented on `capacity_factor_duration_frame`.
# - The figures and tables use the same joined static and schedule inputs.
