"""Materialize accepted solar and wind availability rows into the shared profile contract.
A station trace is keyed by its stem in `station_keys`, a REZ or distributed trace by its target."""
function _isp2026_vre_materialize_profiles(
    solar_traces,
    wind_traces,
    reference_year,
    station_keys,
    identity,
    split_trace_ids,
)
    profiles = _empty_utility_vre_profiles()
    profile_keys = Set{Tuple{String,Symbol,Date}}()
    profile_rez = Set{Tuple{String,Symbol}}()
    trace_tables = (
        (solar_traces, :solar, :isp2026_solar_availability_traces),
        (wind_traces, :wind, :isp2026_wind_availability_traces),
    )
    target_ref = Int(reference_year)
    for (table, technology, source) in trace_tables
        source_text = String(source)
        _require_columns(
            table,
            (:source_file, :source_row, :asset, :reference_year),
            source_text,
        )
        technology == :solar && _require_columns(table, (:technology,), source_text)
        unit_values = hasproperty(table, :source_unit) ? table[!, :source_unit] : nothing
        schema = nothing
        identities =
            Dict{Tuple{String,String,Union{Nothing,String}},Vector{Tuple{String,Bool}}}()
        for row in axes(table, 1)
            Int(table[row, :reference_year]) == target_ref || continue
            if unit_values !== nothing
                unit = _isp_optional_text(unit_values[row])
                unit === missing ||
                    lowercase(String(unit)) == ISP26_UTILITY_VRE_SOURCE_UNIT ||
                    throw(
                        ArgumentError(
                            "Source $(source_text) has unsupported utility-VRE trace unit `$(unit)` at " *
                            "$(_isp_source_row(table, row)); expected `$(ISP26_UTILITY_VRE_SOURCE_UNIT)`.",
                        ),
                    )
            end
            asset_value = _isp_optional_text(table[row, :asset])
            asset_value === missing && throw(
                ArgumentError(
                    "Source $(source) has a trace row without asset identity at " *
                    "$(_isp_source_row(table, row)).",
                ),
            )
            asset = String(asset_value)
            trace_kind = technology == :solar ? String(table[row, :technology]) : nothing
            resolved =
                get!(identities, (String(table[row, :source_file]), asset, trace_kind)) do
                    _isp2026_vre_trace_profile_keys(
                        asset,
                        technology,
                        trace_kind,
                        source_text,
                        station_keys,
                        identity,
                        split_trace_ids,
                    )
                end
            isempty(resolved) && continue
            schema === nothing && (schema = _utility_vre_profile_schema(table, source_text))
            parsed = _utility_vre_profile_row(schema, table, row, source_text)
            for (trace_key, rez_backed) in resolved
                key = (trace_key, technology, parsed.date)
                key in profile_keys && throw(
                    ArgumentError(
                        "2026 ISP utility-VRE traces contain duplicate profile identity $(key). ",
                    ),
                )
                push!(profile_keys, key)
                rez_backed && push!(profile_rez, (trace_key, technology))
                _push_utility_vre_profile!(profiles, trace_key, technology, parsed)
            end
        end
    end
    return profiles, profile_rez
end

function _isp2026_vre_finalize_profiles!(
    profiles,
    profile_rez,
    target_years,
    rez_targets,
    identity,
    subregion_values,
    inventory_rows,
    stations,
)
    if target_years !== nothing
        requested_years = Set(Int.(target_years))
        for group in groupby(profiles, [:trace_key, :technology]; sort = false)
            observed_years = Set(year.(group.date))
            missing_years = sort!(collect(setdiff(requested_years, observed_years)))
            isempty(missing_years) || throw(
                ArgumentError(
                    "2026 ISP utility-VRE trace `$(group[1, :trace_key])` " *
                    "($(group[1, :technology])) has no availability rows for requested " *
                    "target year(s) $(missing_years).",
                ),
            )
        end
    end

    # A profile-backed REZ can have no published REZ-capacity row. A zero-MW row exposes
    # the profile to the shared scheduler without inventing capacity.
    existing_rez_keys = Set(
        (
            Int(row.scenario),
            Int(row.financial_year_start),
            String(row.subregion),
            String(row.rez),
            Symbol(row.technology),
        ) for row in eachrow(rez_targets)
    )
    for (rez, rez_technology) in profile_rez
        haskey(identity.by_id, rez) || continue
        rez_subregion = identity.by_id[rez].subregion
        for scenario_key in keys(subregion_values)
            scenario, fy, target_subregion, target_technology = scenario_key
            target_subregion == rez_subregion && target_technology == rez_technology ||
                continue
            key = (scenario, fy, rez_subregion, rez, rez_technology)
            key in existing_rez_keys && continue
            push!(existing_rez_keys, key)
            push!(
                rez_targets,
                (scenario, fy, rez_subregion, rez, rez_technology, 0.0, missing, true),
            )
        end
    end

    # Every named station, built or not, takes its PLEXOS `Rating` trace. One not yet
    # built has no static MW; its PLEXOS MW per FY comes from `existing_capacity_by_fy`.
    existing_assets = _empty_utility_vre_existing_assets()
    for record in inventory_rows
        trace_key = stations[record.asset_key].trace_key
        _push_utility_vre_asset!(
            existing_assets,
            record,
            trace_key,
            coalesce(record.capacity_mw, 0.0),
        )
    end
    return existing_assets
end

function _isp2026_select_utility_vre_odp(rows::DataFrame)::DataFrame
    selected = select_isp2026_odp(rows)
    hasproperty(selected, :Technology) || throw(
        ArgumentError("2026 ISP utility-VRE ODP selection requires a `Technology` column."),
    )
    allowed = Set(entry.odp_technology for entry in ISP26_VRE_CROSSWALK)
    # REZ Generation Capacity uses `Solar` and `Offshore Wind`; Capacity uses
    # `Utility-scale solar` and `Offshore wind`.
    occursin("REZ", uppercase(join(names(selected)))) &&
        push!(allowed, "Solar", "Offshore Wind")
    return selected[in.(String.(selected[!, :Technology]), Ref(allowed)), :]
end

"""Return the utility-VRE aggregate identities of the static Generator output, each of which must
be active and name an existing Bus subregion. REZ-resolution output (an `id_rez` column) keeps only
the `LSPV_<bus>`/`WIND_<bus>` rows, leaving out its `LSPV_<REZ>`/`WIND_<REZ>` pieces."""
function _isp2026_utility_vre_aggregate_ids(ts::ParseISPtimeStatic)::DataFrame
    generators = ts.gen
    if hasproperty(generators, :id_rez)
        aggregate_names = Set(
            "$(prefix)_$(bus)" for prefix in ("LSPV", "WIND") for
            bus in String.(ts.bus.name)
        )
        generators = generators[in.(String.(generators.name), Ref(aggregate_names)), :]
    end
    rows = _utility_vre_aggregate_ids(Pair.(generators.name, generators.id_gen))
    bus_subregions = Set(String.(ts.bus.name))
    active = Dict(String(row.name) => row.active for row in eachrow(ts.gen))
    for row in eachrow(rows)
        row.subregion in bus_subregions || throw(
            ArgumentError(
                "2026 ISP utility-VRE Generator identity `$(row.asset_key)` references " *
                "unknown Bus subregion `$(row.subregion)`.",
            ),
        )
        active[row.asset_key] === true || throw(
            ArgumentError(
                "2026 ISP utility-VRE Generator identity `$(row.asset_key)` is not active.",
            ),
        )
    end
    return rows
end

_isp2026_vre_outlooks(tables, scenarios) =
    Dict(Int(id) => _isp2026_select_utility_vre_odp(tables[id]) for id in scenarios)

function _isp2026_vre_core_inputs(
    core_capacity,
    core_rez_capacity,
    aggregate_ids,
    core_model_capacity,
)
    _isp2026_validate_odp_tables(
        core_capacity,
        "isp2026_core_capacity_outlook";
        location = "Subregion",
    )
    _isp2026_validate_odp_tables(
        core_rez_capacity,
        "isp2026_core_rez_generation_capacity";
        location = "REZ",
    )
    aggregate_keys = _utility_vre_aggregate_keys(aggregate_ids)
    subregion_values, subregion_targets, target_buckets =
        _utility_vre_subregion_targets(core_capacity, aggregate_keys)
    indexes = Dict{Tuple,Tuple}()
    function model_capacity_index(scenarios)
        return get!(indexes, Tuple(scenarios)) do
            _isp2026_core_model_capacity_index(core_model_capacity, scenarios)
        end
    end
    return (;
        core_rez_capacity,
        aggregate_ids,
        core_model_capacity,
        subregion_values,
        subregion_targets,
        target_buckets,
        model_capacity_index,
    )
end

"""Normalise 2026 utility solar/wind for `populate_utility_vre_pmax_schedule!` using literal `CDP4 (ODP)` and `:solar`/`:wind` technologies.
Preserve MW/fraction units and source-row provenance; `aggregate_ids` supplies existing shared Generator identities.
REZ ID overrides conflicting REZ Location; the verified Guthries Gap subregion correction applies only to that source identity."""
function normalize_isp2026_utility_vre_inputs(
    inventory::DataFrame,
    core_capacity::AbstractDict{<:Integer,<:DataFrame},
    core_rez_capacity::AbstractDict{<:Integer,<:DataFrame},
    rez_identity::DataFrame,
    solar_traces::DataFrame,
    wind_traces::DataFrame,
    aggregate_ids::DataFrame;
    core_model_capacity::AbstractDict,
    offshore_limits::AbstractDict,
    kwargs...,
)
    core = _isp2026_vre_core_inputs(
        core_capacity,
        core_rez_capacity,
        aggregate_ids,
        core_model_capacity,
    )
    return _normalize_isp2026_utility_vre_inputs(
        inventory,
        core,
        rez_identity,
        solar_traces,
        wind_traces;
        offshore_limits,
        kwargs...,
    )
end

"""Return the 2026 utility-VRE REZ split aliases, REZ identity, REZ targets before the
distributed-solar census, and inventory context. Trace tables supply file names only."""
function _isp2026_vre_rez_targets(
    inventory,
    core,
    rez_identity,
    solar_traces,
    wind_traces;
    offshore_limits::AbstractDict,
)
    split_aliases =
        _isp2026_vre_rez_split_aliases(core.core_rez_capacity, solar_traces, wind_traces)
    identity = _isp2026_vre_rez_identity(
        rez_identity;
        aliases = split_aliases.ids,
        alias_names = split_aliases.names,
        alias_subregions = split_aliases.subregions,
        replace_parents = split_aliases.replace_parents,
    )
    rez_targets = _utility_vre_rez_targets(
        core.core_rez_capacity,
        identity,
        split_aliases,
        core.subregion_values;
        distributed_profiles = _ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS,
    )
    rez_targets = _split_offshore_rez_targets(rez_targets, offshore_limits)
    inventory_context =
        _isp2026_vre_inventory_context(inventory, identity, core.target_buckets)
    return (; split_aliases, identity, rez_targets, inventory_context)
end

function _normalize_isp2026_utility_vre_inputs(
    inventory,
    core,
    rez_identity,
    solar_traces,
    wind_traces;
    reference_year::Integer = 2011,
    preflight_only::Bool = false,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    financial_year_starts = nothing,
    offshore_limits::AbstractDict,
    trace_by_generator::AbstractDict,
)
    financial_year_starts =
        _isp2026_vre_financial_year_starts(financial_year_starts, target_years)
    reference_year > 0 || throw(ArgumentError("reference_year must be positive."))
    core_rez_capacity = core.core_rez_capacity
    (; split_aliases, identity, rez_targets, inventory_context) = _isp2026_vre_rez_targets(
        inventory,
        core,
        rez_identity,
        solar_traces,
        wind_traces;
        offshore_limits,
    )
    subregion_values = core.subregion_values
    stations = _isp2026_vre_stations(inventory_context.inventory_rows, trace_by_generator)
    # Reconciliation mutates targets; each weather pass owns its rows.
    subregion_targets = copy(core.subregion_targets)

    # Derive distributed-solar targets before manifest validation so positive residuals
    # must prove that their own trace exists during preflight.
    requested_fys =
        financial_year_starts === nothing ? nothing : Set(Int.(financial_year_starts))
    distributed_solar_census = _isp2026_apply_distributed_solar_targets!(
        subregion_targets,
        rez_targets,
        subregion_values,
        core_rez_capacity,
        inventory_context.inventory_rows,
        core.model_capacity_index,
        requested_fys,
    )
    if preflight_only
        _isp2026_vre_validate_trace_manifest(
            solar_traces,
            wind_traces,
            identity,
            split_aliases.trace_ids,
            stations,
            rez_targets,
            reference_year,
            requested_fys,
        )
        return nothing
    end

    station_keys =
        Set((station.trace_key, station.technology) for station in values(stations))
    profiles, profile_rez = _isp2026_vre_materialize_profiles(
        solar_traces,
        wind_traces,
        reference_year,
        station_keys,
        identity,
        split_aliases.trace_ids,
    )
    existing_assets = _isp2026_vre_finalize_profiles!(
        profiles,
        profile_rez,
        target_years,
        rez_targets,
        identity,
        subregion_values,
        inventory_context.inventory_rows,
        stations,
    )

    # NOTE: The IASR `Maximum capacity` in `existing_assets` and the Core subregion totals
    # disagree on existing fleet MW after the base year. Core counts each existing asset at
    # its PLEXOS capacity (`Units` times `Max Capacity`) at the end of each financial year,
    # for example SEV Bald Hills is 106.6 MW in the IASR and 106.0 MW in PLEXOS and Core.
    # The Core 2025-26 base-year column follows the IASR, but no schedule uses that year.
    # 112 of 187 existing 2026 wind and solar assets differ between the two bases.
    existing_capacity_by_fy = _isp_existing_vre_model_capacity(
        core.core_model_capacity,
        Dict{String,String}(station.generator => key for (key, station) in stations),
    )

    return (
        aggregate_ids = core.aggregate_ids,
        existing_assets = existing_assets,
        existing_capacity_by_fy = existing_capacity_by_fy,
        subregion_targets = subregion_targets,
        rez_targets = rez_targets,
        profiles = profiles,
        provenance = (
            rez_location_mismatches = inventory_context.rez_location_mismatches,
            distributed_solar_census = distributed_solar_census,
        ),
    )
end

function _prepare_isp2026_utility_vre_static_sources(
    root,
    scenarios,
    target_years;
    core_outlooks,
    financial_year_starts = nothing,
)
    financial_year_starts =
        _isp2026_vre_financial_year_starts(financial_year_starts, target_years)
    static_sources = _isp2026_prepare_static_sources(root; core_outlooks)
    scenario_ids = Int.(scenarios)
    inventory_iasr, inventory_station, inventory_technology =
        _isp2026_vre_inventory_columns(static_sources.inventory)
    vre_model_names = Set{String}()
    for row in axes(static_sources.inventory, 1)
        crosswalk = _isp2026_vre_inventory_crosswalk(
            static_sources.inventory[row, inventory_technology],
        )
        crosswalk === nothing && continue
        # Solar matches its PLEXOS object by IASR ID or station name; wind by IASR ID.
        columns =
            crosswalk.schedule_technology == :solar ? (inventory_iasr, inventory_station) :
            (inventory_iasr,)
        for column in columns
            value = _isp_optional_text(static_sources.inventory[row, column])
            value === missing || push!(vre_model_names, String(value))
        end
    end
    core_model_capacity = Dict{Int,DataFrame}()
    for scenario_id in scenario_ids
        financial_years = _isp2026_requested_vre_financial_years(
            static_sources.core_capacity[scenario_id],
            "isp2026_core_capacity_outlook";
            requested_financial_years = financial_year_starts,
        )
        core_model_capacity[scenario_id] = _isp_read_model_vre_capacity(
            _isp_model_path(root, ISP26(), scenario_id),
            scenario_id,
            financial_years,
            vre_model_names;
            name_pattern = r"^[A-Z]+ SAT - Distributed Resources Area\d+$",
        )
    end
    return merge(
        static_sources,
        (
            rez_identity = read_isp2026_renewable_energy_zones(
                static_sources.workbooks.inputs,
            ),
            core_model_capacity = core_model_capacity,
            trace_by_generator = ISP26_VRE_RATING_TRACES,
        ),
    )
end

function _prepare_isp2026_utility_vre_source_inputs(
    root::AbstractString,
    scenarios::AbstractVector{<:Integer},
    reference_year::Integer,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing;
    core_outlooks = nothing,
    static_sources = nothing,
    financial_year_starts = nothing,
)
    financial_year_starts =
        _isp2026_vre_financial_year_starts(financial_year_starts, target_years)
    static_sources =
        static_sources === nothing ?
        _prepare_isp2026_utility_vre_static_sources(
            root,
            scenarios,
            target_years;
            core_outlooks,
            financial_year_starts,
        ) : static_sources
    source_years =
        reference_year == 5000 ? _isp_reftrace_source_years(ISP26(), target_years, :solar) :
        [reference_year]
    cached =
        reference_year == 5000 && all(
            isfile(_isp_reftrace_cache_path(root, ISP26(), family, y)) for
            family in (:solar, :wind) for y in target_years
        )
    manifests = Dict{Symbol,DataFrame}()
    for (family, source_id, metadata) in (
        (:solar, :solar_availability_traces, _isp2026_solar_trace_filename_metadata),
        (:wind, :wind_availability_traces, _isp2026_wind_trace_filename_metadata),
    )
        if cached
            columns =
                family == :solar ?
                [:source_file, :asset, :technology, :source_reference_year] :
                [:source_file, :asset, :source_reference_year]
            tables = [
                _read_isp_reftrace_cache(
                    _isp_reftrace_cache_path(root, ISP26(), family, y);
                    columns,
                ) for y in target_years
            ]
            manifest = unique(vcat(tables...))
            rename!(manifest, :source_reference_year => :reference_year)
            # A RefYear5000 wind row keeps its weather year but lives in the RefYear5000 folder.
            manifest.path = [
                joinpath(
                    root,
                    "Traces",
                    "$(family)_$(metadata(file).reference_year)",
                    file,
                ) for file in manifest.source_file
            ]
            manifests[family] = manifest
        else
            manifests[family] = vcat(
                [
                    _isp2026_availability_manifest(
                        root,
                        source_id,
                        metadata;
                        reference_year = ref,
                    ) for ref in source_years
                ]...,
            )
        end
    end
    solar_manifest, wind_manifest = manifests[:solar], manifests[:wind]
    return merge(
        static_sources,
        (
            solar_trace_manifest = solar_manifest,
            wind_trace_manifest = wind_manifest,
            solar_trace_files = String.(solar_manifest.path),
            wind_trace_files = String.(wind_manifest.path),
            target_years = target_years === nothing ? nothing : Int.(target_years),
            financial_year_starts = financial_year_starts,
        ),
    )
end

"""Return the REZ-resolution pieces, one row per named station and per REZ target, of the 2026
utility-VRE aggregates in `aggregate_keys` (`LSPV_<subregion>`, `WIND_<subregion>`). Columns
are `aggregate`, `asset_key`, `kind` (`:station` or `:rez`), `rez` (published REZ ID, `missing`
outside a REZ), and `capacity_mw` (IASR MW for an existing station, else zero). REZ identities
follow the registered RefYear5000 trace file names, shared by every reference year, so they
work without the RefYear5000 traces on disk."""
function _isp2026_utility_vre_pieces(
    root::AbstractString,
    static_sources,
    aggregate_keys::AbstractVector{<:AbstractString},
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    aggregates =
        _utility_vre_aggregate_ids(Pair.(aggregate_keys, eachindex(aggregate_keys)))
    core = _isp2026_vre_core_inputs(
        _isp2026_vre_outlooks(static_sources.core_capacity, scenarios),
        _isp2026_vre_outlooks(static_sources.core_rez_capacity, scenarios),
        aggregates,
        Dict{Int,DataFrame}(),
    )
    (; rez_targets, inventory_context) = _isp2026_vre_rez_targets(
        _isp2026_static_canonical_inventory(static_sources.inventory),
        core,
        read_isp2026_renewable_energy_zones(static_sources.workbooks.inputs),
        _isp2026_availability_manifest(
            root,
            :solar_availability_traces,
            _isp2026_solar_trace_filename_metadata;
            files = _isp2026_registered_availability_files(
                root,
                :solar_availability_traces,
            ),
        ),
        _isp2026_availability_manifest(
            root,
            :wind_availability_traces,
            _isp2026_wind_trace_filename_metadata;
            files = _isp2026_registered_availability_files(root, :wind_availability_traces),
        );
        offshore_limits = _isp_offshore_build_limits(root, ISP26(), scenarios),
    )
    pieces = DataFrame(
        aggregate = String[],
        asset_key = String[],
        kind = Symbol[],
        rez = Union{Missing,String}[],
        capacity_mw = Float64[],
    )
    for record in inventory_context.inventory_rows
        push!(
            pieces,
            (
                "$(_utility_vre_prefix(Symbol(record.technology)))_$(record.subregion)",
                String(record.asset_key),
                :station,
                record.rez === missing ? missing : String(record.rez),
                coalesce(record.capacity_mw, 0.0),
            ),
        )
    end
    for row in eachrow(unique(rez_targets, [:subregion, :technology, :rez]))
        target = String(row.rez)
        # Offshore targets split one published REZ into fixed (`_WFX`) and floating (`_WFL`)
        # rows; distributed-solar targets lie outside any REZ.
        rez =
            haskey(_ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS, target) ? missing :
            replace(target, r"_(WFX|WFL)$" => "")
        push!(
            pieces,
            (
                "$(_utility_vre_prefix(Symbol(row.technology)))_$(row.subregion)",
                _utility_vre_piece_key(:rez, target, row.technology),
                :rez,
                rez,
                0.0,
            ),
        )
    end
    allunique(pieces.asset_key) ||
        throw(ArgumentError("2026 utility-VRE pieces have duplicate asset keys."))
    clash = intersect(Set(pieces.asset_key), Set(String.(aggregate_keys)))
    isempty(clash) || throw(
        ArgumentError("2026 utility-VRE pieces reuse subregion aggregate keys $(clash)."),
    )
    return pieces
end

function load_isp2026_utility_vre_schedule_inputs(
    root::AbstractString,
    ts::ParseISPtimeStatic,
    scenarios::AbstractVector{<:Integer};
    reference_year::Integer,
    target_years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    vre_sources = nothing,
    financial_year_starts = nothing,
    offshore_limits::AbstractDict,
)::NamedTuple
    isempty(scenarios) && throw(ArgumentError("scenarios must not be empty."))
    scenario_ids = Int.(scenarios)
    allunique(scenario_ids) ||
        throw(ArgumentError("scenarios must contain unique scenario IDs."))
    foreach(isp2026_scenario_label, scenario_ids)
    aggregate_ids = _isp2026_utility_vre_aggregate_ids(ts)

    vre_sources =
        vre_sources === nothing ?
        _prepare_isp2026_utility_vre_source_inputs(
            root,
            scenario_ids,
            reference_year,
            target_years;
            financial_year_starts,
        ) : vre_sources
    requested_years =
        target_years === nothing ? vre_sources.target_years : Int.(target_years)
    preflight_years = get(vre_sources, :financial_year_starts, nothing)
    financial_year_starts = _isp2026_vre_financial_year_starts(
        financial_year_starts === nothing ? preflight_years : financial_year_starts,
        requested_years,
    )
    inventory = _isp2026_static_canonical_inventory(vre_sources.inventory)
    core = _isp2026_vre_core_inputs(
        _isp2026_vre_outlooks(vre_sources.core_capacity, scenario_ids),
        _isp2026_vre_outlooks(vre_sources.core_rez_capacity, scenario_ids),
        aggregate_ids,
        vre_sources.core_model_capacity,
    )
    rez_identity = vre_sources.rez_identity
    refs =
        reference_year == 5000 ?
        _isp_reftrace_source_years(ISP26(), vre_sources.target_years, :solar) :
        [reference_year]
    for ref in refs
        _normalize_isp2026_utility_vre_inputs(
            inventory,
            core,
            vre_sources.rez_identity,
            filter(:reference_year => ==(ref), vre_sources.solar_trace_manifest),
            filter(:reference_year => ==(ref), vre_sources.wind_trace_manifest);
            reference_year = ref,
            preflight_only = true,
            target_years = vre_sources.target_years,
            financial_year_starts = preflight_years,
            offshore_limits,
            vre_sources.trace_by_generator,
        )
    end
    solar_traces = read_isp2026_solar_availability_traces(
        root;
        reference_year = reference_year,
        target_years = requested_years,
        files = vre_sources.solar_trace_files,
        cache = reference_year == 5000,
    )
    wind_traces = read_isp2026_wind_availability_traces(
        root;
        reference_year = reference_year,
        target_years = requested_years,
        files = vre_sources.wind_trace_files,
        cache = reference_year == 5000,
    )

    return _normalize_isp2026_utility_vre_inputs(
        inventory,
        core,
        rez_identity,
        solar_traces,
        wind_traces;
        reference_year = reference_year,
        target_years = requested_years,
        financial_year_starts,
        offshore_limits,
        vre_sources.trace_by_generator,
    )
end

_isp2026_bind_vre_pieces(::Nothing, generator_ids) = nothing
_isp2026_bind_vre_pieces(pieces::DataFrame, generator_ids) =
    transform(pieces, :asset_key => ByRow(key -> Int(generator_ids[key])) => :id_gen)
