register_source_specs!(
    _isp2026_xlsx_source(
        id = :aggregated_energy_storages_forecast_mapping,
        worksheet = "Aggregated energy storages",
        cell_range = "B8:E9",
        title_range = "B7:E7",
        description = "Aggregated energy storages, Forecast mapping",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :aggregated_energy_storages_aggregated_energy_storage_capacity,
        worksheet = "Aggregated energy storages",
        cell_range = "B14:AH62",
        title_range = "B11:AH11",
        note_ranges = ["Q2:R2", "B3:B4", "B12:AH12"],
        description = "Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, MW)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :aggregated_energy_storages_aggregated_energy_storage_degraded_energy,
        worksheet = "Aggregated energy storages",
        cell_range = "B68:AH116",
        title_range = "B65:AH65",
        note_ranges = ["Q2:R2", "B3:B4", "B66:AH66"],
        description = "Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, degraded MWh)",
        source_family = :inputs_and_assumptions,
    ),
)
