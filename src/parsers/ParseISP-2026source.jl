"""Small source-value normalisers shared by 2026 ISP workbook readers."""

const _ISP26_ODP = "CDP4 (ODP)"

_isp2026_header_text(value) = replace(_isp_cell_text(value), r"\s+" => " ")

function _isp2026_stabilize_output_order!(rows::DataFrame, by = :asset_key)
    sort!(rows, by)
    rows.output_order .= eachindex(rows.output_order)
    return rows
end

"""The 2026 inputs and assumptions workbook, read once."""
struct ISP2026InputsWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

"""The 2026 EV workbook, read once."""
struct ISP2026EVWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

"""One 2026 Core scenario workbook, read once. `scenario_id` says which scenario file."""
struct ISP2026CoreWorkbook <: XlsxWorkbook
    scenario_id::Int
    tables::Dict{Symbol,NamedTuple}
end

"""One 2026 Step Change sensitivity workbook, read once. `sensitivity` says which file."""
struct ISP2026SensitivityWorkbook <: XlsxWorkbook
    sensitivity::Symbol
    tables::Dict{Symbol,NamedTuple}
end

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

function _isp2026_table_rows(cells, spec::XlsxSourceSpec, header_rows)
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

    return _isp2026_table_data_rows(cells, spec, header_rows)
end
