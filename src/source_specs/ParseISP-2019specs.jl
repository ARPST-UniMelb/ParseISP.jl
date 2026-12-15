const ISP2019_INPUTS_WORKBOOK = "2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx"

const ISP19_GENERATOR_MIN_UP_SOURCE = XlsxSourceSpec(
    id = :legacy_generator_minimum_up_time,
    edition = 2019,
    workbook = ISP2019_INPUTS_WORKBOOK,
    worksheet = "Generation limits",
    cell_range = "O9:Q69",
    description = "Legacy 2019 unit-level minimum up times retained by the 2024 parser.",
    columns = ColumnSpec[
        ColumnSpec(name = "Generator Station"),
        ColumnSpec(name = "Generating unit"),
        ColumnSpec(name = "Min Up Time (hours)", data_type = :Real, unit = "h"),
    ],
    source_family = :generation,
    consumer = :generator_assets,
)

register_source_specs!(ISP19_GENERATOR_MIN_UP_SOURCE)
