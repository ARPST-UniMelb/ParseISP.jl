register_source_specs!(
    _isp2026_xlsx_source(
        id = :network_losses_existing_flow_path_loss_equations,
        worksheet = "Network losses",
        cell_range = "B7:J24",
        title_range = "B5:J5",
        note_ranges = ["B2:J3", "B6:J6", "B26:J28"],
        description = "Network losses, Inter-regional existing flow-path loss equations and regional loss proportions",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :network_losses_committed_and_anticipated_project_loss_equations,
        worksheet = "Network losses",
        cell_range = "B33:J34",
        title_range = "B30:J30",
        note_ranges = ["B2:J3", "B31:J32"],
        description = "Network losses, Inter-regional committed and anticipated project loss equations and regional loss proportions",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :network_losses_development_option_loss_equations,
        worksheet = "Network losses",
        cell_range = "B39:J88",
        title_range = "B36:J36",
        note_ranges = ["B2:J3", "B37:J37"],
        description = "Network losses, Inter-regional development-option loss equations and regional loss proportions",
        source_family = :inputs_and_assumptions,
    ),
)
