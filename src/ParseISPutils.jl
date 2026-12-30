include("utils/data_processing/filterSortTimeseriesData.jl")
include("utils/mappers/ParseISPutils-mappers.jl")
include("utils/dataframes/ParseISPutils-dataframes.jl")
include("utils/writing/ParseISPutils-writing.jl")
include("utils/general/ParseISPutils-general.jl")

function _isp_source_row(table, row)
    return hasproperty(table, :source_row) ? "source row $(table[row, :source_row])" :
           "row $(row)"
end

function _isp_column(table, candidates, source_label; required = false)
    properties = propertynames(table)
    for candidate in candidates
        candidate in properties && return candidate
        candidate_symbol = Symbol(candidate)
        candidate_symbol in properties && return candidate_symbol
        for property in properties
            string(property) == string(candidate) && return property
        end
    end
    required || return nothing
    throw(
        ArgumentError(
            "Source $(source_label) is missing required column(s): $(join(string.(candidates), ", ")).",
        ),
    )
end

function _isp_optional_text(value)
    value === missing && return missing
    text = strip(string(value))
    isempty(text) && return missing
    return String(text)
end

# The value written for a source quantity marked `Assumed sufficiently high`, such as a ramp
# rate that does not limit dispatch.
const _ISP_SUFFICIENTLY_HIGH = 9999.0

function _isp_number(value, table, row, source_label, field)
    value === missing && return missing
    if value isa Number
        return Float64(value)
    end
    text = lowercase(strip(string(value)))
    text in
    ("", "-", "na", "n/a", "not reported", "not available", "not found", "unknown") &&
        return missing
    text == "assumed sufficiently high" && return _ISP_SUFFICIENTLY_HIGH
    try
        return parse(Float64, text)
    catch
        throw(
            ArgumentError(
                "Source $(source_label) has non-numeric `$(field)` value $(repr(value)) at " *
                "$(_isp_source_row(table, row)).",
            ),
        )
    end
end

# Workbooks spell some names with en or em dashes (for example `NNSW–SQ Option 1`);
# reading them as ASCII hyphens keeps output names and source-name literals ASCII.
_isp_cell_text(value) =
    ismissing(value) ? "" : replace(strip(string(value)), '–' => '-', '—' => '-')

_isp_present(value) =
    value !== missing && !(value isa AbstractString && isempty(strip(value)))

function _isp_cell_range_start_row(cell_range::AbstractString)
    match_ = match(r"^[A-Za-z]+(\d+):", cell_range)
    match_ === nothing &&
        throw(ArgumentError("Cannot parse start row from cell range `$(cell_range)`."))
    return parse(Int, match_.captures[1])
end

function _isp_exact_header(cells, spec::XlsxSourceSpec)
    names = getfield.(spec.columns, :name)
    start_row = _isp_cell_range_start_row(spec.cell_range)
    header = [_isp_cell_text(cells[1, column]) for column in axes(cells, 2)]
    header == names || throw(
        ArgumentError(
            "Source $(spec.id) has an unexpected header at workbook row $(start_row): " *
            "expected $(names), observed $(header).",
        ),
    )
    return names, start_row
end

function _isp_optional_source_row(value, label::AbstractString)
    ismissing(value) && return missing
    value isa Integer || throw(
        ArgumentError(
            "$(label) source_row must be an integer or missing, got $(typeof(value)).",
        ),
    )
    return Int(value)
end

"""Parse a finite capacity value, accepting source footnotes after the leading number."""
function _isp_capacity_value(value, column, source_row; nonnegative::Bool = false)
    if value isa Real && !(value isa Bool)
        parsed = Float64(value)
    else
        text = _isp_cell_text(value)
        isempty(text) && return missing
        uppercase(text) in ("NA", "N/A") && return missing
        matched = match(r"^\s*([+-]?(?:\d[\d,]*(?:\.\d*)?|\.\d+))", text)
        matched === nothing && throw(
            ArgumentError("Invalid $(column) `$(value)` at source row $(source_row)."),
        )
        parsed = tryparse(Float64, replace(matched.captures[1], "," => ""))
        parsed === nothing && throw(
            ArgumentError("Invalid $(column) `$(value)` at source row $(source_row)."),
        )
    end
    if nonnegative
        isfinite(parsed) && parsed >= 0 || throw(
            ArgumentError(
                "$(column) must be a finite non-negative value at source row $(source_row).",
            ),
        )
    else
        isfinite(parsed) ||
            throw(ArgumentError("$(column) must be finite at source row $(source_row)."))
    end
    return parsed
end
