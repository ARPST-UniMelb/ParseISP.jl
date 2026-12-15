#src # NOTE: Purpose: Explain how passive battery and EV schedules affect South Australia's winter evening demand.
# # 2026 ISP: South Australian demand and the evening peak
#
# AEMO's June 2026 [South Australian demand traces](https://www.aemo.com.au/2026-06-ISP-Demand-Traces/ISP-Demand-Traces-SA-Step-Change-POE50) show why the winter evening peak weakens in later years. ParseISP uses their subregional counterpart to `OPSO_MODELLING_PVLITE` in `Demand_load_modelling_poe<poe>_sched.csv`.
#
# The selection is:
#
# - Region: SA, the whole NEM region, not the CSA, NSA, or SESA subregions.
# - Scenario: Step Change.
# - POE: 50.
# - Weather reference year: 2025.
#
# The weather reference year is the historical weather pattern AEMO applies to every forecast year; it is not a calendar year.
# Each file has one row per day from 1 July 2025 to 30 June 2056, with 48 half-hourly MW values.
# The comparison uses five files from the regional archive: `OPSO_MODELLING_PVLITE`, `PV_TOT`, `EVVPP`, `ESS`, and `RES_VTOH`. Their names follow `SA_RefYear_2025_STEP_CHANGE_POE50_<COMPONENT>.csv`.
# ParseISP's own 2026 demand schedules use the subregional archives, which only supply `OPSO_MODELLING`, `OPSO_MODELLING_PVLITE`, and `PV_TOT`, together with the regional `EVVPP` and `ICL` files.
# AEMO publishes `ESS`, `EVVPP`, and `RES_VTOH` only in the five regional archives (NSW, QLD, SA, VIC, and TAS), so no source file gives them for the 15 subregions, such as SESA.
# Column `01` is the half-hour starting 00:00 and column `48` starts 23:30, matching ParseISP's demand schedules.

using DataFrames
using Dates
using Plots
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

COMPONENT_SOURCE = ParseISP.source_spec(:regional_demand_component_trace, 2026)
HALF_HOURS = [lpad(string(index), 2, '0') for index = 1:48]
HOURS = collect(0.0:0.5:23.5)
YEARS = [2025, 2035, 2049]
SEASONS = [("Summer (DJF)", (12, 1, 2)), ("Winter (JJA)", (6, 7, 8))]

function read_component(component)
    path = ParseISP.source_path(
        download_root,
        COMPONENT_SOURCE;
        region = "SA",
        reference_year = 2025,
        scenario_code = "STEP_CHANGE",
        poe = 50,
        component,
    )
    table = ParseISP.read_csv_source(path, COMPONENT_SOURCE; validate_columns = true)
    return Date.(table.Year, table.Month, table.Day), Matrix{Float64}(table[:, HALF_HOURS])
end

dates, modelling_demand = read_component("OPSO_MODELLING_PVLITE")
values = Dict("OPSO_MODELLING_PVLITE" => modelling_demand)
for component in ("PV_TOT", "EVVPP", "ESS", "RES_VTOH")
    component_dates, matrix = read_component(component)
    @assert component_dates == dates "Component dates differ: $(component)" #hide
    values[component] = matrix
end
nothing #hide

# ## What the modelling demand contains
#
# [AEMO's demand forecasting methodology, p. 64](../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=64) defines `OPSO_MODELLING = OPSO - ICL + EVVPP` and `OPSO_MODELLING_PVLITE = OPSO_MODELLING + PV_TOT`.

# `OPSO` is operational sent-out demand, not underlying consumption.
# It already contains the net flow of passive customer batteries (`ESS`, charging minus discharging) and vehicle-to-home operation (`RES_VTOH`).
# Both charge around midday and discharge in the evening, so they move demand from the evening into the solar hours.
# `EVVPP` is coordinated EV charging and is never negative; it adds load mainly around midday and is close to zero in the evening.
# Adding `PV_TOT` back restores rooftop and other small PV output, which raises the midday hours only.

signs = DataFrame(
    component = ["EVVPP", "ESS", "RES_VTOH"],
    minimum_mw = [minimum(values[c]) for c in ("EVVPP", "ESS", "RES_VTOH")],
    maximum_mw = [maximum(values[c]) for c in ("EVVPP", "ESS", "RES_VTOH")],
)
@assert minimum(values["EVVPP"]) >= 0 "EVVPP has negative values; revisit the coordinated-charging description." #hide
signs

# ## Mean daily profiles
#
# The dashed line removes `ESS`, `RES_VTOH`, and `EVVPP` from `OPSO_MODELLING_PVLITE`.
# This is arithmetic on the published components for the same dates; it does not rerun AEMO's forecast.

profile(component, selected) = vec(mean(values[component][selected, :]; dims = 1))

panels = []
for (season, months) in SEASONS, year in YEARS
    selected = findall(date -> Dates.year(date) == year && month(date) in months, dates)
    raw = profile("OPSO_MODELLING_PVLITE", selected)
    shifted =
        raw .- profile("ESS", selected) .- profile("RES_VTOH", selected) .-
        profile("EVVPP", selected)
    panel = plot(
        HOURS,
        raw;
        label = "OPSO_MODELLING_PVLITE",
        color = :darkorange,
        linewidth = 2,
        title = "$(year), $(season)",
        xlabel = "Hour starting",
        ylabel = "Mean MW",
        xticks = 0:3:21,
        legend = isempty(panels) ? :topleft : false,
        legendfontsize = 7,
        titlefontsize = 10,
    )
    plot!(
        panel,
        HOURS,
        shifted;
        label = "minus ESS, RES_VTOH, EVVPP",
        color = :black,
        linestyle = :dash,
        linewidth = 1.5,
    )
    push!(panels, panel)
end
plot(panels...; layout = (2, 3), size = (1350, 760), margin = 4Plots.mm)

# ## Winter noon and evening
#
# The table gives winter means at 12:00 and 18:00.
# In 2035 and 2049 the evening is below noon in `OPSO_MODELLING_PVLITE`, and the evening peak returns once the three components are removed.

winter = DataFrame(
    year = Int[],
    component = String[],
    noon_mw = Float64[],
    evening_mw = Float64[],
)
for year in YEARS
    selected = findall(date -> Dates.year(date) == year && month(date) in (6, 7, 8), dates)
    for component in ("OPSO_MODELLING_PVLITE", "PV_TOT", "ESS", "RES_VTOH", "EVVPP")
        series = profile(component, selected)
        push!(winter, (year, component, series[25], series[37]))
    end
end
winter

# The weak evening peak is part of AEMO's demand definition, not a ParseISP transformation.
# A model that represents customer batteries or vehicle-to-home separately must not also use `OPSO_MODELLING_PVLITE` unchanged, because that counts their evening discharge twice.
# [Demand components](../../../editions/isp2026-demand-schedules.md#Demand-components) lists every component and how ParseISP uses it.

#src # NOTE: Investigation findings for SA, Step Change, POE50, reference year 2025. ESS and RES_VTOH are inside OPSO, so "OPSO_MODELLING_PVLITE = demand + ICL + EVVPP" understates what the trace removes from the evening.
#src # NOTE: Winter 2049 at 18:00: ESS is about -200 MW and RES_VTOH about -65 MW, while EVVPP is about 0 MW. At 12:00 EVVPP adds about 840 MW, ESS about 300 MW and RES_VTOH about 210 MW on top of about 3,000 MW of PV_TOT.
#src # TODO: Confirm the RES_VTOH sign convention. AEMO describes vehicle-to-home in Step Change as embedded discharge only, but the file has positive midday values that look like charging.
#src # TODO: Removing ESS, RES_VTOH and EVVPP restores an evening peak but leaves it only a few hundred MW above the afternoon trough. Check whether AEMO's OPSO shape also embeds tariff-driven hot-water and EV charging shifts that have no separate component file.
#src # TODO: Repeat for another region with all 13 components (NSW) to see whether the evening suppression is SA-specific.
