const ISP24_HYDRO_CLIMATE_FACTOR_SOURCES = (
    _isp2024_xlsx_source(
        id = :hydro_climate_factor_median_north_queensland,
        worksheet = "Hydro Climate Factor",
        cell_range = "B8:AH11",
        title_range = "B6:B6",
        note_ranges = ["B3:B4"],
        description = "Hydro Climate Factor, Median Projections — North Queensland",
        source_family = :inputs_and_assumptions,
        consumer = :read_isp2024_hydro_climate_scalars,
    ),
    _isp2024_xlsx_source(
        id = :hydro_climate_factor_median_south_qld_nsw_vic,
        worksheet = "Hydro Climate Factor",
        cell_range = "B13:AH16",
        title_range = "B6:B6",
        note_ranges = ["B3:B4"],
        description = "Hydro Climate Factor, Median Projections — South QLD, NSW, VIC",
        source_family = :inputs_and_assumptions,
        consumer = :read_isp2024_hydro_climate_scalars,
    ),
    _isp2024_xlsx_source(
        id = :hydro_climate_factor_median_tasmania,
        worksheet = "Hydro Climate Factor",
        cell_range = "B18:AH21",
        title_range = "B6:B6",
        note_ranges = ["B3:B4"],
        description = "Hydro Climate Factor, Median Projections — Tasmania",
        source_family = :inputs_and_assumptions,
        consumer = :read_isp2024_hydro_climate_scalars,
    ),
)

register_source_specs!(ISP24_HYDRO_CLIMATE_FACTOR_SOURCES...)
