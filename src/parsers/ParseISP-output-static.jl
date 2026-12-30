function _static_output_value_valid(value, value_type)
    if value_type <: AbstractVector
        return value isa AbstractVector &&
               all(item -> _static_output_value_valid(item, eltype(value_type)), value)
    elseif value_type === Bool
        return value isa Bool || (value isa Integer && value in (0, 1))
    elseif value_type <: Integer
        return value isa Integer && !(value isa Bool)
    elseif value_type <: Real
        return value isa Real && !(value isa Bool) && isfinite(value)
    end
    return value isa AbstractString
end

function _validate_static_output_table(table::DataFrame, schema, label::AbstractString)
    expected = schema_to_dataframe(schema)
    names(table) == names(expected) ||
        throw(ArgumentError("$(label) does not have the exact accepted output columns."))
    for field in names(expected)
        declared_type = eltype(expected[!, field])
        value_type = Base.nonmissingtype(declared_type)
        for (index, value) in enumerate(table[!, field])
            if ismissing(value)
                Missing <: declared_type && continue
                throw(
                    ArgumentError("$(label) contains a missing $(field) at row $(index)."),
                )
            end
            valid = _static_output_value_valid(value, value_type)
            valid || throw(
                ArgumentError(
                    "$(label) has an invalid $(field) at row $(index): $(repr(value)).",
                ),
            )
            field == "n" &&
                value < 0 &&
                throw(ArgumentError("$(label) has a negative unit count at row $(index)."))
        end
    end
    return nothing
end

function validate_static_outputs(ts::ParseISPtimeStatic)::Nothing
    for (table, schema, label, id_field) in (
        (ts.bus, MOD_BUS, "Bus", :id_bus),
        (ts.dem, MOD_DEMAND, "Demand", :id_dem),
        (ts.line, MOD_LINE, "Line", :id_lin),
        (ts.gen, MOD_GEN, "Generator", :id_gen),
        (ts.ess, MOD_ESS, "ESS", :id_ess),
        (ts.der, MOD_DER, "DER", :id_der),
        (ts.evvpp, MOD_EVVPP, "EVVPP", :id_evvpp),
        (ts.gas_pipeline, MOD_GAS_PIPELINE, "GasPipeline", :id_gpip),
        (ts.gas_processing, MOD_GAS_PROCESSING, "GasProcessing", :id_gprc),
        (ts.gas_storage, MOD_GAS_STORAGE, "GasStorage", :id_gsto),
        (ts.gas_basin, MOD_GAS_BASIN, "GasBasin", :id_gbas),
        (ts.gas_offtake, MOD_GAS_OFFTAKE, "GasOfftake", [:id_goft, :id_gen]),
        (ts.electrolyser, MOD_ELECTROLYSER, "Electrolyser", :id_ely),
    )
        _validate_static_output_table(table, schema, "$(label) output")
        any(nonunique(table, id_field)) &&
            throw(ArgumentError("$(label) IDs are not unique."))
    end
    area_names =
        Dict(id => NAME_BY_AREA[string(code)] for (code, id) in pairs(AREA_ID_BY_NAME))
    for table in (ts.gas_pipeline, ts.gas_processing, ts.gas_storage), row in eachrow(table)
        !isempty(row.id_area) &&
        allunique(row.id_area) &&
        all(id -> haskey(area_names, id), row.id_area) &&
        row.area_name == [area_names[id] for id in row.id_area] || throw(ArgumentError("Gas area IDs/names must be nonempty, unique and aligned."))
    end
    for row in eachrow(ts.gas_pipeline)
        row.id_area_from in row.id_area &&
        row.id_area_to in row.id_area &&
        ((row.id_area_from == row.id_area_to) == (length(row.id_area) == 1)) || throw(
            ArgumentError(
                "Pipeline area endpoints must be distinct members unless it has one area.",
            ),
        )
    end
    basin_ids = Set(ts.gas_basin.id_gbas)
    all(ismissing(id) || id in basin_ids for id in ts.gas_processing.id_gbas) ||
        throw(ArgumentError("GasProcessing has an invalid Basin foreign key."))
    generator_ids = Set(ts.gen.id_gen)
    all(id in generator_ids for id in ts.gas_offtake.id_gen) ||
        throw(ArgumentError("GasOfftake has an invalid Generator foreign key."))
    bus_ids = Set(ts.bus.id_bus)
    for (table, label) in (
        (ts.dem, "Demand"),
        (ts.gen, "Generator"),
        (ts.ess, "ESS"),
        (ts.evvpp, "EVVPP"),
        (ts.electrolyser, "Electrolyser"),
    )
        all(id in bus_ids for id in table.id_bus) ||
            throw(ArgumentError("$(label) has an invalid Bus foreign key."))
    end
    all(id in bus_ids for id in ts.line.id_bus_from) &&
    all(id in bus_ids for id in ts.line.id_bus_to) ||
        throw(ArgumentError("Line has an invalid Bus foreign key."))
    demand_ids = Set(ts.dem.id_dem)
    all(id in demand_ids for id in ts.der.id_dem) ||
        throw(ArgumentError("DER has an invalid Demand foreign key."))
    return nothing
end

function _require_columns(rows::AbstractDataFrame, required, label::AbstractString)
    missing_columns = setdiff(Symbol.(required), propertynames(rows))
    isempty(missing_columns) || throw(
        ArgumentError(
            "$label is missing normalized columns: $(join(string.(missing_columns), ", "))",
        ),
    )
    return nothing
end

_row_source(row) = :source_row in propertynames(row) ? row.source_row : missing
_row_value(row, field) = field in propertynames(row) ? getproperty(row, field) : missing

function _typed_column(values, ::Type{T}) where {T}
    result =
        any(ismissing, values) ? Vector{Union{Missing,T}}(undef, length(values)) :
        Vector{T}(undef, length(values))
    for index in eachindex(values)
        value = values[index]
        result[index] =
            value === missing ? missing :
            T === String ? String(value) :
            T === Bool ? (value isa Bool ? value : Bool(value)) : convert(T, value)
    end
    return result
end

function _validate_identity_rows(rows::DataFrame, required, label::AbstractString)
    _require_columns(rows, required, label)
    any(ismissing, rows.output_order) &&
        throw(ArgumentError("$label contains a missing output_order"))
    any(ismissing, rows.asset_key) &&
        throw(ArgumentError("$label contains a missing asset_key"))
    keys = string.(rows.asset_key)
    any(isempty, keys) && throw(ArgumentError("$label contains an empty asset_key"))
    allunique(keys) || throw(ArgumentError("$label contains duplicate asset_key values"))
    allunique(rows.output_order) ||
        throw(ArgumentError("$label contains duplicate output_order values"))
    return nothing
end

function _require_complete_values(values, fields, label::AbstractString)
    for (field, type) in fields
        !(Missing <: type) &&
            any(ismissing, values[field]) &&
            throw(ArgumentError("$label is incomplete in column `$(field)`"))
    end
    return nothing
end

function _project_output_dataframe(ordered, values, fields, label, require_complete)
    for (field, _) in fields
        haskey(values, field) && continue
        values[field] =
            hasproperty(ordered, field) ? ordered[!, field] : fill(missing, nrow(ordered))
    end
    require_complete && _require_complete_values(values, fields, "normalized $label output")
    return DataFrame(
        [field => _typed_column(values[field], type) for (field, type) in fields];
        makeunique = false,
    )
end

function _append_identity_output!(
    target,
    rows,
    projected,
    id_field::Symbol,
    ids::AbstractDict,
    label::AbstractString,
)
    if isempty(target) && names(projected) != names(target)
        throw(
            ArgumentError(
                "$label output columns $(names(projected)) do not match empty target columns $(names(target)); " *
                "projected-only = $(setdiff(names(projected), names(target))), " *
                "target-only = $(setdiff(names(target), names(projected)))",
            ),
        )
    end
    for (offset, row) in enumerate(eachrow(sort(rows, :output_order)))
        id = Int(ids[string(row.asset_key)])
        projected[offset, id_field] = id
    end
    if isempty(target)
        select!(target, Symbol[])
        for field in names(projected)
            target[!, field] = copy(projected[!, field])
        end
    else
        append!(target, projected; cols = :setequal)
    end
    return ids
end

function _combine_identity_rows(rows::DataFrame...)
    combined = vcat(rows...; cols = :setequal)
    combined.output_order = collect(1:nrow(combined))
    return combined
end

function _static_sort_key(
    row,
    bus_by_id::AbstractDict{Int,<:Any};
    asset::AbstractString,
    fields::Tuple,
)
    asset_key = getproperty(row, :asset_key)
    asset_key isa AbstractString && !isempty(strip(asset_key)) ||
        throw(ArgumentError("$(asset) has missing asset_key required for sorting."))
    asset_key = String(asset_key)
    values = Dict{Symbol,String}()
    for field in (fields..., :name)
        value = getproperty(row, field)
        value isa AbstractString && !isempty(strip(value)) || throw(
            ArgumentError(
                "$(asset) `$(asset_key)` is missing $(String(field)) required for sorting.",
            ),
        )
        values[field] = String(value)
    end
    investment = getproperty(row, :investment)
    investment isa Bool || throw(
        ArgumentError(
            "$(asset) `$(asset_key)` has invalid investment role $(repr(investment)).",
        ),
    )
    id_bus = getproperty(row, :id_bus)
    id_bus isa Integer || throw(
        ArgumentError("$(asset) `$(asset_key)` has invalid Bus reference $(repr(id_bus))."),
    )
    id_bus = Int(id_bus)
    haskey(bus_by_id, id_bus) ||
        throw(ArgumentError("$(asset) `$(asset_key)` references unknown Bus id $(id_bus)."))
    bus_order = getproperty(bus_by_id[id_bus], :output_order)
    bus_order isa Integer || throw(
        ArgumentError(
            "$(asset) `$(asset_key)` references a Bus without semantic output_order.",
        ),
    )
    # Coordinated CER (`VPP_`) storage comes after the new-entrant candidates.
    role = startswith(asset_key, "VPP_") ? 2 : investment ? 1 : 0
    return (
        role,
        (values[field] for field in fields)...,
        Int(bus_order),
        values[:name],
        asset_key,
    )
end

"""Sort static assets by role, classification `fields`, semantic Bus order, name and persistent key.
Existing assets come first, then new entrants, then coordinated CER storage; numeric IDs never
determine order."""
function _static_sort_rows(
    rows::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict;
    asset::AbstractString,
    fields::Tuple,
)
    bus_by_id = Dict(Int(bus_ids[String(row.name)]) => row for row in eachrow(bus_rows))
    perm = sortperm(
        collect(eachrow(rows)),
        by = row -> _static_sort_key(row, bus_by_id; asset, fields),
    )
    sorted = rows[perm, :]
    sorted[!, :output_order] = collect(1:nrow(sorted))
    return sorted
end

_static_sort_generator_rows(rows, bus_rows, bus_ids) = _static_sort_rows(
    rows,
    bus_rows,
    bus_ids;
    asset = "Generator",
    fields = (:tech, :type, :fuel),
)

_static_sort_ess_rows(rows, bus_rows, bus_ids) =
    _static_sort_rows(rows, bus_rows, bus_ids; asset = "ESS", fields = (:tech, :type))

_static_identity_rows(rows, universe) =
    unique(vcat(universe, rows; cols = :union), :asset_key)

"""Whether ParseISP builds `key` rather than reading it from the IASR: utility-VRE and rooftop
lumps (`LSPV_`, `WIND_`, `RTPV_`), New Entrant storage aggregates and REZ children (`STORAGE_`),
coordinated CER, V2G and battery storage (`VPP_`), and identical-unit groups (`group:`)."""
_derived_static_key(key::AbstractString) =
    occursin(r"^(?:(?:LSPV|WIND|RTPV|STORAGE|VPP)_|group:)", key)

const _IDENTITY_EVENT_COLUMNS =
    (:output_order, :asset_key, :scenario, :date, :value, :event)

_empty_identity_events(::Type{T} = Int) where {T} = DataFrame(
    output_order = Int[],
    asset_key = String[],
    scenario = Int[],
    date = DateTime[],
    value = T[],
    source_row = Union{Missing,Int}[],
    event = Symbol[],
)

_identity_event(
    output_order,
    asset_key,
    scenario,
    date,
    value,
    event;
    source_row = missing,
) = (
    output_order = Int(output_order),
    asset_key = string(asset_key),
    scenario = Int(scenario),
    date = DateTime(date),
    value = value,
    source_row = source_row,
    event = Symbol(event),
)

"""Return one zero-count `:retirement` event per `(scenario_id, IASR ID, date)` row, ordered by
scenario, date, and unit."""
function _unit_retirement_events(rows)
    ordered = sort(
        collect(rows);
        by = row -> (Int(row.scenario_id), Date(row.date), String(row."IASR ID")),
    )
    events = _empty_identity_events()
    for (output_order, row) in enumerate(ordered)
        push!(
            events,
            _identity_event(
                output_order,
                String(row."IASR ID"),
                Int(row.scenario_id),
                DateTime(row.date),
                0,
                :retirement,
            ),
        )
    end
    return events
end

function _append_identity_events!(
    target,
    ordered,
    ids,
    id_field::Symbol,
    value_type,
    field = :value,
)
    names = (:id, id_field, :scenario, :date, :value)
    next_id = _next_schedule_id(target)
    rows = ordered isa AbstractDataFrame ? eachrow(ordered) : ordered
    for row in rows
        value = row[field]
        field != :value && ismissing(value) && continue
        push!(
            target,
            NamedTuple{names}((
                next_id,
                Int(ids[string(row.asset_key)]),
                Int(row.scenario),
                DateTime(row.date),
                value_type(value),
            )),
        )
        next_id += 1
    end
    return nothing
end

_empty_bus_rows() = DataFrame(
    output_order = Int[],
    name = String[],
    alias = String[],
    active = Bool[],
    latitude = Float64[],
    longitude = Float64[],
    id_area = Int[],
    source_row = Union{Missing,Int}[],
)

"""Return the subregion code in a trailing parenthesis, such as `SQ` in `South Queensland (SQ)`."""
function subregion_code(label::AbstractString)
    match_result = match(r"\(([^)]+)\)\s*$", strip(label))
    return isnothing(match_result) ? strip(label) : strip(only(match_result.captures))
end

"""Set `ref` on each region's reference-node Bus, read from AEMO's regional reference node table."""
function mark_reference_buses!(
    rows::DataFrame,
    workbook::XlsxWorkbook,
    edition::Integer,
)::DataFrame
    spec = source_spec(:network_representation_regional_reference_nodes, edition)
    labels = read_xlsx_cells(workbook, spec)[2:end, 2]
    codes = Set(String(subregion_code(string(label))) for label in labels)
    unknown = setdiff(codes, String.(rows.name))
    isempty(unknown) || throw(
        ArgumentError(
            "Regional reference nodes name an unknown Bus: $(join(sort!(collect(unknown)), ", ")).",
        ),
    )
    rows.ref = in.(String.(rows.name), Ref(codes))
    return rows
end

# NOTE: DSP Bid Quantity is a Region property in the 2024 and 2026 ISP PLEXOS models. ParseISP
# puts each region's DSP on that region's reference-node Bus.
function reference_bus_allocations(bus::AbstractDataFrame)::DataFrame
    region_by_area = Dict(id => String(region) for (region, id) in pairs(AREA_ID_BY_NAME))
    rows = bus[Bool.(bus.ref), :]
    return DataFrame(
        region = [region_by_area[Int(area)] for area in rows.id_area],
        subregion = String.(rows.name),
    )
end

const _DEMAND_STATIC_CONVENTION =
    (load_mw = 0.0, active = true, controllable = true, contingency = true)

function bus_output_ids(
    rows::AbstractDataFrame,
    registry::StaticIDRegistry,
)::Dict{String,Int}
    allunique(rows.output_order) ||
        throw(ArgumentError("Bus output_order values must be unique."))
    allunique(rows.name) || throw(ArgumentError("Bus names must be unique."))

    ordered = sort(rows, :output_order)
    return static_ids!(registry, :bus, String.(ordered.name))
end

function populate_bus_output!(
    target::DataFrame,
    rows::DataFrame,
    registry::StaticIDRegistry,
)::Dict{String,Int}
    bus_ids = bus_output_ids(rows, registry)
    isempty(rows) && (empty!(target); return bus_ids)

    ordered = sort(rows, :output_order)
    empty!(target)
    for row in eachrow(ordered)
        name = String(row.name)
        push!(
            target,
            [
                bus_ids[name],
                name,
                String(row.alias),
                Bool(row.active),
                Float64(row.latitude),
                Float64(row.longitude),
                Int(row.id_area),
                Bool(row.ref),
            ],
        )
    end
    return bus_ids
end

"""Read each NEM region's value of customer reliability (VCR) in \$/MWh, keyed by area ID."""
function read_value_of_customer_reliability(
    workbook::XlsxWorkbook,
    edition::Integer,
)::Dict{Int,Float64}
    spec = source_spec(:financial_parameters_value_of_customer_reliability, edition)
    cells = read_xlsx_cells(workbook, spec)
    area_ids = Dict(name => AREA_ID_BY_NAME[Symbol(code)] for (code, name) in NAME_BY_AREA)
    return Dict(
        area_ids[region] => Float64(value) for
        (region, value) in zip(cells[1, 2:end], cells[2, 2:end])
    )
end

# NOTE: `voll` is the VCR of the Bus's NEM region. The 2024 and 2026 ISP PLEXOS models use the
# same values, rounded to 1 $/MWh, as `VoLL` of each Region.
# NOTE: `price_cap` is the NEM market price cap. These models leave `Price Cap` of each Region
# at the PLEXOS default, 1E+30, which is no cap in practice.
"""Build one Demand identity row per Bus row, in the same order."""
function build_demand_identity_rows(
    bus_rows::DataFrame;
    voll_by_area::AbstractDict{<:Integer,<:Real},
    price_cap_per_mwh::Real,
)::DataFrame
    convention = _DEMAND_STATIC_CONVENTION
    names = String.(bus_rows.name)
    n = length(names)
    return DataFrame(
        output_order = 1:n,
        name = "DEM_" .* names,
        bus_name = names,
        load_mw = fill(convention.load_mw, n),
        active = fill(convention.active, n),
        controllable = fill(convention.controllable, n),
        voll_per_mwh = Float64[voll_by_area[id] for id in bus_rows.id_area],
        price_cap_per_mwh = fill(Float64(price_cap_per_mwh), n),
        contingency = fill(convention.contingency, n),
        icl = fill(false, n),
        source_row = Union{Missing,Int}[missing for _ = 1:n],
    )
end

function populate_demand_output!(
    target::DataFrame,
    rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
    demand_ids::AbstractDict,
)::Dict{String,Int}
    isempty(rows) && (empty!(target); return Dict{String,Int}())
    allunique(rows.output_order) ||
        throw(ArgumentError("Demand output_order values must be unique."))
    allunique(rows.name) || throw(ArgumentError("Demand names must be unique."))

    ordered = sort(rows, :output_order)
    empty!(target)
    for row in eachrow(ordered)
        name = String(row.name)
        bus_name = String(row.bus_name)
        haskey(bus_ids, bus_name) || throw(
            ArgumentError(
                "Demand $(name) references missing bus $(bus_name) at source row $(row.source_row).",
            ),
        )
        push!(
            target,
            [
                demand_ids[name],
                name,
                Float64(row.load_mw),
                Int(bus_ids[bus_name]),
                Bool(row.active),
                Bool(row.controllable),
                Float64(row.voll_per_mwh),
                Float64(row.price_cap_per_mwh),
                Bool(row.contingency),
                Bool(row.icl),
            ],
        )
    end
    return demand_ids
end

"""Build one EVVPP identity row per ordered Bus name. `lmax` and `energy` are nominal zeros,
like Demand `load_`; the schedules give the values."""
function build_evvpp_identity_rows(bus_names)::DataFrame
    names = String.(collect(bus_names))
    n = length(names)
    return DataFrame(
        output_order = 1:n,
        name = "EVVPP_" .* names,
        bus_name = names,
        active = fill(true, n),
        lmax = zeros(n),
        energy = zeros(n),
    )
end

"""Populate `Electrolyser` from electrolyser `tables.rows` (`name`, `type`, `id_rez`, `bus`, and
`demand`, missing for baseload); return `(; electrolyser_ids, hydrogen_demand_ids)`, each
keyed by name."""
function populate_hydrogen_output!(ts, tables, bus_ids, registry::StaticIDRegistry)
    rows = tables.rows
    ids = static_ids!(registry, :electrolyser, String.(rows.name))
    demand_ids = static_ids!(
        registry,
        :hydrogen_demand,
        sort!(unique(String.(skipmissing(rows.demand)))),
    )
    empty!(ts.electrolyser)
    for row in eachrow(rows)
        push!(
            ts.electrolyser,
            (
                ids[row.name],
                row.name,
                row.type,
                bus_ids[row.bus],
                row.id_rez,
                ismissing(row.demand) ? missing : demand_ids[row.demand],
            ),
        )
    end
    sort!(ts.electrolyser, :id_ely)
    return (; electrolyser_ids = ids, hydrogen_demand_ids = demand_ids)
end

function populate_evvpp_output!(
    target::DataFrame,
    rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
    evvpp_ids::AbstractDict,
)::Nothing
    empty!(target)
    for row in eachrow(sort(rows, :output_order))
        name = String(row.name)
        push!(
            target,
            [
                evvpp_ids[name],
                name,
                Int(bus_ids[String(row.bus_name)]),
                Bool(row.active),
                Float64(row.lmax),
                Float64(row.energy),
            ],
        )
    end
    return nothing
end
