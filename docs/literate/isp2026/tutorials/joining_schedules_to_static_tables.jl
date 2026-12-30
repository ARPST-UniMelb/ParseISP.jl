#src # NOTE: Purpose: Join half-hourly schedules to asset and bus tables before aggregating.
# # 2026 ISP: Joining schedules to static tables
#
# Schedules identify an asset only by a number, such as `id_gen`.
# To work with names, technologies, or regions, join the schedule to its static table first.
# The example below compares available solar and wind with demand in 2030.
# It uses the dataset from the call in [Starter build](../../../editions/isp2026-tutorials.md#Starter-build).

using DataFrames
using Dates
using ParseISP
using Plots
using Statistics

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
reftrace_tag = "ref2017"
schedule_tag = "schedule-2030"
schedule_dir = joinpath(dataset_root, "ODP", reftrace_tag, schedule_tag)

generators = ParseISP.read_table(dataset_root, "Generator")
buses = ParseISP.read_table(dataset_root, "Bus")
nothing #hide

# ## Add a region to each generator
#
# Every generator is on a bus, and every bus is in a NEM region (`id_area`).

area_names = Dict(id => String(name) for (name, id) in pairs(ParseISP.AREA_ID_BY_NAME))
buses.area = [area_names[id] for id in buses.id_area]
@assert allunique(buses.id_bus) && all(in(Set(buses.id_bus)), generators.id_bus) #hide
generators =
    innerjoin(generators, select(buses, :id_bus, :name => :subregion, :area); on = :id_bus)
nothing #hide

# Count the solar and wind generators in each region:

VRE_TECHS = ("Utility-scale solar", "RoofPV", "Wind")
vre = filter(:tech => in(VRE_TECHS), generators)
vre_counts = unstack(
    combine(groupby(vre, [:area, :tech]), nrow => :generators),
    :tech,
    :generators;
    fill = 0,
)
@assert all(==(1), combine(groupby(vre, [:id_bus, :tech]), nrow => :n).n) #hide
select(sort(vre_counts, :area), :area, VRE_TECHS...)
#-

# The counts are low because ParseISP combines all utility-scale solar in a subregion into one generator, and does the same for rooftop PV and for wind.
# With [`spatial_resolution = :rez`](../../../api.md#REZ-resolution), ParseISP divides the utility-scale solar and wind of each subregion into stations and renewable energy zones, and the generator of the subregion contains only the rest.
#
# ## Join the schedules
#
# A schedule contains every scenario of the build, so select one before you join.
# Scenario 2 is Step Change.

STEP_CHANGE = 2

pmax = filter(
    :scenario => ==(STEP_CHANGE),
    ParseISP.read_table(schedule_dir, "Generator_pmax_sched"),
)
@assert all(in(Set(generators.id_gen)), pmax.id_gen) #hide
@assert Set(vre.id_gen) ⊆ Set(pmax.id_gen) #hide
vre_pmax = innerjoin(pmax, select(vre, :id_gen, :tech, :area); on = :id_gen)
first(vre_pmax, 3)

#-

demand_nodes = ParseISP.read_table(dataset_root, "Demand")
@assert all(in(Set(buses.id_bus)), demand_nodes.id_bus) #hide
demand_nodes = innerjoin(demand_nodes, select(buses, :id_bus, :area); on = :id_bus)
demand_load = filter(
    :scenario => ==(STEP_CHANGE),
    ParseISP.read_table(schedule_dir, "Demand_load_poe10_sched"),
)
@assert Set(demand_load.id_dem) == Set(demand_nodes.id_dem) #hide
demand = innerjoin(demand_load, select(demand_nodes, :id_dem, :area); on = :id_dem)
nothing #hide

# Solar, wind, and demand have a value for every half-hour, and each solar or wind generator counts as one unit, so you can add up the values directly.
# For other generators, first [fill in the dates between rows](reading-schedules.md#Filling-a-step-schedule-onto-a-time-grid) and [multiply by the number of units](capacity-unit-count-and-seasonal-pmax.md).

schedule_days = length(unique(Date.(demand.date))) #hide
@assert all(==(48 * schedule_days), combine(groupby(vre_pmax, :id_gen), nrow => :n).n) #hide
@assert all(==(48 * schedule_days), combine(groupby(demand, :id_dem), nrow => :n).n) #hide

# ## Find the half-hours when demand is furthest above solar and wind
#
# A daily mean does not show the evening, when solar output ends and demand is still high.
# To find these half-hours, subtract solar and wind from demand in each half-hour, and take the maximum after that.
# The example is Victoria in 2030, and solar is the sum of utility-scale solar and rooftop PV.

in_victoria(df) = filter(:area => ==("VIC"), df)
half_hourly(df, name) = combine(groupby(df, :date), :value => sum => name)
is_solar(tech) = tech in first(VRE_TECHS, 2)
victoria = innerjoin(
    half_hourly(in_victoria(demand), :demand),
    half_hourly(filter(:tech => is_solar, in_victoria(vre_pmax)), :solar),
    half_hourly(filter(:tech => ==("Wind"), in_victoria(vre_pmax)), :wind);
    on = :date,
)
@assert nrow(victoria) == 48 * schedule_days #hide
victoria.after_solar = victoria.demand .- victoria.solar
victoria.after_both = victoria.after_solar .- victoria.wind

COLUMNS = [:demand, :solar, :wind, :after_both]
victoria.day = Date.(victoria.date)
daily = combine(groupby(victoria, :day), COLUMNS .=> mean .=> COLUMNS)
row(highest, time, values) =
    (; highest, time, (name => round(Int, values[name]) for name in COLUMNS)...)
at_highest(df, column) = df[argmax(df[!, column]), :]
half_hour(date) = Dates.format(date, "d u, HH:MM")

highest_day = at_highest(daily, :demand)
rows = [row("Daily mean demand", Dates.format(highest_day.day, "d u"), highest_day)]
for (highest, column) in (
    "Demand" => :demand,
    "Demand minus solar" => :after_solar,
    "Demand minus solar and wind" => :after_both,
)
    values = at_highest(victoria, column)
    push!(rows, row(highest, half_hour(values.date), values))
end
critical = DataFrame(rows)
@assert critical.time == ["24 Jul", "28 Dec, 18:00", "28 Dec, 19:30", "26 Jun, 18:00"] #hide
@assert (critical.solar[4], critical.wind[4]) == (0, 50) #hide
@assert critical.wind[1] == 6991 #hide
@assert critical.demand[2] - critical.demand[4] == 3559 #hide
rename(
    critical,
    [
        "Highest value of",
        "Time in 2030",
        "Demand (MW)",
        "Solar (MW)",
        "Wind (MW)",
        "Demand minus solar and wind (MW)",
    ],
)

# The first row gives the means of the day, and the other rows give the values of one half-hour.
# The day with the highest mean demand is 24 July, when wind averages 6,991 MW, and the half-hour with the highest demand is at 18:00 on 28 December.
# Demand minus solar and wind is highest at 18:00 on 26 June, after sunset and with only 50 MW of wind, although demand is 3,559 MW lower than on 28 December.
# Whether supply is short in such a half-hour also depends on storage, other generators, imports, and outages.

# ## Daily means
#
# Add up the values of all subregions in each half-hour, and then take the mean of each day.

function daily_gw(df)
    totals = combine(groupby(df, :date), :value => sum => :value)
    totals.day = Date.(totals.date)
    return sort(
        combine(groupby(totals, :day), :value => (v -> sum(v) / length(v) / 1000) => :gw),
        :day,
    )
end

series = Dict(tech => daily_gw(filter(:tech => ==(tech), vre_pmax)) for tech in VRE_TECHS)
demand_daily = daily_gw(demand)

fig = plot(;
    xlabel = "Date",
    ylabel = "Daily mean (GW)",
    legend = :topleft,
    margin = 5Plots.mm,
    size = (900, 400),
)
for (tech, colour) in zip(VRE_TECHS, (:darkorange, :gold, :steelblue))
    plot!(fig, series[tech].day, series[tech].gw; label = "$(tech) pmax", color = colour)
end
plot!(fig, demand_daily.day, demand_daily.gw; label = "Demand POE10", color = :grey)
title!(fig, "2026 ISP Step Change, $(schedule_tag), $(reftrace_tag)")
fig

# The solar and wind lines show what is available, not what is generated.
# Demand is not reduced by rooftop PV or small non-scheduled PV, which are both in `RoofPV`.
# Demand excludes coordinated EV charging and AEMO's estimate of interconnector losses ([ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md#Which-output-contains-each-component)).
#
# ## Energy by region
#
# The same tables give the available solar and wind energy and the demand of each region in 2030, in TWh.

twh(v) = round(sum(v) * 0.5 / 1e6; digits = 1)
energy = unstack(
    combine(groupby(vre_pmax, [:area, :tech]), :value => twh => :twh),
    :tech,
    :twh;
    fill = 0.0,
)
energy = innerjoin(
    energy,
    combine(groupby(demand, :area), :value => twh => Symbol("Demand POE10"));
    on = :area,
)
select(sort(energy, :area), :area, VRE_TECHS..., Symbol("Demand POE10"))
