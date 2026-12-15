register_source_specs!(
    _isp2024_xlsx_source(
        id = :min_up_down_times_new_entrant_minimum_up_and_down_times,
        worksheet = "Min Up&Down Times",
        cell_range = "G8:H12",
        title_range = "G7:H7",
        note_ranges = ["B2:B5", "G13:H13"],
        description = "Min Up&Down Times, new entrant minimum up and down times in hours",
        source_family = :inputs_and_assumptions,
    ),
)
