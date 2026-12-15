register_source_specs!(
    _isp2026_xlsx_source(
        id = :distribution_network_mid_scale_generation_and_storage_build_limits,
        worksheet = "Distribution network",
        cell_range = "B18:G38",
        title_range = "B11:G11",
        note_ranges = ["B7:B9", "B12:G16"],
        description = "Distribution network, Mid-scale generation and storage build limits (MW)",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :distribution_network_distribution_cer_augmentation_tranche_costs,
        worksheet = "Distribution network",
        cell_range = "B43:H57",
        title_range = "B40:H40",
        note_ranges = ["B41:H41"],
        description = "Distribution network, Distribution CER augmentation tranche costs",
        source_family = :inputs_and_assumptions,
    ),
    _isp2026_xlsx_source(
        id = :distribution_network_average_cer_generation_limit_time_of_day_profile,
        worksheet = "Distribution network",
        cell_range = "B65:AZ1433",
        title_range = "B59:AZ59",
        note_ranges = ["B60:AZ62", "B64:AZ64"],
        description = "Distribution network, Average CER generation-limit time-of-day profile",
        source_family = :inputs_and_assumptions,
    ),
)
