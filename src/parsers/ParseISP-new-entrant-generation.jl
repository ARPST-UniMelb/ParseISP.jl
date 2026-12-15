"""Shared thermal unit arithmetic and normalised Generator preparation."""

_thermal_round_units_half_up(units::Real) =
    floor(Int, max(0.0, Float64(units)) + 0.5 + _RATIO_TOLERANCE)

"""Return whole `large` and `small` units for non-negative thermal MW. With both sizes
enabled, take as many large units as fit and round the small remainder half up; with one
size, round half up."""
function _thermal_unitize_increment(
    mw::Float64,
    large_mw::Float64,
    small_mw::Float64;
    large_enabled::Bool,
    small_enabled::Bool,
)
    if large_enabled && small_enabled
        # MW within the MW tolerance below a whole large unit fills that unit.
        large = floor(Int, (mw + _MW_MWH_TOLERANCE) / large_mw)
        return (
            large = large,
            small = _thermal_round_units_half_up((mw - large * large_mw) / small_mw),
        )
    end
    large_enabled && return (large = _thermal_round_units_half_up(mw / large_mw), small = 0)
    small_enabled && return (large = 0, small = _thermal_round_units_half_up(mw / small_mw))
    mw == 0 || throw(ArgumentError("Positive thermal MW has no enabled unit size."))
    return (large = 0, small = 0)
end

"""Unitise each `(scenario_id, region, subregion, core_technology)` series of cumulative
residual MW into whole units of its source candidates.
`pool(row)` returns one residual row's candidates as `technology => candidate`, each with
`unit_size_mw`, `asset_keys`, `source_rows`, and `max_units_built` (`Inf` without a source
limit), plus `candidate_keys` when `candidate_identities` is given. A candidate with
`max_units_built` 0 takes no units.
Units never decrease and keep their source size, so represented MW differs from the
residual by whole-unit rounding. A series that is zero in every year needs no pool, and rows
with no cumulative units are omitted."""
function _thermal_odp_integerisation_table(
    residual::DataFrame,
    pool::Function;
    candidate_identities = nothing,
)
    tolerance = _MW_MWH_TOLERANCE
    rows = NamedTuple[]
    keys_ = [:scenario_id, :region, :subregion, :core_technology]
    for group in groupby(sort(residual, [keys_; :financial_year]), keys_)
        all(abs(value) <= tolerance for value in group.residual_mw) && continue
        sizes = Dict(tech => c.unit_size_mw for (tech, c) in pool(first(group)))
        technologies = sort!(collect(keys(sizes)); by = tech -> -sizes[tech])
        large, small = first(technologies), last(technologies)
        counts = Dict(tech => 0 for tech in technologies)
        previous = 0.0
        for source in eachrow(group)
            context = "$(Tuple(source[keys_])), FY $(source.financial_year)"
            target = Float64(source.residual_mw)
            isfinite(target) && target >= -tolerance || throw(
                ArgumentError("Negative thermal residual $(target) MW for $(context)."),
            )
            target = max(target, 0.0)
            target >= previous - tolerance || throw(
                ArgumentError(
                    "Thermal residual decreases for $(context): previous $(previous) MW, " *
                    "current $(target) MW; in-horizon New Entrant retirement is not supported.",
                ),
            )
            candidates = pool(source)
            represented = sum(counts[tech] * sizes[tech] for tech in technologies)
            required = target - represented
            required = required <= tolerance ? 0.0 : required
            units = _thermal_unitize_increment(
                required,
                sizes[large],
                sizes[small];
                large_enabled = candidates[large].max_units_built > 0,
                small_enabled = small != large && candidates[small].max_units_built > 0,
            )
            increments = Dict(large => units.large)
            small == large || (increments[small] = units.small)
            mergewith!(+, counts, increments)
            represented = sum(counts[tech] * sizes[tech] for tech in technologies)
            for tech in technologies
                candidate, count = candidates[tech], counts[tech]
                count <= candidate.max_units_built || throw(
                    ArgumentError(
                        "Thermal candidate $(candidate.asset_keys) reaches $(count) units for " *
                        "$(context), above its Max Units Built $(candidate.max_units_built).",
                    ),
                )
                count == 0 && continue
                if candidate_identities !== nothing
                    key = (Int(source.scenario_id), String(source.subregion), tech)
                    get!(candidate_identities, key) do
                        _thermal_candidate_identity(candidate.candidate_keys, key...)
                    end
                end
                push!(
                    rows,
                    merge(
                        NamedTuple(source),
                        (
                            candidate_technology = tech,
                            candidate_asset_keys = candidate.asset_keys,
                            candidate_source_rows = candidate.source_rows,
                            unit_size_mw = sizes[tech],
                            target_delta_mw = target - previous,
                            required_mw = required,
                            integer_units = increments[tech],
                            cumulative_integer_units = count,
                            cumulative_represented_mw = count * sizes[tech],
                            represented_residual_mw = represented,
                            residual_rounding_error_mw = represented - target,
                        ),
                    ),
                )
            end
            previous = target
        end
    end
    isempty(rows) && return residual[1:0, :]
    return sort!(DataFrame(rows), [keys_; :candidate_technology; :financial_year])
end

function _thermal_candidate_identity(candidate_keys, scenario, subregion, technology)
    isempty(candidate_keys) && throw(
        ArgumentError(
            "Thermal integerisation has no canonical source catalogue candidate " *
            "for scenario $(scenario), $(subregion)/$(technology).",
        ),
    )
    generic_keys = filter(key -> startswith(key, "$(subregion) "), candidate_keys)
    return length(generic_keys) == 1 ? only(generic_keys) :
           length(candidate_keys) == 1 ? only(candidate_keys) :
           throw(
        ArgumentError(
            "Thermal integerisation has no unique generic source catalogue " *
            "candidate for scenario $(scenario), $(subregion)/$(technology); found " *
            "$(join(candidate_keys, ", ")).",
        ),
    )
end

function _thermal_prepare_generator_events(
    integerisation::DataFrame;
    scenarios = nothing,
    candidate_identities = nothing,
    canonical_asset_keys = String[],
)
    isempty(integerisation) && return Dict{Tuple{Int,String},Any}(),
    scenarios === nothing ? Int[] : sort!(Int.(collect(scenarios)))
    _require_columns(
        integerisation,
        (
            :scenario_id,
            :subregion,
            :candidate_technology,
            :candidate_asset_keys,
            :availability_date,
            :cumulative_integer_units,
            :core_source_row,
        ),
        "Thermal integerisation unit events",
    )
    valid_scenarios = scenarios === nothing ? nothing : Set(Int.(scenarios))
    selected =
        valid_scenarios === nothing ? integerisation :
        filter(row -> Int(row.scenario_id) in valid_scenarios, integerisation)
    ordered =
        sort(selected, [:scenario_id, :subregion, :candidate_technology, :financial_year])
    grouped_keys = Dict{Tuple{Int,String},Any}()
    for group in groupby(ordered, [:scenario_id, :subregion, :candidate_technology])
        candidate_sets = [
            Set(filter(!isempty, split(String(value), '|'))) for
            value in unique(group.candidate_asset_keys)
        ]
        all(==(first(candidate_sets)), candidate_sets) || throw(
            ArgumentError(
                "Thermal integerisation changes canonical candidate identity " *
                "within one schedule group for $(group.subregion[1])/$(group.candidate_technology[1]).",
            ),
        )
        key = (
            Int(group.scenario_id[1]),
            String(group.subregion[1]),
            String(group.candidate_technology[1]),
        )
        candidate_keys = sort!(collect(first(candidate_sets)))
        candidate_key =
            candidate_identities === nothing ?
            _thermal_candidate_identity(candidate_keys, key...) : candidate_identities[key]
        candidate_key in candidate_keys || throw(
            ArgumentError(
                "Thermal integerisation candidate $(repr(candidate_key)) is absent from " *
                "its source catalogue candidates for $(key).",
            ),
        )
        # Core buckets can be coarser than candidate identity. Location-specific
        # candidates stay at zero when the aggregate uses the generic candidate.
        grouped_keys[(key[1], candidate_key)] = group
    end
    scenario_values =
        valid_scenarios === nothing ? sort!(unique(Int.(selected.scenario_id))) :
        sort!(collect(valid_scenarios))
    return grouped_keys, scenario_values
end

"""Build Core-FY unit-count events for explicitly identified thermal candidates."""
function _thermal_generator_n_events(
    integerisation::DataFrame;
    precommission_date::DateTime,
    scenarios::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    canonical_asset_keys::AbstractVector{<:AbstractString} = String[],
    candidate_identities = nothing,
)::DataFrame
    grouped_keys, scenario_values = _thermal_prepare_generator_events(
        integerisation;
        scenarios,
        canonical_asset_keys,
        candidate_identities,
    )
    events = _empty_identity_events()
    output_order = 0
    candidate_keys = sort!(unique(String.(canonical_asset_keys)))
    all_candidate_keys = sort!(union(candidate_keys, last.(keys(grouped_keys))))
    for scenario in scenario_values
        for asset_key in all_candidate_keys
            output_order += 1
            push!(
                events,
                _identity_event(
                    output_order,
                    asset_key,
                    scenario,
                    precommission_date,
                    0,
                    :precommission,
                ),
            )
            group = get(grouped_keys, (scenario, asset_key), nothing)
            group === nothing && continue
            for row in eachrow(group)
                value = Int(row.cumulative_integer_units)
                value >= 0 || throw(
                    ArgumentError(
                        "Thermal integerisation has a negative cumulative unit count for " *
                        "$(repr(asset_key)) at FY $(row.financial_year).",
                    ),
                )
                output_order += 1
                push!(
                    events,
                    _identity_event(
                        output_order,
                        asset_key,
                        scenario,
                        DateTime(row.availability_date),
                        value,
                        :core_fy_build;
                        source_row = row.core_source_row,
                    ),
                )
            end
        end
    end
    return events
end

# With `unknown`, a missing value takes the shared default and is recorded.
function _thermal_candidate_number(asset, field::Symbol, unknown = nothing)
    value = asset[field]
    unknown === nothing || (value = _generator_value_or_default!(unknown, field, value))
    return _finite_value(
        value,
        "Thermal New Entrant candidate $(repr(asset.asset_key)) source $(field)",
    )
end

function _thermal_new_entrant_generator_row(
    asset,
    output_order::Integer;
    asset_key::AbstractString = String(asset.asset_key),
    name::AbstractString = String(asset.name),
    unknown::Vector{Symbol} = Symbol[],
)
    candidate_technology = String(asset.technology)
    fuel = String(asset.fuel)
    generator_technology = _generator_technology_key(fuel, candidate_technology)
    unit_size_mw = _thermal_candidate_number(asset, :unit_size_mw)
    srmc = _thermal_candidate_number(asset, :new_entrant_srmc)
    # Biomass takes the OCGT slope and inertia but keeps its source labels.
    physical =
        fuel == "Biomass" ? (tech = candidate_technology, type = candidate_technology) :
        _generator_physical_labels(generator_technology, candidate_technology)
    ramps = _generator_ramps(asset.new_entrant_rup, asset.new_entrant_rdw)
    append!(unknown, ramps.unknown)
    row = build_vre_generator_row(
        output_order,
        asset_key,
        fuel,
        generator_technology,
        unit_size_mw,
    )
    return merge(
        row,
        _generator_compatibility_values(fuel, generator_technology, unit_size_mw, srmc),
        (
            name = String(name),
            alias = String(asset_key),
            fuel = fuel,
            tech = physical.tech,
            type = physical.type,
            capacity = unit_size_mw,
            pmax = unit_size_mw,
            fullout = _thermal_candidate_number(asset, :fullout),
            partialout = _thermal_candidate_number(asset, :partialout, unknown),
            derate = _thermal_candidate_number(asset, :derate, unknown),
            mttrfull = _thermal_candidate_number(asset, :mttrfull),
            mttrpart = _thermal_candidate_number(asset, :mttrpart, unknown),
            pmin = _thermal_candidate_number(asset, :new_entrant_pmin),
            rup = ramps.rup,
            rdw = ramps.rdw,
            investment = true,
            active = true,
            cvar = srmc,
            cfuel = _thermal_candidate_number(asset, :new_entrant_fuel_cost),
            cvom = _thermal_candidate_number(asset, :new_entrant_vom),
            fom_per_kw_year = _thermal_candidate_number(asset, :new_entrant_fom),
            co2 = _thermal_candidate_number(asset, :new_entrant_emissions_kg_per_mwh),
            hrate = _thermal_candidate_number(asset, :new_entrant_heat_rate),
            aux = _thermal_candidate_number(asset, :new_entrant_auxiliary_load),
            pfrmax = 0.1 * unit_size_mw,
            n = 0,
        ),
    )
end


function _empty_thermal_generator_rows()
    prototype = build_vre_generator_row(0, "", "", "", 0.0)
    return DataFrame([
        field => (
            field == :id_bus ? Union{Missing,Int}[] :
            field in (:latitude, :longitude) ? Union{Missing,Float64}[] :
            typeof(getproperty(prototype, field))[]
        ) for field in _GENERATOR_NORMALIZED_COLUMNS
    ])
end
