register_source_specs!(
    _isp2026_xlsx_source(
        id = :marginal_loss_factors_existing_generator_marginal_loss_factors,
        worksheet = "Marginal Loss Factors",
        cell_range = "B12:G738",
        title_range = "B10:G10",
        note_ranges = ["B3:B4", "B5:B5", "B6:B6", "B8:B8", "G12:G12", "B739:G748"],
        description = "Marginal Loss Factors, Existing generator marginal loss factors — column G contains shadow-connection values for 10 existing rows despite the B6 note",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :marginal_loss_factors_new_entrant_generator_marginal_loss_factors,
        worksheet = "Marginal Loss Factors",
        cell_range = "I12:M536",
        title_range = "I10:M10",
        note_ranges = ["B3:B4", "B7:B7"],
        description = "Marginal Loss Factors, New entrant generator marginal loss factors",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors,
        worksheet = "Marginal Loss Factors",
        cell_range = "O12:S161",
        title_range = "O10:S10",
        note_ranges = ["B3:B4"],
        description = "Marginal Loss Factors, New entrant electrolyser marginal loss factors",
        source_family = :inputs_and_assumptions,
    ),
)
