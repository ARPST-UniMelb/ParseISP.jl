const ISP24_NETWORK_CAPABILITY_SOURCE = _isp2024_xlsx_source(
    id = :network_capability,
    worksheet = "Network Capability",
    cell_range = "B6:H21",
    title_range = "B2:B2",
    note_ranges = ["B3:B4", "B22:B34"],
    description = "Network Capability, Flow Path Transfer Capability (MW) (forward and reverse peak, summer-typical and winter-reference transfer capabilities for ISP flow paths)",
    source_family = :network,
    consumer = :network_lines,
)
const ISP24_TRANSMISSION_RELIABILITY_SOURCE = _isp2024_xlsx_source(
    id = :transmission_reliability,
    worksheet = "Transmission Reliability",
    cell_range = "B7:G11",
    title_range = "B6:B6",
    note_ranges = ["B3:B4", "D6:E6", "F6:G6"],
    description = "Transmission Reliability, Transmission outage rates (outage-rate and repair-time assumptions for four inter-regional lines in Reliability Forecast modelling)",
    source_family = :network,
    consumer = :network_lines,
)
const ISP24_FLOW_PATH_AUGMENTATION_SOURCE = _isp2024_xlsx_source(
    id = :flow_path_augmentation_options,
    worksheet = "Flow Path Augmentation options",
    cell_range = "B11:N94",
    title_range = "B2:B2",
    description = "Flow Path Augmentation options, Flow path augmentation options (forward/reverse capability increments, MW; indicative cost estimates, \$2023 million; lead times)",
    note_ranges = [
        "B3:B8",
        "B10:B10",
        "B17:B17",
        "B22:B22",
        "B31:B31",
        "B40:B40",
        "B49:B49",
        "B64:B64",
        "B72:B72",
        "B77:B77",
        "B84:B84",
        "B91:B91",
        "B97:B109",
    ],
    source_family = :network,
    consumer = :network_investments,
)

register_source_specs!(
    ISP24_NETWORK_CAPABILITY_SOURCE,
    ISP24_TRANSMISSION_RELIABILITY_SOURCE,
    ISP24_FLOW_PATH_AUGMENTATION_SOURCE,
)
