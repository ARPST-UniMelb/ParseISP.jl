register_source_specs!(
    _isp2024_xlsx_source(
        id = :existing_gen_data_summary_existing_committed_and_anticipated_batteries,
        worksheet = "Existing Gen Data Summary",
        cell_range = "B322:U378",
        title_range = "B321:B321",
        note_ranges = ["B2:B7"],
        description = "Existing Gen Data Summary, Existing, Committed and Anticipated batteries",
        source_family = :inputs_and_assumptions,
    ),
)
