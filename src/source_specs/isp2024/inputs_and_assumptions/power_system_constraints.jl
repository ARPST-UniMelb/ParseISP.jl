register_source_specs!(
    _isp2024_xlsx_source(
        id = :power_system_constraints_all_scenarios_except_green_energy_exports,
        worksheet = "Power System Constraints",
        cell_range = "B7:G20",
        title_range = "B6:B6",
        note_ranges = ["B2:B3", "B38:B42"],
        description = "Power System Constraints, Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :power_system_constraints_green_energy_exports,
        worksheet = "Power System Constraints",
        cell_range = "B23:G36",
        title_range = "B22:B22",
        note_ranges = ["B2:B3", "B38:B42"],
        description = "Power System Constraints, Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports",
        source_family = :inputs_and_assumptions,
    ),
)
