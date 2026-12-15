const ISP24_HYDRO_NATURAL_INFLOW_TRACE_SOURCE = CsvSourceSpec(
    id = :hydro_natural_inflow_trace,
    edition = 2024,
    filename_pattern = "2024 ISP {scenario}/Traces/hydro/{file_name}_{hydro_scenario}.csv",
    description = "Daily natural hydro inflow trace for a mapped hydro generator group.",
    columns = ColumnSpec[
        ISP24_TRACE_DATE_COLUMNS...,
        ColumnSpec(name = "Inflows", data_type = :Real),
    ],
    keys = ["Year", "Month", "Day"],
    source_family = :hydro,
    consumer = :hydro_inflow_schedules,
)
const ISP24_HYDRO_ANNUAL_ENERGY_TRACE_SOURCE = CsvSourceSpec(
    id = :hydro_annual_energy_limit_trace,
    edition = 2024,
    filename_pattern = "2024 ISP {scenario}/Traces/hydro/{file_name}_{hydro_scenario}.csv",
    description = "Annual hydro energy-limit trace with one column per mapped constraint.",
    columns = ColumnSpec[ColumnSpec(name = "Year", data_type = :Integer),],
    keys = ["Year"],
    source_family = :hydro,
    consumer = :hydro_inflow_schedules,
)

const ISP24_HYDRO_SCHEME_INFLOWS_SOURCE = XlsxSourceSpec(
    id = :hydro_scheme_inflows,
    edition = 2024,
    workbook = "2024-isp-inputs-and-assumptions-workbook.xlsx",
    worksheet = "Hydro Scheme Inflows",
    cell_range = "B34:N47",
    title_range = "B33:B33",
    note_ranges = ["B2:B2", "B31:B32"],
    description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows (GWh) — Blowering, Eucumbene and Guthega (monthly Snowy scheme storage inflows by reference year, used to construct the Snowy hydro schedule)",
    columns = ColumnSpec[
        ColumnSpec(name = "Reference Year (FYE)", data_type = :Integer),
        (ColumnSpec(name = month, data_type = :Real) for month in (
            "Jul",
            "Aug",
            "Sep",
            "Oct",
            "Nov",
            "Dec",
            "Jan",
            "Feb",
            "Mar",
            "Apr",
            "May",
            "Jun",
        ))...,
    ],
    source_family = :hydro,
    consumer = :build_monthly_snowy,
)

register_source_specs!(
    ISP24_HYDRO_NATURAL_INFLOW_TRACE_SOURCE,
    ISP24_HYDRO_ANNUAL_ENERGY_TRACE_SOURCE,
    ISP24_HYDRO_SCHEME_INFLOWS_SOURCE,
)
