"""Read one buildout sheet into static asset rows and yearly unit-count rows."""
function read_buildout_table(
    filepath::AbstractString;
    source_spec::XlsxSourceSpec = ISP24_BUILDOUT_TABLE_SOURCE,
    sheetname::AbstractString = source_spec.worksheet,
)
    raw = XLSX.openxlsx(filepath) do xf
        data = _xlsx_cells(XLSX.getdata(xf[sheetname]))
        DataFrame(data[2:end, :], Symbol.(vec(data[1, :])))
    end
    validate_source_columns(raw, source_spec)

    raw.tech = String.(raw.tech)
    raw.subregion = String.(raw.subregion)
    raw.year = Int64.(raw.year)
    raw.capacity = Float64.(raw.capacity)
    raw.n = Int64.(raw.n)
    all(>=(0), raw.n) || throw(ArgumentError("Buildout counts must not be negative."))
    raw.name = uppercase.(raw.tech .* "_" .* raw.subregion) .* "_NEW"

    static_data = unique(select(raw, :name, :subregion, :tech, :capacity))
    bounds = combine(groupby(raw, :name), :n => maximum => :n)
    static_data = leftjoin(static_data, bounds; on = :name)
    tvarying_data = select(raw, :name, :subregion, :year, :n)

    return static_data, tvarying_data
end

#! format: off
const _BUILDOUT_ESS_TECHS    = Set(["bess_1h", "bess_2h", "bess_4h", "bess_8h",
                                    "phsp_24h", "phsp_48h"])
const _BUILDOUT_GEN_TECHS    = Set(["ccgt", "ocgt_l", "ocgt_s"])
const _BESS_DURATION_H       = Dict("bess_1h"  => 1.0,  "bess_2h"  => 2.0,
                                    "bess_4h"  => 4.0,  "bess_8h"  => 8.0,
                                    "phsp_24h" => 24.0, "phsp_48h" => 48.0)
#! format: on

function _manual_buildout_properties(defaults::AbstractDict, tech::AbstractString, label)
    haskey(defaults, tech) || throw(
        ArgumentError("No manual $(label) properties are defined for technology $(tech)."),
    )
    return defaults[tech]
end

"""Combine manual `name`, `tech`, `capacity`, `n`, `id_bus` with edition defaults, preserving input order.
Capacity/`pmax` use workbook per-unit MW; convert default FOM from \$/MW/year to \$/kW/year once, then restore it during projection."""
function normalize_manual_generator_rows(rows::DataFrame, defaults::AbstractDict)::DataFrame
    _require_columns(rows, (:name, :tech, :capacity, :n, :id_bus), "manual Generator rows")
    records = map(enumerate(eachrow(rows))) do (output_order, row)
        p = _manual_buildout_properties(defaults, String(row.tech), "Generator")
        name = String(row.name)
        overrides = (;
            output_order,
            asset_key = name,
            name,
            alias = name,
            capacity = Float64(row.capacity),
            id_bus = Int(row.id_bus),
            pmax = Float64(row.capacity),
            investment = true,
            fom_per_kw_year = Float64(p["cfom"]) / 1000,
            latitude = 0.0,
            longitude = 0.0,
            n = Int(row.n),
        )
        NamedTuple{_GENERATOR_NORMALIZED_COLUMNS}(
            Tuple(
                hasproperty(overrides, field) ? getproperty(overrides, field) :
                p[string(field)] for field in _GENERATOR_NORMALIZED_COLUMNS
            ),
        )
    end
    isempty(records) &&
        return DataFrame([field => Any[] for field in _GENERATOR_NORMALIZED_COLUMNS])
    return DataFrame(records)
end

"""Combine manual `name`, `tech`, `capacity`, `n`, `id_bus` with edition defaults, preserving input order.
Charge/discharge limits equal workbook MW; energy equals MW times the technology-label duration."""
function normalize_manual_storage_rows(rows::DataFrame, defaults::AbstractDict)::DataFrame
    _require_columns(rows, (:name, :tech, :capacity, :n, :id_bus), "manual ESS rows")
    records = map(enumerate(eachrow(rows))) do (output_order, row)
        tech = String(row.tech)
        p = _manual_buildout_properties(defaults, tech, "ESS")
        haskey(_BESS_DURATION_H, tech) || throw(
            ArgumentError("No storage duration is defined for technology $(tech)."),
        )
        name = String(row.name)
        capacity = Float64(row.capacity)
        overrides = (;
            output_order,
            asset_key = name,
            name,
            alias = name,
            capacity,
            investment = true,
            id_bus = Int(row.id_bus),
            emax = _BESS_DURATION_H[tech] * capacity,
            pmax = capacity,
            lmax = capacity,
            longitude = 0.0,
            latitude = 0.0,
            n = Int(row.n),
        )
        NamedTuple{_ESS_NORMALIZED_COLUMNS}(
            Tuple(
                hasproperty(overrides, field) ? getproperty(overrides, field) :
                p[string(field)] for field in _ESS_NORMALIZED_COLUMNS
            ),
        )
    end
    isempty(records) &&
        return DataFrame([field => Any[] for field in _ESS_NORMALIZED_COLUMNS])
    return DataFrame(records)
end

function _manual_buildout_bus_rows(rows::DataFrame, bus::DataFrame)
    located = copy(rows)
    located.id_bus = [bus[bus.name .== row.subregion, :id_bus][1] for row in eachrow(rows)]
    return located
end

function _append_buildout_n!(target::DataFrame, rows::DataFrame, name_to_id, scenarios)
    next_id = isempty(target.id) ? 1 : maximum(target.id) + 1
    for row in eachrow(rows)
        haskey(name_to_id, row.name) || continue
        for scenario in scenarios
            push!(
                target,
                [
                    next_id,
                    name_to_id[row.name],
                    scenario,
                    DateTime(row.year, 1, 1, 0, 0, 0),
                    row.n,
                ],
            )
            next_id += 1
        end
    end
    return nothing
end

function _canonical_buildout_static_rows(rows, techs)
    selected = filter(row -> row.tech in techs, rows)
    for group in groupby(selected, :name)
        nrow(unique(select(group, :name, :subregion, :tech, :capacity))) == 1 || throw(
            ArgumentError(
                "conflicting static definition for buildout $(first(group.name))",
            ),
        )
        group.n .= maximum(group.n)
    end
    return unique(sort(filter(:n => >(0), selected), :name), :name)
end

function _append_buildout_window!(
    tv,
    history,
    ts,
    scenarios,
    schedule_start,
    schedule_end;
    fields = fieldnames(ParseISPtimeVarying),
)
    window = ParseISPtimeVarying()
    for (name, id_field) in ((:gen_n, :id_gen), (:ess_n, :id_ess))
        source = getfield(history, name)
        target = getfield(window, name)
        for id in sort!(unique(source[!, id_field])), scenario in sort!(collect(scenarios))
            rows = sort(
                filter(row -> row[id_field] == id && row.scenario == scenario, source),
                :date,
            )
            allunique(rows.date) || throw(
                ArgumentError("Duplicate buildout count dates for $(id_field)=$(id)."),
            )
            start_value = step_value_at(eachrow(rows), schedule_start, 0)
            for entry in
                slice_step_changes(eachrow(rows), schedule_start, schedule_end, start_value)
                push!(target, (nrow(target) + 1, id, scenario, entry.date, entry.value))
            end
        end
    end
    _materialize_lifecycle_capabilities!(ts, window)
    for name in fields
        rows = getfield(window, name)
        isempty(rows) && continue
        target = getfield(tv, name)
        rows.id .+= _next_schedule_id(target) - 1
        append!(target, rows)
    end
    return nothing
end

function _validate_buildout_current_collisions(ts, ess_rows, gen_rows, registry)
    bus_names = Set(String.(ts.bus.name))
    for (rows, target, table, field) in
        ((ess_rows, ts.ess, :ess, :id_ess), (gen_rows, ts.gen, :generator, :id_gen))
        existing_names = Set(String.(target.name))
        existing_ids = Set(Int.(target[!, field]))
        history = get(registry.ids, table, String[])
        for row in eachrow(rows)
            row.subregion in bus_names ||
                throw(ArgumentError("unknown buildout subregion $(row.subregion)"))
            row.name in existing_names &&
                throw(ArgumentError("buildout $(row.name) already exists"))
            id = findfirst(==(row.name), history)
            id in existing_ids && throw(
                ArgumentError("buildout $(row.name) conflicts with an existing $table ID"),
            )
        end
    end
    return nothing
end

function _validate_manual_buildout_counts(tables, known_names)
    for (sheet, rows) in tables
        for row in eachrow(rows)
            row.n == 0 ||
                row.name in known_names ||
                throw(
                    ArgumentError(
                        "Manual buildout sheet $(sheet) gives $(row.n) units of unsupported " *
                        "asset $(row.name) in $(row.year).",
                    ),
                )
        end
        seen = Set{Tuple{String,Int}}()
        for row in eachrow(rows)
            key = (String(row.name), Int(row.year))
            key in seen && throw(
                ArgumentError(
                    "Manual buildout sheet $(sheet) repeats $(row.name) in $(row.year).",
                ),
            )
            push!(seen, key)
        end
    end
    return nothing
end

"""
Read shared or per-scenario manual buildout sheets before output IDs are allocated.
A per-scenario mapping must name an existing sheet for every scenario in `scenarios`; keys for
other scenarios are ignored.
"""
function _manual_buildout_sources(
    filepath::AbstractString;
    scenarios::AbstractVector{<:Integer},
    sc_buildouts::AbstractDict = Dict{Int,String}(),
    sheetname::Union{AbstractString,Nothing} = nothing,
)
    isempty(strip(filepath)) && throw(ArgumentError("buildout_filepath must not be blank."))
    isempty(scenarios) && throw(ArgumentError("scenarios must not be empty."))
    sc_buildouts = Dict(Int(s) => sheet for (s, sheet) in sc_buildouts if s in scenarios)
    all(
        sheet -> sheet isa AbstractString && !isempty(strip(sheet)),
        values(sc_buildouts),
    ) || throw(ArgumentError("Manual sheet names must be nonblank strings."))
    if sheetname === nothing && isempty(sc_buildouts)
        throw(ArgumentError("Either sheetname or sc_buildouts must be provided."))
    elseif sheetname !== nothing && !isempty(sc_buildouts)
        throw(ArgumentError("Cannot provide both sheetname and sc_buildouts."))
    end
    isfile(filepath) ||
        throw(ArgumentError("Manual buildout workbook $(filepath) does not exist."))
    available = XLSX.openxlsx(XLSX.sheetnames, filepath)
    for sheet in (sheetname === nothing ? values(sc_buildouts) : (sheetname,))
        sheet in available || throw(
            ArgumentError("Manual buildout workbook $(filepath) has no sheet $(sheet)."),
        )
    end
    if isempty(sc_buildouts)
        static_data, varying = read_buildout_table(filepath; sheetname = sheetname)
        sc_data = Dict{Int,Tuple{DataFrame,DataFrame}}()
    else
        for k in scenarios
            haskey(sc_buildouts, k) || throw(
                ArgumentError(
                    "sc_buildouts must include a key for every scenario. Missing: $k",
                ),
            )
        end
        sc_data = Dict(
            scid => read_buildout_table(filepath; sheetname = sc_buildouts[scid]) for
            scid in sort!(collect(keys(sc_buildouts)))
        )
        static_data = vcat(
            (sc_data[scid][1] for scid in sort!(collect(keys(sc_data))))...;
            cols = :setequal,
        )
        varying = DataFrame()
    end
    sheets =
        isempty(sc_buildouts) ? Dict(Int(s) => String(sheetname) for s in scenarios) :
        Dict(Int(s) => String(sheet) for (s, sheet) in sc_buildouts)
    return (; static_data, varying, sc_data, filepath = String(filepath), sheets)
end

"""
    ParseISP.add_buildouts!(ts, tv, filepath::AbstractString; id_registry, sc_buildouts=Dict{Int,String}(), sheetname=nothing, scenarios, defaults)
    ParseISP.add_buildouts!(ts, tv, sources::NamedTuple; id_registry, scenarios, defaults)

Append 2024 manual buildouts to `ts` and 1 January unit counts to `tv`. Allocate IDs with the required `id_registry`. Return `nothing`.

Pass one shared `sheetname` or map each selected scenario ID to a sheet in `sc_buildouts`. Prepared `sources` include sheet selections. `scenarios` defaults to all 2024 scenarios and `defaults` to `ISP24_MANUAL_BUILDOUT_DEFAULTS`.
"""
function add_buildouts!(
    ts::ParseISPtimeStatic,
    tv::ParseISPtimeVarying,
    filepath::AbstractString;
    sc_buildouts::Dict{Int,String} = Dict{Int,String}(),
    sheetname::Union{AbstractString,Nothing} = nothing,
    id_registry::StaticIDRegistry,
    scenarios::AbstractVector{<:Integer} = collect(keys(ISP24_SCENARIO_NAME_BY_ID)),
    defaults::NamedTuple = ISP24_MANUAL_BUILDOUT_DEFAULTS,
)
    sources = _manual_buildout_sources(filepath; scenarios, sc_buildouts, sheetname)
    return add_buildouts!(ts, tv, sources; id_registry, scenarios, defaults)
end

function add_buildouts!(
    ts::ParseISPtimeStatic,
    tv::ParseISPtimeVarying,
    sources::NamedTuple;
    id_registry::StaticIDRegistry,
    scenarios::AbstractVector{<:Integer} = collect(keys(ISP24_SCENARIO_NAME_BY_ID)),
    defaults::NamedTuple = ISP24_MANUAL_BUILDOUT_DEFAULTS,
)
    return _apply_manual_buildouts!(ts, tv, sources; id_registry, scenarios, defaults)
end

function _apply_manual_buildouts!(
    ts::ParseISPtimeStatic,
    tv::ParseISPtimeVarying,
    sources::NamedTuple;
    id_registry::StaticIDRegistry,
    scenarios::AbstractVector{<:Integer},
    defaults::NamedTuple,
)
    static_data = sources.static_data
    varying = sources.varying
    sc_data = sources.sc_data
    ess_rows = _canonical_buildout_static_rows(static_data, _BUILDOUT_ESS_TECHS)
    gen_rows = _canonical_buildout_static_rows(static_data, _BUILDOUT_GEN_TECHS)
    _validate_buildout_current_collisions(ts, ess_rows, gen_rows, id_registry)
    counts =
        isempty(sc_data) ? ["shared" => varying] :
        ["scenario $(scid)" => sc_data[scid][2] for scid in sort!(collect(keys(sc_data)))]
    _validate_manual_buildout_counts(counts, Set(vcat(ess_rows.name, gen_rows.name)))
    # Validate both families before allocating IDs or appending either family.
    storage = normalize_manual_storage_rows(
        _manual_buildout_bus_rows(ess_rows, ts.bus),
        defaults.storage,
    )
    generator = normalize_manual_generator_rows(
        _manual_buildout_bus_rows(gen_rows, ts.bus),
        defaults.generator,
    )
    for (rows, normalized, namespace, target, schedule, populate!) in (
        (ess_rows, storage, :ess, ts.ess, tv.ess_n, append_ess_output!),
        (gen_rows, generator, :generator, ts.gen, tv.gen_n, append_generator_output!),
    )
        ids = static_ids!(id_registry, namespace, String.(rows.name))
        isempty(rows) || populate!(target, normalized; ids)
        _append_buildout_n!(schedule, varying, ids, scenarios)
        for scid in sort!(collect(keys(sc_data)))
            _append_buildout_n!(schedule, sc_data[scid][2], ids, (scid,))
        end
    end
    return nothing
end
