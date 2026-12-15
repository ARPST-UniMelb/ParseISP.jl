register_source_specs!(
    _isp2024_xlsx_source(
        id = :gpg_min_stable_level_new_entrant_minimum_stable_levels,
        worksheet = "GPG Min Stable Level",
        cell_range = "G9:H12",
        title_range = "G8:H8",
        note_ranges = ["B5:B5", "G13:H13"],
        description = "GPG Min Stable Level, new entrant minimum stable levels (% of nameplate)",
        source_family = :inputs_and_assumptions,
        consumer = :thermal_new_entrant_assets,
    ),
)
