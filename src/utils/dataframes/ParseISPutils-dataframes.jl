
function parseif(list)
    for i in eachindex(list)
        if typeof(list[i]) == String
            list[i] = parse(Float64, list[i])
        end
    end
    return list
end

function read_xlsx_with_header(
    filepath::AbstractString,
    sheetname::AbstractString,
    range::AbstractString;
    makeunique::Bool = true,
)
    return _dataframe_with_header(
        _xlsx_cells(XLSX.readdata(filepath, sheetname, range));
        makeunique = makeunique,
    )
end

function _dataframe_with_header(rawdata; makeunique::Bool = true)
    raw_header = string.(rawdata[1, :])
    clean_header = [
        isempty(header) ? "Column_$(index)" : header for
        (index, header) in enumerate(raw_header)
    ]
    return DataFrame(rawdata[2:end, :], Symbol.(clean_header); makeunique = makeunique)
end

function _resolved_xlsx_location(
    spec::XlsxSourceSpec;
    worksheet::AbstractString = spec.worksheet,
    cell_range = spec.cell_range,
)
    resolved_worksheet = String(strip(String(worksheet)))
    isempty(resolved_worksheet) &&
        throw(ArgumentError("Resolved worksheet must not be empty for source $(spec.id)."))

    cell_range === nothing &&
        throw(ArgumentError("Source $(spec.id) does not define a cell range."))
    resolved_range = String(strip(String(cell_range)))
    is_valid_excel_range(resolved_range) || throw(
        ArgumentError("Invalid Excel range `$(resolved_range)` for source $(spec.id)."),
    )

    return resolved_worksheet, resolved_range
end

function validate_source_columns(table, spec::SourceSpec)
    isempty(spec.columns) && return table
    available = Set(string.(names(table)))
    missing_columns = [
        column.name for
        column in spec.columns if column.required && !(column.name in available)
    ]
    isempty(missing_columns) || throw(
        ArgumentError(
            "Source $(spec.id) is missing required columns: $(join(missing_columns, ", ")).",
        ),
    )
    return table
end

function read_xlsx_cells(
    filepath::AbstractString,
    spec::XlsxSourceSpec;
    worksheet::AbstractString = spec.worksheet,
    cell_range = spec.cell_range,
)
    resolved_worksheet, resolved_range =
        _resolved_xlsx_location(spec; worksheet = worksheet, cell_range = cell_range)
    return _xlsx_cells(XLSX.readdata(filepath, resolved_worksheet, resolved_range))
end

# XLSX.jl 0.13 decodes Excel's `_x000D_` escape, so in-cell line breaks arrive as
# "\r\n". Keep them as "\n" so names match the text written in the parsers.
_xlsx_cells(cells) = map(v -> v isa AbstractString ? replace(v, "\r\n" => "\n") : v, cells)

"""
    read_xlsx_sources(path, specs; tables = :used)

Read each spec's cell range, title and notes from the workbook at `path`, opening
it once. `tables = :used` reads the specs that name a `consumer`, and `tables = :all`
reads every spec. Returns a `Dict` from spec id to `(cells, title, notes)`, where
`cells` is the raw cell matrix, `title` is the title text (or `nothing` without a
`title_range`), and `notes` holds the text of each note range.

Wrap the result in an `XlsxWorkbook` subtype so the readers of that workbook can
share one open.
"""
function read_xlsx_sources(path::AbstractString, specs; tables::Symbol = :used)
    tables in (:used, :all) ||
        throw(ArgumentError("tables must be :used or :all, not $(repr(tables))."))
    selected = [spec for spec in specs if tables == :all || spec.consumer !== nothing]
    return XLSX.openxlsx(path) do workbook
        Dict(
            spec.id => (
                cells = _xlsx_cells(workbook[spec.worksheet][spec.cell_range]),
                title = spec.title_range === nothing ? nothing :
                        _xlsx_text(workbook[spec.worksheet][spec.title_range]),
                notes = [_xlsx_text(workbook[spec.worksheet][r]) for r in spec.note_ranges],
            ) for spec in selected
        )
    end
end

"""Read every `edition` spec of `workbook` from `path` in one open."""
function _read_edition_workbook(edition::Integer, path::AbstractString, workbook; tables)
    isfile(path) || throw(ArgumentError("$(workbook) not found: $(path)."))
    specs = [
        spec for spec in source_specs(edition) if
        spec isa XlsxSourceSpec && spec.workbook == workbook
    ]
    return read_xlsx_sources(path, specs; tables)
end

# Join non-empty cells row by row, the order a reader sees them.
_xlsx_text(cells) =
    join((strip(string(v)) for v in permutedims(_xlsx_cells(cells)) if !ismissing(v)), "\n")

"""
A workbook read once with `read_xlsx_sources`. Each subtype names one workbook and
keeps its `tables`, the `Dict` from spec id to `(cells, title, notes)`. It holds raw
cells only; readers turn them into tables.
"""
abstract type XlsxWorkbook end

function Base.getindex(workbook::XlsxWorkbook, id::Symbol)
    haskey(workbook.tables, id) || throw(
        ArgumentError(
            "$(nameof(typeof(workbook))) has no table $(id). Only specs that name a " *
            "`consumer` are read unless the workbook is read with `tables = :all`.",
        ),
    )
    return workbook.tables[id]
end

function read_xlsx_cells(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec;
    worksheet::AbstractString = spec.worksheet,
)
    worksheet == spec.worksheet || throw(
        ArgumentError(
            "$(nameof(typeof(workbook))) holds $(spec.id) from sheet " *
            "$(repr(spec.worksheet)), not $(repr(worksheet)).",
        ),
    )
    return workbook[spec.id].cells
end

function read_xlsx_with_header(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec;
    makeunique::Bool = true,
    validate_columns::Bool = false,
)
    table = _dataframe_with_header(read_xlsx_cells(workbook, spec); makeunique = makeunique)
    return validate_columns ? validate_source_columns(table, spec) : table
end

function read_xlsx_with_header(
    filepath::AbstractString,
    spec::XlsxSourceSpec;
    worksheet::AbstractString = spec.worksheet,
    cell_range = spec.cell_range,
    makeunique::Bool = true,
    validate_columns::Bool = false,
)
    resolved_worksheet, resolved_range =
        _resolved_xlsx_location(spec; worksheet = worksheet, cell_range = cell_range)
    table = read_xlsx_with_header(
        filepath,
        resolved_worksheet,
        resolved_range;
        makeunique = makeunique,
    )
    return validate_columns ? validate_source_columns(table, spec) : table
end

function read_csv_source(
    filepath::AbstractString,
    spec::CsvSourceSpec;
    validate_columns::Bool = false,
    kwargs...,
)
    table = _read_source_trace(filepath; kwargs...)
    return validate_columns ? validate_source_columns(table, spec) : table
end

"""Build an empty DataFrame with column types defined by a SQL-style schema."""
function schema_to_dataframe(schema::OrderedDict{String,String})
    names = Symbol[]
    cols = Vector{AbstractVector}()
    for (col, decl) in schema
        jtype = nothing
        for (sql, jt) in SQL2JL
            if occursin(sql, decl)
                jtype = jt
                break
            end
        end
        jtype === nothing && error("Unknown type in schema: $decl")
        occursin("[]", decl) && (jtype = Vector{jtype})
        (decl == "REAL" || (endswith(decl, " NULL") && !endswith(decl, " NOT NULL"))) &&
            (jtype = Union{Missing,jtype})

        push!(names, Symbol(col))
        push!(cols, Vector{jtype}())
    end
    return DataFrame(cols, names)
end
