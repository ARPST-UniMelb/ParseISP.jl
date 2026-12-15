const _ELECTRICITY_STATIC_ID_TABLES = (:bus, :demand, :line, :generator, :ess, :der, :evvpp)
const _GAS_STATIC_ID_TABLES =
    (:gas_pipeline, :gas_processing, :gas_storage, :gas_basin, :gas_offtake)
const STATIC_ID_TABLES = (
    _ELECTRICITY_STATIC_ID_TABLES...,
    _GAS_STATIC_ID_TABLES...,
    :electrolyser,
    :hydrogen_demand,
)
_static_id_tables(edition::Integer) =
    edition == 2026 ? STATIC_ID_TABLES : _ELECTRICITY_STATIC_ID_TABLES

"""In-memory static-ID allocator for one build."""
struct StaticIDRegistry
    edition::Int
    ids::Dict{Symbol,Vector{String}}
end

function StaticIDRegistry(edition::Integer)
    edition in (2024, 2026) || throw(ArgumentError("unsupported ISP edition $edition"))
    return StaticIDRegistry(Int(edition), Dict{Symbol,Vector{String}}())
end

function _validate_static_id_keys(values, table)
    values isa AbstractVector && all(x -> x isa AbstractString, values) ||
        throw(ArgumentError("static-ID namespace $table must be an array of strings"))
    any(isempty ∘ strip, values) && throw(ArgumentError("empty static-ID key in $table"))
    allunique(values) || throw(ArgumentError("duplicate static-ID key in $table"))
    return nothing
end

function validate_static_id_registry(registry::StaticIDRegistry)
    Set(keys(registry.ids)) == Set(_static_id_tables(registry.edition)) ||
        throw(ArgumentError("static-ID registry must contain every static-ID namespace"))
    for (table, values) in registry.ids
        _validate_static_id_keys(values, table)
    end
    return nothing
end

function static_ids!(registry::StaticIDRegistry, table::Symbol, keys)
    table in _static_id_tables(registry.edition) ||
        throw(ArgumentError("unknown static-ID namespace $table"))
    requested = collect(keys)
    _validate_static_id_keys(requested, table)
    requested = String.(requested)
    if !haskey(registry.ids, table)
        registry.ids[table] = copy(requested)
    else
        append!(registry.ids[table], sort!(setdiff(requested, registry.ids[table])))
    end
    lookup = Dict(key => id for (id, key) in enumerate(registry.ids[table]))
    return Dict(key => lookup[key] for key in requested)
end
