# NOTE: Core Storage Capacity books these exact named assets in a different
# depth from their IASR duration class. Keep the generic duration taxonomy
# unchanged; this map is only for named Core residual accounting.
#! format: off
const _ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET = Dict(
    "Phoenix Pumped Hydro Project"   => :deep,
    "Liddell BESS"                    => :medium,
    "Eraring Big Battery 2"            => :shallow,
    "Stanwell BESS"                    => :shallow,
    "Summerfield BESS 1"               => :shallow,
    "Summerfield BESS 2"               => :shallow,
    "Baranduda BESS"                   => :shallow,
    "Kiamal BESS"                      => :shallow,
    "Mortlake Energy Hub BESS"         => :shallow,
    "Noblevale BESS"                   => :shallow,
    "Punchs Creek Solar Farm BESS"     => :medium,
)
#! format: on

# NOTE: Core first counts Waratah Super Battery in FY2027-28, although the IASR commissions
# it on 2025-01-01; FY2026-27 Core SNW shallow storage equals the other named batteries.
const _ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET = Dict("WTAHB1" => "2027-28")

const _ISP26_UTILITY_STORAGE_CATEGORIES = (
    shallow = "Shallow utility-scale storage",
    medium = "Medium utility-scale storage",
    deep = "Deep utility-scale storage",
)

# NOTE: 2026 ISP sources disagree on Kidston storage energy:
# Maximum capacity = 1,800 MWh, Storage properties = 6 h × 250 MW,
# while Core ODP accounts the NQ medium Kidston scheme as 2,000 MWh.
# Use 2,000 MWh for Core residual accounting.
const _ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH = Dict("Kidston" => 2000.0)

# NOTE: The 2026 IASR lists 3,000 MWh on each 285 MW Wivenhoe unit,
# which would sum to 6,000 MWh. The 2026 Storage properties sheet
# defines Wivenhoe as a 570 MW, 10 h scheme, and Core ODP accounts
# 5,700 MWh in the SQ medium bucket. Preserve the 2026 unit rows but
# use the Core-aligned 10 h duration: 285 MW × 10 h = 2,850 MWh/unit.
const _ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS = Dict("Wivenhoe" => 10.0)

function isp2026_core_storage_depth(asset_key::AbstractString, duration_hours::Real)::Symbol
    generic_depth = storage_depth(duration_hours)
    return get(_ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET, asset_key, generic_depth)
end

function _isp2026_core_named_storage_included(
    asset_key::AbstractString,
    financial_year::AbstractString,
)::Bool
    first_financial_year = get(_ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET, asset_key, nothing)
    first_financial_year === nothing || financial_year >= first_financial_year
end

function _isp2026_core_scheme_member_ids(inventory::DataFrame, station::AbstractString)
    station_column = Symbol("Power Station")
    id_column = Symbol("IASR ID")
    return sort!(
        unique([
            String(row[id_column]) for row in eachrow(inventory) if
            !ismissing(row[id_column]) && strip(String(row[station_column])) == station
        ]),
    )
end

function _isp2026_apply_core_scheme_energy_overrides(
    result::DataFrame,
    inventory::DataFrame,
)::DataFrame
    output = result
    for (station, energy_mwh) in _ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH
        members = Set(_isp2026_core_scheme_member_ids(inventory, station))
        indices = findall(
            asset -> String(asset) == station || String(asset) in members,
            output.asset_key,
        )
        isempty(indices) && continue
        subregions = unique(String.(output.subregion[indices]))
        depths = unique(output.core_accounting_depth[indices])
        length(subregions) == 1 && length(depths) == 1 || throw(
            ArgumentError(
                "2026 ISP Core ESS scheme `$(station)` has inconsistent member " *
                "subregions or depth classes.",
            ),
        )
        owner_index = first(indices)
        output[owner_index, :asset_key] = station
        output[owner_index, :core_member_asset_keys] = sort!(collect(members))
        output[owner_index, :capacity] = sum(output.capacity[indices])
        output[owner_index, :emax] = energy_mwh
        keep = trues(nrow(output))
        keep[setdiff(indices, [owner_index])] .= false
        output = output[keep, :]
    end
    return output
end

function _isp2026_core_fy_winter_power(
    seasonal_ratings::Union{Nothing,DataFrame},
    asset_key::AbstractString,
    station::AbstractString,
    financial_year::AbstractString,
    fallback_power::Real,
    ;
    member_asset_keys = nothing,
)::Float64
    seasonal_ratings === nothing && return Float64(fallback_power)
    snapshot_year = year(financial_year_bounds(financial_year).end_exclusive)
    first_year = parse(Int, first(_ISP26_SEASONAL_RATING_WINTER_YEARS))
    last_year = parse(Int, last(_ISP26_SEASONAL_RATING_WINTER_YEARS))
    snapshot_year < first_year && return Float64(fallback_power)
    winter_year = min(snapshot_year, last_year)
    winter_column = Symbol("Winter $(winter_year)")
    matches = if member_asset_keys !== nothing
        members = sort!(unique(String.(member_asset_keys)))
        isempty(members) && throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has no validated members for collapsed " *
                "Core ESS scheme `$(asset_key)`.",
            ),
        )
        member_set = Set(members)
        member_matches = findall(
            value -> !ismissing(value) && strip(String(value)) in member_set,
            seasonal_ratings[!, Symbol("IASR ID")],
        )
        matched_ids =
            strip.(String.(seasonal_ratings[member_matches, Symbol("IASR ID")]))
        length(member_matches) == length(members) && Set(matched_ids) == member_set ||
            throw(
                ArgumentError(
                    "2026 ISP Seasonal ratings does not contain exactly the validated " *
                    "members for collapsed Core ESS scheme `$(asset_key)`: " *
                    "expected $(join(members, ", ")), found $(join(sort!(unique(matched_ids)), ", ")).",
                ),
            )
        all(
            strip(String(seasonal_ratings[row, Symbol("Power Station")])) == station for
            row in member_matches
        ) || throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has a validated member outside station `$(station)` " *
                "for collapsed Core ESS scheme `$(asset_key)`.",
            ),
        )
        member_matches
    else
        key_matches = findall(
            value -> !ismissing(value) && strip(String(value)) == asset_key,
            seasonal_ratings[!, Symbol("IASR ID")],
        )
        isempty(key_matches) ?
        findall(
            value -> !ismissing(value) && strip(String(value)) == station,
            seasonal_ratings[!, Symbol("Power Station")],
        ) : key_matches
    end
    isempty(matches) && return Float64(fallback_power)
    member_asset_keys !== nothing &&
        any(seasonal_ratings[row, winter_column] === missing for row in matches) &&
        throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has a missing Winter $(winter_year) value for " *
                "a validated member of collapsed Core ESS scheme `$(asset_key)`.",
            ),
        )
    if member_asset_keys === nothing
        length(matches) == 1 || throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has $(length(matches)) rows for `$(asset_key)` " *
                "or station `$(station)`. ",
            ),
        )
    end
    value =
        member_asset_keys === nothing ? seasonal_ratings[first(matches), winter_column] :
        sum(Float64(seasonal_ratings[row, winter_column]) for row in matches)
    value === missing && return Float64(fallback_power)
    value isa Real && isfinite(value) || throw(
        ArgumentError(
            "2026 ISP Seasonal ratings has an invalid Winter $(winter_year) value for " *
            "`$(asset_key)`: $(repr(value)).",
        ),
    )
    return Float64(value)
end

function isp2026_named_utility_storage(
    inventory::DataFrame,
    named_ess::DataFrame,
    evidence::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    inventory_by_key =
        Dict(String(row[Symbol("IASR ID")]) => row for row in eachrow(inventory))
    properties_by_key = Dict(String(row.join_key) => row for row in eachrow(evidence))
    bus_names = Dict(Int(id) => String(name) for (name, id) in bus_ids)
    result = DataFrame(
        asset_key = String[],
        station = String[],
        subregion = String[],
        technology_depth = Symbol[],
        core_accounting_depth = Symbol[],
        capacity = Float64[],
        emax = Float64[],
        n = Int[],
        core_member_asset_keys = Union{Missing,Vector{String}}[],
    )
    for row in eachrow(named_ess)
        asset_key = String(row.alias)
        source = get(inventory_by_key, asset_key, nothing)
        member_asset_keys = missing
        if source === nothing
            hasproperty(row, :name) &&
            hasproperty(row, :tech) &&
            String(row.tech) == "PS" || throw(
                ArgumentError(
                    "2026 ISP utility ESS `$(asset_key)` is not an IASR identity " *
                    "and is not a collapsed PHES scheme row.",
                ),
            )
            station = strip(String(row.name))
            technology = "Pumped Hydro Storage"
            members = _isp2026_core_scheme_member_ids(inventory, station)
            member_asset_keys = isempty(members) ? missing : members
        else
            station = strip(String(source[Symbol("Power Station")]))
            technology = strip(String(source[Symbol("Technology Type")]))
        end
        # Core reports these projects separately from the utility-storage depth buckets;
        # Tumut 3 is not Core storage at all (see `_ISP26_TUMUT3_STATION`).
        station in ("Snowy 2.0", "Borumba Pumped Hydro", _ISP26_TUMUT3_STATION) && continue
        property_key = startswith(technology, "Battery storage") ? technology : station
        properties = properties_by_key[property_key]
        ismissing(properties.duration_hours) && throw(
            ArgumentError(
                "2026 ISP utility storage $(row.alias) has no source duration ($(property_key)).",
            ),
        )
        duration_override =
            get(_ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS, station, nothing)
        energy_mwh =
            duration_override === nothing ? Float64(row.emax) :
            Float64(row.capacity) * duration_override
        push!(
            result,
            (
                asset_key,
                station,
                bus_names[Int(row.id_bus)],
                storage_depth(properties.duration_hours),
                isp2026_core_storage_depth(String(row.alias), properties.duration_hours),
                Float64(row.capacity),
                energy_mwh,
                Int(row.n),
                member_asset_keys,
            ),
        )
    end
    return _isp2026_apply_core_scheme_energy_overrides(result, inventory)
end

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
                        _isp2026_core_named_storage_included(
                            String(asset.asset_key),
                            financial_year,
                        ) || continue
                        events = get(
                            events_by_asset,
                            (String(asset.asset_key), Int(scenario)),
                            nothing,
                        )
                        n =
                            events === nothing ? Int(asset.n) :
                            step_value_at(eachrow(events), date, Int(asset.n))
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
                            active_member_asset_keys = [
                                String(k) for k in member_asset_keys if
                                !haskey(retirement_by_member, String(k)) ||
                                    retirement_by_member[String(k)] > date
                            ]
                        end
                        if active_member_asset_keys === nothing ||
                           !isempty(active_member_asset_keys)
                            named_power +=
                                _isp2026_core_fy_winter_power(
                                    seasonal_ratings,
                                    String(asset.asset_key),
                                    hasproperty(asset, :station) ? String(asset.station) :
                                    "",
                                    financial_year,
                                    asset.capacity;
                                    member_asset_keys = active_member_asset_keys,
                                ) * n
                        end
                        named_energy += asset.emax * n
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

"""Return Core `Large-scale storage` MW per `(scenario, financial_year_start, REZ)`."""
function _isp2026_core_rez_storage(core_rez_capacity::AbstractDict, scenarios)
    result = Dict{Tuple{Int,Int,String},Float64}()
    for scenario in scenarios
        table = select_isp2026_odp(core_rez_capacity[scenario])
        table = table[String.(table.Technology) .== "Large-scale storage", :]
        for column in _core_outlook_fy_columns(table, "Core REZ storage outlook")
            fy = parse(Int, first(split(String(column), "-")))
            for row in axes(table, 1)
                result[(Int(scenario), fy, String(table[row, :REZ]))] = _core_outlook_mw(
                    table[row, column],
                    table,
                    row,
                    "Core REZ storage outlook",
                    :capacity_mw,
                )
            end
        end
    end
    return result
end

"""Return named storage MW per `(scenario, financial_year_start, REZ)` for the `named` assets
with a REZ in `rez_by_key`, from each asset's own Core residual contribution."""
function _isp2026_named_rez_storage(
    core_capacity,
    core_energy,
    bus_rows,
    named::DataFrame,
    events,
    rez_by_key::AbstractDict;
    seasonal_ratings,
    member_retirement_records,
)
    result = Dict{Tuple{Int,Int,String},Float64}()
    for index in axes(named, 1)
        rez = get(rez_by_key, String(named.asset_key[index]), nothing)
        rez === nothing && continue
        for row in eachrow(
            build_isp2026_utility_storage_residuals(
                core_capacity,
                core_energy,
                bus_rows,
                named[index:index, :],
                events;
                seasonal_ratings,
                member_retirement_records,
            ),
        )
            row.subregion == named.subregion[index] &&
            row.depth == named.core_accounting_depth[index] || continue
            key = (
                Int(row.scenario),
                parse(Int, first(split(String(row.financial_year), "-"))),
                rez,
            )
            result[key] = get(result, key, 0.0) + Float64(row.named_power)
        end
    end
    return result
end

const _ISP26_NEW_ENTRANT_BESS_ENERGY_CONTRACT = (
    (duration_hours = 1.0, annual_degradation = 0.018, effective_fraction = 0.82),
    (duration_hours = 2.0, annual_degradation = 0.018, effective_fraction = 0.82),
    (duration_hours = 4.0, annual_degradation = 0.014, effective_fraction = 0.86),
    (duration_hours = 8.0, annual_degradation = 0.012, effective_fraction = 0.88),
)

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
        duration => begin
            matches = filter(
                contract -> contract.duration_hours == duration,
                _ISP26_NEW_ENTRANT_BESS_ENERGY_CONTRACT,
            )
            length(matches) == 1 || throw(
                ArgumentError(
                    "Unsupported 2026 New Entrant BESS duration $(duration) h; " *
                    "expected 1, 2, 4, or 8 h.",
                ),
            )
            only(matches)
        end for (family, duration) in keys if family == "BESS"
    )
    return build_new_entrant_storage_ess_rows(
        trajectories,
        properties,
        bus_rows,
        bus_ids;
        energy_contracts = contracts,
    )
end
