const ISP24_TRACE_DATE_COLUMNS = ColumnSpec[
    ColumnSpec(name = "Year", data_type = :Integer),
    ColumnSpec(name = "Month", data_type = :Integer),
    ColumnSpec(name = "Day", data_type = :Integer),
]

const ISP24_DISTRIBUTED_PV_TRACE_SOURCE = CsvSourceSpec(
    id = :distributed_pv_demand_trace,
    edition = 2024,
    filename_pattern = "demand_{subregion}_{scenario}/{subregion}_RefYear_{reference_year}_{scenario_code}_POE{poe}_PV_TOT.csv",
    description = "Distributed-PV traces embedded in the AEMO demand-trace publication.",
    columns = ISP24_TRACE_DATE_COLUMNS,
    keys = ["Year", "Month", "Day"],
    source_family = :demand_traces,
    consumer = :rooftop_pv_schedules,
)
const ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE = CsvSourceSpec(
    id = :operational_demand_trace,
    edition = 2024,
    filename_pattern = "demand_{subregion}_{scenario}/{subregion}_RefYear_{reference_year}_{scenario_code}_POE{poe}_OPSO_MODELLING_PVLITE.csv",
    description = "Operational demand traces net of rooftop PV-lite profiles.",
    columns = ISP24_TRACE_DATE_COLUMNS,
    keys = ["Year", "Month", "Day"],
    source_family = :demand_traces,
    consumer = :demand_schedules,
)
const ISP24_EXISTING_SOLAR_TRACE_SOURCE = CsvSourceSpec(
    id = :existing_solar_trace,
    edition = 2024,
    filename_pattern = "solar_{reference_year}/{generator_file}",
    description = "Utility-scale solar trace that a named station's PLEXOS `Rating` names.",
    columns = ISP24_TRACE_DATE_COLUMNS,
    keys = ["Year", "Month", "Day"],
    source_family = :solar_traces,
    consumer = :utility_solar_schedules,
)
const ISP24_REZ_SOLAR_TRACE_SOURCE = CsvSourceSpec(
    id = :rez_solar_trace,
    edition = 2024,
    filename_pattern = "solar_{reference_year}/{rez_trace_file}",
    description = "Renewable-energy-zone solar trace used for future capacity profiles.",
    columns = ISP24_TRACE_DATE_COLUMNS,
    keys = ["Year", "Month", "Day"],
    source_family = :solar_traces,
    consumer = :utility_solar_schedules,
)
const ISP24_EXISTING_WIND_TRACE_SOURCE = CsvSourceSpec(
    id = :existing_wind_trace,
    edition = 2024,
    filename_pattern = "wind_{reference_year}/{generator_file}",
    description = "Wind trace that a named station's PLEXOS `Rating` names.",
    columns = ISP24_TRACE_DATE_COLUMNS,
    keys = ["Year", "Month", "Day"],
    source_family = :wind_traces,
    consumer = :utility_wind_schedules,
)
const ISP24_REZ_WIND_TRACE_SOURCE = CsvSourceSpec(
    id = :rez_wind_trace,
    edition = 2024,
    filename_pattern = "wind_{reference_year}/{rez_trace_file}",
    description = "Renewable-energy-zone wind trace used for future capacity profiles.",
    columns = ISP24_TRACE_DATE_COLUMNS,
    keys = ["Year", "Month", "Day"],
    source_family = :wind_traces,
    consumer = :utility_wind_schedules,
)

const ISP24_REFERENCE_YEAR_TRACE_SOURCE = CsvSourceSpec(
    id = :reference_year_trace,
    edition = 2024,
    filename_pattern = "Traces/{technology}_{reference_year}/{trace_file}",
    description = "Historical reference-year trace read to compose the synthetic RefYear4006 trace.",
    columns = ColumnSpec[
        ColumnSpec(name = "Year", data_type = :Integer),
        ColumnSpec(name = "Month", data_type = :Integer),
        ColumnSpec(name = "Day", data_type = :Integer),
    ],
    keys = ["Year", "Month", "Day"],
    source_family = :reference_year_traces,
    consumer = :reftrace_composition,
)

const ISP24_TIMESLICE_TRACE_SOURCE = CsvSourceSpec(
    id = :timeslice_trace,
    edition = 2024,
    filename_pattern = "timeslice/timeslice_RefYear4006.csv",
    description = "2024 ISP Timeslice (Hot Day/Typical Summer/Winter) NEM-region state trace.",
    columns = ColumnSpec[
        ColumnSpec(name = "DATETIME", data_type = :String),
        ColumnSpec(name = "NAME", data_type = :String),
        ColumnSpec(name = "TIMESLICE", data_type = :Integer),
    ],
    keys = ["DATETIME", "NAME"],
    source_family = :timeslice_trace,
    consumer = :line_schedules,
)

register_source_specs!(
    ISP24_TIMESLICE_TRACE_SOURCE,
    ISP24_DISTRIBUTED_PV_TRACE_SOURCE,
    ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
    ISP24_EXISTING_SOLAR_TRACE_SOURCE,
    ISP24_REZ_SOLAR_TRACE_SOURCE,
    ISP24_EXISTING_WIND_TRACE_SOURCE,
    ISP24_REZ_WIND_TRACE_SOURCE,
    ISP24_REFERENCE_YEAR_TRACE_SOURCE,
)
