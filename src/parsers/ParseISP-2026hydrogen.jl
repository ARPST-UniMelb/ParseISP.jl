# PLEXOS `Purchaser` categories of 2026 ISP electrolysers, by output `Electrolyser.type`.
const _ISP26_HYDROGEN_TYPES = Dict(
    "REZ Baseload Demand for Electrolysers Of All Types" => "BASELOAD",
    "REZ Flexible Electrolyser for Domestic H2 at SRRN" => "DOMESTIC",
    "REZ Flexible Electrolyser for Green Commodities at SRRN" => "COMMODITIES",
    "REZ Flexible Electrolyser for Green Commodities at REZs" => "COMMODITIES",
)
const _ISP26_PLEXOS_PURCHASER_CLASS_ID = "14"
const _ISP26_PLEXOS_NODE_CLASS_ID = "24"
const _ISP26_PLEXOS_CONSTRAINT_CLASS_ID = "77"
const _ISP26_HYDROGEN_DEMAND =
    r"^\S+ H2 (Domestic|Green Commodities) Consumption Purchaser$"

# NOTE: The IASR gives GG and MEL domestic hydrogen, but PLEXOS has no electrolyser there
# and consumes it in the CQ and WNV domestic demands (annual RHS -0.05% to +0.25% from the
# merged IASR). We follow PLEXOS: it places the demand where electrolysers exist.
const _ISP26_HYDROGEN_DOMESTIC_MERGE = Dict("GG" => "CQ", "MEL" => "WNV")
# NOTE: The IASR gives SA green-commodities hydrogen per subregion, while PLEXOS consumes it
# in REZs S1, S3, S5, and S7, split 10:30:50:10 in every non-zero month of all three
# scenarios. We follow PLEXOS: no IASR or report source gives a REZ split.
const _ISP26_HYDROGEN_SA_REZ_SHARES =
    Dict("S1" => 0.1, "S3" => 0.3, "S5" => 0.5, "S7" => 0.1)

_isp2026_fy_start(cell) = year(financial_year_bounds(_isp_cell_text(cell)).start)

"""Return `(scenario, subregion, financial year start) => value` from one 2026 IASR hydrogen
table with `Subregion`, `Region`, `Scenario`, and financial-year columns."""
function _isp2026_hydrogen_table(sources::ISP2026InputsWorkbook, id::Symbol)
    raw = read_xlsx_cells(sources, source_spec(id, 2026))
    return Dict(
        (
            isp2026_scenario_id(_isp_cell_text(raw[row, 3])),
            _isp_cell_text(raw[row, 1]),
            _isp2026_fy_start(raw[1, column]),
        ) => Float64(raw[row, column]) for row = 2:size(raw, 1) for column = 4:size(raw, 2)
    )
end

"""Read the 2026 IASR hydrogen and green-steel inputs: `hydrogen_mt[(scenario, subregion,
use, financial year start)]` (Mt H2, `use` "Domestic" or "Green Commodities"),
`green_steel_twh[(scenario, subregion, financial year start)]`, `monthly_share[(scenario,
calendar month, financial year start)]`, Alkaline `kwh_per_kg[financial year start]`, and
`balance_of_plant` (fraction of electrolyser capacity)."""
function read_isp2026_hydrogen_inputs(sources::ISP2026InputsWorkbook)
    hydrogen_mt = Dict{Tuple{Int,String,String,Int},Float64}()
    for (use, id) in (
        "Domestic" => :hydrogen_demand_domestic_hydrogen_demand,
        "Green Commodities" =>
            :hydrogen_demand_export_and_commod_hydrogen_demand_for_green_commodities,
    )
        for ((scenario, subregion, fy), mt) in _isp2026_hydrogen_table(sources, id)
            hydrogen_mt[(scenario, subregion, use, fy)] = mt
        end
    end

    raw = read_xlsx_cells(
        sources,
        source_spec(:hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles, 2026),
    )
    monthly_share = Dict(
        (
            isp2026_scenario_id(_isp_cell_text(raw[row, 2])),
            Dates.monthname_to_value(_isp_cell_text(raw[row, 1]), Dates.ENGLISH),
            _isp2026_fy_start(raw[1, column]),
        ) => Float64(raw[row, column]) for row = 2:size(raw, 1) for
        column = 3:size(raw, 2)
    )

    raw = read_xlsx_cells(
        sources,
        source_spec(
            :other_hydrogen_assumptions_electrolyser_electricity_consumption_rate,
            2026,
        ),
    )
    # Every 2026 IASR candidate electrolyser is Alkaline (`New Electrolyser Data Summary`).
    row = findfirst(==("Alkaline Electrolyser (AE)"), _isp_cell_text.(raw[:, 1]))
    kwh_per_kg = Dict(
        _isp2026_fy_start(raw[1, column]) => Float64(raw[row, column]) for
        column = 2:size(raw, 2)
    )

    spec = source_spec(:other_hydrogen_assumptions_electrolyser_balance_of_plant, 2026)
    balance_of_plant = Float64(read_xlsx_cells(sources, spec)[2, 2])

    green_steel_twh = _isp2026_hydrogen_table(
        sources,
        :hydrogen_demand_export_and_commod_electricity_demand_for_green_steel,
    )
    return (; hydrogen_mt, green_steel_twh, monthly_share, kwh_per_kg, balance_of_plant)
end

"""Return the electrolyser `Purchaser` rows of one 2026 ISP PLEXOS model: `name`, `type`,
`id_rez`, `bus` (PLEXOS Node), and `demand` (the `… Consumption Purchaser` constraint, or
`missing` for baseload)."""
function _isp2026_hydrogen_purchasers(path::AbstractString)::DataFrame
    categories = Dict{String,String}()
    objects = Dict{String,NamedTuple}()
    memberships = Tuple{String,String}[]
    _isp_each_plexos_record(
        path,
        Set(["t_category", "t_object", "t_membership"]),
    ) do table, fields
        if table == "t_category"
            categories[fields["category_id"]] = fields["name"]
        elseif table == "t_object"
            objects[fields["object_id"]] = (
                class_id = fields["class_id"],
                name = fields["name"],
                category_id = fields["category_id"],
            )
        elseif fields["parent_class_id"] == _ISP26_PLEXOS_PURCHASER_CLASS_ID &&
               fields["child_class_id"] in
               (_ISP26_PLEXOS_NODE_CLASS_ID, _ISP26_PLEXOS_CONSTRAINT_CLASS_ID)
            push!(memberships, (fields["parent_object_id"], fields["child_object_id"]))
        end
    end
    linked = Dict{String,Vector{NamedTuple}}()
    for (parent, child) in memberships
        push!(get!(linked, parent, NamedTuple[]), objects[child])
    end
    rows = NamedTuple[]
    for (id, object) in objects
        object.class_id == _ISP26_PLEXOS_PURCHASER_CLASS_ID || continue
        type = get(_ISP26_HYDROGEN_TYPES, categories[object.category_id], nothing)
        type === nothing && continue
        children = get(linked, id, NamedTuple[])
        demands = [
            child.name for
            child in children if child.class_id == _ISP26_PLEXOS_CONSTRAINT_CLASS_ID &&
                occursin(_ISP26_HYDROGEN_DEMAND, child.name)
        ]
        push!(
            rows,
            (
                name = object.name,
                type = type,
                # Every electrolyser name starts with its REZ, as in `Q1 in CQ …`.
                id_rez = String(first(split(object.name))),
                bus = only(
                    child.name for
                    child in children if child.class_id == _ISP26_PLEXOS_NODE_CLASS_ID
                ),
                demand = isempty(demands) ? missing : only(demands),
            ),
        )
    end
    return sort!(DataFrame(rows), :name)
end

"""Return the electrolysers of the 2026 ISP PLEXOS model of `scenario` (see
`_isp2026_hydrogen_purchasers`) that are baseload or belong to a hydrogen demand."""
function _isp2026_electrolyser_rows(root::AbstractString, scenario::Integer)
    # NOTE: PLEXOS has `S2 to NSA Flexible Electrolyser Purchaser Green Commodities` in no
    # hydrogen demand, with `Max Load` 0. We leave it out: it is not an IASR candidate.
    return filter(
        row -> row.type == "BASELOAD" || !ismissing(row.demand),
        _isp2026_hydrogen_purchasers(_isp_model_path(root, 2026, scenario)),
    )
end

"""Return `(scenario, name, financial year start) => MW`, each flexible electrolyser's
`Max Load` at 1 July of `financial_years` in the 2026 ISP PLEXOS models of `scenarios`."""
function _isp2026_electrolyser_lmax(root::AbstractString, rows, scenarios, financial_years)
    flexible = Set(rows.name[rows.type .!= "BASELOAD"])
    lmax = Dict{Tuple{Int,String,Int},Float64}()
    for scenario in scenarios
        objects, records = _isp_read_model_properties(
            _isp_model_path(root, 2026, scenario),
            ("Max Load",);
            class_ids = (_ISP26_PLEXOS_PURCHASER_CLASS_ID,),
            object_label = "flexible electrolysers",
        ) do fields
            fields["name"] in flexible ?
            (parse(Int, fields["object_id"]) => fields["name"]) : nothing
        end
        for (object_id, name) in objects, fy in financial_years
            lmax[(Int(scenario), name, Int(fy))] = _isp_plexos_property_value_at(
                get(records, (object_id, "Max Load"), NamedTuple[]),
                Date(fy, 7, 1),
            )
        end
    end
    return lmax
end

"""Return `(scenario, name, financial year start) => MW`, each baseload electrolyser's
`balance_of_plant` times the summed `lmax` of the flexible electrolysers in its REZ."""
function _isp2026_hydrogen_baseload(rows::DataFrame, lmax::AbstractDict, balance_of_plant)
    rez = Dict(String(row.name) => String(row.id_rez) for row in eachrow(rows))
    flexible = Dict{Tuple{Int,String,Int},Float64}()
    for ((scenario, name, fy), mw) in lmax
        key = (scenario, rez[name], fy)
        flexible[key] = get(flexible, key, 0.0) + mw
    end
    # NOTE: PLEXOS baseload `Fixed Load` is this value rounded up to 0.1 MW. We follow the
    # IASR: the rounding is a PLEXOS simplification.
    periods = unique((scenario, fy) for (scenario, _, fy) in keys(lmax))
    return Dict(
        (scenario, String(row.name), fy) =>
            balance_of_plant * get(flexible, (scenario, row.id_rez, fy), 0.0) for
        row in eachrow(rows) if row.type == "BASELOAD" for (scenario, fy) in periods
    )
end

"""Return the 2026 ISP PLEXOS hydrogen demands that consume IASR `use` hydrogen of
`subregion`, each with its share."""
function _isp2026_hydrogen_demands(subregion, use)
    use == "Domestic" && return [
        "$(get(_ISP26_HYDROGEN_DOMESTIC_MERGE, subregion, subregion)) H2 Domestic Consumption Purchaser" =>
            1.0,
    ]
    _ISP26_BUS_NEM_REGION[subregion] == "SA" && return [
        "$(rez) H2 Green Commodities Consumption Purchaser" => share for
        (rez, share) in _ISP26_HYDROGEN_SA_REZ_SHARES
    ]
    return ["$(subregion) H2 Green Commodities Consumption Purchaser" => 1.0]
end

"""Return `(scenario, demand, month start) => MWh` for each hydrogen demand in `demands`,
scenario in `scenarios`, and month of `financial_years`: the IASR hydrogen consumed there
times the Alkaline electricity rate and the IASR monthly share."""
function _isp2026_hydrogen_energy(inputs, demands, scenarios, financial_years)
    months = Date(first(financial_years), 7, 1):Month(1):Date(last(financial_years)+1, 6, 1)
    energy = Dict(
        (Int(scenario), demand, date) => 0.0 for scenario in scenarios for
        demand in demands for date in months
    )
    for ((scenario, subregion, use, fy), mt) in inputs.hydrogen_mt
        scenario in scenarios && fy in financial_years && mt > 0 || continue
        for (demand, share) in _isp2026_hydrogen_demands(subregion, use)
            # NOTE: PLEXOS domestic `RHS Month` splits each financial year by days in the
            # month, so it differs from the IASR monthly profile by -10.2% to +7.7% per
            # month and -0.89% to +1.14% per financial year. We follow the IASR: the even
            # daily split is a PLEXOS flattening simplification.
            mwh = mt * share * inputs.kwh_per_kg[fy] * 1e6
            for date = Date(fy, 7, 1):Month(1):Date(fy+1, 6, 1)
                energy[(scenario, demand, date)] +=
                    mwh * inputs.monthly_share[(scenario, month(date), fy)]
            end
        end
    end
    return energy
end

"""Fit `energy` (see `_isp2026_hydrogen_energy`) within the electrolysers' `lmax`: cap each
month above its hydrogen demand's summed `lmax` times the month's hours, and move the excess
to the nearest months of the same financial year. Return `energy`."""
function _isp2026_fit_hydrogen_energy!(energy, rows, lmax, financial_years)
    # NOTE: With the IASR monthly profile, 635 of 12,408 non-zero 2026 demand-months across
    # the three scenarios exceed the summed PLEXOS `Max Load` of their electrolysers, by up to
    # 10%, while no financial year does. No source says how to fit them. Going from July to
    # June, we move each excess to the months 1, 2, ... away in the same financial year, split
    # evenly between the earlier and later month and capped by their spare `lmax`, so annual
    # energy and the IASR shape elsewhere are kept.
    members = Dict(
        demand => rows.name[isequal.(rows.demand, demand)] for
        demand in skipmissing(unique(rows.demand))
    )
    for scenario in unique(key[1] for key in keys(lmax)),
        (demand, names) in members,
        fy in financial_years

        dates = Date(fy, 7, 1):Month(1):Date(fy+1, 6, 1)
        mw = sum(lmax[(scenario, name, fy)] for name in names)
        cap = [mw * 24 * daysinmonth(date) for date in dates]
        values = [energy[(scenario, demand, date)] for date in dates]
        for month in eachindex(values)
            excess = values[month] - cap[month]
            excess > 0 || continue
            values[month] = cap[month]
            distance = 0
            while excess > 0
                distance += 1
                sides = filter(in(eachindex(values)), [month - distance, month + distance])
                isempty(sides) && throw(
                    ArgumentError(
                        "2026 ISP hydrogen energy of $(demand) in scenario $(scenario) " *
                        "exceeds its lmax in financial year $(fy).",
                    ),
                )
                spare = [max(cap[side] - values[side], 0.0) for side in sides]
                if sum(spare) < excess
                    values[sides] .+= spare
                    excess -= sum(spare)
                    continue
                end
                if length(sides) == 1
                    values[only(sides)] += excess
                else
                    earlier = clamp(excess / 2, excess - spare[2], spare[1])
                    values[sides] .+= [earlier, excess - earlier]
                end
                excess = 0.0
            end
        end
        for (date, value) in zip(dates, values)
            energy[(scenario, demand, date)] = value
        end
    end
    return energy
end

"""Return the 2026 arc-furnace load `[(scenario, demand name, financial year start)]`: IASR
green-steel electricity spread evenly over the financial year's hours (MW), for each
subregion with any green-steel electricity."""
function _isp2026_furnace_load(inputs, financial_years)
    subregions = sort!(
        unique(subregion for ((_, subregion, _), twh) in inputs.green_steel_twh if twh > 0),
    )
    # NOTE: PLEXOS Step Change NSA arc-furnace `Fixed Load` divides by 8,784 h in the
    # financial years starting 2032, 2036, 2040, 2044, and 2048 instead of those containing
    # 29 February, so it differs by 0.27% in those ten years. We follow the IASR: PLEXOS
    # uses the wrong years.
    hours(fy) = Dates.value(DateTime(fy + 1, 7, 1) - DateTime(fy, 7, 1)) / 3_600_000
    return Dict(
        (scenario, "DEM_$(subregion)", fy) => twh * 1e6 / hours(fy) for
        ((scenario, subregion, fy), twh) in inputs.green_steel_twh if
        subregion in subregions && fy in financial_years
    )
end

"""Check that the summed `lmax` per subregion, use, and financial year is at least 2026 Core
`Electrolyzer Capacity` (`core`, wide, one development path)."""
function _isp2026_check_hydrogen_capacity(rows, lmax, core)
    demand = Dict(row.name => row.demand for row in eachrow(rows) if !ismissing(row.demand))
    totals = Dict{Tuple{Int,String,Bool,Int},Float64}()
    for ((scenario, name, fy), mw) in lmax
        place = first(split(demand[name]))
        haskey(_ISP26_HYDROGEN_SA_REZ_SHARES, place) && (place = "NSA")
        key = (scenario, place, occursin(" Domestic ", demand[name]), fy)
        totals[key] = get(totals, key, 0.0) + mw
    end
    scenarios, fys = unique(k[1] for k in keys(lmax)), unique(k[3] for k in keys(lmax))
    # NOTE: PLEXOS Slower Growth domestic `Max Load` exceeds Core by up to 0.74 MW in
    # FY2029-30 to FY2031-32, thus `lmax` may exceed Core. We follow PLEXOS: Core has no
    # per-electrolyser split.
    for row in eachrow(core), fy in fys
        Int(row.scenario_id) in scenarios || continue
        key =
            (Int(row.scenario_id), String(row.subregions), row.Technology == "Domestic", fy)
        get(totals, key, 0.0) >= row["$(fy)-$(lpad(mod(fy + 1, 100), 2, '0'))"] || throw(
            ArgumentError("2026 ISP electrolyser lmax is below Core capacity at $(key)."),
        )
    end
    return nothing
end

"""Return the 2026 electrolyser `rows` for the static tables."""
function _isp2026_hydrogen_static_tables(root, scenarios)
    # The three 2026 ISP PLEXOS models have the same electrolysers.
    return (; rows = _isp2026_electrolyser_rows(root, first(scenarios)))
end

"""Return the 2026 electrolyser schedules of `rows` for `scenarios` and `financial_years`:
`electrolyser_lmax` and baseload `electrolyser_load` (MW by `(scenario, name, financial
year start)`), and hydrogen-demand `electrolyser_energy` (monthly MWh identity events)."""
function _isp2026_electrolyser_schedules(
    root,
    inputs_workbook,
    rows,
    core_capacity,
    scenarios,
    financial_years,
)
    lmax = _isp2026_electrolyser_lmax(root, rows, scenarios, financial_years)
    _isp2026_check_hydrogen_capacity(rows, lmax, core_capacity)
    inputs = read_isp2026_hydrogen_inputs(inputs_workbook)
    energy = _isp2026_hydrogen_energy(
        inputs,
        Set(skipmissing(rows.demand)),
        scenarios,
        financial_years,
    )
    _isp2026_fit_hydrogen_energy!(energy, rows, lmax, financial_years)
    events = _empty_identity_events(Float64)
    for (order, key) in
        enumerate(sort!(collect(keys(energy)); by = key -> (key[2], key[1], key[3])))
        push!(events, _identity_event(order, key[2], key[1], key[3], energy[key], :energy))
    end
    return (;
        electrolyser_lmax = lmax,
        electrolyser_load = _isp2026_hydrogen_baseload(rows, lmax, inputs.balance_of_plant),
        electrolyser_energy = events,
    )
end
