function _source_spec_row(spec::ParseISP.XlsxSourceSpec)
    return (
        id = string(spec.id),
        source_format = "xlsx",
        workbook_or_pattern = spec.workbook,
        worksheet = spec.worksheet,
        cell_range = something(spec.cell_range, ""),
        columns = join(getfield.(spec.columns, :name), "; "),
        units = join(
            [
                "$(column.name)=$(column.unit)" for
                column in spec.columns if column.unit !== nothing
            ],
            "; ",
        ),
        keys = "",
        consumer = spec.consumer === nothing ? "" : string(spec.consumer),
    )
end

function _source_spec_row(spec::ParseISP.CsvSourceSpec)
    return (
        id = string(spec.id),
        source_format = "csv",
        workbook_or_pattern = spec.filename_pattern,
        worksheet = "",
        cell_range = "",
        columns = join(getfield.(spec.columns, :name), "; "),
        units = join(
            [
                "$(column.name)=$(column.unit)" for
                column in spec.columns if column.unit !== nothing
            ],
            "; ",
        ),
        keys = join(spec.keys, "; "),
        consumer = spec.consumer === nothing ? "" : string(spec.consumer),
    )
end

source_spec_rows(edition::Integer) = _source_spec_row.(ParseISP.source_specs(edition))

function sheet_spec_table(edition::Integer, workbook, sheet_name)
    rows = filter(
        row -> row.workbook_or_pattern == workbook && row.worksheet == sheet_name,
        source_spec_rows(edition),
    )
    isempty(rows) && return RawMarkdown("")
    table = DataFrame(
        spec = [row.id for row in rows],
        cell_range = [row.cell_range for row in rows],
        columns = [
            isempty(row.columns) ? ParseISP.source_spec(row.id, edition).description :
            row.columns for row in rows
        ],
        consumer = [isempty(row.consumer) ? "" : row.consumer for row in rows],
    )
    return markdown_table(
        table;
        column_labels = ["Source spec", "Cell range", "Columns or description", "Consumer"],
    )
end
