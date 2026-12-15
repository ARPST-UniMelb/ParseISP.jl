register_source_specs!(
    _isp2026_xlsx_source(
        id = :hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles,
        consumer = :read_isp2026_hydrogen_inputs,
        worksheet = "Hydrogen monthly profiles",
        cell_range = "B8:AG44",
        title_range = "B2:AG2",
        note_ranges = ["B3:AG6"],
        description = "Hydrogen monthly profiles, NEM monthly hydrogen consumption profiles (%)",
        source_family = :inputs_and_assumptions,
    ),
)
