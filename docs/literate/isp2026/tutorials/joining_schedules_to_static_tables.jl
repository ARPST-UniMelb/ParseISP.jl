#src # NOTE: Purpose: Join half-hourly schedules to asset and bus tables before aggregating.
# # 2026 ISP: Joining schedules to static tables
#
# A schedule row holds only identifiers, a scenario, a date, and a value.
# The static tables give each identifier its name, technology, and location, so most analyses start by joining a schedule to its static table.
# The example uses `Generator.csv`, `Demand.csv`, and `Bus.csv` to calculate daily generation and demand totals.
#
# ## What this needs
#
# | File | Role |
# |---|---|
# | `Generator.csv` | Generator identity, technology `tech`, and bus `id_bus` |
# | `Demand.csv` | Demand node identity and bus `id_bus` |
# | `Bus.csv` | Subregion of each bus and its NEM area `id_area` |
# | `Generator_pmax_sched.csv` | Maximum available output of each generator (MW) |
# | `Demand_load_poe10_sched.csv` | Demand of each subregion at 10% probability of exceedance (MW) |
#
# By default the schedules come from `ODP/ref2017/schedule-2030`.

using DataFrames
using Dates
using ParseISP
using Plots

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
reftrace_tag = "ref2017"
schedule_tag = "schedule-2030"
schedule_dir = joinpath(dataset_root, "ODP", reftrace_tag, schedule_tag)

generators = ParseISP.read_table(dataset_root, "Generator")
buses = ParseISP.read_table(dataset_root, "Bus")
nothing #hide

# ## Static context for each generator
#
# `Bus.csv` maps each bus to a NEM area, and `ParseISP.AREA_ID_BY_NAME` names the area IDs.
# Joining through `id_bus` gives every generator its subregion and area.

area_names = Dict(id => String(name) for (name, id) in pairs(ParseISP.AREA_ID_BY_NAME))
buses.area = [area_names[id] for id in buses.id_area]
@assert allunique(buses.id_bus) && all(in(Set(buses.id_bus)), generators.id_bus) #hide
generators =
    innerjoin(generators, select(buses, :id_bus, :name => :subregion, :area); on = :id_bus)
nothing #hide

# Utility-scale solar, rooftop PV, and wind have their own `tech` values.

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

# Each subregion has at most one generator of each of these technologies.
#
# ## Join the schedules
#
# Each schedule holds one series per scenario, so it is filtered to Step Change (scenario 2) first.
# The inner join with the static table keeps only the solar and wind generators and adds their `tech` and `area`.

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

# Every solar and wind generator and every demand node has one row for each half-hour, 48 a day, so a sum over rows at one timestamp is the NEM total at that time.
# A step schedule, such as the `pmax` of a thermal generator, has rows only where its value changes and must be filled onto the time grid first, as [Reading schedules](reading-schedules.md#Filling-a-step-schedule-onto-a-time-grid) shows.

schedule_days = length(unique(Date.(demand.date))) #hide
@assert all(==(48 * schedule_days), combine(groupby(vre_pmax, :id_gen), nrow => :n).n) #hide
@assert all(==(48 * schedule_days), combine(groupby(demand, :id_dem), nrow => :n).n) #hide

# ## Daily totals
#
# The NEM total at each timestamp is averaged over each day and converted from MW to GW.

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

# The figure compares available output with demand, and is not a supply-demand balance.
# It leaves out dispatch, curtailment, storage, network limits, and the thermal and hydro fleet.
# `Demand_load_poe10_sched` excludes coordinated EV charging, as [Demand components](../../../editions/isp2026-demand-schedules.md#Demand-components) explains.
#
# ## Energy by area
#
# The `area` column from the joins groups both schedules by NEM area.
# A half-hourly MW value is MW × 0.5 h of energy, so the solar and wind columns give available energy and the demand column gives demand energy, in TWh.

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
#-

# ## What to remember
#
# - Schedules carry identifiers only, and `Generator.csv`, `Demand.csv`, and `Bus.csv` add names, technologies, and locations.
# - Filter one scenario before you sum, because each schedule holds every scenario.
# - Sum over rows at one timestamp only when every asset has a row at every timestamp.
# - `Generator_pmax_sched` is available output, not generation.
