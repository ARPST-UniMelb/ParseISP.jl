```@meta
EditURL = "../../../../literate/isp2026/reference/hydro_storage_and_cascades.jl"
```

# 2026 ISP: Hydro storage, energy limits and cascades

This page answers three questions about the 2026 ISP hydro model:

1. How does AEMO's PLEXOS model limit each station's water and energy, and move water between storages?
2. Which model storage and generators does each inflow trace feed? ParseISP's hydro constants copy this pairing.
3. How does ParseISP represent water that passes through several stations while keeping every station a separate generator, and how much inflow energy does that add?

The examples use the Step Change PLEXOS model, the `Traces/hydro` folder, and the inputs workbook's `Hydro Scheme Inflows` sheet.
Averages cover the financial years 2026-27 to 2050-51 of the published `RefYear5000` traces.

[Hydro parameters and constants](hydro-parameters-and-constants.md) lists the trace assignments and conversion coefficients that ParseISP uses.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")

SCENARIO = ParseISP.ISP26_ESS_STATIC_BASELINE_SCENARIO
MODEL = ParseISP._isp_model_path(download_root, 2026, SCENARIO)
TRACES = joinpath(dirname(MODEL), "Traces", "hydro")
WORKBOOK = joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
FIRST_FY, LAST_FY = 2026, 2050

fy_label(start) = "$(start)-$(lpad(mod(start + 1, 100), 2, '0'))"
fy_hours(start) = 24 * Dates.value(Date(start + 1, 7, 1) - Date(start, 7, 1))
r(x, digits = 1) = round(x; digits)
````

```@raw html
</details>
```

Read the PLEXOS model once: objects, memberships, and the undated, untagged property values
of the storages and generators.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

Storages that feed pumped hydro or an `ESS` row are kept apart from conventional hydro: Shoalhaven,
Kidston and Wivenhoe through `_ISP_PHES_PLEXOS_PUMP_UNITS`, and Snowy 2.0 and Tumut 3 through
`HYDRO2026_ESS_TRACE_GENERATORS`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

The trace filenames spell some storages differently from the model, for example `LowerDerwent` for `Lower Derwent`.
The package's cascade table uses the trace spelling, so `to_model` maps it back.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
trace_name = Dict(
    s => only(match(r"^[A-Za-z]+NaturalInflow_(.+)_RefYear\d+_Flat\.csv$", file).captures) for (s, file) in inflow_file
)
model_name = Dict(name => s for (s, name) in trace_name)
to_model(name) = get(model_name, name, name)
````

```@raw html
</details>
```

## How AEMO represents hydro

The [2025 IASR (§3.4.5, pp. 126–127)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=126) sorts NEM hydro into five categories:
power-only, primary hydroelectric, secondary hydroelectric (irrigation), run-of-river, and pumped hydro.
[Appendix A2 (pp. 216–222)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=216) describes how each scheme is modelled.
In the released PLEXOS model a station is limited in one of two ways:

- by a **head storage**, a `Storage` object with a `Max Volume` that receives a natural inflow trace and feeds the station's generators, or
- by an **annual energy limit**, the generator's `Max Energy Year` from `MaxEnergyYear_RefYear5000_Flat.csv`, with no storage object.

## Which storage each inflow trace feeds

Each natural inflow trace is named after the storage that receives it, and `to_model` gives the model's spelling of that storage.
The table lists the storage's `Head Storage` generators, their stations, and their `Efficiency Incr` in MW per m³/s.
`ParseISP.HYDRO2026_TRACE_GENERATORS`, `HYDRO2026_CASCADE_ONLY_GENERATORS`, and `HYDRO2026_ESS_TRACE_GENERATORS` list the same generators for each trace, and the matching `*_EFFICIENCY_MW_PER_M3S` constants hold the same `Efficiency Incr`.
The exception is `Talbingo`: its generators are the six Tumut 3 units of the Lower Tumut station, which ParseISP builds as one `Tumut 3` `ESS` row.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
    push!(
        pairing,
        (trace, model, role, join(generators_of[model], ", "), stations(model), efficiency),
    )
end
sort!(pairing, [:parseisp_rows, :trace])
pairing
````

```@raw html
</details>
```

| trace | model_storage | parseisp_rows | model_generators | stations | efficiency_MW_per_m3s |
|:--|:--|:--|:--|:--|--:|
| Murray 2 Pondage | Murray 2 Pondage | Cascade only | MURRAY11, MURRAY12, MURRAY13, MURRAY14 | Murray 2 | 2.493 |
| Talbingo | Talbingo | ESS | TUMUT3_01, TUMUT3_02, TUMUT3_03, TUMUT3_04, TUMUT3_05, TUMUT3_06 | Lower Tumut | 1.325 |
| Tantangara | Tantangara | ESS | SNO2PH01, SNO2PH02, SNO2PH03, SNO2PH04, SNO2PH05, SNO2PH06 | Snowy 2.0 | 5.713 |
| AnthonyPieman | Anthony Pieman | Generator | BASTYAN, MACKNTSH, REECE1, REECE2, TRIBUTE | Anthony Pieman | 3.6 |
| Blowering | Blowering | Generator | BLOWERNG | Blowering | 0.651 |
| Dartmouth | Dartmouth | Generator | DARTM1 | Dartmouth | 1.441 |
| Eildon | Eildon | Generator | EILDON1, EILDON2 | Eildon | 0.79 |
| Geehi | Geehi | Generator | MURRAY01, MURRAY02, MURRAY03, MURRAY04, MURRAY05, MURRAY06, MURRAY07, MURRAY08, MURRAY09, MURRAY10 | Murray 1 | 4.258 |
| Gordon | Gordon | Generator | GO181-1, GO182-2, GO183-3 | Gordon | 3.6 |
| Guthega | Guthega | Generator | GUTHEGA1, GUTHEGA2 | Guthega | 2.378 |
| Hume Dam | Hume Dam | Generator | HUMENSW, HUMEV | Hume NSW, Hume VIC | 0.24 |
| JohnButters | John Butters | Generator | JBUTTERS | John Butters | 3.6 |
| Koombaloomba Dam | Koombooloomba Dam | Generator | KAREEYA1, KAREEYA2, KAREEYA3, KAREEYA4 | Kareeya | 3.419 |
| Kuranda Weir | Kuranda Weir | Generator | BARRON-1, BARRON-2 | Barron Gorge | 2.32 |
| LowerDerwent | Lower Derwent | Generator | CA111-1, CA112-2, LI111-1, LI112-2, LI113-3, MEADOWBK, WY111-1, WY111-2, WY111-3 | Catagunya, Liapootah, Lower Derwent, Wayatinah | 3.6 |
| MerseyForthLower | MF Low | Generator | CETHANA, DEVILS_G, WI111-1 | MF Low | 3.6 |
| MerseyForthUpper | MF Top | Generator | FISHER, LM111-1 | MF Top | 15.973 |
| Poatina | Poatina | Generator | PO161-1, PO162-2, PO163-3, PO164-4, PO165-5, PO166-6 | Poatina | 25.904 |
| Tarraleah | Tarraleah | Generator | TA111-1, TA111-2, TA111-3, TA112-4, TA112-5, TA112-6 | Tarraleah | 4.183 |
| Trevallyn | Trevallyn | Generator | TR111-1, TR111-2, TR112-3, TR112-4 | Trevallyn | 3.6 |
| Tumut | Tumut | Generator | TUMUT1_01, TUMUT1_02, TUMUT1_03, TUMUT1_04 | Upper Tumut 1 | 2.81 |
| Tumut 2 | Tumut 2 | Generator | TUMUT2_01, TUMUT2_02, TUMUT2_03, TUMUT2_04 | Upper Tumut 2 | 2.433 |
| Tungatinah | Tungatinah | Generator | TU111-1, TU112-2, TU113-3, TU114-4, TU115-5 | Tungatinah | 5.364 |


## Energy held by each head storage

A storage's `Max Volume` and `Min Volume` are in 1000 m³ (ML).
Its energy is the usable volume converted at the head generators' `Efficiency Incr` (MW per m³/s):

```math
E\,[\mathrm{MWh}] = (\mathrm{Max\ Volume} - \mathrm{Min\ Volume}) \times 1000 \times \mathrm{Efficiency\ Incr} / 3600
```

`Min Volume` is 0 for every storage, and no storage has a dated or tagged volume.
Downstream stations are not counted: water that also passes a station below generates again there (see [How PLEXOS connects the stations](#How-PLEXOS-connects-the-stations)); with cascades on, ParseISP adds the volumes of the storages above to the storage below (see [How `Generator.emax` is filled](#How-Generator.emax-is-filled)).
`MW` is the sum of the head generators' `Max Capacity` in the PLEXOS model, which can differ from `Generator.pmax`, and `hours` is the energy divided by `MW`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
aliases = reduce(vcat, [generators_of[s] for s in conventional])
storage_energy = ParseISP._isp_read_model_hydro_storage_energy(MODEL, aliases)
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
````

```@raw html
</details>
```

| storage | stations | region | MW | max_volume_ML | min_volume_ML | efficiency_MW_per_m3s | energy_GWh | hours |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|
| Dartmouth | Dartmouth | Mainland | 185.0 | 3.906e6 | 0.0 | 1.441 | 1563.48 | 8451.3 |
| Eildon | Eildon | Mainland | 135.0 | 3.387e6 | 0.0 | 0.79 | 743.26 | 5505.6 |
| Blowering | Blowering | Mainland | 80.0 | 1.61e6 | 0.0 | 0.651 | 291.14 | 3639.3 |
| Hume Dam | Hume NSW, Hume VIC | Mainland | 58.0 | 3.04e6 | 0.0 | 0.24 | 202.67 | 3494.3 |
| Koombooloomba Dam | Kareeya | Mainland | 86.4 | 184500.0 | 0.0 | 3.419 | 175.22 | 2028.1 |
| Tumut | Upper Tumut 1 | Mainland | 328.0 | 48538.0 | 0.0 | 2.81 | 37.89 | 115.5 |
| Geehi | Murray 1 | Mainland | 950.0 | 12679.0 | 0.0 | 4.258 | 15.0 | 15.8 |
| Guthega | Guthega | Mainland | 60.0 | 1655.0 | 0.0 | 2.378 | 1.09 | 18.2 |
| Tumut 2 | Upper Tumut 2 | Mainland | 288.0 | 1457.0 | 0.0 | 2.433 | 0.98 | 3.4 |
| Kuranda Weir | Barron Gorge | Mainland | 70.0 | 1387.0 | 0.0 | 2.32 | 0.89 | 12.8 |
| Murray 2 Pondage | Murray 2 | Mainland | 600.0 | 1032.0 | 0.0 | 2.493 | 0.71 | 1.2 |
| Poatina | Poatina | Tasmania | 300.0 | 954418.0 | 0.0 | 25.904 | 6867.57 | 22891.9 |
| Gordon | Gordon | Tasmania | 432.0 | 4.24292e6 | 0.0 | 3.6 | 4242.92 | 9821.6 |
| Tarraleah | Tarraleah | Tasmania | 90.0 | 348021.0 | 0.0 | 4.183 | 404.38 | 4493.1 |
| John Butters | John Butters | Tasmania | 144.0 | 238091.0 | 0.0 | 3.6 | 238.09 | 1653.4 |
| Anthony Pieman | Anthony Pieman | Tasmania | 473.8 | 101580.0 | 0.0 | 3.6 | 101.58 | 214.4 |
| MF Top | MF Top | Tasmania | 94.2 | 20060.0 | 0.0 | 15.973 | 89.01 | 944.9 |
| Tungatinah | Tungatinah | Tasmania | 125.0 | 35664.0 | 0.0 | 5.364 | 53.14 | 425.1 |
| MF Low | MF Low | Tasmania | 175.6 | 14820.0 | 0.0 | 3.6 | 14.82 | 84.4 |
| Lower Derwent | Catagunya, Liapootah, Lower Derwent, Wayatinah | Tasmania | 216.7 | 3132.0 | 0.0 | 3.6 | 3.13 | 14.5 |
| Trevallyn | Trevallyn | Tasmania | 93.0 | 2302.0 | 0.0 | 3.6 | 2.3 | 24.8 |


The sizes range from multi-year reservoirs (Gordon and Poatina, about 9,800 and 22,900 hours) to pondages and weirs holding a few hours (Murray 2 Pondage, Tumut 2, Kuranda Weir).
Kareeya and Barron Gorge are labelled run-of-river, but only Kuranda Weir behaves like one: Koombooloomba Dam holds about 2,000 hours of Kareeya's output.

## Stations limited by an annual energy limit

Thirteen units have no head storage.
PLEXOS limits each one only by its `Max Energy Year`, so it can place the year's energy at any time within the financial year.
The file's `Year` is the year a financial year ends; ParseISP reads it with `_isp2026_hydro_annual_limits`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| station | unit | MW | mean_GWh | min_GWh | max_GWh | max_in_FY | capacity_factor_at_max_pct |
|:--|:--|--:|--:|--:|--:|:--|--:|
| Bogong / Mackay | BOGONG1 | 70.0 | 49.5 | 7.783 | 68.925 | 2026-27 | 11.2 |
| Bogong / Mackay | BOGONG2 | 70.0 | 49.5 | 7.783 | 68.925 | 2026-27 | 11.2 |
| Lake Echo | LK_ECHO | 32.4 | 71.4 | 0.709 | 109.396 | 2027-28 | 38.5 |
| Bogong / Mackay | MCKAY11 | 26.7 | 16.5 | 2.594 | 22.975 | 2026-27 | 9.8 |
| Bogong / Mackay | MCKAY12 | 26.7 | 16.5 | 2.594 | 22.975 | 2026-27 | 9.8 |
| Bogong / Mackay | MCKAY13 | 26.7 | 16.5 | 2.594 | 22.975 | 2026-27 | 9.8 |
| Bogong / Mackay | MCKAY14 | 26.7 | 16.5 | 2.594 | 22.975 | 2026-27 | 9.8 |
| Bogong / Mackay | MCKAY15 | 26.7 | 16.5 | 2.594 | 22.975 | 2026-27 | 9.8 |
| Bogong / Mackay | MCKAY16 | 26.7 | 16.5 | 2.594 | 22.975 | 2026-27 | 9.8 |
| West Kiewa | WKIEWA1_1 | 17.0 | 42.8 | 16.507 | 69.695 | 2022-23 | 46.8 |
| West Kiewa | WKIEWA1_2 | 17.0 | 42.8 | 16.507 | 69.695 | 2022-23 | 46.8 |
| West Kiewa | WKIEWA2_1 | 17.0 | 31.4 | 15.118 | 49.224 | 2026-27 | 33.1 |
| West Kiewa | WKIEWA2_2 | 17.0 | 31.4 | 15.118 | 49.224 | 2026-27 | 33.1 |


The [2025 IASR, Appendix A2.4 (p. 222)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=222) gives the reason for the Kiewa scheme (West Kiewa, Bogong and McKay Creek):

> This hydroelectric scheme is modelled using maximum energy constraints (yearly) on each individual generator object; these are West Kiewa and Bogong-Mackay.

Its footnote 244 adds:

> These generators are fed from a very large storage (Rocky Valley Dam), which effectively means they have an annual energy supply from rain and snow that they can use flexibly throughout the year. Annual capacity factor constraints are therefore most appropriate to constrain the generation from these units.

No 2026 ISP report names Lake Echo.
[Appendix A2.2 (pp. 219–220)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=219) only says that where the Tasmanian topology simplifies a cascade, the generators are operated "in a run-of-river-like fashion".
In the PLEXOS model Lake Echo, like the Kiewa units, has an annual limit and no head storage.

For these units ParseISP writes the annual limit as a constant MW inflow for each financial year in `Generator_inflow_sched`, which keeps the annual energy but not PLEXOS's freedom to shift it within the year.

## Annual energy limits of stations with a head storage

Stations with a head storage also carry a `MaxEnergyYear` column.
ParseISP gives them their inflow trace instead (see [Annual energy limits](hydro-parameters-and-constants.md#Annual-energy-limits)).
The table compares each station's largest annual limit, summed over its units, with its storage energy.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| storage | stations | MW | mean_GWh | max_GWh | max_in_FY | capacity_factor_at_max_pct | storage_GWh | max_over_storage |
|:--|:--|--:|--:|--:|:--|--:|--:|--:|
| Eildon | Eildon | 135.0 | 80.8 | 145.5 | 2022-23 | 12.3 | 743.26 | 0.2 |
| Poatina | Poatina | 300.0 | 1260.0 | 1757.4 | 2026-27 | 66.9 | 6867.57 | 0.26 |
| Dartmouth | Dartmouth | 185.0 | 239.4 | 516.0 | 2031-32 | 31.8 | 1563.48 | 0.33 |
| Gordon | Gordon | 432.0 | 1139.3 | 1532.6 | 2019-20 | 40.5 | 4242.92 | 0.36 |
| Koombooloomba Dam | Kareeya | 86.4 | 121.8 | 169.0 | 2026-27 | 22.3 | 175.22 | 0.96 |
| Blowering | Blowering | 80.0 | 205.3 | 364.0 | 2028-29 | 51.9 | 291.14 | 1.25 |
| Hume Dam | Hume NSW, Hume VIC | 58.0 | 206.1 | 296.7 | 2022-23 | 58.4 | 202.67 | 1.46 |
| John Butters | John Butters | 144.0 | 561.1 | 747.3 | 2019-20 | 59.2 | 238.09 | 3.14 |
| Guthega | Guthega | 60.0 | 145.1 | 205.6 | 2022-23 | 39.1 | 1.09 | 188.05 |
| Kuranda Weir | Barron Gorge | 70.0 | 101.0 | 170.4 | 2022-23 | 27.8 | 0.89 | 190.66 |
| Trevallyn | Trevallyn | 93.0 | 587.6 | 1053.1 | 2022-23 | 129.3 | 2.3 | 457.46 |


Large reservoirs (Gordon, Poatina, Dartmouth, Eildon) hold several times their largest year.
Pondages (Guthega, Trevallyn, Kuranda Weir) hold well under a day, so their annual limit is a budget, not a storage size.

## Inflow above turbine capacity

A station's turbines pass at most `MW / Efficiency Incr` m³/s.
The table compares that flow with the storage's natural inflow trace.
PLEXOS stores the excess up to `Max Volume` and spills it up to `Max Spill`; any further inflow must be absorbed by the storage.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| storage | stations | turbine_flow_m3s | mean_inflow_m3s | max_inflow_m3s | share_above_turbine_pct | max_spill_m3s |
|:--|:--|--:|--:|--:|--:|:--|
| Koombooloomba Dam | Kareeya | 25.3 | 22.1 | 1647.0 | 36.2 | 115.0 |
| Tarraleah | Tarraleah | 21.5 | 16.6 | 53.8 | 35.6 |  |
| MF Top | MF Top | 5.9 | 3.6 | 12.9 | 22.6 |  |
| Poatina | Poatina | 11.6 | 5.6 | 311.7 | 14.2 |  |
| Anthony Pieman | Anthony Pieman | 131.6 | 59.0 | 464.6 | 14.1 |  |
| Tungatinah | Tungatinah | 23.3 | 12.9 | 89.3 | 13.2 |  |
| John Butters | John Butters | 40.0 | 17.8 | 309.7 | 12.4 |  |
| Kuranda Weir | Barron Gorge | 30.2 | 23.5 | 6394.9 | 10.8 | 1000.0 |
| Trevallyn | Trevallyn | 25.8 | 13.1 | 615.4 | 10.8 |  |
| Hume Dam | Hume NSW, Hume VIC | 241.7 | 126.5 | 1075.5 | 7.1 | 240.0 |
| Gordon | Gordon | 120.0 | 36.1 | 666.2 | 6.0 |  |
| MF Low | MF Low | 48.8 | 15.1 | 71.4 | 4.7 |  |
| Guthega | Guthega | 25.2 | 8.4 | 41.4 | 3.4 |  |
| Blowering | Blowering | 122.9 | 44.1 | 203.7 | 0.7 | 120.0 |
| Lower Derwent | Catagunya, Liapootah, Lower Derwent, Wayatinah | 60.2 | 6.6 | 122.7 | 0.6 |  |
| Dartmouth | Dartmouth | 128.4 | 24.5 | 256.9 | 0.3 | 140.0 |
| Eildon | Eildon | 170.9 | 34.0 | 421.5 | 0.3 | 150.0 |
| Geehi | Murray 1 | 223.1 | 31.0 | 83.8 | 0.0 |  |
| Tumut | Upper Tumut 1 | 116.7 | 22.1 | 87.8 | 0.0 |  |
| Tumut 2 | Upper Tumut 2 | 118.4 | 0.7 | 2.6 | 0.0 |  |


The [2025 IASR, Appendix A2.3 (p. 220)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=220) describes Kareeya and Barron Gorge as fed through "very small head `pondages'", where water is "rapidly discharged via generation or else spilled".
In the model, Koombooloomba Dam (184,500 ML) can still hold the excess, while Kuranda Weir (1,387 ML) spills it.

## How PLEXOS connects the stations

In the released model a `Storage` gains water from its natural inflow trace, from the tailrace of every generator whose `Tail Storage` it is, from every `Waterway` whose `Storage To` it is, and from pumping.
It loses water through its head generators' turbines, through every `Waterway` whose `Storage From` it is, and through spill.
A turbine's water goes on to the generator's `Tail Storage`, or leaves the modelled system when the generator has none.
A waterway carries water up to its `Max Flow` and, without a `Storage To`, takes it out of the modelled system.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

Links between two storages:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
sort(links, [:to, :from])
````

```@raw html
</details>
```

| from | to | via | from_natural_inflow | to_natural_inflow |
|:--|:--|:--|:--|:--|
| Fitzroy Falls | Bendeela Pondage | tailrace of Shoalhaven_Kangaroo | no | no |
| Talbingo | Jounama Pondage | tailrace of Lower Tumut | yes | no |
| Kidston Upper | Kidston Lower | tailrace of Kidston Pumped Hydro | no | no |
| Bendeela Pondage | Lake Yarrunga | tailrace of Shoalhaven_Bendeela | no | no |
| Fitzroy Falls | Lake Yarrunga | waterway Fitzroy Falls- Lake Yarrunga (no limit) | no | no |
| Tarraleah | Lower Derwent | tailrace of Tarraleah; waterway Tarraleah-Lower Derwent (no limit) | yes | yes |
| Tungatinah | Lower Derwent | tailrace of Tungatinah; waterway Tungatinah-Lower Derwent (no limit) | yes | yes |
| MF Top | MF Low | tailrace of MF Top; waterway MF Top-MF Low (no limit) | yes | yes |
| Geehi | Murray 2 Pondage | tailrace of Murray 1 | yes | no |
| Tantangara | Talbingo | tailrace of Snowy 2.0 | yes | yes |
| Tumut 2 | Talbingo | tailrace of Upper Tumut 2; waterway Tumut 2 River Outlet (up to 170.8 m³/s); waterway Tumut 2 Spillway (up to 2150.0 m³/s) | yes | yes |
| Poatina | Trevallyn | tailrace of Poatina; waterway Poatina-Trevallyn (no limit) | yes | yes |
| Tantangara | Tumut | waterway Indirect - Tantangara to Tumut (no limit) | yes | yes |
| Tumut | Tumut 2 | tailrace of Upper Tumut 1; waterway Tumut River Outlet (up to 203.8 m³/s); waterway Tumut River Spillway (up to 1926.0 m³/s) | yes | yes |
| Split Yard Creek Dam | Wivenhoe | tailrace of Wivenhoe | no | no |


Water that leaves the modelled system, from storages that feed a generator or lie on a link above.
A storage's `Max Spill` also leaves the system; no storage spills into another.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| storage | route | limit |
|:--|:--|:--|
| Anthony Pieman | tailrace of Anthony Pieman | turbine flow |
| Anthony Pieman | waterway Anthony Pieman-Out | no limit |
| Blowering | spill | up to 120.0 m³/s |
| Blowering | tailrace of Blowering | turbine flow |
| Blowering | waterway Blowering-Out | no limit |
| Dartmouth | spill | up to 140.0 m³/s |
| Dartmouth | tailrace of Dartmouth | turbine flow |
| Dartmouth | waterway Dartmouth-Out | no limit |
| Eildon | spill | up to 150.0 m³/s |
| Eildon | tailrace of Eildon | turbine flow |
| Eildon | waterway Eildon-Out | no limit |
| Geehi | waterway Geehi River Outlet | up to 42.5 m³/s |
| Geehi | waterway Geehi Spillway | up to 1557.0 m³/s |
| Gordon | tailrace of Gordon | turbine flow |
| Gordon | waterway Gordon-Out | no limit |
| Guthega | tailrace of Guthega | turbine flow |
| Guthega | waterway Guthega River Outlet | up to 49.6 m³/s |
| Guthega | waterway Guthega Spillway | up to 1420.0 m³/s |
| Hume Dam | spill | up to 240.0 m³/s |
| Hume Dam | tailrace of Hume NSW | turbine flow |
| Hume Dam | tailrace of Hume VIC | turbine flow |
| Hume Dam | waterway Hume Dam-Out | no limit |
| John Butters | tailrace of John Butters | turbine flow |
| John Butters | waterway John Butters-Out | no limit |
| Jounama Pondage | waterway Jounama River Outlet | up to 62.3 m³/s |
| Jounama Pondage | waterway Jounama Spillway | up to 3965.0 m³/s |
| Koombooloomba Dam | spill | up to 115.0 m³/s |
| Koombooloomba Dam | tailrace of Kareeya | turbine flow |
| Koombooloomba Dam | waterway Koombooloomba Dam-Out | no limit |
| Kuranda Weir | spill | up to 1000.0 m³/s |
| Kuranda Weir | tailrace of Barron Gorge | turbine flow |
| Kuranda Weir | waterway Kuranda Weir-Out | no limit |
| Lower Derwent | tailrace of Catagunya | turbine flow |
| Lower Derwent | tailrace of Liapootah | turbine flow |
| Lower Derwent | tailrace of Lower Derwent | turbine flow |
| Lower Derwent | tailrace of Wayatinah | turbine flow |
| Lower Derwent | waterway Lower Derwent-Out | no limit |
| MF Low | tailrace of MF Low | turbine flow |
| MF Low | waterway MF Low-Out | no limit |
| MF Top | waterway MF Top-Out | no limit |
| Murray 2 Pondage | tailrace of Murray 2 | turbine flow |
| Murray 2 Pondage | waterway Murray 2 River Outlet | up to 5.7 m³/s |
| Murray 2 Pondage | waterway Murray 2 Spillway | up to 566.0 m³/s |
| Poatina | waterway Poatina-Out | no limit |
| Talbingo | waterway Talbingo River Outlet | up to 70.8 m³/s |
| Talbingo | waterway Talbingo Spillway | up to 4250.0 m³/s |
| Tantangara | waterway Tantangara River Outlet | up to 28.3 m³/s |
| Tantangara | waterway Tantangara Spillway | up to 900.0 m³/s |
| Tarraleah | waterway Tarraleah-Out | no limit |
| Trevallyn | tailrace of Trevallyn | turbine flow |
| Trevallyn | waterway Trevallyn-Out | no limit |
| Tungatinah | waterway Tungatinah-Out | no limit |


Pumping moves water from a generator's `Tail Storage` back to its head storage.
The table lists the generators with a `Pump Load`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| station | pumps_from | pumps_into | units | pump_load_MW |
|:--|:--|:--|--:|--:|
| Kidston Pumped Hydro | Kidston Lower | Kidston Upper | 2 | 325.0 |
| Lower Tumut | Jounama Pondage | Talbingo | 3 | 600.0 |
| Shoalhaven_Bendeela | Lake Yarrunga | Bendeela Pondage | 2 | 80.0 |
| Shoalhaven_Kangaroo | Bendeela Pondage | Fitzroy Falls | 2 | 160.0 |
| Snowy 2.0 | Talbingo | Tantangara | 6 | 1998.0 |
| Wivenhoe | Wivenhoe | Split Yard Creek Dam | 2 | 480.0 |


The released traces are each storage's **local** natural inflow.
A downstream storage in PLEXOS therefore receives its own trace plus everything released from the storages above it that does not leave the system on the way.
The [2025 IASR (A2.1.2–A2.1.3, pp. 217–219)](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=217) states this for Murray 2, which "can only receive water from Murray 1 via the Murray 1 generator tailrace", and for Tumut, where "Tumut 1 releases (or spills) flow downstream into the Tumut 2 pondage".

Every way out of Tumut and Tumut 2 ends in the storage below, so all water of the Tumut chain reaches Talbingo.
Geehi can release water into the Geehi River past Murray 2, through its River Outlet and Spillway.
Tantangara's water reaches Talbingo either through Snowy 2.0, which has units only from December 2028, or through the `Indirect - Tantangara to Tumut` waterway, which has no limit, and then Tumut and Tumut 2.
The optimisation chooses between the two routes; the IASR (p. 218) expects little transfer to Tumut once Snowy 2.0 runs.

The IASR draws the modelled cascades in Appendix A2.
Figure 83 shows Murray 1 releasing into the Murray 2 Pondage, which receives no other inflow:

[![IASR Figure 83: mixed natural and transfer inflows enter the Murray 1 Pondage (Geehi Dam), which feeds Murray 1 units 01 to 10. Murray 1's release flows into the Murray 2 Pondage (Murray 2 Dam), which feeds Murray 2 units 11 to 14.](../../../assets/isp2026-hydro/iasr2025-fig83-murray.png)](../../../assets/isp2026-hydro/iasr2025-fig83-murray.png)

*Figure 83, "Model Representation of Murray 1 & 2 (part of Snowy-Murray Scheme)", [2025 IASR, p. 218](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=218). © AEMO.*

Figure 84 shows the Tumut chain into Talbingo, and Snowy 2.0 between Tantangara and Talbingo.
It labels the Tantangara to Tumut link "Pre Snowy 2.0: Indirect Inflow Transfers" and "Post Snowy 2.0: Strategic Inflow Transfers":

[![IASR Figure 84: natural inflows enter the Snowy 2.0 head pondage (Tantangara Dam), linked by a dashed transfer to the Tumut 1 Pondage (Tumut Dam), which also takes mixed inflows. Tumut 1 units 1 to 4 release into the Tumut 2 Pondage, which takes minor additional natural inflow. Tumut 2 units 5 to 8 release into Talbingo Dam, which takes further natural inflow. Snowy 2.0 generates and pumps between Tantangara and Talbingo. Tumut 3 units 4 to 6 generate and units 1 to 3 also pump between Talbingo and Jounama Dam, which releases under constraints out of the system.](../../../assets/isp2026-hydro/iasr2025-fig84-tumut.png)](../../../assets/isp2026-hydro/iasr2025-fig84-tumut.png)

*Figure 84, "Model Representation of Tumut 1, 2, 3, and Snowy 2.0 (part of the Snowy-Tumut Scheme)", [2025 IASR, p. 219](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=219). © AEMO.*

Figure 85 shows the Tasmanian topology: Tungatinah and Tarraleah release into Lower Derwent, Mersey Forth Upper into Mersey Forth Lower, and Poatina (Great Lake) into Trevallyn; Gordon, John Butters and Anthony Pieman stand alone:

[![IASR Figure 85: Hydro Tasmania scheme topology. Tungatinah (units 1 to 5) and Tarraleah (units 1 to 6) each take natural inflow and release into Lower Derwent, which feeds Liapootah, Wayatinah, Catagunya, Repulse and Meadowbank. Mersey Forth Upper feeds Fisher and Lemonthyme, which release into Mersey Forth Lower, feeding Cethana, Devils Gate and Wilmot. Great Lake feeds Poatina units 1 to 6, which release into Trevallyn, feeding Trevallyn units 1 to 4. Gordon, John Butters and Anthony Pieman (Tribute, Mackintosh, Bastyan, Reece) each take natural inflow with no downstream storage.](../../../assets/isp2026-hydro/iasr2025-fig85-tasmania.png)](../../../assets/isp2026-hydro/iasr2025-fig85-tasmania.png)

*Figure 85, "Hydro Tasmania scheme topology", [2025 IASR, p. 220](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=220). © AEMO.*

### Tasmanian traces are local inflow

The workbook gives the inflow of the whole Hydro Tasmania scheme in GWh for each hydrological year.
Converting each Tasmanian trace only at its own station falls short of that total by about 15%.
Adding the efficiency of every station below brings it within about 3%, which shows that the downstream traces do not already contain the upstream water.
Both columns are computed by the package: `own_station_GWh` from the released inflow as ParseISP reads it, and `with_cascades_GWh` after `ParseISP._isp2026_hydro_cascade_inflows`, the function the build applies (see [How ParseISP represents cascades](#How-ParseISP-represents-cascades)).
Each financial year is matched to its hydrological year by the package's `RefYear5000` hydro clock (see [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
released = ParseISP._isp2026_hydro_inflows(download_root, [SCENARIO])
cascaded = ParseISP._isp2026_hydro_cascade_inflows(released.gen, released.ess)
tas_groups = Set(
    group for (group, aliases) in merge(
        ParseISP.HYDRO2026_TRACE_GENERATORS,
        ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS,
    ) if node[first(aliases)] == "TAS"
)
function fy_energy_gwh(daily, fy)
    rows = daily[in(tas_groups).(daily.inflow_group), :]
    rows = rows[ParseISP.financial_year_start_year.(rows.date) .== fy, :]
    return sum(mean(g.equivalent_mw) for g in groupby(rows, :inflow_group)) * fy_hours(fy) /
           1000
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
        hydro_year = strip(string(ParseISP._isp_hydro_clock_year(2026, fy)))
        own = fy_energy_gwh(released.gen, fy)
        cascade = fy_energy_gwh(cascaded.gen, fy)
        book = workbook_gwh[hydro_year]
        (
            financial_year = fy_label(fy),
            hydro_year = hydro_year,
            workbook_GWh = r(book, 0),
            own_station_GWh = r(own, 0),
            own_station_diff_pct = r(100 * (own / book - 1)),
            with_cascades_GWh = r(cascade, 0),
            with_cascades_diff_pct = r(100 * (cascade / book - 1)),
        )
    end for fy = FIRST_FY:LAST_FY
])
tas_rows
````

```@raw html
</details>
```

| financial_year | hydro_year | workbook_GWh | own_station_GWh | own_station_diff_pct | with_cascades_GWh | with_cascades_diff_pct |
|:--|:--|--:|--:|--:|--:|--:|
| 2026-27 | 2011 | 10275.0 | 8805.0 | -14.3 | 10165.0 | -1.1 |
| 2027-28 | 2012 | 9149.0 | 7774.0 | -15.0 | 9019.0 | -1.4 |
| 2028-29 | 2013 | 7031.0 | 5866.0 | -16.6 | 6839.0 | -2.7 |
| 2029-30 | 2014 | 11145.0 | 9549.0 | -14.3 | 11011.0 | -1.2 |
| 2030-31 | 2015 | 8114.0 | 6875.0 | -15.3 | 8028.0 | -1.1 |
| 2031-32 | 2016 | 8592.0 | 7277.0 | -15.3 | 8459.0 | -1.5 |
| 2032-33 | 2017 | 9997.0 | 8529.0 | -14.7 | 9870.0 | -1.3 |
| 2033-34 | 2018 | 9122.0 | 7767.0 | -14.9 | 9034.0 | -1.0 |
| 2034-35 | 2019 | 9041.0 | 7735.0 | -14.5 | 8979.0 | -0.7 |
| 2035-36 | 2020 | 10177.0 | 8693.0 | -14.6 | 9998.0 | -1.8 |
| 2036-37 | 2021 | 7794.0 | 6599.0 | -15.3 | 7672.0 | -1.6 |
| 2037-38 | 2022 | 9417.0 | 8040.0 | -14.6 | 9424.0 | 0.1 |
| 2038-39 | 2023 | 9413.0 | 8146.0 | -13.5 | 9384.0 | -0.3 |
| 2039-40 | 2024 | 6384.0 | 5439.0 | -14.8 | 6310.0 | -1.2 |
| 2040-41 | 2020 | 10177.0 | 8676.0 | -14.7 | 9977.0 | -2.0 |
| 2041-42 | 2007 (Dry) | 6208.0 | 5206.0 | -16.1 | 6076.0 | -2.1 |
| 2042-43 | 2011 | 10275.0 | 8808.0 | -14.3 | 10168.0 | -1.0 |
| 2043-44 | 2012 | 9149.0 | 7731.0 | -15.5 | 8969.0 | -2.0 |
| 2044-45 | 2013 | 7031.0 | 5855.0 | -16.7 | 6827.0 | -2.9 |
| 2045-46 | 2014 | 11145.0 | 9554.0 | -14.3 | 11017.0 | -1.2 |
| 2046-47 | 2015 | 8114.0 | 6879.0 | -15.2 | 8031.0 | -1.0 |
| 2047-48 | 2016 | 8592.0 | 7236.0 | -15.8 | 8411.0 | -2.1 |
| 2048-49 | 2017 | 9997.0 | 8526.0 | -14.7 | 9866.0 | -1.3 |
| 2049-50 | 2018 | 9122.0 | 7765.0 | -14.9 | 9031.0 | -1.0 |
| 2050-51 | 2019 | 9041.0 | 7692.0 | -14.9 | 8932.0 | -1.2 |


## How ParseISP represents cascades

ParseISP keeps every station a separate unit with its own inflow and storage, and does not model releases from one storage into the next.
`build_ISP26_datasets(; cascade_hydro_inflow = true)`, the default, instead gives each storage below others the water of every storage above it:

```math
\mathrm{water}(S) = \mathrm{own}(S) + \sum_{U \text{ directly above } S} \mathrm{water}(U), \qquad \mathrm{inflow}(S)\,[\mathrm{MW}] = \mathrm{water}(S)\,[\mathrm{m^3/s}] \times \mathrm{Efficiency\ Incr}(S)
```

so each storage above counts once, however far up it lies.
The combined series is formed from the source rates, before negative inflow is netted and before a reference year other than `5000` rearranges the hydrological years, and is then split across the storage's units by capacity, as before.
The storages above keep their own inflow, so the same water generates at every station it passes, as it does in PLEXOS.

`ParseISP.HYDRO2026_CASCADE_DOWNSTREAM` lists the links, spelled as the trace filenames spell the storages.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
    ) => "alternative route for Tantangara's water; the Snowy 2.0 route is taken",
    (
        "Talbingo",
        "Jounama Pondage",
    ) => "Jounama feeds no generator; Tumut 3 pumps back from it",
    ("Fitzroy Falls", "Bendeela Pondage") => "Shoalhaven pumped-hydro loop",
    ("Bendeela Pondage", "Lake Yarrunga") => "Shoalhaven pumped-hydro loop",
    ("Fitzroy Falls", "Lake Yarrunga") => "Shoalhaven pumped-hydro loop",
    ("Kidston Upper", "Kidston Lower") => "Kidston pumped-hydro loop",
    ("Split Yard Creek Dam", "Wivenhoe") => "Wivenhoe pumped-hydro loop",
)
used = Set(
    (to_model(from), to_model(to)) for (from, to) in ParseISP.HYDRO2026_CASCADE_DOWNSTREAM
)
cascade_links
````

```@raw html
</details>
```

| upstream | downstream | model_link |
|:--|:--|:--|
| Tungatinah | LowerDerwent | tailrace of Tungatinah; waterway Tungatinah-Lower Derwent (no limit) |
| Tarraleah | LowerDerwent | tailrace of Tarraleah; waterway Tarraleah-Lower Derwent (no limit) |
| MerseyForthUpper | MerseyForthLower | tailrace of MF Top; waterway MF Top-MF Low (no limit) |
| Geehi | Murray 2 Pondage | tailrace of Murray 1 |
| Tumut 2 | Talbingo | tailrace of Upper Tumut 2; waterway Tumut 2 River Outlet (up to 170.8 m³/s); waterway Tumut 2 Spillway (up to 2150.0 m³/s) |
| Tantangara | Talbingo | tailrace of Snowy 2.0 |
| Poatina | Trevallyn | tailrace of Poatina; waterway Poatina-Trevallyn (no limit) |
| Tumut | Tumut 2 | tailrace of Upper Tumut 1; waterway Tumut River Outlet (up to 203.8 m³/s); waterway Tumut River Spillway (up to 1926.0 m³/s) |


Links that are not cascaded:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
DataFrame([
    (from = from, to = to, reason = reason) for
    ((from, to), reason) in sort(collect(NOT_CASCADED); by = first)
])
````

```@raw html
</details>
```

| from | to | reason |
|:--|:--|:--|
| Bendeela Pondage | Lake Yarrunga | Shoalhaven pumped-hydro loop |
| Fitzroy Falls | Bendeela Pondage | Shoalhaven pumped-hydro loop |
| Fitzroy Falls | Lake Yarrunga | Shoalhaven pumped-hydro loop |
| Kidston Upper | Kidston Lower | Kidston pumped-hydro loop |
| Split Yard Creek Dam | Wivenhoe | Wivenhoe pumped-hydro loop |
| Talbingo | Jounama Pondage | Jounama feeds no generator; Tumut 3 pumps back from it |
| Tantangara | Tumut | alternative route for Tantangara's water; the Snowy 2.0 route is taken |


The representation makes these simplifications:

- **All water passes down.** Outlets and spillways that leave the system (Geehi's River Outlet and Spillway) are ignored, so the added energy is an upper bound.
- **Water arrives with the natural inflow.** The storage below receives the upstream inflow when it falls, not when the station above releases it. The added storage below (see [How `Generator.emax` is filled](#How-Generator.emax-is-filled)) lets it hold that water as flexibly as the storage above.
- **Tantangara's water reaches Tumut 3 through Snowy 2.0 at every date**, also before Snowy 2.0 exists. Before then PLEXOS can only route it through Tumut and Tumut 2, so it reaches Talbingo either way. Snowy 2.0 keeps Tantangara's own inflow, and Upper Tumut 1 and 2 do not receive Tantangara's water.
- **Murray 2 Pondage has no trace** and receives only Geehi's water, at Murray 2's `Efficiency Incr` of 2.493 MW per m³/s (`ParseISP.HYDRO2026_CASCADE_ONLY_GENERATORS`).

`cascade_hydro_inflow = false` gives each storage only its own trace, as the PLEXOS storages receive it, so Murray 2 receives no inflow.

### Energy added by the cascades

The energy added at a storage is the upstream water converted at its own efficiency.
Talbingo feeds Tumut 3, which ParseISP builds as one pumped-hydro `ESS`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| storage | stations | region | receives_from | own_trace_m3s | upstream_water_m3s | own_GWh_per_year | added_GWh_per_year |
|:--|:--|:--|:--|--:|--:|--:|--:|
| Lower Derwent | Catagunya, Liapootah, Lower Derwent, Wayatinah | Tasmania | Tarraleah, Tungatinah | 6.59 | 29.46 | 208.0 | 930.0 |
| MF Low | MF Low | Tasmania | MF Top | 15.08 | 3.62 | 476.0 | 114.0 |
| Murray 2 Pondage | Murray 2 | Mainland | Geehi | 0.0 | 31.0 | 0.0 | 678.0 |
| Talbingo | Lower Tumut | Mainland | Tantangara, Tumut 2 | 3.78 | 29.71 | 44.0 | 345.0 |
| Trevallyn | Trevallyn | Tasmania | Poatina | 13.07 | 5.56 | 412.0 | 175.0 |
| Tumut 2 | Upper Tumut 2 | Mainland | Tumut | 0.65 | 22.07 | 14.0 | 471.0 |


The totals compare the added energy with the inflow energy without cascades: every natural inflow trace at its own station's efficiency, plus the mean annual limit of the units without a head storage.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| region | without_cascades_GWh_per_year | added_GWh_per_year | added_pct |
|:--|--:|--:|--:|
| Mainland | 4831.0 | 1494.0 | 30.9 |
| Tasmania | 7713.0 | 1219.0 | 15.8 |
| NEM | 12544.0 | 2713.0 | 21.6 |


The figure without cascades overstates usable energy at Kareeya and Barron Gorge, whose inflow often exceeds turbine flow (see [Inflow above turbine capacity](#Inflow-above-turbine-capacity)).

## How `Generator.emax` is filled

`Generator.emax` is the stored energy of a hydro unit in MWh (see [Output tables](output-tables.md)).
ParseISP fills it in this order:

1. The workbook's `Maximum capacity` `Storage Capacity (MWh)` when it is above zero.
   The workbook leaves this blank for every conventional hydro unit, so no unit takes this value today.
2. ParseISP allocates PLEXOS head-storage energy to generator rows in proportion to `capacity × n`, as for generator inflow. Dividing each row's share by `n` gives the energy per unit.
   With `cascade_hydro_inflow = true`, a storage below others first adds the volume of every storage above it, converted at its own efficiency, so the water it receives from them can be held as in the storages above.
3. For a unit without a head storage, its largest `MaxEnergyYear` value over every row of the file, divided by `n`, following the IASR's "annual energy supply ... they can use flexibly throughout the year".

Every other generator has `emax = 0`.
A storage whose units mix the workbook and PLEXOS values stops the build.
Tumut 3's `ESS.emax` is an inherited ParseISP assumption of 60,000 MWh. The [storage properties worksheet](sources/inputs_and_assumptions/storage-properties.md) leaves Lower Tumut's duration blank.
The value approximates the energy released by drawing down the modelled Talbingo head storage. A repeatable pumping cycle also depends on how much water Jounama Pondage can hold.
See [Hydro parameters and constants](hydro-parameters-and-constants.md) for the inherited value and its use.
The storages whose energy the cascades change, computed with the package's own functions:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| storage | stations | MW | head_storage_GWh | with_cascades_GWh | hours_with_cascades |
|:--|:--|--:|--:|--:|--:|
| Lower Derwent | Catagunya, Liapootah, Lower Derwent, Wayatinah | 216.7 | 3.13 | 386.82 | 1785.0 |
| MF Low | MF Low | 175.6 | 14.82 | 34.88 | 198.6 |
| Murray 2 Pondage | Murray 2 | 600.0 | 0.71 | 9.49 | 15.8 |
| Trevallyn | Trevallyn | 93.0 | 2.3 | 956.72 | 10287.3 |
| Tumut 2 | Upper Tumut 2 | 288.0 | 0.98 | 33.79 | 117.3 |


Trevallyn holds a copy of Great Lake (Poatina's storage) at its own efficiency, about 10,000 hours of its output.

## The 2024 ISP

The 2024 ISP build has no cascade option.
It gives Murray 1 and Murray 2 the same share of the Snowy scheme's monthly workbook inflow (`SNOWY_HYDRO_GROUPS`, Eucumbene's dam share), so both stations receive the same energy, whatever their efficiencies.
That inflow is the workbook's `Hydroelectric Storage Inflows (GWh)` per month divided by the hours in the month and multiplied by 1000, which turns energy into average MW with no head or efficiency factor; the uniform 100 m head and 0.9 efficiency of `_isp2024_hydro_inflow_equivalent_mw` apply only to the `MonthlyNaturalInflow_*` traces.
Tumut 3 is meant to receive Upper Tumut's share of the Eucumbene and Blowering inflow, but `build_ess_hydro_inflow_schedule` divides it by Upper Tumut's unit count (8) instead of Tumut 3's (1), so it receives one eighth of that share.
The Tasmanian stations each take their own trace or a shared annual limit, with no cascade.

## Data oddities

Units whose `MaxEnergyYear` value exceeds what they could produce running at `Max Capacity` all year:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| unit | MW | largest_GWh | physical_max_GWh |
|:--|--:|--:|--:|
| TR111-1 | 20.0 | 263.3 | 175.2 |
| TR111-2 | 20.0 | 263.3 | 175.2 |
| TR112-3 | 26.5 | 263.3 | 232.1 |
| TR112-4 | 26.5 | 263.3 | 232.1 |


The four Trevallyn unit columns carry the same value, which looks like a station total copied onto each unit.
ParseISP does not use them, because Trevallyn takes its inflow trace, and it already leaves Trevallyn's `_summer` and `_winter` columns unused.

Annual limits below 1% capacity factor:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

| unit | GWh | financial_year | capacity_factor_pct |
|:--|--:|:--|--:|
| LK_ECHO | 0.709 | 2021-22 | 0.25 |


No 2026 ISP report explains Lake Echo's limit of under 1 GWh in that hydrological year.
