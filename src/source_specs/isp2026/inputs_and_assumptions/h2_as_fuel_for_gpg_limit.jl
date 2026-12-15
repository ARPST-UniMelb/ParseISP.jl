register_source_specs!(
    _isp2026_xlsx_source(
        id = :h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit,
        worksheet = "H2 as fuel for GPG Limit",
        cell_range = "B6:AG21",
        title_range = "B2:AG2",
        note_ranges = ["B3:AG4"],
        description = "H2 as fuel for GPG Limit, Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year",
        source_family = :inputs_and_assumptions,
    ),
)
