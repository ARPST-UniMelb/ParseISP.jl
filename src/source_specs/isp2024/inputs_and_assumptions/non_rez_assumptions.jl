register_source_specs!(
    _isp2024_xlsx_source(
        id = :non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs,
        worksheet = "Non-REZ Assumptions",
        cell_range = "B8:H11",
        title_range = "B7:B7",
        note_ranges = ["B2:B3", "B19:B20"],
        description = "Non-REZ Assumptions, Candidates for connection of VRE outside REZs",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs,
        worksheet = "Non-REZ Assumptions",
        cell_range = "B15:I17",
        title_range = "B14:B14",
        note_ranges = ["B2:B3", "B19:B19", "B21:B21"],
        description = "Non-REZ Assumptions, Connection Costs for Wind and Solar outside REZs",
        source_family = :inputs_and_assumptions,
    ),
)
