function _isp2026_utility_storage_outlook_index(table, column_candidates, source_label)
    category_column = _isp_column(table, column_candidates, source_label; required = true)
    financial_years = Symbol.(_ISP26_FY_2026_2050)
    _require_columns(table, (:Subregion, financial_years...), "2026 ISP $(source_label)")
    categories = Dict(
        category => depth for (depth, category) in pairs(_ISP26_UTILITY_STORAGE_CATEGORIES)
    )
    index = Dict{Tuple{Symbol,String},DataFrameRow}()
    for row in eachrow(table)
        depth = get(categories, String(row[category_column]), nothing)
        depth === nothing && continue
        subregion = String(row.Subregion)
        key = (depth, subregion)
        haskey(index, key) &&
            throw(ArgumentError("Duplicate 2026 ISP $(source_label) row for $(key)."))
        for financial_year in financial_years
            value = row[financial_year]
            value === missing && throw(
                ArgumentError(
                    "2026 ISP $(source_label) is missing $(financial_year) for $(key).",
                ),
            )
            # Validate all source cells, including subregions omitted from the output.
            Float64(value)
        end
        index[key] = row
    end
    for (depth, category) in pairs(_ISP26_UTILITY_STORAGE_CATEGORIES)
        any(key -> first(key) == depth, keys(index)) ||
            throw(ArgumentError("2026 ISP $(source_label) has no `$(category)` rows."))
    end
    return index
end

"""Subtract 2026 named utility storage from the Core depth outlook for each scenario, FY, bus subregion, and depth."""
function build_isp2026_utility_storage_residuals(
    core_capacity::AbstractDict{<:Integer,DataFrame},
    core_energy::AbstractDict{<:Integer,DataFrame},
    bus_rows::DataFrame,
    named_storage::DataFrame,
    commissioning_events::DataFrame,
    ;
    seasonal_ratings::Union{Nothing,DataFrame} = nothing,
    member_retirement_records::Union{Nothing,DataFrame} = nothing,
)::DataFrame
    core_rows = NamedTuple[]
    named_rows = NamedTuple[]
    events_by_asset = Dict(
        (String(group.asset_key[1]), Int(group.scenario[1])) => sort(group, :date) for
        group in groupby(commissioning_events, [:asset_key, :scenario])
    )
    named_by_pool =
        isempty(named_storage) ? Dict() :
        Dict(
            (String(group.subregion[1]), Symbol(group.core_accounting_depth[1])) =>
                eachrow(group) for group in
            groupby(named_storage, [:subregion, :core_accounting_depth]; sort = false)
        )
    retirements_by_owner = Dict{Tuple{String,Int},Dict{String,DateTime}}()
    for scenario in sort!(collect(keys(core_capacity)))
        haskey(core_energy, scenario) ||
            throw(ArgumentError("2026 ISP Storage Energy is missing scenario $(scenario)."))
        capacity = select_isp2026_odp(core_capacity[scenario])
        energy = select_isp2026_odp(core_energy[scenario])
        power_index, energy_index = try
            (
                _isp2026_utility_storage_outlook_index(
                    capacity,
                    ("storage category",),
                    :core_storage_capacity_outlook,
                ),
                _isp2026_utility_storage_outlook_index(
                    energy,
                    ("Technology",),
                    :core_storage_energy_outlook,
                ),
            )
        catch error
            throw(
                ArgumentError(
                    "2026 ISP utility storage scenario=$(scenario): $(sprint(showerror, error))",
                ),
            )
        end
        for financial_year in _ISP26_FY_2026_2050
            fy_column = Symbol(financial_year)
            date = financial_year_bounds(financial_year).end_exclusive - Day(1)
            for subregion in String.(bus_rows.name)
                for (depth, _) in pairs(_ISP26_UTILITY_STORAGE_CATEGORIES)
                    key = (depth, subregion)
                    context = "scenario=$(scenario), FY=$(financial_year), class=$(depth), subregion=$(subregion)"
                    haskey(power_index, key) && haskey(energy_index, key) || throw(
                        ArgumentError(
                            "2026 ISP Storage Capacity/Energy missing $(context).",
                        ),
                    )
                    source_power = Float64(power_index[key][fy_column])
                    source_energy = Float64(energy_index[key][fy_column]) * 1000.0
                    named_power = 0.0
                    named_energy = 0.0
                    for asset in get(named_by_pool, (subregion, depth), ())
                        events = get(
                            events_by_asset,
                            (String(asset.asset_key), Int(scenario)),
                            nothing,
                        )
                        n =
                            events === nothing ? Int(asset.n) :
                            step_value_at(eachrow(events), date, Int(asset.n))
                        core_included = _isp2026_core_named_storage_included(
                            String(asset.asset_key),
                            financial_year,
                        )
                        member_asset_keys =
                            hasproperty(asset, :core_member_asset_keys) ?
                            asset.core_member_asset_keys : nothing
                        member_asset_keys =
                            ismissing(member_asset_keys) ? nothing : member_asset_keys
                        active_member_asset_keys = member_asset_keys
                        if member_asset_keys !== nothing &&
                           member_retirement_records !== nothing
                            retirement_by_member = get!(
                                retirements_by_owner,
                                (String(asset.asset_key), Int(scenario)),
                            ) do
                                owner_retirements = filter(
                                    row ->
                                        String(row.owner_asset_key) ==
                                        String(asset.asset_key) &&
                                        Int(row.scenario) == Int(scenario),
                                    member_retirement_records,
                                )
                                Dict{String,DateTime}(
                                    String(row.member_asset_key) => DateTime(row.date)
                                    for row in eachrow(owner_retirements)
                                )
                            end
                            active_member_asset_keys = _isp2026_active_ess_member_keys(
                                member_asset_keys,
                                retirement_by_member,
                                date,
                            )
                        end
                        if core_included
                            if active_member_asset_keys === nothing ||
                               !isempty(active_member_asset_keys)
                                named_power +=
                                    _isp2026_core_fy_winter_power(
                                        seasonal_ratings,
                                        String(asset.asset_key),
                                        hasproperty(asset, :station) ?
                                        String(asset.station) : "",
                                        financial_year,
                                        asset.capacity,
                                        ;
                                        member_asset_keys = active_member_asset_keys,
                                    ) * n
                            end
                            named_energy += asset.emax * n
                        end
                    end
                    pool = (scenario = Int(scenario), financial_year, subregion, depth)
                    push!(core_rows, merge(pool, (; source_power, source_energy)))
                    push!(named_rows, merge(pool, (; named_power, named_energy)))
                end
            end
        end
    end
    return build_new_entrant_storage_residuals(DataFrame(core_rows), DataFrame(named_rows))
end

const _ISP26_NEW_ENTRANT_BESS_ENERGY_CONTRACT = (
    (duration_hours = 1.0, annual_degradation = 0.018, effective_fraction = 0.82),
    (duration_hours = 2.0, annual_degradation = 0.018, effective_fraction = 0.82),
    (duration_hours = 4.0, annual_degradation = 0.014, effective_fraction = 0.86),
    (duration_hours = 8.0, annual_degradation = 0.012, effective_fraction = 0.88),
)

function _isp2026_new_entrant_bess_energy_contract(duration_hours::Real)
    matches = filter(
        contract -> contract.duration_hours == duration_hours,
        _ISP26_NEW_ENTRANT_BESS_ENERGY_CONTRACT,
    )
    length(matches) == 1 || throw(
        ArgumentError(
            "Unsupported 2026 New Entrant BESS duration $(duration_hours) h; " *
            "expected 1, 2, 4, or 8 h.",
        ),
    )
    return only(matches)
end

# NOTE: The 2025 IASR (p. 143) derates all new entrant battery storage to its average
# capacity over a 20-year technical life: 18% for 1 h and 2 h (1.8%/year), 14% for 4 h
# (1.4%/year) and 12% for 8 h (1.2%/year). `1 - degradation * life / 2` reproduces these
# factors; PHES is not derated.
function _isp2026_new_entrant_storage_operational_factor(
    family,
    annual_degradation,
    technical_life_years,
)
    startswith(lowercase(String(family)), "bess") || return 1.0
    ismissing(annual_degradation) && return missing
    ismissing(technical_life_years) && return missing
    degradation = Float64(annual_degradation)
    life = Float64(technical_life_years)
    isfinite(degradation) && degradation >= 0.0 || throw(
        ArgumentError(
            "New Entrant storage annual degradation must be finite and non-negative.",
        ),
    )
    isfinite(life) && life > 0.0 || throw(
        ArgumentError("New Entrant storage technical life must be finite and positive."),
    )
    factor = 1.0 - degradation * life / 2.0
    0.0 < factor <= 1.0 || throw(
        ArgumentError("New Entrant storage degradation factor is invalid: $(factor)."),
    )
    return factor
end

"""Return PLEXOS-allowed options per scenario from `ISP26_NEW_ENTRANT_STORAGE_OPTIONS`.
`available_from` is the first permitted stock date, or `missing` for availability throughout."""
function isp2026_new_entrant_storage_options(
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    enabled = [
        (Int(scenario), option) for scenario in scenarios for
        option in ISP26_NEW_ENTRANT_STORAGE_OPTIONS if Int(scenario) in option.scenarios
    ]
    return DataFrame(
        scenario = Int[scenario for (scenario, _) in enabled],
        candidate_asset_key = String[option.asset_key for (_, option) in enabled],
        subregion = String[option.subregion for (_, option) in enabled],
        depth = Symbol[storage_depth(option.duration_hours) for (_, option) in enabled],
        family = String[option.family for (_, option) in enabled],
        duration_hours = Float64[option.duration_hours for (_, option) in enabled],
        available_from = Union{Missing,Date}[
            something(option.available_from, missing) for (_, option) in enabled
        ],
    )
end

"""Return source-backed continuous-MW accounting coefficients for New Entrant storage.
Do not select identities or create ESS rows; joint-bounds reconstruction identifies candidate stocks."""
function build_isp2026_new_entrant_storage_candidates(catalogue::DataFrame)::DataFrame
    _require_columns(
        catalogue,
        (
            :source_section,
            :asset_key,
            :technology,
            :subregion,
            :rez_id,
            :duration_hours,
            :annual_degradation,
            :technical_life_years,
        ),
        "2026 New Entrant storage catalogue",
    )
    rows = NamedTuple[]
    for asset in eachrow(catalogue)
        asset.source_section == :new_entrant_asset || continue
        technology = lowercase(String(asset.technology))
        family =
            startswith(technology, "battery storage") ? "BESS" :
            startswith(technology, "pumped hydro") ? "PHES" : nothing
        family === nothing && continue
        ismissing(asset.duration_hours) && throw(
            ArgumentError(
                "2026 New Entrant storage candidate `$(asset.asset_key)` has no duration.",
            ),
        )
        duration = Float64(asset.duration_hours)
        isfinite(duration) && duration > 0.0 || throw(
            ArgumentError(
                "2026 New Entrant storage candidate `$(asset.asset_key)` has invalid duration $(duration).",
            ),
        )
        factor = _isp2026_new_entrant_storage_operational_factor(
            family,
            asset.annual_degradation,
            asset.technical_life_years,
        )
        push!(
            rows,
            (
                candidate_asset_key = String(asset.asset_key),
                candidate_name = String(asset.name),
                family,
                technology = String(asset.technology),
                subregion = String(asset.subregion),
                rez_id = ismissing(asset.rez_id) ? missing : String(asset.rez_id),
                depth = storage_depth(duration),
                duration_hours = duration,
                pmax_per_mw = 1.0,
                lmax_per_mw = 1.0,
                nominal_emax_per_mw = duration,
                operational_emax_per_mw = ismissing(factor) ? missing :
                                          duration * Float64(factor),
                degradation_factor = factor,
                unit_size_mw = asset.unit_size_mw,
                plant_size_mw = asset.plant_size_mw,
                annual_degradation = asset.annual_degradation,
                technical_life_years = asset.technical_life_years,
            ),
        )
    end
    return isempty(rows) ? DataFrame() : DataFrame(rows)
end

# Solve one FY's duration stock with the shared solver, then apply the 2026 TAS deep convention.
function _isp2026_new_entrant_storage_year_mix(
    power::Float64,
    energy::Float64,
    year_candidates::AbstractVector,
    context::NamedTuple,
)
    result = _new_entrant_storage_year_mix(power, energy, year_candidates, context)
    tas_deep_split =
        result.status == :ambiguous &&
        isp2026_scenario_label(context.scenario) == "Accelerated Transition" &&
        context.subregion == "TAS" &&
        context.depth == :deep &&
        sort!(collect(keys(result.bounds))) == [20.0, 24.0, 48.0]
    tas_deep_split || return result
    # NOTE: The published sources do not identify this 20/24/48 h split. Set 20 h stock
    # to zero for capability schedules and solve 24/48 h; this preserves MW/MWh but is
    # not AEMO's candidate allocation.
    approximation = _new_entrant_storage_duration_bounds(power, energy, [24.0, 48.0])
    approximation.feasible && approximation.identified || return result
    bounds = merge(result.bounds, Dict(20.0 => (0.0, 0.0)), approximation.bounds)
    return (status = :identified_approximation, bounds)
end

"""Reconstruct 2026 New Entrant storage from source-normalised catalogue and allowed options."""
function build_isp2026_new_entrant_storage_reconstruction(
    residuals::DataFrame,
    catalogue::DataFrame;
    options::Union{Nothing,DataFrame} = nothing,
)::DataFrame
    return build_new_entrant_storage_reconstruction(
        residuals,
        build_isp2026_new_entrant_storage_candidates(catalogue);
        options,
        year_mix = _isp2026_new_entrant_storage_year_mix,
    )
end

"""Select source-backed properties by family/duration: BESS uses `Battery storage (Nhrs storage)`; PHES uses `new_entrant_pumped_hydro_storage_properties`.
PHES includes generic `Pumped Hydro (Nhrs storage)` and named `BOTN - Cethana - 20h`; no generic 20 h archetype competes, so match `duration_hours`, not names."""
function _isp2026_new_entrant_storage_properties(
    evidence::DataFrame,
    family::AbstractString,
    duration_hours::Real,
)::DataFrameRow
    source_family =
        family == "BESS" ? :battery_storage_properties :
        family == "PHES" ? :new_entrant_pumped_hydro_storage_properties :
        throw(ArgumentError("Unsupported New Entrant storage family: $(family)."))
    matches = filter(
        row ->
            row.source_family == source_family &&
            (family != "BESS" || startswith(String(row.join_key), "Battery storage (")) &&
            !ismissing(row.duration_hours) &&
            row.duration_hours == duration_hours,
        evidence,
    )
    nrow(matches) == 1 || throw(
        ArgumentError(
            "2026 ISP New Entrant storage properties require exactly one $(family) " *
            "$(duration_hours) h row; found $(nrow(matches)).",
        ),
    )
    return only(eachrow(matches))
end

function build_isp2026_utility_storage_ess_rows(
    trajectories::DataFrame,
    evidence::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    keys = unique([
        (String(row.family), Float64(row.duration_hours)) for row in eachrow(trajectories)
    ])
    properties = Dict(
        key => _isp2026_new_entrant_storage_properties(evidence, key...) for key in keys
    )
    contracts = Dict(
        duration => _isp2026_new_entrant_bess_energy_contract(duration) for
        (family, duration) in keys if family == "BESS"
    )
    return build_new_entrant_storage_ess_rows(
        trajectories,
        properties,
        bus_rows,
        bus_ids;
        energy_contracts = contracts,
    )
end
