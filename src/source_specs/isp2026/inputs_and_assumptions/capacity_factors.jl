register_source_specs!(
    _isp2026_xlsx_source(
        id = :capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology,
        worksheet = "Capacity Factors ",
        cell_range = "B7:V214",
        title_range = "B2:V2",
        note_ranges = ["B3:V5"],
        description = "Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year",
        source_family = :inputs_and_assumptions,
    ),
)
