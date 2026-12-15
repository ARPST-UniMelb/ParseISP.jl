#src # NOTE: Purpose: ParseISP splits AEMO's subregional demand into separate schedules. This page shows that, summed over Queensland, they add back up to AEMO's regional component traces, which AEMO's Demand Forecasting Methodology (p. 64) defines.
# # 2026 ISP: How the demand schedules add up
#
# Summing ParseISP's POE50 demand and rooftop PV schedules across the Queensland subregions gives regional series comparable with AEMO's Queensland traces.
# [Demand components](../../../editions/isp2026-demand-schedules.md#Demand-components) gives the equations, and [Choosing demand schedules](../../../editions/isp2026-demand-schedules.md#Choosing-demand-schedules) lists which combination each kind of model uses.
#
# | ParseISP schedule | AEMO regional comparison |
# | --- | --- |
# | `Demand_load_modelling_poe50_sched.csv` | `OPSO_MODELLING_PVLITE` |
# | `Demand_load_modelling` minus `Demand_load_poe50_sched.csv` | `EVVPP` |
# | `Demand_icl_poe50_sched.csv`, on SQ only | `ICL` |
# | `Demand_load` plus `Demand_icl` | `OPSO_PVLITE` |
# | `Demand_load_modelling` plus `Demand_icl` | `OPSO_PVLITE + EVVPP` |
# | `RTPV_<subregion>` rows of `Generator_pmax_sched.csv` | `PV_TOT` |
#
# The selection is Step Change, reference year 2017, and planning year 2035.
# The figure shows 4 June.
# The AEMO traces are the regional files `QLD_RefYear_2017_STEP_CHANGE_POE50_<COMPONENT>.csv` in `download_root/Traces`, read as CSV or as ParseISP's converted Parquet.
# AEMO's [Electricity Demand Forecasting Methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) defines the components.

using DataFrames
using Dates
using Plots
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

SCHEDULE_DIR = joinpath(dataset_root, "ODP", "ref2017", "schedule-2035")
COMPONENT_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
YEAR = 2035
QLD_SUBREGIONS = ["NQ", "CQ", "GG", "SQ"]
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]

DAY_START = DateTime(YEAR, 6, 4)
in_day(date) = DAY_START <= date < DAY_START + Day(1)
read_schedule(name) = ParseISP.read_table(SCHEDULE_DIR, name)

function aemo_trace(component)
    path = ParseISP.source_path(
        download_root,
        COMPONENT_SOURCE;
        region = "QLD",
        reference_year = 2017,
        scenario_code = "STEP_CHANGE",
        poe = 50,
        component,
    )
    table = ParseISP.read_csv_source(path, COMPONENT_SOURCE; validate_columns = true)
    long = stack(
        table[table.Year .== YEAR, :],
        HALF_HOURS,
        [:Year, :Month, :Day];
        variable_name = :half_hour,
        value_name = Symbol(component),
    )
    long.date =
        DateTime.(long.Year, long.Month, long.Day) .+
        Minute.(30 .* (parse.(Int, long.half_hour) .- 1))
    return select(long, :date, Symbol(component))
end

function queensland_sum(table, id_column, ids, name)
    rows = filter(row -> row[id_column] in ids && row.scenario == SCENARIO, table)
    return combine(groupby(rows, :date), :value => sum => name)
end
nothing #hide

# ## Read the ParseISP schedules
#
# The demand files share the keys `id_dem`, `scenario`, and `date`.
# `Demand_icl` has rows only for the five `Demand.icl` rows, so the other subregions take zero `ICL`.

modelling = read_schedule("Demand_load_modelling_poe50_sched")
load = read_schedule("Demand_load_poe50_sched")
schedules = innerjoin(
    select(modelling, :id_dem, :scenario, :date, :value => :modelling),
    select(load, :id_dem, :scenario, :date, :value => :load);
    on = [:id_dem, :scenario, :date],
)
@assert nrow(schedules) == nrow(modelling) == nrow(load) #hide
@assert all(schedules.modelling .>= schedules.load) #hide
@assert all(>=(0), schedules.load) #hide

demand = ParseISP.read_table(dataset_root, "Demand")
generator = ParseISP.read_table(dataset_root, "Generator")
qld_demand_ids = demand.id_dem[in("DEM_" .* QLD_SUBREGIONS).(demand.name)]
qld_rtpv_ids = generator.id_gen[in("RTPV_" .* QLD_SUBREGIONS).(generator.name)]

join_on_date(tables) = reduce((left, right) -> innerjoin(left, right; on = :date), tables)
parseisp_sums = join_on_date([
    queensland_sum(modelling, :id_dem, qld_demand_ids, :modelling),
    queensland_sum(load, :id_dem, qld_demand_ids, :load),
    queensland_sum(read_schedule("Demand_icl_poe50_sched"), :id_dem, qld_demand_ids, :icl),
    queensland_sum(read_schedule("Generator_pmax_sched"), :id_gen, qld_rtpv_ids, :rtpv),
])
nothing #hide

# ## Read the AEMO regional traces
#
# ParseISP builds `RTPV` from AEMO's PV area traces. AEMO publishes regional `PV_TOT` as a separate product, so the two series differ slightly.

aemo_components = ["OPSO_PVLITE", "OPSO_MODELLING_PVLITE", "EVVPP", "ICL", "PV_TOT"]
qld = sort!(join_on_date([parseisp_sums; aemo_trace.(aemo_components)]), :date)
@assert all(>=(0), qld.rtpv) #hide
@assert all(isapprox.(qld.modelling, qld.OPSO_MODELLING_PVLITE; rtol = eps(Float32))) #hide
@assert all(isapprox.(qld.modelling .- qld.load, qld.EVVPP; rtol = eps(Float32))) #hide
@assert all(isapprox.(qld.icl, qld.ICL; rtol = eps(Float32))) #hide
@assert all(isapprox.(qld.load .+ qld.icl, qld.OPSO_PVLITE; rtol = eps(Float32))) #hide
@assert nrow(qld) == 17_520 #hide
@assert all(isfinite, Matrix(select(qld, Not(:date)))) #hide
nothing #hide

# ## Plot one day
#
# Each ParseISP sum is a wide solid line, and the corresponding AEMO trace is a thin black dashed line.
# `Demand_load_modelling` minus `Demand_load` is `EVVPP`, coordinated EV charging that AEMO places in low-demand periods.
# Unlike a battery VPP, `EVVPP` only charges and never discharges.
# `ICL` is mostly positive but can be negative.

june4 = qld[in_day.(qld.date), :]
hours = Dates.value.(june4.date .- DAY_START) ./ 3_600_000
aemo_style = (color = :black, linestyle = :dash, linewidth = 1)
panel(; kwargs...) = plot(;
    ylabel = "MW",
    xticks = (0:3:24, ["$(lpad(hour, 2, '0')):00" for hour = 0:3:24]),
    legend = :outerbottom,
    legend_column = 2,
    legendfontsize = 7,
    titlefontsize = 10,
    kwargs...,
)

demand_panel = panel(title = "Queensland demand, Step Change, POE50, 4 June $(YEAR)")
plot!(
    demand_panel,
    hours,
    june4.modelling;
    label = "ParseISP sum Demand_load_modelling",
    color = :darkorange,
    linewidth = 4,
    alpha = 0.6,
)
plot!(
    demand_panel,
    hours,
    june4.OPSO_MODELLING_PVLITE;
    label = "AEMO OPSO_MODELLING_PVLITE",
    aemo_style...,
)
plot!(
    demand_panel,
    hours,
    june4.load .+ june4.icl;
    label = "ParseISP sum Demand_load + Demand_icl",
    color = :seagreen,
    linewidth = 4,
    alpha = 0.6,
)
plot!(demand_panel, hours, june4.OPSO_PVLITE; label = "AEMO OPSO_PVLITE", aemo_style...)

difference_panel = panel(title = "EVVPP and ICL")
plot!(
    difference_panel,
    hours,
    june4.modelling .- june4.load;
    label = "ParseISP sum Demand_load_modelling - Demand_load",
    color = :darkorange,
    linewidth = 4,
    alpha = 0.6,
)
plot!(difference_panel, hours, june4.EVVPP; label = "AEMO EVVPP", aemo_style...)
plot!(
    difference_panel,
    hours,
    june4.icl;
    label = "ParseISP Demand_icl on SQ",
    color = :seagreen,
    linewidth = 4,
    alpha = 0.6,
)
plot!(difference_panel, hours, june4.ICL; label = "AEMO ICL", aemo_style...)
hline!(difference_panel, [0]; color = :gray, linestyle = :dot, label = false)

pv_panel = panel(title = "Rooftop PV and PVNSG")
plot!(
    pv_panel,
    hours,
    june4.rtpv;
    label = "ParseISP sum RTPV in Generator_pmax_sched",
    color = :goldenrod,
    linewidth = 4,
    alpha = 0.6,
)
plot!(pv_panel, hours, june4.PV_TOT; label = "AEMO PV_TOT", aemo_style...)

plot(
    demand_panel,
    difference_panel,
    pv_panel;
    layout = (3, 1),
    size = (1100, 1250),
    link = :x,
    margin = 4Plots.mm,
)
