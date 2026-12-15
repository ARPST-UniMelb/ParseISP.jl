const ISP24_BUILDOUT_TABLE_SOURCE = XlsxSourceSpec(
    id = :buildout_schedule,
    edition = 2024,
    workbook = "ParseISP-buildouts/buildouts.xlsx",
    worksheet = "buildout_1",
    cell_range = nothing,
    description = "User-provided generation and storage buildout schedule.",
    columns = ColumnSpec[
        ColumnSpec(name = "tech"),
        ColumnSpec(name = "subregion"),
        ColumnSpec(name = "year", data_type = :Integer),
        ColumnSpec(name = "capacity", data_type = :Real, unit = "MW"),
        ColumnSpec(name = "n", data_type = :Integer),
    ],
    source_family = :buildout,
    consumer = :read_buildout_table,
)

register_source_specs!(ISP24_BUILDOUT_TABLE_SOURCE)
