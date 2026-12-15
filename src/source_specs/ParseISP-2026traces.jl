const _ISP26_CSV_KEYS = ["Year", "Month", "Day"]

function _isp2026_trace_spec(; id, filename_pattern, description, columns, source_family)
    return CsvSourceSpec(
        id = id,
        edition = 2026,
        filename_pattern = filename_pattern,
        description = description,
        columns = columns,
        keys = _ISP26_CSV_KEYS,
        source_family = source_family,
    )
end

register_source_specs!(
    _isp2026_trace_spec(
        id = :operational_demand_trace,
        filename_pattern = "2026 ISP Model/2026 ISP {scenario}/Traces/demand/*.csv",
        description = "2026 ISP operational demand traces.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :demand_traces,
    ),
    _isp2026_trace_spec(
        id = :regional_demand_component_trace,
        filename_pattern = "Traces/{region}_RefYear_{reference_year}_{scenario_code}_POE{poe}_{component}.csv",
        description = "2026 ISP regional demand component traces, such as EVVPP and ICL.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :demand_traces,
    ),
    _isp2026_trace_spec(
        id = :distributed_pv_demand_trace,
        filename_pattern = "2026 ISP Model/2026 ISP {scenario}/Traces/rooftop PV/*.csv",
        description = "2026 ISP distributed PV demand traces.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :demand_traces,
    ),
    _isp2026_trace_spec(
        id = :dnsp_cer_trace,
        filename_pattern = "2026 ISP Model/2026 ISP {scenario}/Traces/dnsp/*.csv",
        description = "2026 ISP DNSP CER traces.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :dnsp_traces,
    ),
    _isp2026_trace_spec(
        id = :gas_limit_trace,
        filename_pattern = "2026 ISP Model/2026 ISP {scenario}/Traces/gas/*.csv",
        description = "2026 ISP gas limit traces.",
        columns = _isp2026_columns(["Year", "Month", "Day", "Value"]),
        source_family = :gas_traces,
    ),
    _isp2026_trace_spec(
        id = :load_subtractor_trace,
        filename_pattern = "2026 ISP Model/2026 ISP {scenario}/Traces/load_subtractor/*.csv",
        description = "2026 ISP load subtractor traces.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :load_subtractor_traces,
    ),
    _isp2026_trace_spec(
        id = :solar_availability_traces,
        filename_pattern = "Traces/2026 ISP Solar traces/solar/*.csv",
        description = "2026 ISP solar availability traces.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :solar_traces,
    ),
    _isp2026_trace_spec(
        id = :wind_availability_traces,
        filename_pattern = "Traces/2026 ISP Wind traces/wind/*.csv",
        description = "2026 ISP wind availability traces.",
        columns = _isp2026_columns(_TRACE_PARQUET_COLUMNS),
        source_family = :wind_traces,
    ),
    CsvSourceSpec(
        id = :timeslice_trace,
        edition = 2026,
        filename_pattern = "Traces/2026 ISP Timeslice traces/timeslice/timeslice_RefYear5000.csv",
        description = "2026 ISP Timeslice (Hot Day/Typical Summer/Winter) NEM-region state trace.",
        columns = ColumnSpec[
            ColumnSpec(name = "DATETIME", data_type = :String),
            ColumnSpec(name = "NAME", data_type = :String),
            ColumnSpec(name = "TIMESLICE", data_type = :Integer),
        ],
        keys = ["DATETIME", "NAME"],
        source_family = :timeslice_trace,
    ),
)
