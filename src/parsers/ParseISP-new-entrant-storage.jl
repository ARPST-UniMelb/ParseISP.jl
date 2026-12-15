"""Shared New Entrant storage stock reconstruction and capability materialisation."""

function _new_entrant_storage_year_mix(power, energy, candidates, context)
    durations = sort!(unique(Float64[c.duration_hours for c in candidates]))
    mix = _new_entrant_storage_duration_bounds(power, energy, durations)
    status = !mix.feasible ? :infeasible : mix.identified ? :identified : :ambiguous
    if mix.identified
        for duration in durations
            cap = sum(
                candidate.cap_mw for
                candidate in candidates if candidate.duration_hours == duration;
                init = 0.0,
            )
            mix.bounds[duration][2] <= cap + _MW_MWH_TOLERANCE ||
                return (status = :infeasible, bounds = mix.bounds)
        end
    end
    return (; status, mix.bounds)
end

# Split residual MW and MWh across IASR candidate durations. The MW/MWh tolerance lets a
# residual of exactly 4 h match the 4 h candidate despite Float64 error; output keeps the
# candidate duration, never MWh divided by MW.
function _new_entrant_storage_duration_bounds(
    power::Real,
    energy::Real,
    durations::AbstractVector{<:Real},
)
    tolerance = _MW_MWH_TOLERANCE
    power_mw = Float64(power)
    energy_mwh = Float64(energy)
    isfinite(power_mw) && isfinite(energy_mwh) ||
        throw(ArgumentError("New Entrant storage residuals must be finite."))
    duration_values = sort!(unique(Float64.(durations)))
    empty_bounds = Dict{Float64,Tuple{Float64,Float64}}()
    (power_mw < -tolerance || energy_mwh < -tolerance) &&
        return (feasible = false, identified = false, bounds = empty_bounds)
    abs(power_mw) <= tolerance && (power_mw = 0.0)
    if power_mw == 0.0
        abs(energy_mwh) <= tolerance ||
            return (feasible = false, identified = false, bounds = empty_bounds)
        zero_bounds = Dict{Float64,Tuple{Float64,Float64}}(
            duration => (0.0, 0.0) for duration in duration_values
        )
        return (feasible = true, identified = true, bounds = zero_bounds)
    end
    isempty(duration_values) &&
        return (feasible = false, identified = false, bounds = empty_bounds)

    solutions = Vector{Vector{Float64}}()
    for index in eachindex(duration_values)
        duration = duration_values[index]
        if abs(energy_mwh - duration * power_mw) <= tolerance
            solution = zeros(length(duration_values))
            solution[index] = power_mw
            push!(solutions, solution)
        end
    end
    for first_index = 1:(length(duration_values)-1),
        second_index = (first_index+1):length(duration_values)

        first_duration = duration_values[first_index]
        second_duration = duration_values[second_index]
        first_stock =
            (second_duration * power_mw - energy_mwh) / (second_duration - first_duration)
        second_stock =
            (energy_mwh - first_duration * power_mw) / (second_duration - first_duration)
        min(first_stock, second_stock) >= -tolerance || continue
        solution = zeros(length(duration_values))
        solution[first_index] = _new_entrant_storage_snap_stock(first_stock)
        solution[second_index] = _new_entrant_storage_snap_stock(second_stock)
        abs(sum(solution) - power_mw) <= tolerance || continue
        abs(sum(duration_values .* solution) - energy_mwh) <= tolerance || continue
        push!(solutions, solution)
    end
    isempty(solutions) &&
        return (feasible = false, identified = false, bounds = empty_bounds)

    bounds = Dict{Float64,Tuple{Float64,Float64}}()
    identified = true
    for (index, duration) in enumerate(duration_values)
        values = Float64[solution[index] for solution in solutions]
        lower, upper = extrema(values)
        if upper - lower <= tolerance
            stock = _new_entrant_storage_snap_stock((lower + upper) / 2.0)
            bounds[duration] = (stock, stock)
        else
            bounds[duration] = (max(lower, 0.0), max(upper, 0.0))
            identified = false
        end
    end
    return (; feasible = true, identified, bounds)
end

function _new_entrant_storage_candidates_for_year(
    candidates::DataFrame,
    option_by_key::AbstractDict,
    has_options::Bool,
    financial_year::AbstractString,
    dated_options::Bool,
)
    financial_year_start = Date(financial_year_bounds(financial_year).start)
    selected = NamedTuple[]
    for candidate in eachrow(candidates)
        key = String(candidate.candidate_asset_key)
        if has_options
            option = get(
                option_by_key,
                dated_options ? (String(financial_year), key) : key,
                nothing,
            )
            option === nothing && continue
            available_from = option.available_from
            !ismissing(available_from) &&
                Date(available_from) > financial_year_start &&
                continue
            hasproperty(option, :cap_mw) && option.cap_mw <= 0 && continue
        end
        push!(
            selected,
            (
                candidate_asset_key = key,
                family = String(candidate.family),
                duration_hours = Float64(candidate.duration_hours),
                operational_emax_per_mw = candidate.operational_emax_per_mw,
                cap_mw = has_options && hasproperty(option, :cap_mw) ?
                         Float64(option.cap_mw) : Inf,
            ),
        )
    end
    return selected
end

# A duration stock within the MW tolerance of zero is zero, so Float64 error never leaves a
# candidate with a noise-sized or negative stock.
_new_entrant_storage_snap_stock(stock::Real) =
    abs(stock) <= _MW_MWH_TOLERANCE ? 0.0 : max(stock, 0.0)

# Candidates for one `(subregion, depth)` pool plus PLEXOS-only options, and the
# single storage family behind each duration.
function _new_entrant_storage_pool(
    candidates::DataFrame,
    option_rows::DataFrame,
    subregion::AbstractString,
    depth::Symbol,
    has_options::Bool,
    coefficients::AbstractDict,
)
    pool = filter(
        row -> String(row.subregion) == subregion && Symbol(row.depth) == depth,
        candidates,
    )
    has_options &&
        filter!(row -> row.candidate_asset_key in option_rows.candidate_asset_key, pool)
    # PLEXOS-only options share the catalogue coefficients of their family and
    # duration.
    extra_options =
        isempty(option_rows) ? DataFrame() :
        unique(
            filter(
                row -> String(row.candidate_asset_key) ∉ candidates.candidate_asset_key,
                select(
                    option_rows,
                    :candidate_asset_key,
                    :family,
                    :subregion,
                    :depth,
                    :duration_hours,
                ),
            ),
        )
    if !isempty(extra_options)
        extra_pool = DataFrame(
            candidate_asset_key = String.(extra_options.candidate_asset_key),
            family = String.(extra_options.family),
            subregion = String.(extra_options.subregion),
            depth = Symbol.(extra_options.depth),
            duration_hours = Float64.(extra_options.duration_hours),
            operational_emax_per_mw = [
                begin
                    factors = get!(
                        coefficients,
                        (String(row.family), Float64(row.duration_hours)),
                    ) do
                        unique(
                            candidates.operational_emax_per_mw[(candidates.family .== row.family) .& (candidates.duration_hours .== row.duration_hours),],
                        )
                    end
                    length(factors) == 1 || throw(
                        ArgumentError(
                            "PLEXOS storage option `$(row.candidate_asset_key)` " *
                            "has no single catalogue coefficient for " *
                            "$(row.family) $(row.duration_hours) h: $(factors).",
                        ),
                    )
                    only(factors)
                end for row in eachrow(extra_options)
            ],
        )
        pool = vcat(pool, extra_pool; cols = :union)
    end

    family_by_duration = Dict{Float64,String}()
    for candidate in eachrow(pool)
        duration = Float64(candidate.duration_hours)
        get!(family_by_duration, duration, String(candidate.family)) == candidate.family ||
            throw(
                ArgumentError(
                    "New Entrant storage duration $(duration) h in " *
                    "$(subregion)/$(depth) mixes storage families.",
                ),
            )
    end
    return pool, family_by_duration
end

# Allowed options for one `(scenario, subregion, depth)` pool, keyed by candidate.
function _new_entrant_storage_pool_options(options, scenario, subregion, depth)
    options === nothing && return DataFrame(), Dict{Any,Any}()
    option_rows = filter(
        row ->
            Int(row.scenario) == scenario &&
            String(row.subregion) == subregion &&
            Symbol(row.depth) == depth,
        options,
    )
    hasproperty(option_rows, :cap_mw) && filter!(:cap_mw => >(0), option_rows)
    option_by_key = Dict{Any,Any}()
    for row in eachrow(option_rows)
        key =
            hasproperty(row, :financial_year) ?
            (String(row.financial_year), String(row.candidate_asset_key)) :
            String(row.candidate_asset_key)
        haskey(option_by_key, key) && throw(
            ArgumentError(
                "New Entrant storage options have duplicate candidate rows " *
                "for scenario=$(scenario), subregion=$(subregion), depth=$(depth).",
            ),
        )
        option_by_key[key] = row
    end
    return option_rows, option_by_key
end

# One reconstruction row for an active duration in an allocated FY.
function _new_entrant_storage_duration_row(
    pool::NamedTuple,
    result::NamedTuple,
    duration::Float64,
    duration_candidates::AbstractVector,
    family::String,
)
    lower, upper = get(result.bounds, duration, (0.0, 0.0))
    stock_mw =
        upper - lower <= _MW_MWH_TOLERANCE ?
        _new_entrant_storage_snap_stock((lower + upper) / 2.0) : missing
    candidate_keys = String[c.candidate_asset_key for c in duration_candidates]
    candidate_key = length(candidate_keys) == 1 ? only(candidate_keys) : missing
    operational_values =
        Union{Missing,Float64}[c.operational_emax_per_mw for c in duration_candidates]
    operational_per_mw =
        isempty(operational_values) ||
        any(ismissing, operational_values) ||
        !allequal(operational_values) ? missing : Float64(first(operational_values))
    allocation_status =
        result.status == :identified_approximation ? :identified_approximation :
        ismissing(stock_mw) ? :ambiguous :
        ismissing(candidate_key) ? :identified_duration_aggregate : :identified_candidate
    return (
        scenario = pool.scenario,
        financial_year = result.financial_year,
        subregion = pool.subregion,
        depth = pool.depth,
        candidate_asset_key = candidate_key,
        candidate_asset_keys = join(candidate_keys, ";"),
        family,
        duration_hours = duration,
        allocation_status,
        stock_mw,
        pmax = stock_mw,
        lmax = stock_mw,
        nominal_emax = ismissing(stock_mw) ? missing : duration * Float64(stock_mw),
        operational_emax = ismissing(stock_mw) || ismissing(operational_per_mw) ? missing :
                           Float64(stock_mw) * Float64(operational_per_mw),
    )
end

const _NEW_ENTRANT_STORAGE_POOL = [:scenario, :financial_year, :subregion, :depth]

"""Subtract named storage from the Core depth outlook in each `(scenario, financial_year, subregion, depth)` pool.
`core` has one row per pool with `source_power` (MW) and `source_energy` (MWh). `named` has at most one row per
Core pool with `named_power` and `named_energy`; a pool without one has no named stock. Rows keep the `core` order.
Named stock above Core by more than `_MW_MWH_TOLERANCE` stops the build rather than leave a negative residual."""
function build_new_entrant_storage_residuals(core::DataFrame, named::DataFrame)::DataFrame
    _require_columns(
        core,
        (_NEW_ENTRANT_STORAGE_POOL..., :source_power, :source_energy),
        "Core storage outlook",
    )
    _require_columns(
        named,
        (_NEW_ENTRANT_STORAGE_POOL..., :named_power, :named_energy),
        "named storage stock",
    )
    label(row) =
        "scenario=$(row.scenario), FY=$(row.financial_year), " *
        "$(row.subregion)/$(row.depth)"
    named = select(named, _NEW_ENTRANT_STORAGE_POOL, :named_power, :named_energy)
    unmatched = antijoin(named, core; on = _NEW_ENTRANT_STORAGE_POOL)
    isempty(unmatched) || throw(
        ArgumentError(
            "Named storage has no Core depth pool: " *
            join(label.(eachrow(unmatched)), "; ") *
            ".",
        ),
    )
    residuals = leftjoin(
        core,
        named;
        on = _NEW_ENTRANT_STORAGE_POOL,
        validate = (true, true),
        order = :left,
    )
    residuals.named_power = Float64.(coalesce.(residuals.named_power, 0.0))
    residuals.named_energy = Float64.(coalesce.(residuals.named_energy, 0.0))
    residuals.residual_power = residuals.source_power .- residuals.named_power
    residuals.residual_energy = residuals.source_energy .- residuals.named_energy
    negative = filter(
        row ->
            row.residual_power < -_MW_MWH_TOLERANCE ||
            row.residual_energy < -_MW_MWH_TOLERANCE,
        residuals,
    )
    isempty(negative) || throw(
        ArgumentError(
            "Named storage exceeds Core in " *
            join(
                (
                    "$(label(row)): $(row.residual_power) MW, $(row.residual_energy) MWh"
                    for row in eachrow(negative)
                ),
                "; ",
            ) *
            ".",
        ),
    )
    return residuals
end

"""Reconstruct each FY from nominal MW/MWh residuals and allowed source-normalised candidates.
Retain unresolved duration stock; an explicit `year_mix` adapter may apply a documented allocation convention."""
function build_new_entrant_storage_reconstruction(
    residuals::DataFrame,
    candidates::DataFrame;
    options::Union{Nothing,DataFrame} = nothing,
    year_mix::Function = _new_entrant_storage_year_mix,
)::DataFrame
    _require_columns(
        residuals,
        (:scenario, :financial_year, :subregion, :depth, :residual_power, :residual_energy),
        "New Entrant storage residuals",
    )
    options === nothing || _require_columns(
        options,
        (
            :scenario,
            :candidate_asset_key,
            :subregion,
            :depth,
            :family,
            :duration_hours,
            :available_from,
        ),
        "New Entrant storage options",
    )

    rows = NamedTuple[]
    has_options = options !== nothing
    dated_options = has_options && hasproperty(options, :financial_year)
    coefficients = Dict{Tuple{String,Float64},Any}()
    for target_group in groupby(residuals, [:scenario, :subregion, :depth])
        scenario = Int(target_group.scenario[1])
        subregion = String(target_group.subregion[1])
        depth = Symbol(target_group.depth[1])
        ordered = sort(target_group, :financial_year)
        years = String.(ordered.financial_year)
        length(years) == length(unique(years)) || throw(
            ArgumentError(
                "New Entrant storage has duplicate residual financial years for " *
                "$(subregion)/$(depth), scenario=$(scenario).",
            ),
        )
        option_rows, option_by_key =
            _new_entrant_storage_pool_options(options, scenario, subregion, depth)
        pool, family_by_duration = _new_entrant_storage_pool(
            candidates,
            option_rows,
            subregion,
            depth,
            has_options,
            coefficients,
        )

        candidates_by_duration = Dict{Float64,Vector{NamedTuple}}()
        seen_candidates = Set{Tuple{Float64,String}}()
        year_results = NamedTuple[]
        for target in eachrow(ordered)
            financial_year = String(target.financial_year)
            power = Float64(target.residual_power)
            energy = Float64(target.residual_energy)
            isfinite(power) && isfinite(energy) || throw(
                ArgumentError(
                    "New Entrant storage residual is non-finite for " *
                    "scenario=$(scenario), subregion=$(subregion), depth=$(depth), " *
                    "FY=$(financial_year).",
                ),
            )
            year_candidates = _new_entrant_storage_candidates_for_year(
                pool,
                option_by_key,
                has_options,
                financial_year,
                dated_options,
            )
            for candidate in year_candidates
                key = (candidate.duration_hours, candidate.candidate_asset_key)
                key in seen_candidates && continue
                push!(seen_candidates, key)
                push!(
                    get!(candidates_by_duration, candidate.duration_hours, NamedTuple[]),
                    candidate,
                )
            end
            context = (; scenario, subregion, depth, financial_year)
            mix = year_mix(power, energy, year_candidates, context)
            push!(year_results, (; financial_year, mix.status, mix.bounds))
        end

        active_year_by_duration = Dict{Float64,Int}()
        for (year_index, result) in enumerate(year_results),
            (duration, bounds) in result.bounds

            haskey(candidates_by_duration, duration) &&
                bounds[2] > _MW_MWH_TOLERANCE &&
                get!(active_year_by_duration, duration, year_index)
        end
        active_durations = sort!(collect(keys(active_year_by_duration)))

        for (year_index, result) in enumerate(year_results)
            # A pool with no active duration reports one row per FY: zero stock
            # when identified, otherwise the failure status.
            if isempty(active_durations) ||
               result.status ∉ (:identified, :ambiguous, :identified_approximation)
                stock =
                    isempty(active_durations) && result.status == :identified ? 0.0 :
                    missing
                push!(
                    rows,
                    (
                        scenario,
                        financial_year = result.financial_year,
                        subregion,
                        depth,
                        candidate_asset_key = missing,
                        candidate_asset_keys = "",
                        family = missing,
                        duration_hours = missing,
                        allocation_status = result.status,
                        stock_mw = stock,
                        pmax = stock,
                        lmax = stock,
                        nominal_emax = stock,
                        operational_emax = missing,
                    ),
                )
                continue
            end
            for duration in active_durations
                year_index < active_year_by_duration[duration] && continue
                push!(
                    rows,
                    _new_entrant_storage_duration_row(
                        (; scenario, subregion, depth),
                        result,
                        duration,
                        get(candidates_by_duration, duration, NamedTuple[]),
                        family_by_duration[duration],
                    ),
                )
            end
        end
    end
    return isempty(rows) ? DataFrame() : DataFrame(rows)
end

_new_entrant_storage_trajectory_schema() = DataFrame(
    output_order = Int[],
    asset_key = String[],
    scenario = Int[],
    date = DateTime[],
    pmax = Float64[],
    lmax = Float64[],
    emax = Float64[],
    subregion = String[],
    depth = Symbol[],
    family = String[],
    duration_hours = Float64[],
)

"""Materialise `(asset_key, scenario, date, pmax, lmax, emax, subregion, depth, family, duration_hours)` from per-FY stock reconstruction; `family`/`duration_hours` select the source-property archetype.
Emit separate `(family, duration)` rows for shallow BESS, medium BESS, medium PHES 10 h and deep PHES.
Every FY must be identified, duration-aggregated or an explicitly marked edition allocation approximation; otherwise fail with a diagnostic, never fabricate allocations.
Never mix BESS/PHES or durations: 4 h/8 h BESS cannot share a `STORAGE_MEDIUM_*` identity.
Skip candidate-free, zero-residual pools with `allocation_status == :identified` and no duration."""
function _new_entrant_storage_trajectories_from_reconstruction(
    reconstruction::DataFrame,
)::DataFrame
    isempty(reconstruction) && return _new_entrant_storage_trajectory_schema()
    rows = NamedTuple[]
    for group in groupby(reconstruction, [:scenario, :subregion, :depth])
        scenario = Int(group.scenario[1])
        subregion = String(group.subregion[1])
        depth = Symbol(group.depth[1])
        failed = filter(
            row -> ismissing(row.family) && row.allocation_status != :identified,
            group,
        )
        isempty(failed) || throw(
            ArgumentError(
                "ISP New Entrant $(depth) storage residual is unresolved for " *
                "$(subregion) (scenario $(scenario)) at FY " *
                "$(join(unique(String.(failed.financial_year)), ", ")): status " *
                "$(join(unique(string.(failed.allocation_status)), ", ")).",
            ),
        )
        resolved_pool = filter(:family => !ismissing, group)
        isempty(resolved_pool) && continue
        for family_group in groupby(resolved_pool, :family)
            family = String(family_group.family[1])
            for duration_group in groupby(family_group, :duration_hours)
                duration_value = duration_group.duration_hours[1]
                unresolved = filter(
                    :allocation_status =>
                        status ->
                            status ∉ (
                                :identified_candidate,
                                :identified_duration_aggregate,
                                :identified_approximation,
                            ),
                    duration_group,
                )
                isempty(unresolved) || throw(
                    ArgumentError(
                        "ISP New Entrant $(depth) storage duration $(duration_value) h " *
                        "($(family)) in $(subregion) (scenario $(scenario)) is not identified " *
                        "for FY $(join(unique(String.(unresolved.financial_year)), ", ")): " *
                        "status $(join(unique(string.(unresolved.allocation_status)), ", ")).",
                    ),
                )
                missing_operational = filter(:operational_emax => ismissing, duration_group)
                isempty(missing_operational) || throw(
                    ArgumentError(
                        "ISP New Entrant $(depth) storage duration $(duration_value) h " *
                        "($(family)) in $(subregion) (scenario $(scenario)) has no operational " *
                        "energy factor for FY " *
                        "$(join(unique(String.(missing_operational.financial_year)), ", ")): " *
                        "candidates at this duration disagree on degradation/technical life.",
                    ),
                )
                asset_keys = unique(
                    ismissing(row.candidate_asset_key) ?
                    _new_entrant_storage_key(family, duration_value, subregion) :
                    String(row.candidate_asset_key) for row in eachrow(duration_group)
                )
                length(asset_keys) == 1 || throw(
                    ArgumentError(
                        "ISP New Entrant $(depth) storage duration $(duration_value) h " *
                        "($(family)) in $(subregion) (scenario $(scenario)) resolves to more " *
                        "than one identity across the horizon: $(join(asset_keys, ", ")).",
                    ),
                )
                asset_key = only(asset_keys)
                for row in eachrow(sort(duration_group, :financial_year))
                    push!(
                        rows,
                        (
                            output_order = length(rows) + 1,
                            asset_key,
                            scenario,
                            date = financial_year_bounds(String(row.financial_year)).start,
                            pmax = Float64(row.pmax),
                            lmax = Float64(row.lmax),
                            emax = Float64(row.operational_emax),
                            subregion,
                            depth,
                            family,
                            duration_hours = Float64(duration_value),
                        ),
                    )
                end
            end
        end
    end
    return isempty(rows) ? _new_entrant_storage_trajectory_schema() : DataFrame(rows)
end

"""Return the New Entrant storage key that aggregates `family` at `duration_hours` in `location`."""
_new_entrant_storage_key(
    family,
    duration_hours,
    location,
) = "STORAGE_$(uppercase(family))_$(Int(round(duration_hours)))H_$(location)"

"""Return one trajectory stub per New Entrant storage identity in `options`, ignoring scenario:
each candidate key and each `STORAGE_<FAMILY>_<d>H_<subregion>` key. With `location = :rez`,
return only the REZ children `STORAGE_<FAMILY>_<d>H_<REZ>` of options with a REZ."""
function _new_entrant_storage_identity_stubs(
    options::DataFrame;
    location::Symbol = :subregion,
)
    columns = [:subregion, :family, :duration_hours]
    located = dropmissing(options, location)
    aggregates = select(located, columns...)
    aggregates.asset_key = _new_entrant_storage_key.(
        located.family,
        located.duration_hours,
        located[!, location],
    )
    stubs =
        location == :subregion ?
        vcat(select(options, :candidate_asset_key => :asset_key, columns...), aggregates) :
        aggregates
    stubs = unique(stubs, :asset_key)
    stubs.depth = storage_depth.(stubs.duration_hours)
    return stubs
end

"""Build static New Entrant ESS rows. Their MW live only in the schedules, so static `capacity`, `pmax`, `lmax`, `emax` and BESS `emax_nom` are 0, as for REZ utility-VRE rows."""
function build_new_entrant_storage_ess_rows(
    trajectories::DataFrame,
    property_by_family_duration::AbstractDict,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer};
    energy_contracts::AbstractDict,
)::DataFrame
    rows = NamedTuple[]
    for asset_trajectories in groupby(trajectories, :asset_key; sort = false)
        row = first(eachrow(asset_trajectories))
        asset_key = String(row.asset_key)
        subregion = String(row.subregion)
        depth = Symbol(row.depth)
        family = String(row.family)
        duration = Float64(row.duration_hours)
        energy_contract = family == "BESS" ? energy_contracts[duration] : nothing
        is_phes = family == "PHES"
        properties = property_by_family_duration[(family, duration)]
        class =
            is_phes ? _ESS_CLASS_CONVENTIONS.pumped_hydro : _ESS_CLASS_CONVENTIONS.battery
        bus = only(filter(:name => ==(subregion), bus_rows))
        nominal_energy = missing
        annual_degradation = missing
        constant_derating = missing
        if family == "BESS"
            nominal_energy = 0.0
            annual_degradation = _finite_value(
                properties.annual_degradation,
                "New Entrant BESS `$(asset_key)` annual degradation",
            )
            0.0 <= annual_degradation <= 1.0 && isapprox(
                annual_degradation,
                energy_contract.annual_degradation;
                atol = _RATIO_TOLERANCE,
            ) || throw(
                ArgumentError(
                    "New Entrant BESS `$(asset_key)` has annual degradation " *
                    "$(annual_degradation), inconsistent with the released " *
                    "$(duration) h value $(energy_contract.annual_degradation).",
                ),
            )
            constant_derating = 1.0 - energy_contract.effective_fraction
        end
        push!(
            rows,
            merge(
                (output_order = length(rows) + 1,),
                _storage_ess_row_fields(
                    asset_key,
                    properties,
                    0.0,
                    0.0,
                    0.0,
                    bus,
                    bus_ids[subregion];
                    tech = is_phes ? "PS" : "BESS",
                    type = uppercase(string(depth)),
                    class = class,
                    investment = true,
                    emax_nom = nominal_energy,
                    emax_derating_ann = annual_degradation,
                    emax_derating_const = constant_derating,
                ),
            ),
        )
    end
    return DataFrame(rows)
end

"""Split New Entrant storage `trajectories` by REZ for each scenario and FY-start date.
`options` holds each candidate's `scenario`, `candidate_asset_key`, `subregion`, `family`,
`duration_hours`, `available_from` and `rez` (`missing` on the bus). `core_rez` and `named_rez` map
`(scenario, financial_year_start, rez)` to Core REZ storage MW and its named-asset share.
A parent with one possible location goes there whole. Each Core REZ remainder after named storage
and those parents goes to the REZ's sole remaining parent, and the rest stays on the parent's bus.
Return `trajectories` with a `STORAGE_<FAMILY>_<d>H_<REZ>` child per split, `lmax`/`emax` in
proportion to `pmax`, and `rez_ids` mapping each REZ-located key to its REZ."""
function _new_entrant_storage_rez_trajectories(
    trajectories::DataFrame,
    options::DataFrame,
    core_rez::AbstractDict,
    named_rez::AbstractDict,
)
    rez_ids = Dict{String,String}()
    shares = Dict{Tuple{String,Int,DateTime},Dict{String,Float64}}()
    for group in groupby(trajectories, [:scenario, :date])
        scenario, date = Int(group.scenario[1]), DateTime(group.date[1])
        fy = financial_year_start_year(date)
        label = "scenario $(scenario), FY $(fy)"
        locations = Dict{String,Vector{Union{Missing,String}}}()
        assigned = Dict{String,Dict{String,Float64}}()
        parents = filter(:pmax => >(0.0), group)
        for parent in eachrow(parents)
            key = String(parent.asset_key)
            gated = filter(
                option ->
                    option.scenario == scenario &&
                    (
                        startswith(key, "STORAGE_") ?
                        option.subregion == parent.subregion &&
                        option.family == parent.family &&
                        option.duration_hours == parent.duration_hours :
                        option.candidate_asset_key == key
                    ) &&
                    (
                        ismissing(option.available_from) ||
                        DateTime(option.available_from) <= date
                    ),
                options,
            )
            locations[key] = unique(gated.rez)
            isempty(locations[key]) && throw(
                ArgumentError(
                    "New Entrant storage `$(key)` has no open option in $(label).",
                ),
            )
            assigned[key] = Dict{String,Float64}()
            only_location = length(locations[key]) == 1 ? only(locations[key]) : missing
            only_location === missing ||
                (assigned[key][only_location] = Float64(parent.pmax))
        end
        for zone in sort!([z for (s, f, z) in keys(core_rez) if s == scenario && f == fy])
            single = sum(
                get(assigned[String(p.asset_key)], zone, 0.0) for
                p in eachrow(parents) if length(locations[String(p.asset_key)]) == 1;
                init = 0.0,
            )
            remainder =
                core_rez[(scenario, fy, zone)] - get(named_rez, (scenario, fy, zone), 0.0) -
                single
            abs(remainder) <= _MW_MWH_TOLERANCE && continue
            remainder > 0 || throw(
                ArgumentError(
                    "REZ $(zone) named and single-location storage exceeds its Core " *
                    "storage by $(-remainder) MW in $(label).",
                ),
            )
            sharing = [
                p for
                p in eachrow(parents) if length(locations[String(p.asset_key)]) > 1 &&
                    zone in skipmissing(locations[String(p.asset_key)])
            ]
            length(sharing) == 1 || throw(
                ArgumentError(
                    "REZ $(zone) has $(remainder) MW of Core storage left for " *
                    "$(length(sharing)) multi-location parents in $(label).",
                ),
            )
            parent = only(sharing)
            key = String(parent.asset_key)
            left = Float64(parent.pmax) - sum(values(assigned[key]); init = 0.0)
            remainder <= left + _MW_MWH_TOLERANCE || throw(
                ArgumentError(
                    "REZ $(zone) needs $(remainder) MW of `$(key)`, which has $(left) MW " *
                    "left in $(label).",
                ),
            )
            assigned[key][zone] = remainder
        end
        for parent in eachrow(parents)
            key = String(parent.asset_key)
            balance = Float64(parent.pmax) - sum(values(assigned[key]); init = 0.0)
            balance > _MW_MWH_TOLERANCE &&
                !any(ismissing, locations[key]) &&
                throw(
                    ArgumentError(
                        "New Entrant storage `$(key)` keeps $(balance) MW on its bus, " *
                        "which has no option, in $(label).",
                    ),
                )
            isempty(assigned[key]) || (shares[(key, scenario, date)] = assigned[key])
        end
    end

    rows = NamedTuple[]
    for parent_rows in groupby(trajectories, :asset_key; sort = false)
        key = String(parent_rows.asset_key[1])
        split = Dict(
            (Int(row.scenario), DateTime(row.date)) => get(
                shares,
                (key, Int(row.scenario), DateTime(row.date)),
                Dict{String,Float64}(),
            ) for row in eachrow(parent_rows)
        )
        zones = sort!(unique(zone for share in values(split) for zone in keys(share)))
        if !startswith(key, "STORAGE_")
            # A candidate-keyed parent has one option, so it is never split.
            isempty(zones) || (rez_ids[key] = only(zones))
            append!(rows, NamedTuple.(eachrow(parent_rows)))
            continue
        end
        parent = first(eachrow(parent_rows))
        children = Dict(
            zone =>
                _new_entrant_storage_key(parent.family, parent.duration_hours, zone) for
            zone in zones
        )
        balance_rows = NamedTuple[]
        for row in eachrow(parent_rows)
            share = split[(Int(row.scenario), DateTime(row.date))]
            fraction(mw) = row.pmax > 0 ? mw / row.pmax : 0.0
            scaled(asset_key, mw) = merge(
                NamedTuple(row),
                (
                    asset_key,
                    pmax = mw,
                    lmax = row.lmax * fraction(mw),
                    emax = row.emax * fraction(mw),
                ),
            )
            push!(
                balance_rows,
                scaled(row.asset_key, Float64(row.pmax) - sum(values(share); init = 0.0)),
            )
            for zone in zones
                push!(rows, scaled(children[zone], get(share, zone, 0.0)))
            end
        end
        # A parent whose MW all lies in REZs leaves no bus row.
        any(row -> row.pmax > 0, balance_rows) && append!(rows, balance_rows)
        for (zone, child) in children
            rez_ids[child] = zone
        end
    end
    result = DataFrame(rows)
    result.output_order = collect(1:nrow(result))
    return (; trajectories = result, rez_ids)
end
