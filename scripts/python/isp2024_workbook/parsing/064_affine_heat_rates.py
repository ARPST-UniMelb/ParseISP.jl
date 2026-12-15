# %% [markdown]
# ## Affine Heat rates

affine_heat_rates_overview = read_text_section(
    "Affine Heat rates", "overview", title_range="B2:B2", note_ranges=("B3:B4",)
)
show_text_section(affine_heat_rates_overview)

affine_heat_rates_existing_affine_heat_rates = read_table_set(
    "Affine Heat rates",
    "existing affine heat rates",
    title_range="B6:F6",
    note_ranges=("B3:B4", "B185:F185"),
    table_range="B7:F184",
)
show_table(affine_heat_rates_existing_affine_heat_rates)

affine_heat_rates_new_entrant_affine_heat_rates = read_table_set(
    "Affine Heat rates",
    "new entrant affine heat rates",
    title_range="H6:K6",
    note_ranges=("B3:B3", "H14:K14"),
    table_range="H7:K13",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)

affine_heat_rates_committed_anticipated_affine_heat_rates = read_table_set(
    "Affine Heat rates",
    "committed anticipated affine heat rates",
    title_range="B187:F187",
    note_ranges=("B3:B3", "B194:F194"),
    table_range="B188:F193",
)
show_table(affine_heat_rates_committed_anticipated_affine_heat_rates)
