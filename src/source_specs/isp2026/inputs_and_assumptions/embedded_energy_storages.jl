register_source_specs!(
    _isp2026_xlsx_source(
        id = :embedded_energy_storages_forecast_mapping,
        worksheet = "Embedded energy storages",
        cell_range = "B8:E9",
        title_range = "B7:E7",
        description = "Embedded energy storages, Forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :embedded_energy_storages_embedded_energy_storage_capacity,
        worksheet = "Embedded energy storages",
        cell_range = "B14:AH62",
        title_range = "B11:AH11",
        note_ranges = ["B2:B5", "T2:U2", "B12:AH12"],
        description = "Embedded energy storages, Embedded energy storages (small-scale batteries, MW)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :embedded_energy_storages_embedded_energy_storage_degraded_energy,
        worksheet = "Embedded energy storages",
        cell_range = "B68:AH116",
        title_range = "B65:AH65",
        note_ranges = ["B2:B5", "T2:U2", "B66:AH66"],
        description = "Embedded energy storages, Embedded energy storages (small-scale batteries, degraded MWh)",
        source_family = :inputs_and_assumptions,
    ),
)
