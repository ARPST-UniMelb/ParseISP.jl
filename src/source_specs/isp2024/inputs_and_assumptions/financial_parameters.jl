register_source_specs!(
    _isp2024_xlsx_source(
        id = :financial_parameters_discount_rate,
        worksheet = "Financial parameters",
        cell_range = "B7:E9",
        title_range = "B2:B2",
        note_ranges = ["B3:B5", "B10:B10"],
        description = "Financial parameters, Discount rate",
        source_family = :inputs_and_assumptions,
    ),
    _isp2024_xlsx_source(
        id = :financial_parameters_value_of_customer_reliability,
        worksheet = "Financial parameters",
        cell_range = "B16:G17",
        title_range = "B12:B12",
        note_ranges = ["B13:B14", "B19:B21"],
        description = "Financial parameters, Value of customer reliability (VCR)",
        source_family = :inputs_and_assumptions,
        consumer = :read_value_of_customer_reliability,
    ),
)
