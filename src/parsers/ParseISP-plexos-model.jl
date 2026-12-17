"""Return `(scenario_id, IASR ID) => retirement date` from a retirement table."""
function _isp_retirement_lookup(retirements)
    retirements === nothing && return Dict{Tuple{Int,String},DateTime}()
    _require_columns(retirements, (:scenario_id, Symbol("IASR ID"), :date), "retirements")
    result = Dict{Tuple{Int,String},DateTime}()
    for row in eachrow(retirements)
        (row."IASR ID" === missing || row.date === missing) && continue
        key = (Int(row.scenario_id), String(strip(String(row."IASR ID"))))
        isempty(key[2]) && continue
        date = DateTime(row.date)
        previous = get!(result, key, date)
        previous == date || throw(
            ArgumentError(
                "Retirements have contradictory dates for scenario $(key[1]) unit " *
                "$(repr(key[2])): $(previous) and $(date).",
            ),
        )
    end
    return result
end

function _isp_each_plexos_record(
    consume::Function,
    path::AbstractString,
    tables::AbstractSet{String},
)
    open_tags = Dict("<$(table)>" => table for table in tables)
    active = nothing
    fields = Dict{String,String}()
    open(path, "r") do io
        for line in eachline(io)
            text = strip(line)
            if active === nothing
                table = get(open_tags, text, nothing)
                table === nothing && continue
                active = table
                empty!(fields)
                continue
            end
            if text == "</$(active)>"
                consume(String(active), fields)
                active = nothing
                empty!(fields)
                continue
            end
            matched = match(r"^<([^/>]+)>(.*)</\1>$", text)
            matched === nothing && continue
            value = replace(
                matched.captures[2],
                "&lt;" => "<",
                "&gt;" => ">",
                "&quot;" => "\"",
                "&apos;" => "'",
                "&amp;" => "&",
            )
            fields[String(matched.captures[1])] = value
        end
    end
    active === nothing ||
        throw(ArgumentError("ISP PLEXOS XML $(path) ends inside <$(active)>."))
    return nothing
end

function _isp_plexos_property_value_at(records, boundary::Date)
    found = false
    best_effective = Date(1, 1, 1)
    best_value = 0.0
    for record in records
        (record.date_from === nothing || record.date_from <= boundary) || continue
        (record.date_to === nothing || boundary <= record.date_to) || continue
        effective = something(record.date_from, Date(1, 1, 1))
        if !found || effective > best_effective
            found = true
            best_effective = effective
            best_value = record.value
        elseif effective == best_effective && record.value != best_value
            throw(
                ArgumentError(
                    "ISP PLEXOS property has contradictory values at $(effective).",
                ),
            )
        end
    end
    return found ? best_value : 0.0
end

"""Read selected Core-model objects and their effective-dated PLEXOS properties."""
function _isp_read_model_properties(
    select_object::Function,
    path::AbstractString,
    properties;
    class_ids = ("2",),
    object_label::AbstractString = "generator units",
    include_data_id::Bool = false,
    include_tag::Bool = false,
)
    isfile(path) || throw(ArgumentError("ISP PLEXOS model XML not found: $(path)."))
    objects = Dict{Int,String}()
    property_names = Dict{Int,String}()
    all_system_memberships = Dict{Int,Int}()
    _isp_each_plexos_record(
        path,
        Set(["t_object", "t_property", "t_membership"]),
    ) do table, fields
        if table == "t_object"
            get(fields, "class_id", "") in class_ids || return
            object = select_object(fields)
            object === nothing || push!(objects, object)
        elseif table == "t_property"
            name = get(fields, "name", "")
            name in properties || return
            property_names[parse(Int, fields["property_id"])] = name
        elseif get(fields, "parent_class_id", "") == "1" &&
               get(fields, "child_class_id", "") in class_ids
            membership_id = parse(Int, fields["membership_id"])
            haskey(all_system_memberships, membership_id) && throw(
                ArgumentError(
                    "ISP PLEXOS XML contains duplicate membership $(membership_id).",
                ),
            )
            all_system_memberships[membership_id] = parse(Int, fields["child_object_id"])
        end
    end
    isempty(objects) && throw(
        ArgumentError(
            "ISP PLEXOS model XML $(path) contains none of the required $(object_label).",
        ),
    )
    system_memberships = Dict(
        membership_id => object_id for
        (membership_id, object_id) in all_system_memberships if haskey(objects, object_id)
    )
    missing_memberships = setdiff(Set(keys(objects)), Set(values(system_memberships)))
    isempty(missing_memberships) || throw(
        ArgumentError(
            "ISP PLEXOS model XML $(path) has $(object_label) without System " *
            "memberships: $(sort!(collect(missing_memberships))).",
        ),
    )

    data = NamedTuple[]
    date_from = Dict{Int,Date}()
    date_to = Dict{Int,Date}()
    tags = Dict{Int,Vector{Int}}()
    tables = Set(["t_data", "t_date_from", "t_date_to"])
    include_tag && push!(tables, "t_tag")
    _isp_each_plexos_record(path, tables) do table, fields
        data_id_text = get(fields, "data_id", "")
        isempty(data_id_text) && return
        data_id = parse(Int, data_id_text)
        if table == "t_tag"
            push!(get!(tags, data_id, Int[]), parse(Int, fields["object_id"]))
            return
        end
        if table == "t_date_from" || table == "t_date_to"
            date_text = get(fields, "date", "")
            length(date_text) >= 10 || throw(
                ArgumentError(
                    "ISP PLEXOS XML $(path) has an invalid date for data $(data_id).",
                ),
            )
            destination = table == "t_date_from" ? date_from : date_to
            destination[data_id] = Date(date_text[1:10])
            return
        end
        membership_text = get(fields, "membership_id", "")
        property_text = get(fields, "property_id", "")
        (isempty(membership_text) || isempty(property_text)) && return
        membership_id = parse(Int, membership_text)
        haskey(system_memberships, membership_id) || return
        property_id = parse(Int, property_text)
        haskey(property_names, property_id) || return
        value_text = get(fields, "value", "")
        isempty(value_text) &&
            throw(ArgumentError("ISP PLEXOS XML $(path) has no value for data $(data_id)."))
        push!(
            data,
            (
                data_id = data_id,
                object_id = system_memberships[membership_id],
                property = property_names[property_id],
                value = parse(Float64, value_text),
            ),
        )
    end
    # Dates may follow their data records in the XML, so join only after the scan.
    records = Dict{Tuple{Int,String},Vector{NamedTuple}}()
    for row in data
        record = (
            date_from = get(date_from, row.data_id, nothing),
            date_to = get(date_to, row.data_id, nothing),
            value = row.value,
        )
        include_data_id && (record = merge(record, (data_id = row.data_id,)))
        if include_tag
            tag = get(tags, row.data_id, Int[])
            length(tag) <= 1 || throw(
                ArgumentError(
                    "ISP PLEXOS XML $(path) has several tags for data $(row.data_id).",
                ),
            )
            record = merge(record, (tag = isempty(tag) ? nothing : only(tag),))
        end
        push!(get!(records, (row.object_id, row.property), NamedTuple[]), record)
    end
    return objects, records
end

"""Read exact Core-model retirement dates from effective-dated PLEXOS `Units`."""
function _isp_read_model_retirement_dates(
    path::AbstractString,
    target_names::AbstractSet{String},
    scenario_id::Integer;
    class_ids = ("2",),
    validate_units::Function = (records, name, scenario_id) -> nothing,
)
    objects, records = _isp_read_model_properties(path, ("Units",); class_ids) do fields
        name = get(fields, "name", "")
        name in target_names ? (parse(Int, fields["object_id"]) => name) : nothing
    end
    result = DataFrame(
        :scenario_id => Int[],
        Symbol("IASR ID") => String[],
        :date => Date[],
        :source_file => String[],
    )
    for (object_id, name) in sort!(collect(objects); by = last)
        unit_records = sort!(
            get(records, (object_id, "Units"), NamedTuple[]),
            by = record -> something(record.date_from, Date(1, 1, 1)),
        )
        validate_units(unit_records, name, scenario_id)
        positive_seen = false
        retirement_date = nothing
        for record in unit_records
            if record.value > 0.0
                positive_seen = true
            elseif positive_seen && iszero(record.value) && record.date_from !== nothing
                retirement_date = record.date_from
                break
            end
        end
        retirement_date === nothing && continue
        push!(result, (Int(scenario_id), name, retirement_date, String(path)))
    end
    return result
end

"""Read the date each named PLEXOS generator first has units, and that `Units` value, from effective-dated `Units`."""
function _isp_read_model_commissioning_dates(
    path::AbstractString,
    target_names::AbstractSet{String},
    scenario_id::Integer,
)
    objects, records = _isp_read_model_properties(path, ("Units",)) do fields
        name = get(fields, "name", "")
        name in target_names ? (parse(Int, fields["object_id"]) => name) : nothing
    end
    result =
        DataFrame(scenario_id = Int[], name = String[], date = Date[], units = Float64[])
    for (object_id, name) in sort!(collect(objects); by = last)
        unit_records = sort(
            get(records, (object_id, "Units"), NamedTuple[]);
            by = record -> something(record.date_from, Date(1, 1, 1)),
        )
        first_built = findfirst(record -> record.value > 0.0, unit_records)
        first_built === nothing && continue
        record = unit_records[first_built]
        record.date_from === nothing ||
            push!(result, (Int(scenario_id), name, record.date_from, record.value))
    end
    return result
end

# PLEXOS Line class id of each edition's models.
const _ISP_PLEXOS_LINE_CLASS_ID = Dict(2024 => "24", 2026 => "26")

"""
Return `Line name => steps` for the named PLEXOS Lines of one edition scenario model, sorted
by date. Each step is a date on which `Max Flow` or `Min Flow` changes, with `fwcap_delta`
and `rvcap_delta` in MW, or `nothing` when the change differs between Timeslice rows. Dates
whose values repeat the previous date's are not steps.
"""
function _isp_read_model_line_steps(
    root::AbstractString,
    edition::Integer,
    scenario::Integer,
    line_names::AbstractSet{String},
)
    path = _isp_model_path(root, edition, scenario)
    objects, records = _isp_read_model_properties(
        path,
        ("Max Flow", "Min Flow");
        class_ids = (_ISP_PLEXOS_LINE_CLASS_ID[Int(edition)],),
        object_label = "Lines",
        include_data_id = true,
        include_tag = true,
    ) do fields
        name = get(fields, "name", "")
        name in line_names ? (parse(Int, fields["object_id"]) => name) : nothing
    end
    absent = setdiff(line_names, Set(values(objects)))
    isempty(absent) || throw(
        ArgumentError(
            "ISP PLEXOS model XML $(path) has no Line $(join(sort!(collect(absent)), ", ")).",
        ),
    )

    # Min Flow is negative, so its delta flips sign.
    deltas = Dict{Tuple{Int,String},Dict{Date,Union{Nothing,Float64}}}()
    for ((object_id, property), property_records) in records
        values_by_date = Dict{Union{Nothing,Date},Dict{Union{Nothing,Int},Float64}}()
        for record in property_records
            record.date_to === nothing || throw(
                ArgumentError(
                    "End-dated PLEXOS Line flow data $(record.data_id) in $path.",
                ),
            )
            values_by_tag = get!(values_by_date, record.date_from) do
                Dict{Union{Nothing,Int},Float64}()
            end
            tag = record.tag
            haskey(values_by_tag, tag) && throw(
                ArgumentError(
                    "Repeated PLEXOS Line flow tag for $(objects[object_id]) $property in $path.",
                ),
            )
            values_by_tag[tag] = record.value
        end
        previous = get(values_by_date, nothing, Dict{Union{Nothing,Int},Float64}())
        changes = Dict{Date,Union{Nothing,Float64}}()
        for date in sort!([date for date in keys(values_by_date) if date !== nothing])
            current = values_by_date[date]
            current == previous && continue
            difference = if isempty(previous)
                collect(values(current))
            elseif keys(current) == keys(previous)
                [value - previous[tag] for (tag, value) in current]
            end
            changes[date] =
                difference !== nothing && allequal(difference) ?
                (property == "Min Flow" ? -1.0 : 1.0) * first(difference) : nothing
            previous = current
        end
        deltas[(object_id, property)] = changes
    end
    steps = Dict(name => NamedTuple[] for name in line_names)
    for (object_id, name) in objects
        forward = get(deltas, (object_id, "Max Flow"), Dict{Date,Union{Nothing,Float64}}())
        reverse = get(deltas, (object_id, "Min Flow"), Dict{Date,Union{Nothing,Float64}}())
        for date in sort!(collect(union(keys(forward), keys(reverse))))
            push!(
                steps[name],
                (
                    date = date,
                    fwcap_delta = get(forward, date, 0.0),
                    rvcap_delta = get(reverse, date, 0.0),
                ),
            )
        end
    end
    return steps
end

# NOTE: Pumped-hydro stations whose pumping comes from the PLEXOS `Pump Load`, keyed by IASR
# station name, with their PLEXOS generator names. These names equal the IASR unit IDs in
# both editions. The IASR gives these stations no pump capacity, except Kidston, whose 2026
# IASR capacity disagrees with PLEXOS. Tumut 3 keeps its IASR pump capacity, and stations that
# PLEXOS models as `Battery` objects (Borumba, Phoenix, Cethana) pump at generation capacity.
# In 2024 this map deliberately replaces `PARAMETERS_BY_PUMPED_STORAGE` pumping for Snowy 2.0 (2,040 MW in `PARAMETERS_BY_PUMPED_STORAGE`,
# 1,998 MW in PLEXOS) and Wivenhoe (570 MW in `PARAMETERS_BY_PUMPED_STORAGE`, 480 MW in PLEXOS).
const _ISP_PHES_PLEXOS_PUMP_UNITS = Dict(
    "Kidston " => ["Kidston Pumped Storage Hydro 1", "Kidston Pumped Storage Hydro 2"],
    "Shoalhaven" => ["SHGEN01", "SHGEN02", "SHGEN03", "SHGEN04"],
    "Snowy 2.0" =>
        ["SNO2PH01", "SNO2PH02", "SNO2PH03", "SNO2PH04", "SNO2PH05", "SNO2PH06"],
    "Wivenhoe" => ["W/HOE#1", "W/HOE#2"],
)

"""Return `unit => MW`, the PLEXOS `Pump Load` times `Pump Units` of every unit in
`_ISP_PHES_PLEXOS_PUMP_UNITS`. Throws if a listed unit has no `Pump Load`."""
function _isp_read_model_pump_loads(path::AbstractString)
    objects, records = _isp_read_model_properties(
        path,
        ("Pump Load", "Pump Units");
        object_label = "pumped-storage generators",
    ) do fields
        parse(Int, fields["object_id"]) => get(fields, "name", "")
    end
    value(object_id, property, default) =
        haskey(records, (object_id, property)) ?
        only(records[(object_id, property)]).value : default
    loads = Dict(
        name =>
            value(object_id, "Pump Load", 0.0) * value(object_id, "Pump Units", 1.0) for
        (object_id, name) in objects if haskey(records, (object_id, "Pump Load"))
    )
    units = reduce(vcat, values(_ISP_PHES_PLEXOS_PUMP_UNITS))
    unmatched = setdiff(units, keys(loads))
    isempty(unmatched) || throw(
        ArgumentError(
            "PLEXOS model has no `Pump Load` for pumped-hydro units $(sort(unmatched)).",
        ),
    )
    return Dict(unit => loads[unit] for unit in units)
end

"""Return `storage => (energy_mwh, aliases, volume_ml, efficiency)` for each PLEXOS Storage
whose `Head Storage` generators are all in `aliases`. `volume_ml` is `Max Volume − Min Volume`
[1000 m³], `efficiency` the head generators' `Efficiency Incr` [MW/(m³/s)], and `energy_mwh`
is `volume_ml × 1000 × efficiency / 3600`. Downstream (tail) stations are not counted.
A storage with none of its head generators in `aliases`, such as a pumped-hydro storage whose
units are ESS rows, is skipped. Throws on partial membership, a generator heading two storages,
a missing, repeated, dated or tagged value, or head generators with different efficiencies."""
function _isp_read_model_hydro_storage_energy(path::AbstractString, aliases; unbuilt = ())
    # Class 2 is Generator and class 9 is Storage.
    objects, records = _isp_read_model_properties(
        path,
        ("Max Volume", "Min Volume", "Efficiency Incr");
        class_ids = ("2", "9"),
        object_label = "generators and storages",
        include_data_id = true,
    ) do fields
        parse(Int, fields["object_id"]) => get(fields, "name", "")
    end
    head_collections = Set{String}()
    memberships = Tuple{String,Int,Int}[]
    tagged = Set{Int}()
    _isp_each_plexos_record(
        path,
        Set(["t_collection", "t_membership", "t_tag"]),
    ) do table, fields
        if table == "t_collection"
            get(fields, "name", "") == "Head Storage" &&
                get(fields, "parent_class_id", "") == "2" &&
                get(fields, "child_class_id", "") == "9" &&
                push!(head_collections, fields["collection_id"])
        elseif table == "t_membership"
            get(fields, "parent_class_id", "") == "2" &&
                get(fields, "child_class_id", "") == "9" &&
                push!(
                    memberships,
                    (
                        fields["collection_id"],
                        parse(Int, fields["parent_object_id"]),
                        parse(Int, fields["child_object_id"]),
                    ),
                )
        else
            push!(tagged, parse(Int, fields["data_id"]))
        end
    end
    # Collections may follow their memberships in the XML, so resolve only after the scan.
    head = Dict{Int,Int}()
    for (collection, generator, storage) in memberships
        collection in head_collections || continue
        haskey(head, generator) && throw(
            ArgumentError(
                "PLEXOS generator $(objects[generator]) has more than one Head Storage.",
            ),
        )
        head[generator] = storage
    end
    function value(object, property)
        rows = get(records, (object, property), NamedTuple[])
        length(rows) == 1 || throw(
            ArgumentError(
                "PLEXOS object $(objects[object]) has $(length(rows)) `$(property)` " *
                "values; expected one.",
            ),
        )
        row = only(rows)
        (
            row.date_from === nothing &&
            row.date_to === nothing &&
            !(row.data_id in tagged)
        ) || throw(
            ArgumentError(
                "PLEXOS object $(objects[object]) has a dated or tagged `$(property)`.",
            ),
        )
        return row.value
    end
    wanted = Set(String.(aliases))
    generators_by_storage = Dict{Int,Vector{Int}}()
    for (generator, storage) in head
        push!(get!(generators_by_storage, storage, Int[]), generator)
    end
    energy = Dict{String,NamedTuple}()
    for (storage, heads) in generators_by_storage
        generators = filter(generator -> !(objects[generator] in unbuilt), heads)
        names = sort([objects[generator] for generator in generators])
        present = filter(in(wanted), names)
        isempty(present) && continue
        length(present) == length(names) || throw(
            ArgumentError(
                "PLEXOS storage $(objects[storage]) feeds $(join(setdiff(names, present), ", ")), " *
                "which are not among the hydro generators; its water would be split over too few units.",
            ),
        )
        efficiency = unique(value(generator, "Efficiency Incr") for generator in generators)
        length(efficiency) == 1 || throw(
            ArgumentError(
                "PLEXOS storage $(objects[storage]) has head generators with different " *
                "`Efficiency Incr` values $(efficiency).",
            ),
        )
        volume = value(storage, "Max Volume") - value(storage, "Min Volume")
        volume >= 0 || throw(
            ArgumentError(
                "PLEXOS storage $(objects[storage]) has `Min Volume` above `Max Volume`.",
            ),
        )
        energy[objects[storage]] = (
            energy_mwh = volume * 1000 * only(efficiency) / 3600,
            aliases = names,
            volume_ml = volume,
            efficiency = only(efficiency),
        )
    end
    return energy
end

"""Read selected objects' Node memberships and raw property-tag references in one XML pass."""
function _isp_read_model_metadata(path::AbstractString, selected)
    node_names, tag_names = Dict{Int,String}(), Dict{Int,String}()
    memberships, tags = Tuple{Int,Int}[], Dict{Int,Vector{Int}}()
    _isp_each_plexos_record(
        path,
        Set(["t_object", "t_membership", "t_tag"]),
    ) do table, fields
        if table == "t_object"
            id = parse(Int, fields["object_id"])
            tag_names[id] = fields["name"]
            get(fields, "class_id", "") == "22" && (node_names[id] = fields["name"])
        elseif table == "t_membership" && get(fields, "child_class_id", "") == "22"
            parent = parse(Int, fields["parent_object_id"])
            haskey(selected, parent) &&
                push!(memberships, (parent, parse(Int, fields["child_object_id"])))
        elseif table == "t_tag"
            push!(
                get!(tags, parse(Int, fields["data_id"]), Int[]),
                parse(Int, fields["object_id"]),
            )
        end
    end
    nodes = Dict(
        id => only(
            unique(node_names[child] for (parent, child) in memberships if parent == id),
        ) for id in keys(selected)
    )
    return (; nodes, tags, tag_names)
end

function _isp_model_path(root::AbstractString, edition::Integer, scenario_id::Integer)
    scenario = _isp_scenario_labels(Val(Int(edition)))[Int(scenario_id)]
    return normpath(
        root,
        "$(edition) ISP Model",
        "$(edition) ISP $(scenario)",
        "$(edition) ISP $(scenario) Model.xml",
    )
end

# NOTE: The 2026 IASR `Build limits - REZs` sheet disagrees with the 2026 PLEXOS models: it
# gives T4 8,024 MW fixed and 20,360 MW floating, and N10 7,420 MW and N11 4,452 MW floating
# in every scenario, while PLEXOS allows no T4 build and N10 and N11 only in Accelerated
# Transition. PLEXOS is followed.
"""Return `(scenario_id, REZ) => (fixed = MW, floating = MW)` offshore wind build limits from
the PLEXOS `<REZ>_WFX_*` (fixed) and `<REZ>_WFL_*` (floating) generators."""
function _isp_offshore_build_limits(root::AbstractString, edition::Integer, scenarios)
    result =
        Dict{Tuple{Int,String},NamedTuple{(:fixed, :floating),Tuple{Float64,Float64}}}()
    for scenario in scenarios
        objects, records = _isp_read_model_properties(
            _isp_model_path(root, edition, scenario),
            ("Max Capacity", "Max Units Built");
            object_label = "offshore wind generators",
        ) do fields
            name = get(fields, "name", "")
            occursin(r"^[^_]+_WF[LX]_", name) ?
            (parse(Int, fields["object_id"]) => name) : nothing
        end
        for (object_id, name) in objects
            rez, kind = split(name, '_')[1:2]
            value(property, default) = maximum(
                (
                    record.value for
                    record in get(records, (object_id, property), NamedTuple[])
                );
                init = default,
            )
            mw = value("Max Units Built", 0.0) * value("Max Capacity", 0.0)
            limit = get(result, (Int(scenario), String(rez)), (fixed = 0.0, floating = 0.0))
            result[(Int(scenario), String(rez))] =
                kind == "WFX" ? (fixed = mw, floating = limit.floating) :
                (fixed = limit.fixed, floating = mw)
        end
    end
    return result
end

"""Return each named PLEXOS Generator's nameplate in `static`: `Max Capacity` times its
largest `Units` (`unit_count`), effective at `start`, or its first record for a unit that
starts later. `events` hold each later `Max Capacity` change before `stop`, in every scenario."""
function _isp_generator_unit_capacity(
    root::AbstractString,
    edition::Integer,
    names::AbstractSet{String},
    scenarios::AbstractVector{<:Integer},
    start::DateTime,
    stop::DateTime,
)
    # NOTE: `Max Capacity` and `Units` of the named thermal units are the same in all three
    # PLEXOS models of each edition, so ParseISP reads Step Change (scenario 2).
    path = _isp_model_path(root, edition, 2)
    objects, records = _isp_read_model_properties(path, ("Max Capacity", "Units")) do fields
        name = String(get(fields, "name", ""))
        name in names ? parse(Int, fields["object_id"]) => name : nothing
    end
    static = Dict{String,Float64}()
    unit_count = Dict{String,Float64}()
    events = _empty_identity_events(Float64)
    for (id, name) in sort!(collect(objects); by = last)
        capacity = sort(
            get(records, (id, "Max Capacity"), NamedTuple[]);
            by = record -> something(record.date_from, Date(1, 1, 1)),
        )
        isempty(capacity) && continue
        count = maximum(
            (record.value for record in get(records, (id, "Units"), NamedTuple[]));
            init = 1.0,
        )
        first_date = something(first(capacity).date_from, Date(start))
        previous =
            count * _isp_plexos_property_value_at(capacity, max(Date(start), first_date))
        static[name] = previous
        unit_count[name] = count
        for record in capacity
            record.date_from === nothing && continue
            date = DateTime(record.date_from)
            mw = count * record.value
            (start < date < stop && mw != previous) || continue
            for scenario in scenarios
                push!(
                    events,
                    _identity_event(
                        nrow(events) + 1,
                        name,
                        Int(scenario),
                        date,
                        mw,
                        :max_capacity,
                    ),
                )
            end
            previous = mw
        end
    end
    return (; static, unit_count, events)
end

"""Return one row per selected PLEXOS generator and financial year with `Units` times
`Max Capacity` (and `Max Units Built` times `Max Capacity`) at that financial year's end.
Generators are selected by name from `target_names` or by `name_pattern`."""
function _isp_read_model_vre_capacity(
    path::AbstractString,
    scenario_id::Integer,
    financial_years::AbstractVector{<:Integer},
    target_names::AbstractSet{String};
    name_pattern::Union{Nothing,Regex} = nothing,
)
    objects, records = _isp_read_model_properties(
        path,
        ("Units", "Max Capacity", "Max Units Built");
        object_label = "wind and solar generators",
    ) do fields
        object_id = parse(Int, fields["object_id"])
        name = get(fields, "name", "")
        selected =
            name in target_names ||
            (name_pattern !== nothing && occursin(name_pattern, name))
        selected ? (object_id => name) : nothing
    end
    result = DataFrame(
        scenario = Int[],
        financial_year_start = Int[],
        generator = String[],
        installed_capacity_mw = Float64[],
        max_units_built_mw = Float64[],
        source_file = String[],
    )
    for (object_id, name) in sort!(collect(objects); by = last)
        units = get(records, (object_id, "Units"), NamedTuple[])
        max_capacity = get(records, (object_id, "Max Capacity"), NamedTuple[])
        max_units_built = get(records, (object_id, "Max Units Built"), NamedTuple[])
        for fy in sort!(unique(Int.(financial_years)))
            # The cross-source join reconciles each labelled Core FY column to
            # effective-dated PLEXOS Units immediately before the following
            # 1 July. Using the opening boundary manufactures project-sized
            # residuals (for example Middlebrook and Guthries Gap).
            boundary = Date(fy + 1, 7, 1) - Day(1)
            max_capacity_mw = _isp_plexos_property_value_at(max_capacity, boundary)
            push!(
                result,
                (
                    Int(scenario_id),
                    fy,
                    name,
                    _isp_plexos_property_value_at(units, boundary) * max_capacity_mw,
                    _isp_plexos_property_value_at(max_units_built, boundary) *
                    max_capacity_mw,
                    String(path),
                ),
            )
        end
    end
    return result
end

"""Return `(scenario, asset, financial_year_start) => MW`, the sum of `installed_capacity_mw`
over each asset's PLEXOS units in `asset_by_unit` (unit name => asset). An asset with no PLEXOS
unit in a scenario and financial year is an error."""
function _isp_existing_vre_model_capacity(
    model_capacity::AbstractDict,
    asset_by_unit::AbstractDict{String,String},
)
    result = Dict{Tuple{Int,String,Int},Float64}()
    assets = Set(values(asset_by_unit))
    for (scenario, table) in model_capacity
        for row in eachrow(table)
            asset = get(asset_by_unit, String(row.generator), nothing)
            asset === nothing && continue
            key = (Int(scenario), asset, Int(row.financial_year_start))
            result[key] = get(result, key, 0.0) + Float64(row.installed_capacity_mw)
        end
        for financial_year_start in unique(Int.(table.financial_year_start)),
            asset in assets

            haskey(result, (Int(scenario), asset, financial_year_start)) || throw(
                ArgumentError(
                    "Existing VRE asset `$(asset)` has no PLEXOS capacity for scenario " *
                    "$(scenario), FY $(financial_year_start).",
                ),
            )
        end
    end
    return result
end
