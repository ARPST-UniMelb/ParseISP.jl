#src # NOTE: Purpose: Show how AEMO's PLEXOS model limits and moves hydro water, which model storage and generators each inflow trace feeds (the pairing ParseISP's hydro constants copy), and how ParseISP turns cascades into separate generators.
# # 2026 ISP: Hydro storage, energy limits, and cascades
#
# Murray 2, Upper Tumut 2, and Tumut 3 generate with water that has already passed a station above them.
# AEMO's inflow traces for Upper Tumut 2 and Tumut 3 do not include this water, and Murray 2 has no trace at all.
# AEMO's PLEXOS model passes the water from one storage to the next.
# ParseISP has no links between stations, so by default it adds the inflow of the upper storages to the stations below.
#
# This page shows how AEMO limits the water and energy of each station, which generators use each trace, and how much energy ParseISP adds for the cascades.
# The tables use the Step Change PLEXOS model, the `Traces/hydro` folder, and the `Hydro Scheme Inflows` worksheet of the inputs workbook.
# Averages cover FY2026–27 to FY2050–51 of AEMO's `RefYear5000` traces.
#
# [Hydro parameters and constants](hydro-parameters-and-constants.md) lists the trace assignments and conversion coefficients that ParseISP uses.

using DataFrames
using Dates
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

SCENARIO = ParseISP.ISP26_ESS_STATIC_BASELINE_SCENARIO
MODEL = ParseISP._isp_model_path(download_root, ISP26(), SCENARIO)
TRACES = joinpath(download_root, "Traces", "hydro")
WORKBOOK = joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
FIRST_FY, LAST_FY = 2026, 2050

fy_label(start) = "$(start)-$(lpad(mod(start + 1, 100), 2, '0'))"
fy_hours(start) = 24 * Dates.value(Date(start + 1, 7, 1) - Date(start, 7, 1))
r(x, digits = 1) = round(x; digits)
nothing #hide

classes = Dict{String,String}()
collections = Dict{String,String}()
properties = Dict{String,String}()
objects = Tuple{Int,String,String}[]
memberships = Dict{String,Tuple{String,Int,Int}}()
data = Tuple{Int,String,String,Float64}[]
tagged = Dict{Int,Vector{Int}}()
dated = Set{Int}()
texts = Dict{Int,String}()
ParseISP._isp_each_plexos_record(
    MODEL,
    Set([
        "t_class",
        "t_object",
        "t_collection",
        "t_membership",
        "t_property",
        "t_data",
        "t_tag",
        "t_text",
        "t_date_from",
        "t_date_to",
    ]),
) do table, f
    if table == "t_class"
        classes[f["class_id"]] = f["name"]
    elseif table == "t_object"
        push!(objects, (parse(Int, f["object_id"]), f["class_id"], get(f, "name", "")))
    elseif table == "t_collection"
        collections[f["collection_id"]] = get(f, "name", "")
    elseif table == "t_membership"
        memberships[f["membership_id"]] = (
            f["collection_id"],
            parse(Int, f["parent_object_id"]),
            parse(Int, f["child_object_id"]),
        )
    elseif table == "t_property"
        properties[f["property_id"]] = get(f, "name", "")
    elseif table == "t_data"
        value = tryparse(Float64, get(f, "value", ""))
        value === nothing || push!(
            data,
            (parse(Int, f["data_id"]), f["membership_id"], f["property_id"], value),
        )
    elseif table == "t_tag"
        push!(get!(tagged, parse(Int, f["data_id"]), Int[]), parse(Int, f["object_id"]))
    elseif table == "t_text"
        texts[parse(Int, f["data_id"])] = get(f, "value", "")
    else
        push!(dated, parse(Int, f["data_id"]))
    end
end

class_of = Dict(id => classes[class] for (id, class, _) in objects)
name_of = Dict(id => name for (id, _, name) in objects)
VALUE_PROPERTIES = (
    "Max Volume",
    "Min Volume",
    "Max Spill",
    "Efficiency Incr",
    "Max Capacity",
    "Max Flow",
    "Pump Load",
)
value_of = Dict{Tuple{String,String},Float64}()
datafile_name = Dict{Int,String}()
for (data_id, membership, property, value) in data
    _, parent, child = memberships[membership]
    class_of[parent] == "System" || continue
    if class_of[child] == "Data File" && haskey(texts, data_id)
        datafile_name[child] = basename(replace(texts[data_id], "\\" => "/"))
    end
end
inflow_file = Dict{String,String}()
for (data_id, membership, property, value) in data
    _, parent, child = memberships[membership]
    class_of[parent] == "System" || continue
    name = properties[property]
    if class_of[child] == "Storage" && name == "Natural Inflow"
        for object in get(tagged, data_id, Int[])
            class_of[object] == "Data File" &&
                (inflow_file[name_of[child]] = datafile_name[object])
        end
    elseif name in VALUE_PROPERTIES && !(data_id in dated) && !haskey(tagged, data_id)
        value_of[(name_of[child], name)] = value
    end
end

head = Dict{String,String}()
tail = Dict{String,String}()
node = Dict{String,String}()
station = Dict{String,String}()
waterway_from = Dict{String,String}()
waterway_to = Dict{String,String}()
for (collection, parent, child) in values(memberships)
    kind, p, c = collections[collection], name_of[parent], name_of[child]
    if kind == "Head Storage"
        head[p] = c
    elseif kind == "Tail Storage"
        tail[p] = c
    elseif kind == "Storage From"
        waterway_from[p] = c
    elseif kind == "Storage To"
        waterway_to[p] = c
    elseif class_of[parent] == "Generator" && class_of[child] == "Node"
        node[p] = c
    elseif class_of[parent] == "Generator" && class_of[child] == "Power Station"
        station[p] = c
    end
end
nothing #hide

UNBUILT = ParseISP.HYDRO2026_UNBUILT_HEAD_GENERATORS
foreach(generator -> delete!(head, generator), UNBUILT)
nothing #hide

generators_of = Dict{String,Vector{String}}()
for (generator, storage) in head
    push!(get!(generators_of, storage, String[]), generator)
end
foreach(sort!, values(generators_of))
PUMPED_UNITS = Set(reduce(vcat, collect(values(ParseISP._ISP_PHES_PLEXOS_PUMP_UNITS))))
ESS_STORAGES = Set(keys(ParseISP.HYDRO2026_ESS_TRACE_GENERATORS))
pumped(storage) =
    storage in ESS_STORAGES || any(in(PUMPED_UNITS), get(generators_of, storage, String[]))
conventional = sort([s for s in keys(generators_of) if !pumped(s)])
storage_mw(s) = sum(value_of[(g, "Max Capacity")] for g in generators_of[s])
storage_efficiency(s) = value_of[(first(generators_of[s]), "Efficiency Incr")]
region(s) = node[first(generators_of[s])] == "TAS" ? "Tasmania" : "Mainland"
stations(s) = join(unique(station[g] for g in generators_of[s]), ", ")
nothing #hide

trace_name = Dict(
    s => only(match(r"^[A-Za-z]+NaturalInflow_(.+)_RefYear\d+_Flat\.csv$", file).captures) for (s, file) in inflow_file
)
model_name = Dict(name => s for (s, name) in trace_name)
to_model(name) = get(model_name, name, name)
nothing #hide

# ## How AEMO represents hydro
#
# The [2025 IASR (§3.4.5, pp. 126–127)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=126) sorts NEM hydro into five categories:
# power-only, primary hydroelectric, secondary hydroelectric (irrigation), run-of-river, and pumped hydro.
# [Appendix A2 (pp. 216–222)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=216) describes how each scheme is modelled.
# AEMO models each hydro generator with one of two methods, "Storage management" or "Energy constraints" ([2025 ISP Methodology, p. 32](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=32)).
# In its PLEXOS model, a station is therefore limited in one of two ways:
#
# - by a **head storage**, a `Storage` object with a `Max Volume` that receives water from an inflow trace or from other storages and feeds the station's generators, or
# - by an **annual energy limit**, the generator's `Max Energy Year` from `MaxEnergyYear_RefYear5000_Flat.csv`, with no storage object.

# ## Which storage each inflow trace feeds
#
# Each natural inflow trace has the name of the storage that receives it.
# Some names differ from the PLEXOS model, for example `Tasmania` for `Hydro TAS`, so the table gives both.
# The file names say natural inflow, but the [Hydro Scheme Inflows](sources/inputs_and_assumptions/hydro-scheme-inflows.md) worksheet describes most of the traces in another way:
#
# - **Blowering, Dartmouth, Eildon, and Hume Dam:** releases from the dams, mainly for irrigation (`B4` and `B5`). AEMO says that "the scheduled releases must occur irrespective of discharge via generators, or outlet releases" ([2025 IASR, p. 222](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=222)), so a study that stores this water for months gives these stations more flexibility than they have.
# - **Kareeya (`Koombaloomba Dam`) and Barron Gorge (`Kuranda Weir`):** historical outflows (`B82`).
# - **The Snowy storages:** net inflows, which include "inferred historic transfers from major upstream reservoirs" (`B144`).
#
# `efficiency_MW_per_m3s` is the `Efficiency Incr` of the generators that use the water of the storage: the MW that they generate from 1 m³/s.
# `parseisp_rows` gives the ParseISP table that receives the inflow. `Cascade only` marks Murray 2 Pondage, which has no trace: its rows in `Generator` receive only the water from the storage above.
#
# ParseISP uses the generators and efficiencies of the PLEXOS model ([Hydro trace assignments](hydro-parameters-and-constants.md#Hydro-trace-assignments)), with two differences:
#
# - The six generators of `Talbingo` form the Lower Tumut station in the model. ParseISP builds them as one `Tumut 3` row in `ESS`.
# - `Hydro Tas NS flexibility` also uses water from `Hydro TAS` in the model. The inputs workbook does not list this generator, so ParseISP has no row for it, and the tables on this page leave it out.

trace_groups = [
    (
        "Generator",
        ParseISP.HYDRO2026_TRACE_GENERATORS,
        ParseISP.HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S,
    ),
    (
        "Cascade only",
        ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS,
        ParseISP.HYDRO2026_CASCADE_ONLY_EFFICIENCY_MW_PER_M3S,
    ),
    (
        "ESS",
        ParseISP.HYDRO2026_ESS_TRACE_GENERATORS,
        ParseISP.HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S,
    ),
]
pairing = DataFrame(
    trace = String[],
    model_storage = String[],
    parseisp_rows = String[],
    model_generators = String[],
    stations = String[],
    efficiency_MW_per_m3s = Float64[],
)
for (role, members, coefficient) in trace_groups, (trace, units) in members
    model = to_model(trace)
    efficiency =
        only(unique(value_of[(g, "Efficiency Incr")] for g in generators_of[model]))
    @assert trace == "Talbingo" || Set(generators_of[model]) == Set(units) #hide
    @assert efficiency == coefficient[trace] #hide
    push!(
        pairing,
        (trace, model, role, join(generators_of[model], ", "), stations(model), efficiency),
    )
end
sort!(pairing, [:parseisp_rows, :trace])
@assert only(filter(:trace => ==("Talbingo"), pairing)).stations == "Lower Tumut" #hide
@assert ParseISP.HYDRO2026_ESS_TRACE_GENERATORS["Talbingo"] == ["Tumut 3"] #hide
pairing

# ## Energy held by each head storage
#
# A storage's `Max Volume` and `Min Volume` are in 1000 m³ (ML).
# Its energy is the usable volume converted at the head generators' `Efficiency Incr` (MW per m³/s):
#
# ```math
# E\,[\mathrm{MWh}] = (\mathrm{Max\ Volume} - \mathrm{Min\ Volume}) \times 1000 \times \mathrm{Efficiency\ Incr} / 3600
# ```
#
# The energy counts only the generators of the storage itself, although water that also passes a station below generates there again ([How PLEXOS connects the stations](#How-PLEXOS-connects-the-stations)).
# By default, `Generator.emax` of Murray 2 and Upper Tumut 2 also includes the volume of the storages above them ([How `Generator.emax` is filled](#How-Generator.emax-is-filled)).
# `MW` is the sum of the generators' `Max Capacity` in the PLEXOS model, which can differ from `Generator.pmax`, and `hours` is the energy divided by `MW`.
# The table leaves out the storages of Shoalhaven, Kidston, Wivenhoe, Snowy 2.0, and Tumut 3, which are pumped hydro and `ESS` rows in ParseISP.

@assert all(value_of[(s, "Min Volume")] == 0 for s in conventional) #hide
aliases = reduce(vcat, [generators_of[s] for s in conventional])
storage_energy =
    ParseISP._isp_read_model_hydro_storage_energy(MODEL, aliases; unbuilt = UNBUILT)
head_storages = sort(
    DataFrame([
        (
            storage = s,
            stations = stations(s),
            region = region(s),
            MW = r(storage_mw(s)),
            max_volume_ML = value_of[(s, "Max Volume")],
            min_volume_ML = value_of[(s, "Min Volume")],
            efficiency_MW_per_m3s = storage_efficiency(s),
            energy_GWh = r(storage_energy[s].energy_mwh / 1000, 2),
            hours = r(storage_energy[s].energy_mwh / storage_mw(s)),
        ) for s in conventional
    ]),
    [:region, order(:energy_GWh; rev = true)],
)
head_storages

# The sizes range from large reservoirs, such as Dartmouth and Eildon with about 8,500 and 5,500 hours of full output, to pondages and weirs with less than a day, such as Murray 2 Pondage, Tumut 2, and Kuranda Weir.
# `Hydro TAS` combines all the reservoirs of the Tasmanian scheme, and holds about 2,700 hours of its units' full output.
# AEMO describes Kareeya and Barron Gorge as run-of-river stations "modelled with no effective water management capacity" ([2025 IASR, p. 220](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=220)).
# The published PLEXOS model nevertheless gives Kareeya the volume of Koombooloomba Dam, about 2,000 hours of its output.
# ParseISP uses this volume for `Generator.emax`, so a study can move Kareeya's energy over months.

# ## Stations limited by an annual energy limit
#
# Only the twelve units of the Kiewa scheme have no head storage.
# Their only energy limit in the PLEXOS model is a `Max Energy Year` for each unit, so the model can use this energy at any time within the financial year.
# AEMO's file labels a financial year by the year in which it ends, so `2027` is FY2026–27.

annual = ParseISP._isp2026_hydro_annual_limits(download_root, [SCENARIO]).annual
no_storage = sort(unique(filter(a -> !haskey(head, a), annual.constraint)))
annual_rows = DataFrame([
    begin
        rows = annual[annual.constraint .== alias, :]
        window = rows[FIRST_FY .<= rows.financial_year_start .<= LAST_FY, :]
        largest = argmax(rows.annual_energy_gwh)
        mw = value_of[(alias, "Max Capacity")]
        (
            station = station[alias],
            unit = alias,
            MW = mw,
            mean_GWh = r(mean(window.annual_energy_gwh)),
            min_GWh = r(minimum(rows.annual_energy_gwh), 3),
            max_GWh = r(rows.annual_energy_gwh[largest], 3),
            max_in_FY = fy_label(rows.financial_year_start[largest]),
            capacity_factor_at_max_pct = r(
                100 * rows.annual_energy_gwh[largest] / (mw * 8.76),
            ),
        )
    end for alias in no_storage
])
annual_rows

# The [2025 IASR, Appendix A2.4 (p. 222)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=222) gives the reason for the Kiewa scheme (West Kiewa, Bogong, and McKay Creek):
#
# > This hydroelectric scheme is modelled using maximum energy constraints (yearly) on each individual generator object; these are West Kiewa and Bogong-Mackay.
#
# Its footnote 244 adds:
#
# > These generators are fed from a very large storage (Rocky Valley Dam), which effectively means they have an annual energy supply from rain and snow that they can use flexibly throughout the year. Annual capacity factor constraints are therefore most appropriate to constrain the generation from these units.
#
# For these units, ParseISP writes the annual limit as a constant MW inflow for each financial year in `Generator_inflow_sched`.
# The inflow is an energy budget for the financial year, and not a limit on the power in each hour ([Hydro inflow schedules](../../../editions/output-data-model.md#Hydro-inflow-schedules)).
# A model that receives the energy hour by hour cannot use it earlier in the year, as AEMO's model can.

# ## Annual energy limits of stations with a head storage
#
# The `MaxEnergyYear` file also has annual limits for some of the stations with a head storage.
# AEMO's PLEXOS model does not apply these limits, and ParseISP also uses only the inflow trace of these stations ([Annual energy limits](hydro-parameters-and-constants.md#Annual-energy-limits)).
# The table compares each station's largest annual limit, summed over its units, with its storage energy.

seasonal = Set(ParseISP.HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES)
with_storage = filter(a -> haskey(head, a), unique(annual.constraint))
limit_rows = DataFrame([
    begin
        units = filter(a -> head[a] == s, with_storage)
        rows = annual[in(units).(annual.constraint), :]
        totals = combine(
            groupby(rows, :financial_year_start),
            :annual_energy_gwh => sum => :gwh,
        )
        window = totals[FIRST_FY .<= totals.financial_year_start .<= LAST_FY, :]
        largest = argmax(totals.gwh)
        (
            storage = s,
            stations = stations(s),
            MW = r(storage_mw(s)),
            mean_GWh = r(mean(window.gwh)),
            max_GWh = r(totals.gwh[largest]),
            max_in_FY = fy_label(totals.financial_year_start[largest]),
            capacity_factor_at_max_pct = r(
                100 * totals.gwh[largest] / (storage_mw(s) * 8.76),
            ),
            storage_GWh = r(storage_energy[s].energy_mwh / 1000, 2),
            max_over_storage = r(
                1000 * totals.gwh[largest] / storage_energy[s].energy_mwh,
                2,
            ),
        )
    end for s in conventional if any(a -> head[a] == s, with_storage)
])
sort(limit_rows, :max_over_storage)

# The reservoirs of Eildon and Dartmouth hold several times their largest annual limit.
# The `Hydro TAS` row adds the limits of only 15 units, but its `MW` and `storage_GWh` are for all 45, so its capacity factor and ratio do not describe the scheme.
# The scheme's storage holds roughly two thirds of its mean inflow of about 9,000 GWh a year ([The Tasmania trace is the scheme inflow](#The-Tasmania-trace-is-the-scheme-inflow)).
# The pondages of Guthega and Barron Gorge hold less than a day of full output, so their annual limit does not show the size of the storage.

# ## Inflow above turbine capacity
#
# A station's turbines pass at most `MW / Efficiency Incr` m³/s.
# The table compares that flow with the storage's inflow trace.
# In the PLEXOS model, a storage keeps the excess up to its `Max Volume`, and the rest spills or leaves through a waterway ([How PLEXOS connects the stations](#How-PLEXOS-connects-the-stations)).
# `max_spill_m3s` is the `Max Spill` of the storage, and is empty where the model does not set one.

function trace_values(file)
    table = ParseISP._read_source_trace(joinpath(TRACES, file))
    fy = [m >= 7 ? y : y - 1 for (y, m) in zip(table.Year, table.Month)]
    return fy, Matrix{Float64}(table[:, 4:end])
end
trace = Dict(s => trace_values(file) for (s, file) in inflow_file)
window_mean(s) =
    haskey(trace, s) ? mean(trace[s][2][FIRST_FY .<= trace[s][1] .<= LAST_FY, :]) : 0.0
fy_mean(s, fy) = haskey(trace, s) ? mean(trace[s][2][trace[s][1] .== fy, :]) : 0.0

turbine_rows = DataFrame([
    begin
        turbine = storage_mw(s) / storage_efficiency(s)
        values = trace[s][2][FIRST_FY .<= trace[s][1] .<= LAST_FY, :]
        (
            storage = s,
            stations = stations(s),
            turbine_flow_m3s = r(turbine),
            mean_inflow_m3s = r(mean(values)),
            max_inflow_m3s = r(maximum(values)),
            share_above_turbine_pct = r(100 * count(>(turbine), values) / length(values)),
            max_spill_m3s = haskey(value_of, (s, "Max Spill")) ?
                            string(value_of[(s, "Max Spill")]) : "",
        )
    end for s in conventional if haskey(trace, s)
])
sort(turbine_rows, :share_above_turbine_pct; rev = true)

# The [2025 IASR, Appendix A2.3 (p. 220)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=220) describes Kareeya and Barron Gorge as fed through "very small head ‘pondages’", where water is "rapidly discharged via generation or else spilled".
# In the PLEXOS model, Koombooloomba Dam (184,500 ML) can store much of the excess, but not all of it, while Kuranda Weir (1,387 ML) can store almost none.

# `Generator_inflow_sched` contains the whole inflow, including the part above the turbine flow, so a model needs to allow spill.
# At Barron Gorge, the largest inflow is about 210 times the turbine flow, and in every financial year some of the water comes faster than the station can use or store it.
# Without spill, a model of a full year therefore has no solution there.
# AEMO says that many of the very high flows there "would be the result of extreme tropical weather and could not be converted into energy (naturally spilling)" ([Hydro Scheme Inflows](sources/inputs_and_assumptions/hydro-scheme-inflows.md), `B121`).
#
# ## How PLEXOS connects the stations
#
# In AEMO's PLEXOS model, water moves between storages in three ways:
#
# - **Turbines:** the water of a generator flows from its head storage to its `Tail Storage`.
# - **Waterways:** a `Waterway`, such as a river outlet or a spillway, moves water from its `Storage From` to its `Storage To`, up to its `Max Flow`.
# - **Pumps:** a pump moves water from the `Tail Storage` of a generator back to its head storage.
#
# Water leaves the model where a generator has no `Tail Storage`, where a waterway has no `Storage To`, and where a storage spills.

@assert all(in(keys(head)), keys(tail)) #hide
flow_limit(waterway) =
    haskey(value_of, (waterway, "Max Flow")) ?
    "up to $(value_of[(waterway, "Max Flow")]) m³/s" : "no limit"
links = DataFrame(from = String[], to = String[], via = String[])
for (generator, storage) in tail
    push!(links, (head[generator], storage, "tailrace of $(station[generator])"))
end
for (waterway, from) in waterway_from
    haskey(waterway_to, waterway) && push!(
        links,
        (from, waterway_to[waterway], "waterway $(waterway) ($(flow_limit(waterway)))"),
    )
end
links = combine(
    groupby(links, [:from, :to]),
    :via => (v -> join(sort(unique(v)), "; ")) => :via,
)
links.from_natural_inflow = [haskey(inflow_file, s) ? "yes" : "no" for s in links.from]
links.to_natural_inflow = [haskey(inflow_file, s) ? "yes" : "no" for s in links.to]
nothing #hide

# This table lists the links between two storages, and whether AEMO publishes a natural inflow trace for each of them:

sort(links, [:to, :from])

# The next table lists where water leaves the model, for the storages that have generators or a link in the table above.
# The `spill` rows give the `Max Spill` of a storage.

relevant = union(keys(generators_of), links.from, links.to)
leaving = DataFrame(storage = String[], route = String[], limit = String[])
for (waterway, from) in waterway_from
    from in relevant &&
        !haskey(waterway_to, waterway) &&
        push!(leaving, (from, "waterway $(waterway)", flow_limit(waterway)))
end
for s in relevant
    haskey(value_of, (s, "Max Spill")) &&
        push!(leaving, (s, "spill", "up to $(value_of[(s, "Max Spill")]) m³/s"))
end
for (generator, storage) in head
    haskey(tail, generator) ||
        push!(leaving, (storage, "tailrace of $(station[generator])", "turbine flow"))
end
sort(unique(leaving), [:storage, :route])

# These stations have a `Pump Load`, so they can pump water back up:

pump_units =
    [g for g in keys(head) if get(value_of, (g, "Pump Load"), 0.0) > 0 && haskey(tail, g)]
pumps = combine(
    groupby(
        DataFrame(
            station = [station[g] for g in pump_units],
            pumps_from = [tail[g] for g in pump_units],
            pumps_into = [head[g] for g in pump_units],
            pump_load_MW = [value_of[(g, "Pump Load")] for g in pump_units],
        ),
        [:station, :pumps_from, :pumps_into],
    ),
    nrow => :units,
    :pump_load_MW => sum => :pump_load_MW,
)
sort(pumps, :station)

# The traces of Tumut 2 and Talbingo do not include the water that the storages above release to them.
# In the PLEXOS model, these two storages receive this water in addition to their own trace, and Murray 2 Pondage, which has no trace, receives only the water from Murray 1.
# The [2025 IASR (A2.1.2–A2.1.3, pp. 217–219)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=217) describes both cascades: Murray 2 "can only receive water from Murray 1 via the Murray 1 generator tailrace", and "Tumut 1 releases (or spills) flow downstream into the Tumut 2 pondage".
#
# Every way out of Tumut and Tumut 2 ends in the storage below, so all water of the Tumut chain reaches Talbingo.
# Geehi can release water into the Geehi River past Murray 2, through its River Outlet and Spillway.
# Tantangara's water reaches Talbingo either through Snowy 2.0, which has units only from December 2028, or through the `Indirect - Tantangara to Tumut` waterway, which has no limit, and then Tumut and Tumut 2.
# Tantangara's water can also leave the model, through the Tantangara River Outlet and Spillway.
# The model chooses between these routes.
# AEMO expects the route through Snowy 2.0 once it is commissioned: "it is unlikely inflows into Tantangara will be transferred to Tumut 1 as occurred historically", and "The inflow traces into Tumut 1 reflect this" ([2025 IASR, p. 218](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=218)).
#
# The IASR draws the modelled cascades in Appendix A2.
# Figure 83 shows Murray 1 releasing into the Murray 2 Pondage, which receives no other inflow:
#
# [![IASR Figure 83: mixed natural and transfer inflows enter the Murray 1 Pondage (Geehi Dam), which feeds Murray 1 units 01 to 10. Murray 1's release flows into the Murray 2 Pondage (Murray 2 Dam), which feeds Murray 2 units 11 to 14.](../../../assets/isp2026-hydro/iasr2025-fig83-murray.png)](../../../assets/isp2026-hydro/iasr2025-fig83-murray.png)
#
# *Figure 83, "Model Representation of Murray 1 & 2 (part of Snowy-Murray Scheme)", [2025 IASR, p. 218](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=218). © AEMO.*
#
# Figure 84 shows the Tumut chain into Talbingo, and Snowy 2.0 between Tantangara and Talbingo.
# It labels the Tantangara to Tumut link "Pre Snowy 2.0: Indirect Inflow Transfers" and "Post Snowy 2.0: Strategic Inflow Transfers":
#
# [![IASR Figure 84: natural inflows enter the Snowy 2.0 head pondage (Tantangara Dam), linked by a dashed transfer to the Tumut 1 Pondage (Tumut Dam), which also takes mixed inflows. Tumut 1 units 1 to 4 release into the Tumut 2 Pondage, which takes minor additional natural inflow. Tumut 2 units 5 to 8 release into Talbingo Dam, which takes further natural inflow. Snowy 2.0 generates and pumps between Tantangara and Talbingo. Tumut 3 units 4 to 6 generate and units 1 to 3 also pump between Talbingo and Jounama Dam, which releases under constraints out of the system.](../../../assets/isp2026-hydro/iasr2025-fig84-tumut.png)](../../../assets/isp2026-hydro/iasr2025-fig84-tumut.png)
#
# *Figure 84, "Model Representation of Tumut 1, 2, 3, and Snowy 2.0 (part of the Snowy-Tumut Scheme)", [2025 IASR, p. 219](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=219). © AEMO.*
#
# Figure 85 shows the Tasmanian topology: Tungatinah and Tarraleah release into Lower Derwent, Mersey Forth Upper into Mersey Forth Lower, and Poatina (Great Lake) into Trevallyn. In the figure, Gordon, John Butters, and Anthony Pieman have no storage below them:
#
# [![IASR Figure 85: Hydro Tasmania scheme topology. Tungatinah (units 1 to 5) and Tarraleah (units 1 to 6) each take natural inflow and release into Lower Derwent, which feeds Liapootah, Wayatinah, Catagunya, Repulse and Meadowbank. Mersey Forth Upper feeds Fisher and Lemonthyme, which release into Mersey Forth Lower, feeding Cethana, Devils Gate and Wilmot. Great Lake feeds Poatina units 1 to 6, which release into Trevallyn, feeding Trevallyn units 1 to 4. Gordon, John Butters and Anthony Pieman (Tribute, Mackintosh, Bastyan, Reece) each take natural inflow with no downstream storage.](../../../assets/isp2026-hydro/iasr2025-fig85-tasmania.png)](../../../assets/isp2026-hydro/iasr2025-fig85-tasmania.png)
#
# *Figure 85, "Hydro Tasmania scheme topology", [2025 IASR, p. 220](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=220). © AEMO.*
#
# AEMO's published PLEXOS model has only one storage for the whole scheme, `Hydro TAS`, with one trace, `MonthlyNaturalInflow_Tasmania`.
# All conventional hydro units in Tasmania use its water at 3.6 MW per m³/s, so the model has no Tasmanian cascade.
# AEMO says that "The capacity outlook model may aggregate long-term storages together to reduce simulation time" ([2025 IASR, p. 219, footnote 243](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=219)), and the published model is a capacity outlook model ([2026 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)).

# ### The Tasmania trace is the scheme inflow
#
# The inputs workbook gives the inflow of the whole Hydro Tasmania scheme as energy, in GWh for each hydrological year, and AEMO treats it "with a corresponding fixed conversion factor in modelling" ([Hydro Scheme Inflows](sources/inputs_and_assumptions/hydro-scheme-inflows.md), `B125`).
# At the 3.6 MW per m³/s of the PLEXOS model, the Tasmania trace gives the same energy within 1.5% in every year.
# The trace therefore already contains the energy of the whole scheme, and ParseISP adds no cascade in Tasmania.
# [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) gives the hydrological year of each financial year.

released = ParseISP._isp2026_hydro_inflows(download_root, [SCENARIO])
function fy_energy_gwh(rows, fy)
    rows = rows[(rows.inflow_group .== "Tasmania"), :]
    rows = rows[ParseISP.financial_year_start_year.(rows.date) .== fy, :]
    days = Dates.value.(diff(vcat(Date.(rows.date), Date(fy + 1, 7, 1))))
    return sum(rows.equivalent_mw .* days) * 24 / 1000
end

specs =
    [ParseISP.source_spec(id, 2026) for (id, _, _) in ParseISP._ISP26_HYDRO_SCHEME_BLOCKS]
scheme = ParseISP.read_isp2026_hydro_scheme_inflows(
    ParseISP.ISP2026InputsWorkbook(
        ParseISP.read_xlsx_sources(WORKBOOK, specs; tables = :all),
    ),
)
tasmania = scheme[scheme.source_id .== "hydro_inflow_tasmania", :]
workbook_gwh = Dict(
    strip(string(row."Reference Year (FYE)")) => Float64(row."Annual Total") for
    row in eachrow(tasmania)
)
tas_rows = DataFrame([
    begin
        hydro_year = strip(string(ParseISP._isp_hydro_clock_year(ISP26(), fy)))
        trace = fy_energy_gwh(released.gen, fy)
        book = workbook_gwh[hydro_year]
        (
            financial_year = fy_label(fy),
            hydro_year = hydro_year,
            workbook_GWh = r(book, 0),
            trace_GWh = r(trace, 0),
            diff_pct = r(100 * (trace / book - 1)),
        )
    end for fy = FIRST_FY:LAST_FY
])
@assert all(abs.(tas_rows.diff_pct) .< 1.5) #hide
tas_rows

# ## How ParseISP represents cascades
#
# ParseISP gives every station its own inflow and storage, and has no links between stations.
# With `build_datasets(ISP26(); cascade_hydro_inflow = true)`, the default, a lower storage therefore receives the water of every storage above it:
#
# ```math
# \mathrm{water}(S) = \mathrm{own}(S) + \sum_{U \text{ directly above } S} \mathrm{water}(U), \qquad \mathrm{inflow}(S)\,[\mathrm{MW}] = \mathrm{water}(S)\,[\mathrm{m^3/s}] \times \mathrm{Efficiency\ Incr}(S)
# ```
#
# Each upper storage counts once, however far up it is.
# ParseISP combines the source traces before offsetting negative inflow and before a historical reference year rearranges the hydrological years, then divides the combined inflow between the storage's units.
# Each upper storage keeps its own inflow, so the same water generates at every station that it passes, as in the PLEXOS model.
# A model that passes water from one station to the next needs `cascade_hydro_inflow = false`, so that it does not count the water twice.
#
# ParseISP uses these links (`ParseISP.HYDRO2026_CASCADE_DOWNSTREAM`):

upstream = Dict(
    to_model(to) => to_model.(froms) for
    (to, froms) in ParseISP._isp2026_hydro_cascade_upstream()
)
cascade_links = DataFrame([
    (
        upstream = from,
        downstream = to,
        model_link = links.via[(links.from .== to_model(from)) .& (links.to .== to_model(to))] |> only,
    ) for (from, to) in sort(collect(ParseISP.HYDRO2026_CASCADE_DOWNSTREAM); by = last)
])
NOT_CASCADED = Dict(
    (
        "Tantangara",
        "Tumut",
    ) => "ParseISP takes the other route for this water, through Snowy 2.0",
    (
        "Talbingo",
        "Jounama Pondage",
    ) => "no generator uses the water of Jounama, and Tumut 3 pumps back from it",
    ("Fitzroy Falls", "Bendeela Pondage") => "Shoalhaven pumped-hydro loop",
    ("Bendeela Pondage", "Lake Yarrunga") => "Shoalhaven pumped-hydro loop",
    ("Fitzroy Falls", "Lake Yarrunga") => "Shoalhaven pumped-hydro loop",
    ("Kidston Upper", "Kidston Lower") => "Kidston pumped-hydro loop",
    ("Split Yard Creek Dam", "Wivenhoe") => "Wivenhoe pumped-hydro loop",
)
used = Set(
    (to_model(from), to_model(to)) for (from, to) in ParseISP.HYDRO2026_CASCADE_DOWNSTREAM
)
@assert issubset(Set(zip(links.from, links.to)), union(used, keys(NOT_CASCADED))) #hide
cascade_links

# ParseISP leaves out the other links between two storages:

DataFrame([
    (from = from, to = to, reason = reason) for
    ((from, to), reason) in sort(collect(NOT_CASCADED); by = first)
])

# The representation makes these simplifications:
#
# - **All water passes down.** ParseISP ignores the outlets and spillways that take water out of the model (the River Outlet and Spillway of Geehi and of Tantangara), so a station below can receive more water than in the PLEXOS model.
# - **Water arrives with the natural inflow.** The storage below receives the upstream inflow when it falls, not when the station above releases it. The added storage of Murray 2 and Upper Tumut 2 (see [How `Generator.emax` is filled](#How-Generator.emax-is-filled)) lets them hold that water as flexibly as the storage above, but Tumut 3 has no added storage.
# - **Tantangara's water reaches Tumut 3 through Snowy 2.0 at every date**, also before Snowy 2.0 exists. Before then, PLEXOS can send it to Talbingo only through Tumut and Tumut 2, where it also generates. Snowy 2.0 keeps Tantangara's own inflow, and Upper Tumut 1 and 2 do not receive Tantangara's water.
# - **Murray 2 Pondage has no trace** and receives only Geehi's water, at Murray 2's `Efficiency Incr` of 2.493 MW per m³/s (`ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS`).
#
# `cascade_hydro_inflow = false` gives each storage only its own trace, as the PLEXOS storages receive it, so Murray 2 receives no inflow.

# ### Energy added by the cascades
#
# The water from above generates at the efficiency of the lower storage.
# The PLEXOS model gives Tumut 3 the name Lower Tumut, and ParseISP builds it as one pumped-hydro `ESS` row.

water(s) = window_mean(s) + sum((water(u) for u in get(upstream, s, String[])); init = 0.0)
added_rows = DataFrame([
    begin
        extra = water(s) - window_mean(s)
        (
            storage = s,
            stations = stations(s),
            region = region(s),
            receives_from = join(upstream[s], ", "),
            own_trace_m3s = r(window_mean(s), 2),
            upstream_water_m3s = r(extra, 2),
            own_GWh_per_year = r(window_mean(s) * storage_efficiency(s) * 8.766, 0),
            added_GWh_per_year = r(extra * storage_efficiency(s) * 8.766, 0),
        )
    end for s in sort(collect(keys(upstream)))
])
added_rows

# The next table compares this energy with the inflow energy without cascades, which is every natural inflow trace at the efficiency of its own storage, plus the mean annual limits of the Kiewa units:

current = Dict("Mainland" => 0.0, "Tasmania" => 0.0)
for s in keys(trace)
    haskey(generators_of, s) || continue
    current[region(s)] += window_mean(s) * storage_efficiency(s) * 8.766
end
for alias in no_storage
    rows = annual[
        (annual.constraint .== alias) .& (FIRST_FY .<= annual.financial_year_start .<= LAST_FY),
        :,
    ]
    current[node[alias] == "TAS" ? "Tasmania" : "Mainland"] += mean(rows.annual_energy_gwh)
end
totals = DataFrame([
    begin
        added = sum(added_rows.added_GWh_per_year[added_rows.region .== g]; init = 0.0)
        (
            region = g,
            without_cascades_GWh_per_year = r(current[g], 0),
            added_GWh_per_year = r(added, 0),
            added_pct = r(100 * added / current[g]),
        )
    end for g in ("Mainland", "Tasmania")
])
push!(
    totals,
    (
        "NEM",
        r(sum(values(current)), 0),
        r(sum(added_rows.added_GWh_per_year), 0),
        r(100 * sum(added_rows.added_GWh_per_year) / sum(values(current))),
    ),
)
totals

# The energy without cascades includes inflow that Kareeya and Barron Gorge cannot use, because their inflow is often above the turbine flow ([Inflow above turbine capacity](#Inflow-above-turbine-capacity)).

# ## How `Generator.emax` is filled
#
# `Generator.emax` is the energy that a hydro unit can store, in MWh (see [Output tables](output-tables.md)).
# The `Storage Capacity (MWh)` column of the `Maximum capacity` worksheet is empty for conventional hydro, so ParseISP uses two other AEMO sources:
#
# - **Units with a head storage** share the energy of that storage in proportion to their capacity. With `cascade_hydro_inflow = true`, the energy of a lower storage also includes the volume of every storage above it, converted at the efficiency of the lower storage. A model can then keep the water for as long as the upper storage could.
# - **The Kiewa units** have no head storage, so their `emax` is the largest annual limit of any year in AEMO's file. This follows the IASR, which says that they have an "annual energy supply ... they can use flexibly throughout the year".
#
# All other generators have `emax = 0`.
#
# `ESS.emax` of Tumut 3 is 60,000 MWh. This is a ParseISP assumption, because the [storage properties worksheet](sources/inputs_and_assumptions/storage-properties.md) gives no duration for Lower Tumut.
# It is close to the energy of a full Talbingo storage: 160,400 ML × 1000 × 1.325 MW per m³/s ÷ 3600 ≈ 59,000 MWh.
# Repeated pumping also depends on how much water Jounama Pondage can hold.
# [Hydro parameters and constants](hydro-parameters-and-constants.md) describes the use of the 60,000 MWh.
#
# The cascades change the stored energy of these storages:

cascade_energy = ParseISP._isp2026_hydro_cascade_energy!(
    Dict(s => v.energy_mwh for (s, v) in storage_energy),
    storage_energy,
)
emax_rows = DataFrame([
    (
        storage = s,
        stations = stations(s),
        MW = r(storage_mw(s)),
        head_storage_GWh = r(storage_energy[s].energy_mwh / 1000, 2),
        with_cascades_GWh = r(cascade_energy[s] / 1000, 2),
        hours_with_cascades = r(cascade_energy[s] / storage_mw(s)),
    ) for s in sort(collect(keys(storage_energy))) if
    cascade_energy[s] != storage_energy[s].energy_mwh
])
emax_rows

# The cascades raise the storage of Upper Tumut 2 from about 3 to 117 hours of full output, and the storage of Murray 2 from about 1 to 16 hours.
# `ESS.emax` of Tumut 3 does not change.

# ## The 2024 ISP
#
# The 2024 ISP build has no cascade option.
# [Hydro inflow](../../../editions/isp2024.md#Hydro-inflow) on the 2024 ISP page explains how ParseISP calculates the inflow and divides it between the Snowy stations.
# Tumut 3 is meant to receive Upper Tumut's share of the Eucumbene and Blowering inflow, but `build_ess_hydro_inflow_schedule` divides it by Upper Tumut's unit count (8) instead of Tumut 3's (1), so it receives one eighth of that share.

# ## Data oddities
#
# For these units, the largest annual limit is more energy than they can generate in a whole year at `Max Capacity`:

impossible = DataFrame([
    (
        unit = a,
        MW = value_of[(a, "Max Capacity")],
        largest_GWh = r(maximum(annual.annual_energy_gwh[annual.constraint .== a]), 1),
        physical_max_GWh = r(value_of[(a, "Max Capacity")] * 8.76, 1),
    ) for a in unique(annual.constraint) if haskey(value_of, (a, "Max Capacity")) &&
        maximum(annual.annual_energy_gwh[annual.constraint .== a]) >
        value_of[(a, "Max Capacity")] * 8.76
])
impossible

# The four Trevallyn units have the same limit as each other in every year, so it looks like the limit of the whole station, repeated for each unit.
# Neither AEMO's PLEXOS model nor ParseISP uses it: both take the water of these units from the Tasmania trace.
#
# Lake Echo is the only unit with an annual limit below a capacity factor of 1%:

low = DataFrame([
    (
        unit = a,
        GWh = r(v, 3),
        financial_year = fy_label(fy),
        capacity_factor_pct = r(100 * v / (value_of[(a, "Max Capacity")] * 8.76), 2),
    ) for (a, fy, v) in
    zip(annual.constraint, annual.financial_year_start, annual.annual_energy_gwh) if
    haskey(value_of, (a, "Max Capacity")) &&
        v < 0.01 * value_of[(a, "Max Capacity")] * 8.76
])
unique(low, [:unit, :GWh])

# No 2026 ISP report explains Lake Echo's limit of under 1 GWh in FY2021–22, FY2037–38, and FY2053–54.
# Lake Echo takes the Tasmania inflow trace, so ParseISP does not use the limit.
