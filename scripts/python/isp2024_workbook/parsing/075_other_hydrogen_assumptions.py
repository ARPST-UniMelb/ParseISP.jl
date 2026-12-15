# %% [markdown]
# ## Other hydrogen assumptions

other_hydrogen_assumptions_hydrogen_heat_content = read_table_set(
    "Other hydrogen assumptions",
    "hydrogen heat content",
    title_range="B3:B3",
    note_ranges=("B4:B4",),
    table_range="B5:C6",
)
show_table(other_hydrogen_assumptions_hydrogen_heat_content)

other_hydrogen_assumptions_electrolyser_electricity_consumption_rate = read_table_set(
    "Other hydrogen assumptions",
    "electrolysers electricity consumption rate (kWh/kg H2)",
    title_range="B8:B8",
    note_ranges=("B9:B9",),
    table_range="B10:AH11",
)
show_table(other_hydrogen_assumptions_electrolyser_electricity_consumption_rate)

other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment = read_table_set(
    "Other hydrogen assumptions",
    "electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2)",
    title_range="B13:B13",
    note_ranges=("B14:B14", "B17:B17"),
    table_range="B15:AH16",
)
show_table(other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment)

other_hydrogen_assumptions_electrolyser_baseload_by_application = read_table_set(
    "Other hydrogen assumptions",
    "electrolysers baseload (%) by domestic and export applications",
    title_range="B19:B19",
    note_ranges=("B20:B20",),
    table_range="B21:C23",
)
show_table(other_hydrogen_assumptions_electrolyser_baseload_by_application)

other_hydrogen_assumptions_pem_electrolyser_technical_parameters = read_table_set(
    "Other hydrogen assumptions",
    "PEM Electrolyser technical parameters",
    title_range="B25:B25",
    note_ranges=("B26:B26", "B29:B35"),
    table_range="B27:H28",
)
show_table(other_hydrogen_assumptions_pem_electrolyser_technical_parameters)
