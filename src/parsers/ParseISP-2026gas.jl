function _read_isp2026_gas_table(workbook::ISP2026InputsWorkbook, suffix, headers)
    spec = source_spec(Symbol("gas_system_properties_", suffix), 2026)
    cells = read_xlsx_cells(workbook, spec)
    first_row = _isp_cell_range_start_row(spec.cell_range)
    width = length(headers)
    _isp2026_header_text.(cells[1, 1:width]) == headers ||
        throw(ArgumentError("Source $(spec.id) has unexpected gas headers."))
    all(ismissing, cells[:, (width+1):end]) || throw(
        ArgumentError("Source $(spec.id) has data in an unregistered trailing column."),
    )
    rows = filter(row -> !all(ismissing, cells[row, 1:width]), 2:size(cells, 1))
    table = DataFrame(:source_row => collect(first_row .+ rows .- 1))
    for (column, name) in enumerate(headers)
        table[!, name] = cells[rows, column]
    end
    all(value -> value isa AbstractString && !isempty(strip(value)), table[!, 2]) ||
        throw(ArgumentError("Source $(spec.id) has an empty gas identity."))
    return table
end

"""Read physical pipelines, retaining mixed capacity cells in their source types (TJ/day)."""
read_isp2026_gas_pipelines(workbook::ISP2026InputsWorkbook) = _read_isp2026_gas_table(
    workbook,
    :gas_pipelines,
    ["Name", "Status", "Location", "Capacity (TJ per day)", "Source"],
)

"""Read processing facilities and their reported basin labels and capacities (TJ/day)."""
read_isp2026_gas_processing_facilities(workbook::ISP2026InputsWorkbook) =
    _read_isp2026_gas_table(
        workbook,
        :gas_processing_facilities,
        ["Name", "Status", "Location", "Basin", "Capacity (TJ per day)", "Source"],
    )

"""Read storage injection/withdrawal rates (TJ/day) and inventory (PJ), retaining qualifiers."""
read_isp2026_gas_storage_facilities(workbook::ISP2026InputsWorkbook) =
    _read_isp2026_gas_table(
        workbook,
        :gas_storage_facilities,
        [
            "Storage Facility Name",
            "Status",
            "Location",
            "Injection Rate into Storage (TJ/day)",
            "Withdrawl Rate from Storage (TJ/day)",
            "Storage Capacity (PJ)",
            "Source",
        ],
    )

"""Read named basin reserves/resources (PJ); published totals remain in source-spec notes."""
read_isp2026_gas_reserves_and_resources_by_basin(workbook::ISP2026InputsWorkbook) =
    _read_isp2026_gas_table(
        workbook,
        :gas_reserves_and_resources_by_basin,
        ["Basin (1,2)", "2P", "2C (3)", "Source"],
    )

"""Read reported transmission tariffs and direction labels; the sheet gives no denomination."""
read_isp2026_pipeline_transmission_tariffs(workbook::ISP2026InputsWorkbook) =
    _read_isp2026_gas_table(
        workbook,
        :pipeline_transmission_tariffs,
        ["Pipeline", "Direction", "Tariff", "Source"],
    )

"""Read basin production costs per GJ of sales gas; currency is unspecified."""
read_isp2026_gas_production_costs(workbook::ISP2026InputsWorkbook) =
    _read_isp2026_gas_table(
        workbook,
        :gas_production_costs,
        ["Basin", "2P", "2C", "Source"],
    )

"""Read the six gas component/cost blocks."""
function read_isp2026_gas_sources(workbook::ISP2026InputsWorkbook)
    return (
        pipelines = read_isp2026_gas_pipelines(workbook),
        processing = read_isp2026_gas_processing_facilities(workbook),
        storage = read_isp2026_gas_storage_facilities(workbook),
        reserves = read_isp2026_gas_reserves_and_resources_by_basin(workbook),
        tariffs = read_isp2026_pipeline_transmission_tariffs(workbook),
        costs = read_isp2026_gas_production_costs(workbook),
    )
end

function _isp2026_gas_scalar_raw(value)
    if value isa Real && !(value isa Bool) && isfinite(value) && value >= 0
        return (Float64(value), missing)
    elseif value isa AbstractString && !isempty(strip(value))
        return (missing, String(value))
    elseif ismissing(value)
        return (missing, missing)
    end
    throw(ArgumentError("Invalid gas source value: $(repr(value))."))
end

function _isp2026_gas_number(value)
    number, raw = _isp2026_gas_scalar_raw(value)
    ismissing(raw) && !ismissing(number) ||
        throw(ArgumentError("Expected an unqualified gas number, received $(repr(value))."))
    return number
end

_isp2026_gas_number_or_dash(value) =
    ismissing(value) || (value isa AbstractString && strip(value) == "-") ? missing :
    _isp2026_gas_number(value)

const _GJ_PER_TJ = 1.0e3
const _GJ_PER_PJ = 1.0e6

# Rounding to Float64's 15 reliable significant digits removes multiplication residue,
# so 1024.68 TJ becomes 1024680.0 GJ rather than 1024680.0000000001.
_isp2026_gas_to_gj(value, gj_per_unit) = round(value * gj_per_unit; sigdigits = 15)

function _isp2026_gas_area(location::AbstractString)
    # Venice Energy's Outer Harbor LNG project page identifies Port Adelaide, South Australia:
    # https://veniceenergy.com/outer-harbor-lng-project/
    labels = location == "Outer Harbour, Adelaide" ? "South Australia" : location
    matches = Tuple{Int,Symbol}[]
    for code in keys(AREA_ID_BY_NAME)
        name = NAME_BY_AREA[string(code)]
        found = match(Regex("\\b(?:$(code)|$(name))\\b", "i"), labels)
        found === nothing || push!(matches, (found.offset, code))
    end
    isempty(matches) &&
        throw(ArgumentError("Unresolved gas area in location $(repr(location))."))
    sort!(matches; by = first)
    codes = last.(matches)
    return (
        id_area = Int[AREA_ID_BY_NAME[code] for code in codes],
        area_name = String[NAME_BY_AREA[string(code)] for code in codes],
    )
end

# Parenthesised labels come from the workbook; AGP is named in AEMO's 2025
# Transportation Service Point Register, section 19 (p. 81).
function _isp2026_gas_pipeline_alias(name)
    # NOTE: The Mortlake row's only label is its operator, SEA Gas, which also runs PCA.
    # The workbook gives Mortlake no short code, so `Mortlake` is a ParseISP label.
    occursin("Mortlake", name) && return "Mortlake"
    labels = collect(eachmatch(r"\([“\"]?([^()”\"]+)[”\"]?\)", name))
    isempty(labels) && return name == "Amadeus Gas Pipeline" ? "AGP" : missing
    return String(last(labels).captures[1])
end

_isp2026_gas_direction_pair(first_value, first_label, second_value, second_label) = (
    fwcap = parse(Float64, first_value),
    rvcap = parse(Float64, second_value),
    fwdir = String(first_label),
    rvdir = String(second_label),
)

"""Return directional capacities and the source text of one pipeline capacity cell.
Forward is the first labelled direction; a single number applies in both directions.
Cells without a clear capacity leave both directions missing."""
function _isp2026_gas_pipeline_capacity(value)
    unknown = (
        fwcap = missing,
        rvcap = missing,
        fwdir = missing,
        rvdir = missing,
        cap_raw = ismissing(value) ? missing : string(value),
    )
    ismissing(value) && return unknown
    if !(value isa AbstractString)
        number = _isp2026_gas_number(value)
        return merge(unknown, (fwcap = number, rvcap = number))
    end
    pair = match(
        r"^\s*(\d+(?:\.\d+)?)\s*(?:TJ/d\s*)?(North|South|East|West|forward|reverse)\s+(\d+(?:\.\d+)?)\s*(?:TJ/d\s*)?(North|South|East|West|forward|reverse)\s*$",
        value,
    )
    pair === nothing || return merge(unknown, _isp2026_gas_direction_pair(pair.captures...))
    seasons =
        match(r"^\s*(\d+(?:\.\d+)?)\s*\(Summer\)\s+(\d+(?:\.\d+)?)\s*\(Winter\)\s*$", value)
    if seasons !== nothing
        # NOTE: A seasonal capacity (EGP) uses its larger season in both directions;
        # `cap_raw` keeps both seasonal values.
        peak = maximum(parse.(Float64, seasons.captures))
        return merge(unknown, (fwcap = peak, rvcap = peak))
    end
    return unknown
end

# NOTE: DDP is the only capacity cell that names segments. DDP90, DDP133, and DDP134 each become one pipeline row.
"""Split a capacity cell that lists named pipeline segments, such as `DDP90 Southern 155 TJ/d`.
Return `nothing` unless every line names a segment, direction and value.
A segment with one stated direction has zero reverse capacity."""
function _isp2026_gas_pipeline_segments(value)
    value isa AbstractString || return nothing
    lines = filter(!isempty, strip.(split(value, '\n')))
    found = [
        match(r"^(\S+)\s+(North|South|East|West)ern\s+(\d+(?:\.\d+)?)\s*TJ/d$", line)
        for line in lines
    ]
    any(isnothing, found) && return nothing
    return map(unique(row[1] for row in found)) do segment
        rows = filter(row -> row[1] == segment, found)
        length(rows) <= 2 || throw(
            ArgumentError("Gas pipeline segment $(segment) lists over two directions."),
        )
        fw, rv = rows[1], get(rows, 2, nothing)
        capacity = (
            fwcap = parse(Float64, fw[3]),
            rvcap = rv === nothing ? 0.0 : parse(Float64, rv[3]),
            fwdir = String(fw[2]),
            rvdir = rv === nothing ? missing : String(rv[2]),
            cap_raw = join((row.match for row in rows), "\n"),
        )
        (segment = segment, capacity = capacity)
    end
end

# AEMO DWGM Technical Guide (2024), section 1.6, explicitly lists these DTS members.
# The workbook's B169 system-average tariff is repeated on members, not apportioned.
const _ISP26_GAS_DTS_ALIASES = ("VNI", "SWP", "LMP")
# NOTE: Three tariff codes do not match one pipeline alias. DTS* covers VNI, SWP, and LMP;
# MAP is the MAPS pipeline; DDP covers its three segments.
const _ISP26_GAS_TARIFF_PIPELINES = Dict(
    "DTS*" => _ISP26_GAS_DTS_ALIASES,
    "MAP" => ("MAPS",),
    "DDP" => ("DDP90", "DDP133", "DDP134"),
)
# NOTE: A tariff label names the direction gas flows toward, not where it comes from.
# TGP shows this: its only tariff is `Southern flow`, and Tasmania produces no gas,
# so TGP gas can only flow south from Victoria to Tasmania.
const _ISP26_GAS_TARIFF_DIRECTIONS = Dict(
    "Northern flow" => "North",
    "Southern flow" => "South",
    "Eastern flow" => "East",
    "Western flow" => "West",
    "South-eastern flow" => "South-east",
)

# NOTE: Tariffs attach by direction label, so tariff row order never changes forward.
# SWQP capacity lists East then West, its tariffs list Western then Eastern, and each
# tariff still lands on its own direction.
function _isp2026_attach_gas_tariffs!(pipelines, tariffs)
    for tariff in eachrow(tariffs)
        code = String(tariff.Pipeline)
        aliases = get(_ISP26_GAS_TARIFF_PIPELINES, code, (code,))
        indices = findall(alias -> !ismissing(alias) && alias in aliases, pipelines.alias)
        length(indices) == length(aliases) || throw(
            ArgumentError("Gas tariff $(code) lacks unique physical pipeline attribution."),
        )
        for index in indices
            direction = String(tariff.Direction)
            fields = if direction == "Both directions"
                (:fwcvar, :rvcvar)
            else
                label = get(_ISP26_GAS_TARIFF_DIRECTIONS, direction, nothing)
                label === nothing && throw(
                    ArgumentError("Unresolved gas tariff direction $(direction)."),
                )
                forward, reverse = pipelines.fwdir[index], pipelines.rvdir[index]
                if ismissing(forward) && ismissing(reverse)
                    # NOTE: PCA, EGP, NGP, TGP, WGP, and NQGP have no capacity direction label.
                    # Their sole directional tariff gives `fwdir`; `rvdir` stays missing because
                    # the source names no reverse label.
                    pipelines.fwdir[index] = label
                    (:fwcvar,)
                elseif isequal(forward, label)
                    (:fwcvar,)
                elseif isequal(reverse, label)
                    (:rvcvar,)
                else
                    throw(
                        ArgumentError(
                            "Gas tariff $(code) direction conflicts with capacity labels.",
                        ),
                    )
                end
            end
            for field in fields
                ismissing(pipelines[index, field]) ||
                    throw(ArgumentError("Duplicate gas tariff for $(code), $(field)."))
                pipelines[index, field] = _isp2026_gas_number(tariff.Tariff)
            end
        end
    end
    return nothing
end

# Cross-border pipelines map their forward label to the state gas leaves and the state it reaches.
# Membership order cannot identify these endpoints; the source route names and operator routes do.
# NOTE: Relative state positions, north up and west left. SA lies west of both NSW and VIC.
#     NT   QLD
#     SA   NSW
#     SA   VIC
#          TAS
const _ISP26_GAS_FORWARD_AREAS = Dict(
    ("MSP", "South") => (:SA, :NSW),
    ("VNI", "South") => (:NSW, :VIC),
    ("SWQP", "East") => (:SA, :QLD),
    ("PCA", "West") => (:VIC, :SA),
    ("EGP", "North") => (:VIC, :NSW),
    ("NGP", "South-east") => (:NT, :QLD),
    ("TGP", "South") => (:VIC, :TAS),
)

function _isp2026_gas_pipeline_endpoints!(pipelines)
    for row in eachrow(pipelines)
        endpoints = if length(row.id_area) == 1
            (only(row.id_area), only(row.id_area))
        else
            codes = _ISP26_GAS_FORWARD_AREAS[(row.alias, row.fwdir)]
            Tuple(AREA_ID_BY_NAME[code] for code in codes)
        end
        row.id_area_from, row.id_area_to = endpoints
    end
    return nothing
end

# The source reports Bowen/Surat reserves and costs as one group; facility basin labels remain unchanged.
const _ISP26_GAS_PROCESSING_BASINS = Dict(
    "Bowen Surat" => "Bowen/Surat",
    "Bowen Surat Basin" => "Bowen/Surat",
    "Bowen" => "Bowen/Surat",
    "Bowen Basin" => "Bowen/Surat",
    "Surat" => "Bowen/Surat",
    "Surat Basin" => "Bowen/Surat",
    "Surat Basin / Atlas" => "Bowen/Surat",
    "Surat Basin / Roma North" => "Bowen/Surat",
    "Cooper Eromanga Basin" => "Cooper/Eromanga",
    "Gippsland Basin" => "Gippsland",
    "Otway Basin" => "Otway",
    "Bass Basin" => "Bass",
)

"""Normalise gas source facts into four static tables, retaining raw qualifiers and join evidence.
Pipeline forward is the first capacity direction label, otherwise the first directional tariff.
Area endpoints follow forward; area membership retains source order.
Unverified basin references remain missing.
Rates are converted to GJ/day and inventories to GJ; raw qualifiers keep the source TJ/day or PJ text."""
function normalize_isp2026_gas_sources(sources)
    pipelines = select(schema_to_dataframe(MOD_GAS_PIPELINE), Not(:id_gpip))
    allowmissing!(pipelines, [:id_area_from, :id_area_to])
    for row in eachrow(sources.pipelines)
        areas = _isp2026_gas_area(row.Location)
        name, value = String(row.Name), row["Capacity (TJ per day)"]
        segments = _isp2026_gas_pipeline_segments(value)
        entries =
            segments === nothing ?
            [(
                name,
                _isp2026_gas_pipeline_alias(name),
                _isp2026_gas_pipeline_capacity(value),
            )] : [("$(name) $(s.segment)", s.segment, s.capacity) for s in segments]
        for (entry_name, alias, capacity) in entries
            push!(
                pipelines,
                merge(
                    (name = entry_name, alias = alias, status = String(row.Status)),
                    areas,
                    (id_area_from = missing, id_area_to = missing),
                    capacity,
                    (fwcvar = missing, rvcvar = missing),
                ),
            )
        end
    end
    allunique(skipmissing(pipelines.alias)) ||
        throw(ArgumentError("Duplicate gas pipeline aliases."))
    _isp2026_attach_gas_tariffs!(pipelines, sources.tariffs)
    _isp2026_gas_pipeline_endpoints!(pipelines)
    disallowmissing!(pipelines, [:id_area_from, :id_area_to])

    basins = select(schema_to_dataframe(MOD_GAS_BASIN), Not(:id_gbas))
    for row in eachrow(sources.reserves)
        push!(
            basins,
            (
                String(row["Basin (1,2)"]),
                _isp2026_gas_number_or_dash(row["2P"]),
                _isp2026_gas_number(row["2C (3)"]),
                missing,
                missing,
            ),
        )
    end
    allunique(basins.name) || throw(ArgumentError("Duplicate reserve basins."))
    cost_names = String[]
    for row in eachrow(sources.costs)
        name = row.Basin == "Beetaloo2" ? "Beetaloo" : String(row.Basin)
        name in cost_names && throw(ArgumentError("Duplicate production cost for $(name)."))
        push!(cost_names, name)
        index = only(findall(==(name), basins.name))
        basins[index, :cprod_2p] = _isp2026_gas_number_or_dash(row["2P"])
        basins[index, :cprod_2c] = _isp2026_gas_number(row["2C"])
    end
    Set(cost_names) == Set(basins.name) || throw(
        ArgumentError("Production costs do not cover the named reserve basins exactly."),
    )

    processing = select(schema_to_dataframe(MOD_GAS_PROCESSING), Not(:id_gprc))
    processing.basin_key = Union{Missing,String}[]
    unresolved = String[]
    for row in eachrow(sources.processing)
        basin = String(row.Basin)
        label = strip(basin)
        key = get(_ISP26_GAS_PROCESSING_BASINS, label, label)
        verified = key in basins.name
        !verified && label != "N/A" && push!(unresolved, basin)
        capacity, raw = _isp2026_gas_scalar_raw(row["Capacity (TJ per day)"])
        push!(
            processing,
            (
                String(row.Name),
                String(row.Status),
                String(row.Location),
                values(_isp2026_gas_area(row.Location))...,
                basin,
                missing,
                capacity,
                raw,
                verified ? key : missing,
            ),
        )
    end
    storage = select(schema_to_dataframe(MOD_GAS_STORAGE), Not(:id_gsto))
    for row in eachrow(sources.storage)
        withdrawal, withdrawal_raw =
            _isp2026_gas_scalar_raw(row["Withdrawl Rate from Storage (TJ/day)"])
        inventory, inventory_raw = _isp2026_gas_scalar_raw(row["Storage Capacity (PJ)"])
        push!(
            storage,
            (
                String(row["Storage Facility Name"]),
                String(row.Status),
                String(row.Location),
                values(_isp2026_gas_area(row.Location))...,
                _isp2026_gas_number(row["Injection Rate into Storage (TJ/day)"]),
                withdrawal,
                withdrawal_raw,
                inventory,
                inventory_raw,
            ),
        )
    end
    isempty(unresolved) ||
        @warn "Gas processing basin references remain unverified; raw labels are retained" basin_labels =
            sort!(unique(unresolved)) facility_count = length(unresolved)
    # GJ matches `Generator.hrate` and `cfuel`, so gas and electricity terms need no scale factor.
    for (table, columns, gj_per_unit) in (
            (pipelines, (:fwcap, :rvcap), _GJ_PER_TJ),
            (processing, (:capacity,), _GJ_PER_TJ),
            (storage, (:lmax, :pmax), _GJ_PER_TJ),
            (storage, (:emax,), _GJ_PER_PJ),
            (basins, (:reserves_2p, :resources_2c), _GJ_PER_PJ),
        ),
        column in columns

        quantities = table[!, column]
        quantities .= _isp2026_gas_to_gj.(quantities, gj_per_unit)
    end
    return (
        gas_pipeline = pipelines,
        gas_processing = processing,
        gas_storage = storage,
        gas_basin = basins,
        offtake_generators = GAS2026_OFFTAKE_GENERATORS,
    )
end

"""Read the supplied 5000/POE10 daily gas budgets once for the selected scenarios.
Keep source dates, convert the source TJ budgets to GJ, and use shared step slicing when materialising each window."""
function load_isp2026_gas_limit_inputs(root, scenarios, windows)
    raw = vcat([read_isp2026_gas_limit_traces(root, scenario) for scenario in scenarios]...)
    all(==(5000), raw.reference_year) && all(==(10), raw.poe) ||
        throw(ArgumentError("Gas limits require the supplied 5000/POE10 source."))
    all(v -> v isa Real && isfinite(v) && v >= 0, raw.Value) ||
        throw(ArgumentError("Gas daily budgets must be finite, non-negative TJ values."))
    events = _empty_identity_events(Float64)
    for (order, row) in enumerate(eachrow(raw))
        push!(
            events,
            _identity_event(
                order,
                row.gas_region,
                row.scenario_id,
                DateTime(row.Year, row.Month, row.Day),
                _isp2026_gas_to_gj(Float64(row.Value), _GJ_PER_TJ),
                :gas_offtake;
                source_row = row.source_row,
            ),
        )
    end
    sort!(events, [:scenario, :asset_key, :date])
    for scenario in scenarios
        Set(events.asset_key[events.scenario .== scenario]) ==
        Set(keys(GAS2026_OFFTAKE_GENERATORS)) || throw(
            ArgumentError(
                "Gas trace groups do not match the fixed catalogue for scenario $scenario.",
            ),
        )
    end
    for group in groupby(events, [:asset_key, :scenario])
        first(group.date) <= minimum(w.dstart for w in windows) &&
        Date(last(group.date)) >= maximum(Date(w.dend) for w in windows) || throw(
            ArgumentError(
                "Gas trace $(first(group.asset_key)) does not cover the requested window.",
            ),
        )
    end
    return events
end
