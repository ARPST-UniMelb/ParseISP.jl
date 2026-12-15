"""Source-faithful 2026 ISP reliability, operation, and retirement readers."""

function _read_isp2026_reliability_table(
    inputs_workbook::ISP2026InputsWorkbook,
    spec::XlsxSourceSpec;
    header_rows::Integer = 1,
)
    cells = read_xlsx_cells(inputs_workbook, spec)
    if spec.id === :coal_minimum_stable_level
        parent_header = _isp2026_header_text(cells[1, 4])
        parent_header == "Minimum Stable Level (MW)" || throw(
            ArgumentError(
                "Source $(spec.id) expected parent header `Minimum Stable Level (MW)`, " *
                "observed `$(parent_header)`.",
            ),
        )
    end

    return _isp2026_table_rows(cells, spec, header_rows)
end

read_isp2026_generator_reliability_long_duration(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:generator_reliability_long_duration, 2026),
    )

read_isp2026_generator_reliability_outage_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:generator_reliability_outage_rates, 2026),
    )

read_isp2026_generator_reliability_new_entrants(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:generator_reliability_new_entrants, 2026),
    )

read_isp2026_generator_retirement(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:generator_retirement, 2026),
    )

read_isp2026_coal_minimum_stable_level(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:coal_minimum_stable_level, 2026);
        header_rows = 2,
    )

read_isp2026_gpg_minimum_stable_level(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:gpg_minimum_stable_level, 2026),
    )

read_isp2026_new_gpg_minimum_stable_level(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:new_gpg_minimum_stable_level, 2026),
    )

read_isp2026_generator_max_ramp_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:generator_max_ramp_rates, 2026),
    )

read_isp2026_new_generator_max_ramp_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_reliability_table(
        inputs_workbook,
        source_spec(:new_generator_max_ramp_rates, 2026),
    )
