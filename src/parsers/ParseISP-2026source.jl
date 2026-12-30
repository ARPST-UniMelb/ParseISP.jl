const _ISP26_ODP = "CDP4 (ODP)"

"""The 2026 inputs and assumptions workbook, read once."""
struct ISP2026InputsWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

struct ISP2026EVWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

struct ISP2026CoreWorkbook <: XlsxWorkbook
    scenario_id::Int
    tables::Dict{Symbol,NamedTuple}
end

struct ISP2026SensitivityWorkbook <: XlsxWorkbook
    sensitivity::Symbol
    tables::Dict{Symbol,NamedTuple}
end

"""Read the 2026 inputs and assumptions workbook in one open. The result is what every
`read_isp2026_*` inputs-workbook reader takes."""
read_isp2026_inputs_workbook(path::AbstractString; tables::Symbol = :used) =
    ISP2026InputsWorkbook(
        _read_edition_workbook(2026, path, _ISP26_INPUTS_WORKBOOK; tables),
    )

function read_isp2026_ev_workbook(root::AbstractString; tables::Symbol = :used)
    path = source_path(root, source_spec(:bev_numbers, 2026))
    return ISP2026EVWorkbook(_read_edition_workbook(2026, path, _ISP26_EV_WORKBOOK; tables))
end

_isp2026_core_workbook_name(scenario_id::Integer) = resolve_source_pattern(
    _ISP26_CORE_WORKBOOK;
    scenario = isp2026_scenario_label(Int(scenario_id)),
)

"""The specs in one Core scenario workbook: the sheets every scenario shares, and that
scenario's own `Timings`."""
_isp2026_core_workbook_specs(scenario_id::Integer) = [
    spec for spec in source_specs(2026) if spec isa XlsxSourceSpec && spec.workbook in
    (_ISP26_CORE_WORKBOOK, _isp2026_core_workbook_name(scenario_id))
]

read_isp2026_core_workbook(
    root::AbstractString,
    scenario_id::Integer;
    tables::Symbol = :used,
) = _read_isp2026_core_workbook(
    root,
    scenario_id,
    _isp2026_core_workbook_specs(scenario_id);
    tables,
)

function _read_isp2026_core_workbook(root, scenario_id, specs; tables::Symbol = :used)
    path = normpath(root, _isp2026_core_workbook_name(scenario_id))
    isfile(path) || throw(ArgumentError("2026 ISP Core workbook not found: $(path)."))
    return ISP2026CoreWorkbook(Int(scenario_id), read_xlsx_sources(path, specs; tables))
end

function _isp2026_sensitivity_workbook_name(sensitivity::Symbol)
    for table in _ISP26_SENSITIVITY_TABLES
        table.id == sensitivity && return table.workbook
    end
    throw(
        ArgumentError(
            "Unsupported 2026 ISP sensitivity: $(repr(sensitivity)). Supported sensitivities: " *
            join(string.(ISP26_SENSITIVITIES), ", ") *
            ".",
        ),
    )
end

_isp2026_sensitivity_workbook_specs(sensitivity::Symbol) = [
    spec for spec in source_specs(2026) if spec isa XlsxSourceSpec &&
        spec.workbook == _isp2026_sensitivity_workbook_name(sensitivity)
]

function read_isp2026_sensitivity_workbook(
    root::AbstractString,
    sensitivity::Symbol;
    tables::Symbol = :used,
)
    path = normpath(root, _isp2026_sensitivity_workbook_name(sensitivity))
    isfile(path) ||
        throw(ArgumentError("2026 ISP sensitivity workbook not found: $(path)."))
    return ISP2026SensitivityWorkbook(
        sensitivity,
        read_xlsx_sources(path, _isp2026_sensitivity_workbook_specs(sensitivity); tables),
    )
end

function _isp2026_outlook_label(value, column, source_id, worksheet_row)
    value isa AbstractString && !isempty(strip(value)) || throw(
        ArgumentError(
            "Source $(source_id) has a missing or blank `$(column)` value at workbook row " *
            "$(worksheet_row): $(repr(value)).",
        ),
    )
    return String(strip(value))
end

function _isp2026_outlook_optional_string(value, column, source_id, worksheet_row)
    value === missing && return missing
    value isa AbstractString || throw(
        ArgumentError(
            "Source $(source_id) has a non-string value for `$(column)` at workbook row " *
            "$(worksheet_row): $(repr(value)).",
        ),
    )
    text = strip(value)
    return isempty(text) ? missing : String(text)
end

function _isp2026_outlook_rows(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec;
    complete_label_rows::Bool = false,
)
    cells = read_xlsx_cells(workbook, spec)
    size(cells, 2) == length(spec.columns) || throw(
        ArgumentError(
            "Source $(spec.id) returned $(size(cells, 2)) columns; expected $(length(spec.columns)).",
        ),
    )
    names_, start_row = _isp_exact_header(cells, spec)
    kept_rows = if complete_label_rows
        [local_row for local_row = 2:size(cells, 1) if all(_isp_present, cells[local_row, 1:4])]
    else
        [local_row for local_row = 2:size(cells, 1) if any(_isp_present, cells[local_row, :])]
    end
    source_rows = [start_row + local_row - 1 for local_row in kept_rows]
    # Parse one column of the kept rows into a `Vector{T}`.
    parse_column(T, parse, index) = T[
        parse(cells[row, index], names_[index], spec.id, source_rows[i]) for
        (i, row) in enumerate(kept_rows)
    ]
    return names_, source_rows, parse_column
end

"""Read one outlook table, label columns followed by financial-year numbers, and prepend
`source_row`. Fully blank rows are dropped; with `complete_label_rows=true`, so are rows
missing any of the first four cells. Callers add scenario and sensitivity columns."""
function _read_isp2026_outlook_table(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec;
    complete_label_rows::Bool = false,
)
    names_, source_rows, parse_column =
        _isp2026_outlook_rows(workbook, spec; complete_label_rows)
    n_label =
        something(
            findfirst(column -> column.data_type !== nothing, spec.columns),
            length(names_) + 1,
        ) - 1
    columns = Pair{Symbol,Any}[:source_row=>source_rows]
    for (index, name) in enumerate(names_)
        values =
            index <= n_label ? parse_column(String, _isp2026_outlook_label, index) :
            parse_column(Union{Missing,Float64}, _isp2026_numeric, index)
        push!(columns, Symbol(name) => values)
    end
    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

"""
Read one `CDPs` catalogue spec, checking that literal `CDP4 (ODP)` is present without selecting it.
"""
function _read_isp2026_cdp_table(workbook::XlsxWorkbook, spec::XlsxSourceSpec)
    names_, source_rows, parse_column = _isp2026_outlook_rows(workbook, spec)
    columns = Pair{Symbol,Any}[:source_row=>source_rows]
    for (index, name) in enumerate(names_)
        values =
            index <= 2 ? parse_column(String, _isp2026_outlook_label, index) :
            parse_column(Union{Missing,String}, _isp2026_outlook_optional_string, index)
        push!(columns, Symbol(name) => values)
    end
    _ISP26_ODP in columns[2].second || throw(
        ArgumentError(
            "Source $(spec.id) is missing the expected `$(_ISP26_ODP)` development path.",
        ),
    )

    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

"""
Read one `Available CDPs` identifier spec, checking that literal `CDP4 (ODP)` is present without selecting it.
"""
function _read_isp2026_available_cdp_table(workbook::XlsxWorkbook, spec::XlsxSourceSpec)
    names_, source_rows, parse_column = _isp2026_outlook_rows(workbook, spec)
    values = parse_column(String, _isp2026_outlook_label, 1)
    _ISP26_ODP in values || throw(
        ArgumentError(
            "Source $(spec.id) is missing the expected `$(_ISP26_ODP)` development path.",
        ),
    )

    table = DataFrame(:source_row => source_rows, Symbol(names_[1]) => values)
    return validate_source_columns(table, spec)
end

function _read_isp2026_core_table(core::ISP2026CoreWorkbook, spec_id::Symbol, reader)
    scenario = isp2026_scenario_label(core.scenario_id)
    table = reader(core, source_spec(spec_id, 2026))
    metadata = DataFrame(
        source_row = table.source_row,
        scenario_id = fill(core.scenario_id, nrow(table)),
        scenario = fill(String(scenario), nrow(table)),
    )
    return hcat(metadata, table[:, Not(:source_row)]; makeunique = false)
end

function _read_isp2026_sensitivity_table(
    workbook::ISP2026SensitivityWorkbook,
    id_suffix::Symbol,
    reader,
)
    label = isp2026_sensitivity_label(workbook.sensitivity)
    spec = source_spec(Symbol("sensitivity_$(workbook.sensitivity)_$(id_suffix)"), 2026)
    table = reader(workbook, spec)
    metadata = DataFrame(
        source_row = table.source_row,
        scenario_id = fill(2, nrow(table)),
        scenario = fill("Step Change", nrow(table)),
        sensitivity = fill(String(label), nrow(table)),
    )
    return hcat(metadata, table[:, Not(:source_row)]; makeunique = false)
end

const _ISP26_CORE_OUTLOOK_SPECS =
    Dict{Symbol,NamedTuple{(:spec_id, :reader),Tuple{Symbol,Function}}}(
        :capacity =>
            (spec_id = :core_capacity_outlook, reader = _read_isp2026_outlook_table),
        :dispatchable_built => (
            spec_id = :core_dispatchable_built_outlook,
            reader = _read_isp2026_outlook_table,
        ),
        :dispatchable_retired => (
            spec_id = :core_dispatchable_retired_outlook,
            reader = (wb, spec) ->
                _read_isp2026_outlook_table(wb, spec; complete_label_rows = true),
        ),
        :storage_capacity => (
            spec_id = :core_storage_capacity_outlook,
            reader = _read_isp2026_outlook_table,
        ),
        :storage_energy =>
            (spec_id = :core_storage_energy_outlook, reader = _read_isp2026_outlook_table),
        :electrolyzer_capacity => (
            spec_id = :core_electrolyzer_capacity_outlook,
            reader = _read_isp2026_outlook_table,
        ),
        :electrolyzer_load => (
            spec_id = :core_electrolyzer_load_outlook,
            reader = _read_isp2026_outlook_table,
        ),
        :rez_capacity =>
            (spec_id = :core_rez_generation_capacity, reader = _read_isp2026_outlook_table),
        :retirements => (spec_id = :core_retirements, reader = _read_isp2026_outlook_table),
        :cdps => (spec_id = :core_cdps, reader = _read_isp2026_cdp_table),
        :available_cdps =>
            (spec_id = :core_available_cdps, reader = _read_isp2026_available_cdp_table),
    )

const _ISP26_SENSITIVITY_OUTLOOK_SPECS =
    Dict{Symbol,NamedTuple{(:suffix, :reader),Tuple{Symbol,Function}}}(
        :capacity => (suffix = :capacity, reader = _read_isp2026_outlook_table),
        :storage_capacity =>
            (suffix = :storage_capacity, reader = _read_isp2026_outlook_table),
        :storage_energy => (suffix = :storage_energy, reader = _read_isp2026_outlook_table),
        :rez_capacity =>
            (suffix = :rez_generation_capacity, reader = _read_isp2026_outlook_table),
        :cdps => (suffix = :cdps, reader = _read_isp2026_cdp_table),
        :available_cdps =>
            (suffix = :available_cdps, reader = _read_isp2026_available_cdp_table),
    )

"""Read one 2026 ISP Core outlook or CDP table selected by `kind`: `:capacity`,
`:dispatchable_built`, `:dispatchable_retired`, `:storage_capacity`, `:storage_energy`,
`:electrolyzer_capacity`, `:electrolyzer_load`, `:rez_capacity`, `:retirements`, `:cdps`,
or `:available_cdps`."""
function read_isp2026_core_outlook(core::ISP2026CoreWorkbook, kind::Symbol)
    haskey(_ISP26_CORE_OUTLOOK_SPECS, kind) || throw(
        ArgumentError(
            "Unsupported 2026 ISP Core outlook kind: $(repr(kind)). " *
            "Supported kinds: $(join(sort!(string.(keys(_ISP26_CORE_OUTLOOK_SPECS))), ", ")).",
        ),
    )
    entry = _ISP26_CORE_OUTLOOK_SPECS[kind]
    return _read_isp2026_core_table(core, entry.spec_id, entry.reader)
end

"""Read one 2026 ISP Step Change sensitivity outlook or CDP table selected by `kind`:
`:capacity`, `:storage_capacity`, `:storage_energy`, `:rez_capacity`, `:cdps`, or
`:available_cdps`."""
function read_isp2026_sensitivity_outlook(
    workbook::ISP2026SensitivityWorkbook,
    kind::Symbol,
)
    haskey(_ISP26_SENSITIVITY_OUTLOOK_SPECS, kind) || throw(
        ArgumentError(
            "Unsupported 2026 ISP sensitivity outlook kind: $(repr(kind)). " *
            "Supported kinds: $(join(sort!(string.(keys(_ISP26_SENSITIVITY_OUTLOOK_SPECS))), ", ")).",
        ),
    )
    entry = _ISP26_SENSITIVITY_OUTLOOK_SPECS[kind]
    return _read_isp2026_sensitivity_table(workbook, entry.suffix, entry.reader)
end

"""Read the static `Renewable energy zones!B6:E53` identity table (47 records)."""
function read_isp2026_renewable_energy_zones(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:renewable_energy_zones, 2026)
    names_, source_rows, parse_column = _isp2026_outlook_rows(inputs_workbook, spec)
    columns = Pair{Symbol,Any}[:source_row=>source_rows]
    for (index, name) in enumerate(names_)
        push!(columns, Symbol(name) => parse_column(String, _isp2026_outlook_label, index))
    end
    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

"""Select the literal `CDP4 (ODP)` rows from a CDP-labelled outlook table, never `CDP14`."""
function select_isp2026_odp(rows::DataFrame)::DataFrame
    hasproperty(rows, :CDP) ||
        throw(ArgumentError("select_isp2026_odp requires a `CDP` column."))
    selected = rows[rows.CDP .== _ISP26_ODP, :]
    nrow(selected) > 0 ||
        throw(ArgumentError("No `$(_ISP26_ODP)` rows found in the supplied outlook table."))
    return selected
end

function _isp2026_validate_odp_tables(
    tables::AbstractDict{<:Integer,<:DataFrame},
    label::AbstractString;
    location = nothing,
)
    isempty(tables) && throw(ArgumentError("$(label) must not be empty."))
    for (scenario_id, table) in tables
        scenario = isp2026_scenario_label(Int(scenario_id))
        hasproperty(table, :CDP) || throw(
            ArgumentError(
                "$(label) for scenario $(scenario_id) has no `CDP` column; pass the literal `$(_ISP26_ODP)` selection from `select_isp2026_odp`.",
            ),
        )
        all(value -> value !== missing && String(value) == _ISP26_ODP, table[!, :CDP]) ||
            throw(
                ArgumentError(
                    "$(label) for scenario $(scenario_id) must contain only the literal `$(_ISP26_ODP)` development path.",
                ),
            )
        hasproperty(table, :sensitivity) && throw(
            ArgumentError(
                "$(label) for scenario $(scenario_id) carries `sensitivity`; a sensitivity table cannot be used as a core scenario.",
            ),
        )
        hasproperty(table, :scenario_id) &&
            !all(
                value -> value !== missing && Int(value) == Int(scenario_id),
                table[!, :scenario_id],
            ) &&
            throw(
                ArgumentError(
                    "$(label) for scenario $(scenario_id) has contradictory `scenario_id` provenance.",
                ),
            )
        hasproperty(table, :scenario) &&
            !all(
                value -> value !== missing && String(value) == scenario,
                table[!, :scenario],
            ) &&
            throw(
                ArgumentError(
                    "$(label) for scenario $(scenario_id) has contradictory `scenario` provenance.",
                ),
            )
        if location !== nothing
            _isp_column(table, (location,), label; required = true)
            _isp_column(table, ("Technology",), label; required = true)
            _core_outlook_fy_columns(table, label)
        end
    end
    return nothing
end

_isp_core_outlook_kinds(::ISP26) =
    (_CORE_OUTLOOK_KINDS..., :rez_capacity, :electrolyzer_capacity, :electrolyzer_load)
_isp_other_outlook_kinds(::ISP26) = (:retirements,)

function _read_isp_core_outlook(::ISP26, root, kind, scenario_id)
    entry = _ISP26_CORE_OUTLOOK_SPECS[kind]
    spec = source_spec(entry.spec_id, 2026)
    # Each kind is cached on its own, so read only its sheet.
    core = _read_isp2026_core_workbook(root, scenario_id, [spec])
    return select(read_isp2026_core_outlook(core, kind), Not(:source_row))
end

function _ensure_isp2026_retirements_aux(
    root;
    save_csv::Bool = false,
    reader = _read_isp2026_retirement_outlook,
)
    return _ensure_outlook_auxiliary(root, ISP26(), :retirements; save_csv) do
        reader(root)
    end
end

_isp2026_header_text(value) = replace(_isp_cell_text(value), r"\s+" => " ")

function _isp2026_csv_files(directory::AbstractString, source_id)
    isdir(directory) ||
        throw(ArgumentError("Source $(source_id) trace directory not found: $(directory)."))
    files = unique([
        _source_trace_csv_filename(name) for name in readdir(directory) if
        endswith(name, ".csv") || endswith(name, ".parquet")
    ])
    isempty(files) &&
        throw(ArgumentError("No $(source_id) trace CSV files found in: $(directory)."))
    return sort!(normpath.(joinpath.(directory, files)))
end

function _isp2026_read_halfhour_csv(path::AbstractString, label::AbstractString)
    source_file = basename(path)
    raw = _read_source_trace(path)
    _half_hour_trace_columns(string.(names(raw)), label)
    rename!(raw, _TRACE_PARQUET_COLUMNS)
    _validate_unique_source_dates(raw, source_file)
    return raw
end

function _isp2026_filename_match(
    path::AbstractString,
    pattern::Regex,
    expected::AbstractString,
)
    filename = basename(path)
    match_ = match(pattern, filename)
    match_ === nothing && throw(
        ArgumentError(
            "Source file $(filename) does not match the expected $(expected) filename grammar.",
        ),
    )
    return match_
end

function _isp2026_numeric(value, column, source_id, worksheet_row)
    value === missing && return missing
    value isa Real || throw(
        ArgumentError(
            "Source $(source_id) has a non-numeric value for `$(column)` at workbook row " *
            "$(worksheet_row): $(repr(value)).",
        ),
    )
    return Float64(value)
end

function _isp2026_table_data_rows(cells, spec::XlsxSourceSpec, header_rows)
    data_rows = (header_rows+1):size(cells, 1)
    first_source_row = _isp_cell_range_start_row(spec.cell_range) + header_rows
    columns = Pair{Symbol,Any}[:source_row=>collect(
        first_source_row:(first_source_row+length(data_rows)-1),
    ),]
    for (column, spec_column) in enumerate(spec.columns)
        push!(
            columns,
            Symbol(spec_column.name) => Any[cells[row, column] for row in data_rows],
        )
    end
    return validate_source_columns(DataFrame(columns; makeunique = false), spec)
end

function _isp2026_is_storage_identity(technology)
    text = String(technology)
    return startswith(text, "Battery storage") || occursin("Pumped Hydro", text)
end

function _isp2026_validate_headers(cells, spec::XlsxSourceSpec, header_rows)
    names = getfield.(spec.columns, :name)
    size(cells, 2) == length(names) || throw(
        ArgumentError(
            "Source $(spec.id) returned $(size(cells, 2)) columns; expected $(length(names)).",
        ),
    )

    expected = replace.(_isp2026_header_text.(names), r" \(\d+\)$" => "")
    for column in axes(cells, 2)
        observed = replace.(
            filter(
                value -> !isempty(value),
                _isp2026_header_text.(cells[1:header_rows, column]),
            ),
            r" \(\d+\)$" => "",
        )
        expected[column] in observed || throw(
            ArgumentError(
                "Source $(spec.id) has an unexpected header in column $(column): " *
                "expected `$(names[column])`, observed $(observed).",
            ),
        )
    end
    return nothing
end

function _isp2026_table_rows(cells, spec::XlsxSourceSpec, header_rows)
    _isp2026_validate_headers(cells, spec, header_rows)
    return _isp2026_table_data_rows(cells, spec, header_rows)
end
