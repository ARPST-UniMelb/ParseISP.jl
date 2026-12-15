register_source_specs!(
    _isp2026_xlsx_source(
        id = :build_limits_phes_pumped_hydro_build_limits,
        worksheet = "Build limits - PHES",
        cell_range = "B8:H24",
        title_range = "B2:H2",
        note_ranges = ["B3:H6", "B25:H27"],
        description = "Build limits - PHES, Pumped-hydro build limits (MW)",
        source_family = :inputs_and_assumptions,
    ),
)
