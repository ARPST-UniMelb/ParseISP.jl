register_source_specs!(
    _isp2024_xlsx_source(
        id = :max_ramp_rates_new_entrant_maximum_ramp_rates,
        worksheet = "Max Ramp Rates",
        cell_range = "H8:J14",
        title_range = "H7:J7",
        note_ranges = ["B4:B5", "H15:J15"],
        description = "Max Ramp Rates, new entrant maximum ramp rates",
        source_family = :inputs_and_assumptions,
        consumer = :thermal_new_entrant_assets,
    ),
)
