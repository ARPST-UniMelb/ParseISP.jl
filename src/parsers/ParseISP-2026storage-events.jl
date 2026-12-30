function build_isp2026_ess_commissioning_events(
    inventory::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    return _isp2026_commissioning_events(
        inventory,
        capacity,
        scenarios,
        "ESS",
        _isp2026_is_storage_identity,
    )
end

function _isp2026_validate_ess_units(records, asset_key, scenario)
    states = Dict{Union{Nothing,Date},Float64}()
    positive_seen = false
    retired = false
    for record in records
        context = "2026 ISP ESS `$(asset_key)` in scenario $(scenario)"
        record.value in (0.0, 1.0) && record.date_to === nothing || throw(
            ArgumentError("$(context) has unsupported PLEXOS Units records: $(records)."),
        )
        previous = get!(states, record.date_from, record.value)
        previous == record.value ||
            throw(ArgumentError("$(context) has conflicting Units at $(record.date_from)."))
        if isone(record.value)
            retired && throw(ArgumentError("$(context) reactivates after retirement."))
            positive_seen = true
        else
            positive_seen && record.date_from !== nothing || throw(
                ArgumentError(
                    "$(context) has no positive Units state before dated retirement.",
                ),
            )
            retired = true
        end
    end
    return nothing
end

function _isp2026_ess_owner_members(owner, capacity::DataFrame)
    id_column = _isp_column(
        capacity,
        ("IASR ID",),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    power_column = _isp_column(
        capacity,
        ("Installed capacity (MW)",),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    owner_key = String(owner.alias)
    direct = findall(String.(capacity[!, id_column]) .== owner_key)
    if !isempty(direct)
        return [
            (asset_key = owner_key, power_mw = Float64(capacity[row, power_column])) for
            row in direct
        ]
    end
    station = String(owner.name)
    technology_column = _isp_column(
        capacity,
        ("Technology", "Technology Type"),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    matches = findall(
        (String.(capacity[!, Symbol("Power Station")]) .== station) .&
        occursin.("pumped hydro", lowercase.(String.(capacity[!, technology_column]))),
    )
    return [
        (
            asset_key = String(capacity[row, id_column]),
            power_mw = Float64(capacity[row, power_column]),
        ) for row in matches
    ]
end

function _isp2026_ess_retirement_records(
    root::AbstractString,
    ess::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    member_owner = Dict{String,String}()
    member_power = Dict{String,Float64}()
    for owner in eachrow(ess)
        for member in _isp2026_ess_owner_members(owner, capacity)
            member_owner[member.asset_key] = String(owner.alias)
            member_power[member.asset_key] = member.power_mw
        end
    end
    isempty(member_owner) && return DataFrame(
        owner_asset_key = String[],
        member_asset_key = String[],
        scenario = Int[],
        date = DateTime[],
        power_mw = Float64[],
    )
    commissioning_dates =
        Dict(String(row."IASR ID") => row."Commissioning date" for row in eachrow(capacity))
    rows = NamedTuple[]
    for scenario in scenarios
        retirements = _isp_read_model_retirement_dates(
            _isp_model_path(root, ISP26(), scenario),
            Set(keys(member_owner)),
            scenario;
            class_ids = ("2", "7"),
            validate_units = _isp2026_validate_ess_units,
        )
        for retirement in eachrow(retirements)
            member_key = String(retirement."IASR ID")
            commissioning = commissioning_dates[member_key]
            ismissing(commissioning) ||
                DateTime(retirement.date) > DateTime(commissioning) ||
                throw(
                    ArgumentError(
                        "2026 ISP ESS `$(member_key)` retires at $(retirement.date), " *
                        "which does not follow commissioning at $(commissioning).",
                    ),
                )
            push!(
                rows,
                (
                    owner_asset_key = member_owner[member_key],
                    member_asset_key = member_key,
                    scenario = Int(scenario),
                    date = DateTime(retirement.date),
                    power_mw = member_power[member_key],
                ),
            )
        end
    end
    return DataFrame(rows)
end

function _isp2026_ess_retirement_events(
    records::DataFrame,
    ess::DataFrame,
    capacity::DataFrame,
)::DataFrame
    events = _empty_identity_events()
    isempty(records) && return events
    ess_by_key = Dict(String(row.alias) => row for row in eachrow(ess))
    for group in groupby(records, [:owner_asset_key, :scenario])
        owner_key = String(group.owner_asset_key[1])
        owner = ess_by_key[owner_key]
        members =
            String.(getfield.(_isp2026_ess_owner_members(owner, capacity), :asset_key))
        retired_members = String.(group.member_asset_key)
        length(unique(retired_members)) == length(retired_members) || throw(
            ArgumentError(
                "2026 ISP ESS `$(owner_key)` has duplicate PLEXOS retirement records " *
                "in scenario $(group.scenario[1]).",
            ),
        )
        Set(retired_members) == Set(members) || continue
        push!(
            events,
            _identity_event(
                nrow(events) + 1,
                owner_key,
                Int(group.scenario[1]),
                maximum(group.date),
                0,
                :retirement,
            ),
        )
    end
    return events
end

function _isp2026_ess_capability_events(
    records::DataFrame,
    ess::DataFrame,
    capacity::DataFrame,
)::DataFrame
    isempty(records) && return _empty_ess_trajectory_rows()
    ess_by_key = Dict(String(row.alias) => row for row in eachrow(ess))
    rows = NamedTuple[]
    for owner_group in groupby(records, :owner_asset_key)
        owner_key = String(owner_group.owner_asset_key[1])
        owner = ess_by_key[owner_key]
        members = _isp2026_ess_owner_members(owner, capacity)
        length(members) > 1 || continue
        for scenario_group in groupby(owner_group, :scenario)
            retirement_by_member = Dict(
                String(row.member_asset_key) => DateTime(row.date) for
                row in eachrow(scenario_group)
            )
            for date in sort(unique(DateTime.(scenario_group.date)))
                active_power = sum(
                    member.power_mw for member in members if
                    !haskey(retirement_by_member, member.asset_key) ||
                        retirement_by_member[member.asset_key] > date;
                    init = 0.0,
                )
                push!(
                    rows,
                    (
                        output_order = Int(owner.output_order),
                        asset_key = owner_key,
                        scenario = Int(scenario_group.scenario[1]),
                        date,
                        pmax = active_power,
                        # Active members keep the scheme's pump-to-generation ratio.
                        # NOTE: Scaling by the scheme's pump-to-generation ratio is exact only
                        # when every member has the same ratio; a partial retirement of members
                        # with different ratios would need the active members' own pump loads.
                        lmax = active_power * Float64(owner.lmax) / Float64(owner.capacity),
                        emax = active_power == 0.0 ? 0.0 : Float64(owner.emax),
                    ),
                )
            end
        end
    end
    return isempty(rows) ? _empty_ess_trajectory_rows() : DataFrame(rows)
end

function _isp2026_apply_core_scheme_event_overrides(
    events::DataFrame,
    inventory::DataFrame,
)::DataFrame
    output = copy(events, copycols = true)
    for station in keys(_ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH)
        members = Set(_isp2026_core_scheme_member_ids(inventory, station))
        member_rows = findall(asset -> String(asset) in members, output.asset_key)
        isempty(member_rows) && continue
        output[member_rows, :asset_key] .= station
        for group in groupby(output[member_rows, :], [:asset_key, :scenario, :date])
            signatures = [(row.value, row.event) for row in eachrow(group)]
            all(signature == first(signatures) for signature in signatures) || throw(
                ArgumentError(
                    "2026 ISP Core ESS scheme `$(station)` has conflicting " *
                    "member lifecycle events at $(group.date[1]).",
                ),
            )
        end
        output = unique(output, [:asset_key, :scenario, :date, :value, :event])
    end
    output.output_order = collect(1:nrow(output))
    return output
end

function _isp2026_ess_seasonal_members(ess, inventory, seasonal)
    members =
        DataFrame(asset_key = String[], member_asset_key = String[], region = String[])
    inventory_ids =
        Dict(String(row[Symbol("IASR ID")]) => row for row in eachrow(inventory))
    rated = Set(lowercase.(String.(seasonal.asset_key)))
    for owner in eachrow(ess)
        key = String(owner.asset_key)
        source_ids =
            haskey(inventory_ids, key) ? [key] :
            _isp2026_core_scheme_member_ids(inventory, strip(String(owner.name)))
        isempty(source_ids) && continue
        for source_id in source_ids
            source = inventory_ids[source_id]
            _isp2026_is_storage_identity(source[Symbol("Technology Type")]) || throw(
                ArgumentError(
                    "ESS $(repr(key)) contains a non-storage source member $(repr(source_id)).",
                ),
            )
            lowercase(source_id) in rated || throw(
                ArgumentError(
                    "ESS $(repr(key)) has an unrated source member $(repr(source_id)).",
                ),
            )
            push!(members, (key, source_id, String(source.Region)))
        end
    end
    expected = Set(
        lowercase(String(row[Symbol("IASR ID")])) for row in eachrow(inventory) if
        _isp2026_is_storage_identity(row[Symbol("Technology Type")]) &&
            lowercase(String(row[Symbol("IASR ID")])) in rated
    )
    missing_members = setdiff(expected, Set(lowercase.(members.member_asset_key)))
    isempty(missing_members) || throw(
        ArgumentError(
            "Rated ESS source members have no output owner: $(sort!(collect(missing_members))).",
        ),
    )
    return members
end
