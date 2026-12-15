"""Return sorted distinct utility-VRE FY starts validated against calendar `target_years`.
`nothing` selects every FY."""
function _isp2026_vre_financial_year_starts(
    financial_year_starts,
    target_years::Union{Nothing,AbstractVector{<:Integer}},
)
    financial_year_starts === nothing && return nothing
    valid =
        financial_year_starts isa AbstractVector{<:Integer} &&
        !isempty(financial_year_starts)
    valid || throw(
        ArgumentError("financial_year_starts must be a nonempty vector of integer years."),
    )
    starts = sort!(unique(Int.(financial_year_starts)))
    if target_years !== nothing
        years = Set(Int.(target_years))
        outside = [fy for fy in starts if !(fy in years || fy + 1 in years)]
        isempty(outside) || throw(
            ArgumentError(
                "financial_year_starts $(outside) do not intersect target_years " *
                "$(sort!(collect(years))).",
            ),
        )
    end
    return starts
end

"""Return the requested utility-VRE FY starts as a set; `nothing` selects every FY."""
_isp2026_vre_requested_fy_starts(financial_year_starts) =
    financial_year_starts === nothing ? nothing : Set(Int.(financial_year_starts))

function _isp2026_requested_vre_financial_years(
    table::DataFrame,
    label::AbstractString;
    requested_financial_years = nothing,
)
    available = [
        parse(Int, first(split(String(column), "-"))) for
        column in _core_outlook_fy_columns(table, label)
    ]
    requested_financial_years === nothing && return available
    requested = _isp2026_vre_requested_fy_starts(requested_financial_years)
    return [fy for fy in available if fy in requested]
end

function _isp2026_vre_validate_outlook_tables(
    tables::AbstractDict{<:Integer,<:DataFrame},
    label::AbstractString;
    rez::Bool = false,
)
    isempty(tables) && throw(ArgumentError("$(label) must not be empty."))
    for (scenario_id, table) in tables
        scenario = isp2026_scenario_label(Int(scenario_id))
        hasproperty(table, :CDP) || throw(
            ArgumentError("$(label) for scenario $(scenario_id) has no `CDP` column."),
        )
        all(==(String(_ISP26_ODP)), String.(table[!, :CDP])) || throw(
            ArgumentError(
                "$(label) for scenario $(scenario_id) must contain only the literal " *
                "`$(_ISP26_ODP)` development path.",
            ),
        )
        hasproperty(table, :sensitivity) && throw(
            ArgumentError(
                "$(label) for scenario $(scenario_id) carries sensitivity provenance; " *
                "a sensitivity table cannot be used as a core scenario.",
            ),
        )
        hasproperty(table, :scenario_id) &&
            !all(
                value -> value !== missing && Int(value) == Int(scenario_id),
                table[!, :scenario_id],
            ) &&
            throw(
                ArgumentError(
                    "$(label) for scenario $(scenario_id) has contradictory `scenario_id` provenance.",
                ),
            )
        hasproperty(table, :scenario) &&
            !all(
                value -> value !== missing && String(value) == String(scenario),
                table[!, :scenario],
            ) &&
            throw(
                ArgumentError(
                    "$(label) for scenario $(scenario_id) has contradictory `scenario` provenance.",
                ),
            )
        _isp_column(table, (rez ? "REZ" : "Subregion",), label; required = true)
        _isp_column(table, ("Technology",), label; required = true)
        _core_outlook_fy_columns(table, label)
    end
    return nothing
end

function _isp2026_vre_nonnegative(
    value,
    table::DataFrame,
    row::Integer,
    source_label::AbstractString,
    field::Symbol,
)
    value === missing && throw(
        ArgumentError(
            "Source $(source_label) has a missing `$(field)` at $(_isp_source_row(table, row)).",
        ),
    )
    return _core_outlook_mw(value, table, row, source_label, field)
end

# Keep split-REZ parent identities aligned with their canonical source IDs.
const _ISP26_REZ_SPLIT_PARENTS =
    Dict("Q8a" => "Q8", "Q8b" => "Q8", "Q8c" => "Q8", "N9a" => "N9", "N9b" => "N9")

# NOTE: The capacity source splits N9 across CNSW and SNW, while the trace
# archive publishes one canonical N9 weather profile. Keep the capacity
# geography and reuse the physical N9 trace for both split identities.
# Keep split-REZ subregion assignments aligned for visual auditing.
const _ISP26_REZ_SPLIT_SUBREGIONS = Dict("N9a" => "CNSW", "N9b" => "SNW")

# NOTE: Distribution REZ trace filenames use canonical names instead of the
# DN identifiers used by the REZ capacity and identity tables.
# Keep distribution-REZ filename aliases aligned with their DN identities.
const _ISP26_DISTRIBUTION_REZ_TRACE_IDS = Dict(
    "Distribution_REZ_Dubbo" => "DN1",
    "Distribution_REZ_Yass" => "DN2",
    "Distribution_REZ_Marulan" => "DN3",
)

function _isp2026_vre_rez_split_aliases(
    core_rez_capacity::AbstractDict{<:Integer,<:DataFrame},
    solar_traces::DataFrame,
    wind_traces::DataFrame,
)
    observed = Set{String}()
    trace_children = Set{String}()
    names = Dict{String,String}()
    for table in (solar_traces, wind_traces)
        hasproperty(table, :asset) || continue
        for value in unique(skipmissing(table[!, :asset]))
            asset = String(value)
            for child in keys(_ISP26_REZ_SPLIT_PARENTS)
                (
                    asset == child ||
                    startswith(asset, "$(child)_") ||
                    startswith(asset, "REZ_$(child)_")
                ) || continue
                push!(trace_children, child)
            end
        end
    end
    for (_, table) in sort!(collect(core_rez_capacity); by = first)
        rez_column = _isp_column(
            table,
            ("REZ",),
            :isp2026_core_rez_generation_capacity;
            required = true,
        )
        name_column =
            _isp_column(table, ("REZ Name",), :isp2026_core_rez_generation_capacity)
        for row in axes(table, 1)
            value = _isp_optional_text(table[row, rez_column])
            value === missing && continue
            id = String(value)
            if occursin(r"^[A-Z]+\d+[a-z]+$", id) && !haskey(_ISP26_REZ_SPLIT_PARENTS, id)
                throw(
                    ArgumentError(
                        "2026 ISP core REZ capacity contains unsupported split REZ ID `$(id)`. ",
                    ),
                )
            end
            parent = get(_ISP26_REZ_SPLIT_PARENTS, id, nothing)
            parent === nothing && continue
            push!(observed, id)
            name_column === nothing && continue
            name = _isp_optional_text(table[row, name_column])
            name === missing && continue
            name = String(name)
            previous = get(names, id, nothing)
            previous !== nothing &&
                previous != name &&
                throw(
                    ArgumentError(
                        "2026 ISP split REZ ID `$(id)` has contradictory source names `$(previous)` and `$(name)`. ",
                    ),
                )
            names[id] = name
        end
    end
    virtual_ids = union(
        Set(intersect(observed, trace_children)),
        Set(intersect(observed, keys(_ISP26_REZ_SPLIT_SUBREGIONS))),
    )
    aggregate_ids = setdiff(observed, virtual_ids)
    trace_ids = Dict{String,Vector{String}}()
    for id in setdiff(virtual_ids, trace_children)
        push!(get!(trace_ids, _ISP26_REZ_SPLIT_PARENTS[id], String[]), id)
    end
    foreach(sort!, values(trace_ids))
    return (
        ids = Dict(id => _ISP26_REZ_SPLIT_PARENTS[id] for id in virtual_ids),
        names = Dict(id => names[id] for id in virtual_ids if haskey(names, id)),
        subregions = Dict(
            id => _ISP26_REZ_SPLIT_SUBREGIONS[id] for
            id in virtual_ids if haskey(_ISP26_REZ_SPLIT_SUBREGIONS, id)
        ),
        trace_ids = trace_ids,
        aggregate = Dict(id => _ISP26_REZ_SPLIT_PARENTS[id] for id in aggregate_ids),
        replace_parents = Set(_ISP26_REZ_SPLIT_PARENTS[id] for id in virtual_ids),
    )
end

function _isp2026_vre_rez_identity(
    identity::DataFrame;
    aliases::AbstractDict{<:AbstractString,<:AbstractString} = Dict{String,String}(),
    alias_names::AbstractDict{<:AbstractString,<:AbstractString} = Dict{String,String}(),
    alias_subregions::AbstractDict{<:AbstractString,<:AbstractString} = Dict{
        String,
        String,
    }(),
    replace_parents::AbstractSet{<:AbstractString} = Set{String}(),
)
    id_column =
        _isp_column(identity, ("ID",), :isp2026_renewable_energy_zones; required = true)
    subregion_column = _isp_column(
        identity,
        ("ISP sub-region", "ISP Sub-region"),
        :isp2026_renewable_energy_zones;
        required = true,
    )
    name_column = _isp_column(identity, ("Name",), :isp2026_renewable_energy_zones)
    by_id = Dict{String,NamedTuple}()
    by_name = Dict{String,String}()
    ambiguous_names = Set{String}()
    for row in axes(identity, 1)
        id = _isp_optional_text(identity[row, id_column])
        subregion = _isp_optional_text(identity[row, subregion_column])
        id === missing && throw(
            ArgumentError(
                "2026 ISP REZ identity has a missing ID at $(_isp_source_row(identity, row)).",
            ),
        )
        subregion === missing && throw(
            ArgumentError(
                "2026 ISP REZ identity `$(id)` has no ISP sub-region at " *
                "$(_isp_source_row(identity, row)).",
            ),
        )
        haskey(by_id, String(id)) &&
            throw(ArgumentError("2026 ISP REZ identity contains duplicate ID `$(id)`. "))
        name =
            name_column === nothing ? missing :
            _isp_optional_text(identity[row, name_column])
        if name !== missing
            name = String(name)
            if haskey(by_name, name)
                push!(ambiguous_names, name)
                delete!(by_name, name)
            elseif !(name in ambiguous_names)
                by_name[name] = String(id)
            end
        end
        by_id[String(id)] = (
            subregion = String(subregion),
            name = name,
            source_row = _utility_vre_source_row(identity, row),
        )
    end
    for alias in sort!(collect(keys(aliases)))
        parent = String(aliases[alias])
        haskey(by_id, parent) || throw(
            ArgumentError(
                "2026 ISP split REZ ID `$(alias)` references unknown parent `$(parent)`. ",
            ),
        )
        haskey(by_id, alias) && continue
        name = get(alias_names, alias, missing)
        by_id[alias] = (
            subregion = get(alias_subregions, alias, by_id[parent].subregion),
            name = name === missing ? missing : String(name),
            source_row = missing,
        )
        name === missing && continue
        name = String(name)
        if haskey(by_name, name)
            push!(ambiguous_names, name)
            delete!(by_name, name)
        elseif !(name in ambiguous_names)
            by_name[name] = String(alias)
        end
    end
    for parent in replace_parents
        delete!(by_id, String(parent))
        by_name = filter(pair -> pair.second != String(parent), by_name)
    end
    isempty(by_id) && throw(ArgumentError("2026 ISP REZ identity must not be empty."))
    return (by_id = by_id, by_name = by_name, ambiguous_names = ambiguous_names)
end

_isp2026_vre_matches_rez(asset::AbstractString, rez::AbstractString) =
    asset == rez || startswith(asset, "$(rez)_") || startswith(asset, "REZ_$(rez)_")

function _isp2026_vre_rez_id(asset::AbstractString, rez_ids)
    matches = String[]
    for rez in rez_ids
        prefix = String(rez)
        _isp2026_vre_matches_rez(asset, prefix) && push!(matches, prefix)
    end
    length(matches) == 1 && return only(matches)
    isempty(matches) && return nothing
    throw(
        ArgumentError(
            "2026 ISP utility-VRE trace asset `$(asset)` matches multiple REZ identities " *
            "($(join(sort(matches), ", "))).",
        ),
    )
end

function _isp2026_vre_trace_rez_ids(asset::AbstractString, identity, trace_ids)
    distribution_matches = [
        rez for (prefix, rez) in _ISP26_DISTRIBUTION_REZ_TRACE_IDS if
        asset == prefix || startswith(asset, "$(prefix)_")
    ]
    if !isempty(distribution_matches)
        length(distribution_matches) == 1 || throw(
            ArgumentError(
                "2026 ISP utility-VRE trace asset `$(asset)` matches multiple " *
                "Distribution REZ identities.",
            ),
        )
        rez = only(distribution_matches)
        haskey(identity.by_id, rez) || throw(
            ArgumentError(
                "2026 ISP utility-VRE trace asset `$(asset)` maps to unknown " *
                "Distribution REZ identity `$(rez)`.",
            ),
        )
        return [rez]
    end
    direct = _isp2026_vre_rez_id(asset, keys(identity.by_id))
    direct !== nothing && return [direct]
    matches =
        [parent for parent in keys(trace_ids) if _isp2026_vre_matches_rez(asset, parent)]
    isempty(matches) && return String[]
    length(matches) == 1 || throw(
        ArgumentError(
            "2026 ISP utility-VRE trace asset `$(asset)` matches multiple split " *
            "REZ profile identities ($(join(sort(matches), ", "))).",
        ),
    )
    return trace_ids[only(matches)]
end

# The three supported Core scenarios model one `<SUB> SAT - Distributed Resources`
# solar candidate per subregion, each with its own `Distributed_Resources_<SUB>` trace.
# RefYear5000 is methodology-derived, not an alias of observed-weather traces.
# Distributed Resources Solar is distinct from DREZ and N0/V0 candidates; the latter
# have zero build in the released Core solar models. AEMO does not publish solved ODR
# build by candidate, so derive it from the published capacity layers:
#
#     DR capacity = subregion Utility-scale solar total
#                   - REZ-allocated capacity
#                   - Core-modelled non-REZ project capacity for that FY
#
# Evaluate project `Units * Max Capacity` immediately before the closing 1 July;
# the opening boundary creates project-sized false residuals. IASR maximum capacity
# is nameplate metadata, not modelled installed MW.
const _ISP26_DISTRIBUTED_SOLAR_SUBREGIONS = (
    "CNSW",
    "CQ",
    "CSA",
    "GG",
    "MEL",
    "NNSW",
    "NQ",
    "NSA",
    "SESA",
    "SEV",
    "SNSW",
    "SNW",
    "SQ",
    "TAS",
    "WNV",
)

# Keep distributed-resource profile keys aligned with their subregions.
const _ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS = Dict(
    "Distributed_Resources_CNSW" => "CNSW",
    "Distributed_Resources_CQ" => "CQ",
    "Distributed_Resources_CSA" => "CSA",
    "Distributed_Resources_GG" => "GG",
    "Distributed_Resources_MEL" => "MEL",
    "Distributed_Resources_NNSW" => "NNSW",
    "Distributed_Resources_NSA" => "NSA",
    "Distributed_Resources_SEV" => "SEV",
    "Distributed_Resources_SNSW" => "SNSW",
    "Distributed_Resources_SNW" => "SNW",
    "Distributed_Resources_SQ" => "SQ",
    "Distributed_Resources_TAS" => "TAS",
    "Distributed_Resources_WNV" => "WNV",
)

# NOTE: These exact SQ projects have no canonical IASR REZ, but their modelled
# MW is already present in the Core REZ solar totals. Subtracting them again
# creates the characteristic negative SQ residual. The future projects also
# carry Q8 OCLimit/ResourceLimit memberships in the released PLEXOS XML. Keep
# this as an exact released-source exception list; do not infer that every
# project with `REZ ID = Not Applicable` is embedded in a REZ.
const _ISP26_REZ_EMBEDDED_SOLAR_PROJECTS = Set([
    "MARYRSF1",
    "OAKEY1SF",
    "OAKEY2SF",
    "WARWSF1",
    "WARWSF2",
    "YARANSF1",
    "KINGASF1",
    "Punch's Creek Renewable Energy Solar Farm",
    "GUSF1",
])

# NOTE: 2026 ISP publishes WH for onshore REZ profiles and WFX (fixed) and WFL (floating) for
# offshore REZ profiles. The 2026 PLEXOS models allow both offshore kinds in V8 and V9 and only
# floating in N10 and N11, whose WFX objects point at the WFL trace. WM is a companion trace,
# not the schedule profile.
const _ISP26_WIND_REZ_TRACE_PATTERN = r"_(WH|WFL|WFX)(_|$)"

function _isp2026_vre_validate_profile_unit(
    value,
    table::DataFrame,
    row::Integer,
    source_label::AbstractString,
)
    unit = _isp_optional_text(value)
    unit === missing && return nothing
    lowercase(String(unit)) == ISP26_UTILITY_VRE_SOURCE_UNIT || throw(
        ArgumentError(
            "Source $(source_label) has unsupported utility-VRE trace unit `$(unit)` at " *
            "$(_isp_source_row(table, row)); expected `$(ISP26_UTILITY_VRE_SOURCE_UNIT)`.",
        ),
    )
    return nothing
end

"""Return `asset_key => (; generator, trace_key, technology)` for every named VRE station: its
PLEXOS generator, named by its IASR ID, and the trace stem `trace_by_generator` gives it."""
function _isp2026_vre_stations(inventory_rows, trace_by_generator::AbstractDict)
    stations = Dict{String,NamedTuple}()
    for record in inventory_rows
        haskey(trace_by_generator, record.asset_key) || throw(
            ArgumentError(
                "2026 ISP VRE station `$(record.asset_key)` has no PLEXOS `Rating` trace.",
            ),
        )
        stations[record.asset_key] = (
            generator = String(record.asset_key),
            trace_key = String(trace_by_generator[record.asset_key]),
            technology = record.technology,
        )
    end
    return stations
end

"""Return the trace file stem PLEXOS `Rating` names: the asset, and for solar its kind."""
_isp2026_vre_trace_stem(asset, technology::Symbol, trace_kind) =
    technology == :solar ? "$(asset)_$(trace_kind)" : String(asset)

"""Return the REZ IDs and distributed-solar key of one source trace, or `nothing` for a trace
that is neither."""
function _isp2026_vre_classify_trace_asset(
    asset::AbstractString,
    technology::Symbol,
    trace_kind::Union{Nothing,String},
    source::AbstractString,
    identity,
    split_trace_ids::AbstractDict,
)
    rez_ids = _isp2026_vre_trace_rez_ids(asset, identity, split_trace_ids)
    # Fixed (WFX) and floating (WFL) offshore traces keep separate profiles, matching the
    # targets from `_split_offshore_rez_targets`.
    offshore = technology == :wind ? match(r"_(WF[LX])(_|$)", asset) : nothing
    offshore === nothing || (rez_ids = ["$(rez)_$(offshore[1])" for rez in rez_ids])
    distributed =
        technology == :solar ?
        get(_ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS, asset, nothing) : nothing
    isempty(rez_ids) && distributed === nothing && return nothing
    if technology == :solar
        trace_kind in ("SAT", "FFP", "CST") || throw(
            ArgumentError(
                "Source $(source) has unsupported solar trace technology `$(trace_kind)`. ",
            ),
        )
        !isempty(rez_ids) &&
            trace_kind != _ISP26_SOLAR_REZ_TRACE_TECHNOLOGY &&
            return nothing
    elseif !isempty(rez_ids) && !occursin(_ISP26_WIND_REZ_TRACE_PATTERN, asset)
        return nothing
    end
    return (rez_ids = String.(rez_ids), distributed = distributed)
end

"""Return `(trace_key, rez_backed)` for each profile one source trace feeds: its stem when a
station in `station_keys` reads it, and its REZ or distributed-solar target."""
function _isp2026_vre_trace_profile_keys(
    asset::AbstractString,
    technology::Symbol,
    trace_kind::Union{Nothing,String},
    source::AbstractString,
    station_keys::AbstractSet,
    identity,
    split_trace_ids::AbstractDict,
)
    keys = Tuple{String,Bool}[]
    stem = _isp2026_vre_trace_stem(asset, technology, trace_kind)
    (stem, technology) in station_keys && push!(keys, (stem, false))
    classification = _isp2026_vre_classify_trace_asset(
        asset,
        technology,
        trace_kind,
        source,
        identity,
        split_trace_ids,
    )
    classification === nothing && return keys
    for rez in classification.rez_ids
        push!(keys, (rez, true))
    end
    classification.distributed === nothing || push!(keys, (String(asset), true))
    return keys
end

function _isp2026_vre_validate_trace_manifest(
    solar_traces::DataFrame,
    wind_traces::DataFrame,
    identity,
    split_trace_ids::AbstractDict,
    stations::AbstractDict,
    rez_targets::DataFrame,
    reference_year::Integer,
    target_years;
    financial_year_starts = nothing,
)
    station_keys =
        Set((station.trace_key, station.technology) for station in values(stations))
    profile_assets = Set{Tuple{String,Symbol}}()
    profile_rez = Set{Tuple{String,Symbol}}()
    for (table, technology, source) in (
        (solar_traces, :solar, :isp2026_solar_availability_traces),
        (wind_traces, :wind, :isp2026_wind_availability_traces),
    )
        _require_columns(table, (:source_file, :asset, :reference_year), String(source))
        technology == :solar && _require_columns(table, (:technology,), String(source))
        for row in axes(table, 1)
            Int(table[row, :reference_year]) == Int(reference_year) || continue
            asset_value = _isp_optional_text(table[row, :asset])
            asset_value === missing && throw(
                ArgumentError(
                    "Source $(source) file $(table[row, :source_file]) has no asset identity.",
                ),
            )
            asset = String(asset_value)
            trace_kind = technology == :solar ? String(table[row, :technology]) : nothing
            keys = _isp2026_vre_trace_profile_keys(
                asset,
                technology,
                trace_kind,
                String(source),
                station_keys,
                identity,
                split_trace_ids,
            )
            isempty(keys) && continue
            identity_key =
                (_isp2026_vre_trace_stem(asset, technology, trace_kind), technology)
            identity_key in profile_assets && throw(
                ArgumentError(
                    "2026 ISP availability trace manifest contains duplicate identity " *
                    "$(identity_key).",
                ),
            )
            push!(profile_assets, identity_key)
            for (key, rez_backed) in keys
                rez_backed && push!(profile_rez, (key, technology))
            end
        end
    end

    for (asset_key, station) in stations
        (station.trace_key, station.technology) in profile_assets || throw(
            ArgumentError(
                "2026 ISP VRE station `$(asset_key)` has no RefYear$(reference_year) " *
                "availability trace `$(station.trace_key)`.",
            ),
        )
    end

    requested_fys = _isp2026_vre_requested_fy_starts(financial_year_starts)
    for target in eachrow(rez_targets)
        requested_fys !== nothing &&
            !(Int(target.financial_year_start) in requested_fys) &&
            continue
        Float64(target.capacity_mw) > 0 || continue
        key = (String(target.rez), Symbol(target.technology))
        key in profile_rez || throw(
            ArgumentError(
                "2026 ISP positive REZ target $(key) at source row " *
                "$(target.source_row) has no RefYear$(reference_year) availability profile.",
            ),
        )
    end
    return nothing
end
