register_source_specs!(
    _isp2024_xlsx_source(
        id = :build_limits_phes_initial,
        worksheet = "Build limits - PHES",
        cell_range = "B8:H21",
        title_range = "B2:B2",
        note_ranges = ["B3:B6", "B22:K30"],
        description = "Build limits - PHES, Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)",
        source_family = :inputs_and_assumptions,
    ),
)
