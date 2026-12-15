register_source_specs!(
    _isp2026_xlsx_source(
        id = :desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen,
        worksheet = "Desalination demand for H2",
        cell_range = "B7:AH52",
        title_range = "B2:AH2",
        note_ranges = ["B3:AH5"],
        description = "Desalination demand for H2, Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios",
        source_family = :inputs_and_assumptions,
    ),
)
