"""Source-independent ESS projection, event, and trajectory materialisation."""

# NOTE: ParseISP decision, not an AEMO input: pumped hydro starts at and never falls below 10% of
# `emax` (`eini` and `emin` are percentages of `emax`). The IASR pumped hydro tables publish no
# minimum storage level.
const _PUMPED_HYDRO_STORED_ENERGY_PERCENT = 10.0

"""Return each leg's efficiency from a round-trip fraction, assuming equal charge/discharge losses."""
_storage_symmetric_leg_efficiency(round_trip_fraction::Real) = sqrt(round_trip_fraction)

"""Classify nominal storage duration as shallow (<4 h), medium (4–12 h) or deep (>12 h)."""
function storage_depth(duration_hours::Real)::Symbol
    isfinite(duration_hours) && duration_hours > 0 || throw(
        ArgumentError("Storage duration must be finite and positive: $(duration_hours)."),
    )
    return duration_hours < 4 ? :shallow : duration_hours <= 12 ? :medium : :deep
end

# Reduced storage uses shared ParseISP output conventions; reliability values come from source properties.
const _ESS_REDUCED_STORAGE_CONVENTION = (
    active = true,
    initial_energy_percent = 0.0,
    minimum_power_mw = 0.0,
    minimum_load_mw = 0.0,
    fullout = 0.0,
    partialout = 0.0,
    # Storage without a reliability row uses the VPP 1 h repair convention.
    mttrfull_hours = 1.0,
    n = 1,
    contingency = false,
)


# Storage class settings shared by both editions. `vpp` is coordinated CER storage.
# TODO: Find the source of the battery and pumped hydro `mttrpart` and frequency-response
# settings (`fr_db`, `fr_ad`, `fr_dt`, `fr_frt`, `fr_fr`). The original 2024 parser
# hard-coded them without citing an AEMO input.
# NOTE: ParseISP decision, not an AEMO input: `vpp` storage offers no frequency response,
# inertia, or reserve service, has a power factor of 1, and repairs in 1 h.
const _ESS_CLASS_CONVENTIONS = (
    battery = (
        inertia = 0.0,
        powerfactor = 1.0,
        ffr = true,
        pfr = false,
        res2 = true,
        res3 = false,
        mttrpart = 1.0,
        fr_db = 0.0,
        fr_ad = 0.3,
        fr_dt = 0.05,
        fr_frt = 1000.0,
        fr_fr = 70.0,
    ),
    pumped_hydro = (
        inertia = 2.2,
        powerfactor = 0.85,
        ffr = false,
        pfr = true,
        res2 = true,
        res3 = false,
        mttrpart = 1.0,
        fr_db = 0.0,
        fr_ad = 0.0,
        fr_dt = 0.0,
        fr_frt = 0.0,
        fr_fr = 70.0,
    ),
    vpp = (
        inertia = 0.0,
        powerfactor = 1.0,
        ffr = false,
        pfr = false,
        res2 = false,
        res3 = false,
        mttrpart = 1.0,
        fr_db = 0.0,
        fr_ad = 0.0,
        fr_dt = 0.0,
        fr_frt = 0.0,
        fr_fr = 0.0,
    ),
)

const _ESS_NORMALIZED_COLUMNS = (
    :output_order,
    :asset_key,
    :name,
    :alias,
    :tech,
    :type,
    :capacity,
    :investment,
    :active,
    :id_bus,
    :ch_eff,
    :dch_eff,
    :eini,
    :emin,
    :emax,
    :pmin,
    :pmax,
    :lmin,
    :lmax,
    :fullout,
    :partialout,
    :mttrfull,
    :mttrpart,
    :inertia,
    :powerfactor,
    :ffr,
    :pfr,
    :res2,
    :res3,
    :fr_db,
    :fr_ad,
    :fr_dt,
    :fr_frt,
    :fr_fr,
    :longitude,
    :latitude,
    :n,
    :contingency,
)

const _ESS_OUTPUT_FIELDS = (
    (:id_ess, Int),
    (:name, String),
    (:alias, String),
    (:tech, String),
    (:type, String),
    (:capacity, Float64),
    (:investment, Bool),
    (:active, Bool),
    (:id_bus, Int),
    (:ch_eff, Float64),
    (:dch_eff, Float64),
    (:eini, Float64),
    (:emin, Float64),
    (:emax, Float64),
    (:emax_nom, Union{Missing,Float64}),
    (:emax_derating_ann, Union{Missing,Float64}),
    (:emax_derating_const, Union{Missing,Float64}),
    (:pmin, Float64),
    (:pmax, Float64),
    (:lmin, Float64),
    (:lmax, Float64),
    (:fullout, Float64),
    (:partialout, Float64),
    (:mttrfull, Float64),
    (:mttrpart, Float64),
    (:inertia, Float64),
    (:powerfactor, Float64),
    (:ffr, Bool),
    (:pfr, Bool),
    (:res2, Bool),
    (:res3, Bool),
    (:fr_db, Float64),
    (:fr_ad, Float64),
    (:fr_dt, Float64),
    (:fr_frt, Float64),
    (:fr_fr, Float64),
    (:longitude, Float64),
    (:latitude, Float64),
    (:n, Int),
    (:contingency, Bool),
)

const _ESS_TRAJECTORY_COLUMNS =
    (:output_order, :asset_key, :scenario, :date, :pmax, :lmax, :emax)

"""Project normalized ESS facts into the exact `MOD_ESS` column order."""
function ess_output_dataframe(rows::DataFrame; require_complete::Bool = false)
    _validate_identity_rows(rows, _ESS_NORMALIZED_COLUMNS, "ESS rows")
    ordered = sort(rows, :output_order)
    values = Dict{Symbol,Vector}(:id_ess => collect(1:nrow(ordered)))
    for (field, _) in _ESS_OUTPUT_FIELDS
        haskey(values, field) ||
            (values[field] = [_row_value(row, field) for row in eachrow(ordered)])
    end
    require_complete &&
        _require_complete_values(values, _ESS_OUTPUT_FIELDS, "normalized ESS output")

    return _project_output_dataframe(values, _ESS_OUTPUT_FIELDS)
end

"""Append complete normalized ESS rows without renumbering existing rows."""
function append_ess_output!(target::DataFrame, rows::DataFrame; ids::AbstractDict)
    projected = ess_output_dataframe(rows; require_complete = true)
    if isempty(target) && names(projected) != names(target)
        throw(
            ArgumentError(
                "ESS output columns $(names(projected)) do not match empty target columns $(names(target)); " *
                "projected-only = $(setdiff(names(projected), names(target))), " *
                "target-only = $(setdiff(names(target), names(projected)))",
            ),
        )
    end
    return _append_identity_output!(target, rows, projected, :id_ess, ids)
end

"""Append normalized unit-count events to `ESS_n_sched`."""
function append_ess_n_events!(
    target::DataFrame,
    events::DataFrame,
    ess_ids::AbstractDict{<:AbstractString,<:Integer},
)
    ordered = _ordered_event_rows(events, _IDENTITY_EVENT_COLUMNS, "ESS unit events")
    _require_unit_counts(ordered, "ESS")
    for row in eachrow(ordered)
        haskey(ess_ids, string(row.asset_key)) || throw(
            ArgumentError(
                "ESS unit event references unknown asset_key '$(row.asset_key)' at source row $(_row_source(row))",
            ),
        )
    end
    return _append_identity_events!(target, ordered, ess_ids, :id_ess, Int)
end

function _ess_trajectory_rows(trajectories::DataFrame)
    _require_columns(trajectories, _ESS_TRAJECTORY_COLUMNS, "ESS trajectories")
    any(ismissing, trajectories.output_order) &&
        throw(ArgumentError("ESS trajectories contain a missing output_order"))
    any(ismissing, trajectories.asset_key) &&
        throw(ArgumentError("ESS trajectories contain a missing asset_key"))
    any(ismissing, trajectories.scenario) &&
        throw(ArgumentError("ESS trajectories contain a missing scenario"))
    ordered = sort(trajectories, [:output_order, :scenario, :date])
    seen = Set{Tuple{String,Int,DateTime}}()
    for row in eachrow(ordered)
        key = (string(row.asset_key), Int(row.scenario), DateTime(row.date))
        key in seen && throw(ArgumentError("ESS trajectories contain duplicate key $(key)"))
        push!(seen, key)
    end
    return ordered
end

function _append_ess_trajectory!(target, ordered, ess_ids, field::Symbol)
    next_id = _next_schedule_id(target)
    count = 0
    for row in eachrow(ordered)
        value = getproperty(row, field)
        value === missing && continue
        count += 1
        push!(
            target,
            (
                id = next_id + count - 1,
                id_ess = Int(ess_ids[string(row.asset_key)]),
                scenario = Int(row.scenario),
                date = DateTime(row.date),
                value = Float64(value),
            ),
        )
    end
    return nothing
end

"""Append normalized ESS capacity and energy trajectories to their schedules."""
function populate_ess_trajectory_schedules!(
    pmax_target::DataFrame,
    lmax_target::DataFrame,
    emax_target::DataFrame,
    trajectories::DataFrame,
    ess_ids::AbstractDict{<:AbstractString,<:Integer},
)
    ordered = _ess_trajectory_rows(trajectories)
    for row in eachrow(ordered)
        haskey(ess_ids, string(row.asset_key)) || throw(
            ArgumentError(
                "ESS trajectory references unknown asset_key '$(row.asset_key)' at source row $(_row_source(row))",
            ),
        )
    end
    _append_ess_trajectory!(pmax_target, ordered, ess_ids, :pmax)
    _append_ess_trajectory!(lmax_target, ordered, ess_ids, :lmax)
    _append_ess_trajectory!(emax_target, ordered, ess_ids, :emax)
    return nothing
end

"""Append intrinsic ESS power capacity from explicit pmax trajectories."""
function populate_ess_capacity_trajectory_schedules!(
    target::DataFrame,
    trajectories::DataFrame,
    ess_ids::AbstractDict{<:AbstractString,<:Integer},
)
    ordered = _ess_trajectory_rows(trajectories)
    rows = NamedTuple[]
    for group in groupby(ordered, [:asset_key, :scenario])
        asset_key = String(first(group.asset_key))
        scenario = Int(first(group.scenario))
        haskey(ess_ids, asset_key) || throw(
            ArgumentError(
                "ESS capacity trajectory references unknown asset_key `$(asset_key)`.",
            ),
        )
        pmax = missing
        previous = missing
        for row in eachrow(sort(group, :date))
            if row.pmax !== missing
                pmax = Float64(row.pmax)
            end
            pmax === missing && throw(
                ArgumentError(
                    "ESS capacity trajectory for `$(asset_key)` has no pmax state " *
                    "at $(row.date).",
                ),
            )
            value = pmax
            isfinite(value) && value >= 0.0 || throw(
                ArgumentError(
                    "ESS capacity trajectory for `$(asset_key)` has invalid value $(value).",
                ),
            )
            previous !== missing && value == previous && continue
            push!(rows, (asset_key, scenario, date = DateTime(row.date), value))
            previous = value
        end
    end
    next_id = _next_schedule_id(target)
    sort!(rows; by = row -> (ess_ids[row.asset_key], row.scenario, row.date))
    for (offset, row) in enumerate(rows)
        push!(
            target,
            (
                id = next_id + offset - 1,
                id_ess = Int(ess_ids[row.asset_key]),
                scenario = row.scenario,
                date = row.date,
                value = row.value,
            ),
        )
    end
    return nothing
end

"""Build the shared static ESS field `NamedTuple` for utility/New Entrant storage, preserving common efficiency, reliability and class conventions."""
function _storage_ess_row_fields(
    asset_key::AbstractString,
    properties,
    power::Real,
    load::Real,
    energy_mwh::Real,
    bus,
    bus_id::Integer;
    tech::AbstractString,
    type::AbstractString,
    class,
    investment::Bool,
    name::AbstractString = asset_key,
    minimum_soc::Float64 = coalesce(properties.minimum_state_of_charge, 0.0),
    initial_energy_percent::Real = tech == "PS" ? _PUMPED_HYDRO_STORED_ENERGY_PERCENT :
                                   _ESS_REDUCED_STORAGE_CONVENTION.initial_energy_percent,
    capacity_mw = nothing,
    emax_nom = missing,
    emax_derating_ann = missing,
    emax_derating_const = missing,
)::NamedTuple
    convention = _ESS_REDUCED_STORAGE_CONVENTION
    # Reconciled IASR IDs keep distinct identities within one station, so the
    # alias is always the asset key.
    return (
        asset_key = String(asset_key),
        name = String(name),
        alias = String(asset_key),
        tech = String(tech),
        type = String(type),
        capacity = capacity_mw === nothing ? Float64(power) : Float64(capacity_mw),
        investment = investment,
        active = convention.active,
        id_bus = Int(bus_id),
        ch_eff = Float64(properties.charge_efficiency),
        dch_eff = Float64(properties.discharge_efficiency),
        eini = Float64(initial_energy_percent),
        emin = tech == "PS" ? _PUMPED_HYDRO_STORED_ENERGY_PERCENT : 100 * minimum_soc,
        emax = Float64(energy_mwh),
        emax_nom = ismissing(emax_nom) ? missing : Float64(emax_nom),
        emax_derating_ann = ismissing(emax_derating_ann) ? missing :
                            Float64(emax_derating_ann),
        emax_derating_const = ismissing(emax_derating_const) ? missing :
                              Float64(emax_derating_const),
        pmin = convention.minimum_power_mw,
        pmax = Float64(power),
        lmin = convention.minimum_load_mw,
        lmax = Float64(load),
        fullout = Float64(properties.fullout),
        partialout = convention.partialout,
        mttrfull = Float64(properties.mttrfull_hours),
        mttrpart = class.mttrpart,
        inertia = Float64(class.inertia),
        powerfactor = Float64(class.powerfactor),
        ffr = Bool(class.ffr),
        pfr = Bool(class.pfr),
        res2 = Bool(class.res2),
        res3 = Bool(class.res3),
        fr_db = Float64(class.fr_db),
        fr_ad = Float64(class.fr_ad),
        fr_dt = Float64(class.fr_dt),
        fr_frt = Float64(class.fr_frt),
        fr_fr = Float64(class.fr_fr),
        longitude = Float64(bus.longitude),
        latitude = Float64(bus.latitude),
        n = convention.n,
        contingency = Bool(convention.contingency),
    )
end


"""Aggregate published member ratings into existing ESS owners, retaining the source years."""
function _ess_owner_seasonal_ratings(seasonal, members)
    allunique(lowercase.(String.(members.member_asset_key))) ||
        throw(ArgumentError("An ESS seasonal member has more than one owner."))
    result = DataFrame(
        asset_key = String[],
        rating_year = Int[],
        state = Symbol[],
        rating_mw = Float64[],
        source_row = Int[],
    )
    for owner in groupby(members, :asset_key)
        keys = Set(lowercase.(String.(owner.member_asset_key)))
        selected = filter(row -> lowercase(String(row.asset_key)) in keys, seasonal)
        for group in groupby(selected, [:rating_year, :state])
            observed = lowercase.(String.(group.asset_key))
            length(observed) == length(keys) && Set(observed) == keys || throw(
                ArgumentError(
                    "ESS $(first(owner.asset_key)) has incomplete seasonal members.",
                ),
            )
            any(ismissing, group.rating_mw) && throw(
                ArgumentError(
                    "ESS $(first(owner.asset_key)) has missing seasonal member MW.",
                ),
            )
            push!(
                result,
                (
                    String(first(owner.asset_key)),
                    Int(first(group.rating_year)),
                    first(group.state),
                    sum(group.rating_mw),
                    minimum(group.source_row),
                ),
            )
        end
    end
    return result
end

"""Rate each member before summing owners, so retirement removes that member's MW."""
function _member_seasonal_pmax_events(
    assets,
    members,
    seasonal,
    retirements,
    timeslice,
    scenarios,
    dstart,
    dend,
    rating_boundaries,
)
    keys = Set(lowercase.(String.(members.member_asset_key)))
    ratings = _seasonal_rating_indexes(
        filter(row -> lowercase(String(row.asset_key)) in keys, seasonal),
    )
    targets = DataFrame(
        output_order = collect(1:nrow(members)),
        asset_key = String.(members.member_asset_key),
        capacity = [
            Float64(ratings.maxima[lowercase(String(key))][1]) for
            key in members.member_asset_key
        ],
    )
    regions = Dict(
        lowercase(String(row.member_asset_key)) => String(row.region) for
        row in eachrow(members)
    )
    _validate_seasonal_region_keys(regions)
    limits = _empty_identity_events(Float64)
    for row in eachrow(retirements)
        push!(
            limits,
            _identity_event(
                nrow(limits) + 1,
                row.member_asset_key,
                Int(row.scenario),
                DateTime(row.date),
                0.0,
                :retirement,
            ),
        )
    end
    member_events = _seasonal_pmax_events(
        targets,
        regions,
        ratings,
        timeslice,
        scenarios,
        dstart,
        dend,
        rating_boundaries;
        limits,
    )
    member_histories = Dict(
        (String(first(group.asset_key)), Int(first(group.scenario))) =>
            sort(group, :date) for
        group in groupby(member_events, [:asset_key, :scenario])
    )
    output_order =
        Dict(String(row.asset_key) => Int(row.output_order) for row in eachrow(assets))
    events = _empty_identity_events(Float64)
    for owner in groupby(members, :asset_key), scenario in scenarios
        key = String(first(owner.asset_key))
        histories = [
            member_histories[(member, Int(scenario))] for
            member in String.(owner.member_asset_key)
        ]
        dates = sort!(
            unique(DateTime[row.date for history in histories for row in eachrow(history)]),
        )
        previous = nothing
        for date in dates
            power = sum(step_value_at(eachrow(history), date, 0.0) for history in histories)
            if previous === nothing || power != previous
                push!(
                    events,
                    _identity_event(
                        output_order[key],
                        key,
                        Int(scenario),
                        date,
                        Float64(power),
                        :seasonal_rating,
                    ),
                )
                previous = power
            end
        end
    end
    return events
end

"""Apply source technology factors once to the original dated nominal storage stock."""
function _storage_stock_seasonal_pmax_events(
    stock,
    factors,
    named_technologies,
    regions_by_subregion,
    timeslice,
    scenarios,
    dstart,
    dend,
    rating_boundaries,
)
    by_technology = Dict(
        String(first(group.technology)) => group for group in groupby(factors, :technology)
    )
    by_class = Dict{Tuple{String,Float64},String}()
    for technology in keys(by_technology)
        matched =
            match(r"^(Battery storage|Pumped Hydro) \((\d+)hrs? storage\)$"i, technology)
        matched === nothing && continue
        family = lowercase(matched[1]) == "battery storage" ? "BESS" : "PHES"
        by_class[(family, parse(Float64, matched[2]))] = technology
    end
    constants = Dict{String,Dict{Symbol,Tuple{Float64,Int}}}()
    regions = Dict{String,String}()
    assets = DataFrame(output_order = Int[], asset_key = String[], capacity = Float64[])
    for group in groupby(stock, :asset_key)
        row = first(eachrow(group))
        key = String(row.asset_key)
        technology =
            haskey(named_technologies, key) ? named_technologies[key] :
            by_class[(String(row.family), Float64(row.duration_hours))]
        regions[lowercase(key)] = String(regions_by_subregion[String(row.subregion)])
        all(==(1.0), by_technology[technology].factor) && continue
        constants[lowercase(key)] = Dict(
            r.state => (Float64(r.factor), Int(r.source_row)) for
            r in eachrow(by_technology[technology])
        )
        push!(assets, (nrow(assets) + 1, key, 1.0))
    end
    _validate_seasonal_region_keys(regions)
    factor_events = _seasonal_pmax_events(
        assets,
        regions,
        nothing,
        timeslice,
        scenarios,
        dstart,
        dend,
        rating_boundaries;
        constant_ratings = constants,
    )
    factor_histories = Dict(
        (String(first(group.asset_key)), Int(first(group.scenario))) =>
            sort(group, :date) for
        group in groupby(factor_events, [:asset_key, :scenario])
    )
    events = _empty_identity_events(Float64)
    for group in groupby(stock, [:asset_key, :scenario])
        key, scenario = String(first(group.asset_key)), Int(first(group.scenario))
        scenario in scenarios || continue
        haskey(constants, lowercase(key)) || continue
        history = [
            (date = DateTime(row.date), value = Float64(row.pmax)) for
            row in eachrow(sort(group, :date))
        ]
        factor = factor_histories[(key, scenario)]
        dates = sort!(unique(vcat([dstart], DateTime.(group.date), DateTime.(factor.date))))
        previous = nothing
        for date in dates
            dstart <= date <= dend || continue
            power =
                step_value_at(history, date, 0.0) *
                step_value_at(eachrow(factor), date, 1.0)
            if previous === nothing || power != previous
                push!(
                    events,
                    _identity_event(
                        nrow(events) + 1,
                        key,
                        scenario,
                        date,
                        power,
                        :seasonal_rating,
                    ),
                )
                previous = power
            end
        end
    end
    return events
end

"""Replace rated ESS pmax rows; nominal stock, pumping and energy producers retain their own fields."""
function _replace_ess_seasonal_pmax!(target, events, ess_ids)
    isempty(events) && return nothing
    pairs = Set(
        (Int(ess_ids[String(row.asset_key)]), Int(row.scenario)) for row in eachrow(events)
    )
    filter!(row -> !((Int(row.id_ess), Int(row.scenario)) in pairs), target)
    _append_identity_events!(target, events, ess_ids, :id_ess, Float64)
    sort!(target, [:id_ess, :scenario, :date])
    target.id = collect(1:nrow(target))
    return nothing
end
