"""Common abstraction for one semantic ParseISP source definition."""
abstract type SourceSpec end

struct ColumnSpec
    name::String
    required::Bool
    data_type::Union{Nothing,Symbol}
    unit::Union{Nothing,String}
    description::String
end

function ColumnSpec(;
    name,
    required::Bool = true,
    data_type = nothing,
    unit = nothing,
    description = "",
)
    column_name = strip(string(name))
    isempty(column_name) && throw(ArgumentError("ColumnSpec.name must not be empty."))

    return ColumnSpec(
        column_name,
        required,
        data_type === nothing ? nothing : Symbol(data_type),
        unit === nothing ? nothing : strip(string(unit)),
        strip(string(description)),
    )
end

"""
Excel workbook source location and expected table schema. `title_range` is the table's title cell range. `note_ranges` holds associated text: notes, footnotes, sources, and contextual headings. Notes may reuse their own table's cells. Flattened notes lose empty-cell positions, so `description` states which column each note concerns. `consumer` names the ParseISP reader that uses the source, or `nothing` when the spec only documents the table.
"""
struct XlsxSourceSpec <: SourceSpec
    id::Symbol
    edition::Int
    workbook::String
    worksheet::String
    cell_range::Union{Nothing,String}
    title_range::Union{Nothing,String}
    note_ranges::Vector{String}
    description::String
    columns::Vector{ColumnSpec}
    source_family::Symbol
    consumer::Union{Nothing,Symbol}
end

function XlsxSourceSpec(;
    id,
    edition,
    workbook,
    worksheet,
    cell_range = nothing,
    title_range = nothing,
    note_ranges = String[],
    description,
    columns = ColumnSpec[],
    source_family = :unspecified,
    consumer = nothing,
)
    spec = XlsxSourceSpec(
        Symbol(id),
        Int(edition),
        strip(string(workbook)),
        string(worksheet),
        cell_range === nothing ? nothing : strip(string(cell_range)),
        title_range === nothing ? nothing : strip(string(title_range)),
        String[strip(string(range)) for range in note_ranges],
        strip(string(description)),
        ColumnSpec[columns...],
        Symbol(source_family),
        consumer === nothing ? nothing : Symbol(consumer),
    )
    return validate_source_spec(spec)
end

"""CSV filename selection and expected table schema."""
struct CsvSourceSpec <: SourceSpec
    id::Symbol
    edition::Int
    filename_pattern::String
    description::String
    columns::Vector{ColumnSpec}
    keys::Vector{String}
    source_family::Symbol
    consumer::Union{Nothing,Symbol}
end

function CsvSourceSpec(;
    id,
    edition,
    filename_pattern,
    description,
    columns = ColumnSpec[],
    keys = String[],
    source_family = :unspecified,
    consumer = nothing,
)
    spec = CsvSourceSpec(
        Symbol(id),
        Int(edition),
        strip(string(filename_pattern)),
        strip(string(description)),
        ColumnSpec[columns...],
        string.(keys),
        Symbol(source_family),
        consumer === nothing ? nothing : Symbol(consumer),
    )
    return validate_source_spec(spec)
end

const SOURCE_SPECS = SourceSpec[]

function resolve_source_pattern(pattern::AbstractString; replacements...)
    resolved = String(pattern)
    for (name, value) in replacements
        resolved = replace(resolved, "{$(name)}" => string(value))
    end

    unresolved = match(r"\{[^{}]+\}", resolved)
    unresolved === nothing || throw(
        ArgumentError(
            "Unresolved source-pattern token $(unresolved.match) in `$(pattern)`.",
        ),
    )
    return resolved
end

"""
    ParseISP.source_path(root, spec; replacements...)

Return the normalised workbook or CSV path under `root`. Replace placeholders by keyword, e.g. `scenario="Step Change"` for `{scenario}`. Unresolved placeholders raise an `ArgumentError`. The file need not exist.
"""
source_path(root::AbstractString, spec::XlsxSourceSpec; replacements...) =
    normpath(root, resolve_source_pattern(spec.workbook; replacements...))

source_path(root::AbstractString, spec::CsvSourceSpec; replacements...) =
    normpath(root, resolve_source_pattern(spec.filename_pattern; replacements...))

function is_valid_excel_range(cell_range::AbstractString)
    return occursin(
        r"^\$?[A-Za-z]{1,3}(?:\$?\d+)?(?::\$?[A-Za-z]{1,3}(?:\$?\d+)?)?$",
        cell_range,
    )
end

function _validate_columns(columns::Vector{ColumnSpec}, source_id::Symbol)
    names = getfield.(columns, :name)
    allunique(names) || throw(
        ArgumentError(
            "Column names must be unique within source specification $(source_id).",
        ),
    )
    return nothing
end

function validate_source_spec(spec::XlsxSourceSpec)
    spec.edition > 0 ||
        throw(ArgumentError("Source specification edition must be positive."))
    isempty(string(spec.id)) && throw(ArgumentError("XlsxSourceSpec.id must not be empty."))
    isempty(spec.workbook) &&
        throw(ArgumentError("XlsxSourceSpec.workbook must not be empty."))
    isempty(spec.worksheet) &&
        throw(ArgumentError("XlsxSourceSpec.worksheet must not be empty."))
    isempty(spec.description) &&
        throw(ArgumentError("XlsxSourceSpec.description must not be empty."))
    spec.source_family == :unspecified && throw(
        ArgumentError(
            "XlsxSourceSpec.source_family must be specified for source $(spec.id).",
        ),
    )
    for range in (spec.cell_range, spec.title_range, spec.note_ranges...)
        range === nothing ||
            is_valid_excel_range(range) ||
            throw(ArgumentError("Invalid Excel range `$(range)` for source $(spec.id)."))
    end
    _validate_columns(spec.columns, spec.id)
    return spec
end

function validate_source_spec(spec::CsvSourceSpec)
    spec.edition > 0 ||
        throw(ArgumentError("Source specification edition must be positive."))
    isempty(string(spec.id)) && throw(ArgumentError("CsvSourceSpec.id must not be empty."))
    isempty(spec.filename_pattern) &&
        throw(ArgumentError("CsvSourceSpec.filename_pattern must not be empty."))
    isempty(spec.description) &&
        throw(ArgumentError("CsvSourceSpec.description must not be empty."))
    spec.source_family == :unspecified && throw(
        ArgumentError(
            "CsvSourceSpec.source_family must be specified for source $(spec.id).",
        ),
    )
    allunique(spec.keys) || throw(
        ArgumentError("CSV keys must be unique within source specification $(spec.id)."),
    )
    _validate_columns(spec.columns, spec.id)
    if !isempty(spec.columns)
        column_names = Set(getfield.(spec.columns, :name))
        unknown_keys = setdiff(Set(spec.keys), column_names)
        isempty(unknown_keys) || throw(
            ArgumentError(
                "CSV keys must be declared as columns for source $(spec.id): " *
                join(sort!(collect(unknown_keys)), ", "),
            ),
        )
    end
    return spec
end

function register_source_specs!(specs::SourceSpec...)
    seen = Set((spec.edition, spec.id) for spec in SOURCE_SPECS)
    for spec in specs
        validate_source_spec(spec)
        key = (spec.edition, spec.id)
        key in seen && throw(
            ArgumentError(
                "Source specification $(spec.id) is already registered for edition $(spec.edition).",
            ),
        )
        push!(seen, key)
    end
    append!(SOURCE_SPECS, specs)
    return nothing
end

"""
    ParseISP.source_specs(edition::Integer)

Return source specifications for an edition year (e.g. `2026`) in ID order, or an empty vector for unregistered years.
"""
function source_specs(edition::Integer)
    specs = SourceSpec[spec for spec in SOURCE_SPECS if spec.edition == Int(edition)]
    return sort!(specs; by = spec -> string(spec.id))
end

"""
    ParseISP.source_spec(id, edition::Integer)

Look up a source by name or symbol and edition year, e.g. `ParseISP.source_spec(:network_capability, 2024)`. Unknown pairs raise a `KeyError`.
"""
function source_spec(id, edition::Integer)
    source_id = Symbol(id)
    matches = filter(spec -> spec.id == source_id, source_specs(edition))
    isempty(matches) && throw(KeyError((edition, source_id)))
    return only(matches)
end

# AEMO half-hour trace CSV header, shared by every edition's trace sources and Parquet files.
const _TRACE_PARQUET_COLUMNS = vcat(["Year", "Month", "Day"], lpad.(string.(1:48), 2, '0'))

include("source_specs/ParseISP-2019specs.jl")
include("source_specs/ParseISP-2024specs.jl")
include("source_specs/ParseISP-2026specs.jl")
