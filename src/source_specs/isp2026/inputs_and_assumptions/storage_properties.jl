register_source_specs!(
    _isp2026_xlsx_source(
        id = :storage_properties_on_site_diesel_storage,
        worksheet = "Storage properties",
        cell_range = "B41:C42",
        title_range = "B38:C38",
        note_ranges = ["B39:C39", "B43:C45"],
        description = "Storage properties, On-site diesel storage",
        source_family = :inputs_and_assumptions,
    ),
)
