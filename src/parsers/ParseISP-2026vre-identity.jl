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

function _isp2026_requested_vre_financial_years(
    table::DataFrame,
    label::AbstractString;
    requested_financial_years = nothing,
)
    available = _core_outlook_fy_starts(table, label)
    requested_financial_years === nothing && return available
    requested = Set(Int.(requested_financial_years))
    return [fy for fy in available if fy in requested]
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
                _isp2026_vre_matches_rez(asset, child) || continue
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
    virtual_ids =
        intersect(observed, union(trace_children, keys(_ISP26_REZ_SPLIT_SUBREGIONS)))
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
    function record_name!(name, id)
        name === missing && return
        text = String(name)
        if haskey(by_name, text)
            push!(ambiguous_names, text)
            delete!(by_name, text)
        elseif !(text in ambiguous_names)
            by_name[text] = String(id)
        end
    end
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
        name = name === missing ? missing : String(name)
        record_name!(name, id)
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
        name = name === missing ? missing : String(name)
        by_id[alias] = (
            subregion = get(alias_subregions, alias, by_id[parent].subregion),
            name = name,
            source_row = missing,
        )
        record_name!(name, alias)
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

function _isp2026_vre_trace_rez_ids(asset::AbstractString, identity, trace_ids)
    function single_match(matches, label)
        isempty(matches) && return nothing
        length(matches) == 1 && return only(matches)
        throw(
            ArgumentError(
                "2026 ISP utility-VRE trace asset `$(asset)` matches multiple " *
                "$(label) ($(join(sort(matches), ", "))).",
            ),
        )
    end
    distribution_matches = [
        rez for (prefix, rez) in _ISP26_DISTRIBUTION_REZ_TRACE_IDS if
        asset == prefix || startswith(asset, "$(prefix)_")
    ]
    distribution_rez = single_match(distribution_matches, "Distribution REZ identities")
    if distribution_rez !== nothing
        haskey(identity.by_id, distribution_rez) || throw(
            ArgumentError(
                "2026 ISP utility-VRE trace asset `$(asset)` maps to unknown " *
                "Distribution REZ identity `$(distribution_rez)`.",
            ),
        )
        return [distribution_rez]
    end
    direct_matches = [
        String(rez) for
        rez in keys(identity.by_id) if _isp2026_vre_matches_rez(asset, String(rez))
    ]
    direct = single_match(direct_matches, "REZ identities")
    direct !== nothing && return [direct]
    split_matches =
        [parent for parent in keys(trace_ids) if _isp2026_vre_matches_rez(asset, parent)]
    parent = single_match(split_matches, "split REZ profile identities")
    return parent === nothing ? String[] : trace_ids[parent]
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

# AEMO ships `Distributed_Resources_<SUB>_SAT` traces for all 15 subregions, but NQ and
# SESA are omitted because REZ capacity covers their Core solar with no material
# distributed-solar residual.
const _ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS = Dict(
    "Distributed_Resources_$(sub)" => sub for
    sub in _ISP26_DISTRIBUTED_SOLAR_SUBREGIONS if !(sub in ("NQ", "SESA"))
)

# NOTE: Some AEMO 2026 traces have fractions above 1.0, such as 1.001 in
# `Bomen_SAT_RefYear2017.csv` (source row 2743, half-hour 20) and up to about 1.048941 in
# REZ CST traces. The fractions are kept as AEMO publishes them and are not clipped to 1.0.
# A fraction above 1.0 is either an error in the AEMO trace or a sign that the aggregate's
# VRE mix does not match its traces after thinning, which is worth investigating rather
# than hiding.
const ISP26_UTILITY_VRE_SOURCE_UNIT = "fraction"

const _ISP26_SOLAR_REZ_TRACE_TECHNOLOGY = "SAT"

# NOTE: 2026 ISP publishes WH for onshore REZ profiles and WFX (fixed) and WFL (floating) for
# offshore REZ profiles. The 2026 PLEXOS models allow both offshore kinds in V8 and V9 and only
# floating in N10 and N11, whose WFX objects point at the WFL trace. WM is a companion trace,
# not the schedule profile.
const _ISP26_WIND_REZ_TRACE_PATTERN = r"_(WH|WFL|WFX)(_|$)"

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
    rez_ids = _isp2026_vre_trace_rez_ids(asset, identity, split_trace_ids)
    # Fixed (WFX) and floating (WFL) offshore traces keep separate profiles, matching the
    # targets from `_split_offshore_rez_targets`.
    offshore = technology == :wind ? match(r"_(WF[LX])(_|$)", asset) : nothing
    offshore === nothing || (rez_ids = ["$(rez)_$(offshore[1])" for rez in rez_ids])
    distributed =
        technology == :solar ?
        get(_ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS, asset, nothing) : nothing
    isempty(rez_ids) && distributed === nothing && return keys
    if technology == :solar
        trace_kind in ("SAT", "FFP", "CST") || throw(
            ArgumentError(
                "Source $(source) has unsupported solar trace technology `$(trace_kind)`. ",
            ),
        )
        !isempty(rez_ids) && trace_kind != _ISP26_SOLAR_REZ_TRACE_TECHNOLOGY && return keys
    elseif !isempty(rez_ids) && !occursin(_ISP26_WIND_REZ_TRACE_PATTERN, asset)
        return keys
    end
    for rez in rez_ids
        push!(keys, (String(rez), true))
    end
    distributed === nothing || push!(keys, (String(asset), true))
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
    requested_fys,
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

_isp2026_without_rez_pieces(rows::DataFrame, ::Nothing) = rows
_isp2026_without_rez_pieces(rows::DataFrame, pieces::DataFrame) =
    rows[.!in.(String.(rows.asset_key), Ref(Set(String.(pieces.asset_key)))), :]

"""
Replace each utility-VRE aggregate row with its REZ-resolution `pieces` rows plus the aggregate itself as the subregion remainder. A station takes its IASR MW as static `capacity`/`pmax`, and REZ and remainder rows take zero, so the static MW of each group equals its aggregate's.
"""
function _isp2026_rez_vre_generator_rows(
    aggregates::DataFrame,
    pieces::DataFrame,
    catalogue::DataFrame,
)::DataFrame
    unknown = setdiff(Set(pieces.aggregate), Set(String.(aggregates.asset_key)))
    isempty(unknown) || throw(
        ArgumentError("2026 utility-VRE pieces reference unknown aggregates $(unknown)."),
    )
    names = Dict(String(row.asset_key) => String(row.name) for row in eachrow(catalogue))
    rows = similar(aggregates, 0)
    for aggregate in eachrow(aggregates)
        key = String(aggregate.asset_key)
        members = pieces[pieces.aggregate .== key, :]
        station_mw = sum(members.capacity_mw; init = 0.0)
        abs(station_mw - Float64(aggregate.pmax)) <= _MW_MWH_TOLERANCE || throw(
            ArgumentError(
                "2026 utility-VRE stations of `$(key)` total $(station_mw) MW, but the " *
                "aggregate has $(aggregate.pmax) MW.",
            ),
        )
        values = NamedTuple(aggregate)
        for piece in eachrow(members)
            push!(
                rows,
                merge(
                    values,
                    (
                        asset_key = piece.asset_key,
                        name = piece.kind == :station ? names[piece.asset_key] :
                               piece.asset_key,
                        alias = piece.asset_key,
                        capacity = piece.capacity_mw,
                        pmax = piece.capacity_mw,
                    ),
                ),
            )
        end
        push!(rows, merge(values, (capacity = 0.0, pmax = 0.0)))
    end
    return rows
end
