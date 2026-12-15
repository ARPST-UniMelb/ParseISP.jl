# %% [markdown]
# ## Fixed OPEX

fixed_opex_overview = read_text_section(
    "Fixed OPEX", "overview", title_range="B2:B2", note_ranges=("B3:B3",)
)
show_text_section(fixed_opex_overview)

fixed_opex_existing_committed_anticipated_and_additional_generators = read_table_set(
    "Fixed OPEX",
    "existing, committed, anticipated, and additional generators ($/kW/year, real 2023 dollars)",
    title_range="B5:D5",
    note_ranges=("B2:B3", "B78:D84"),
    table_range="B6:D77",
)
show_table(fixed_opex_existing_committed_anticipated_and_additional_generators)

fixed_opex_new_entrant_fixed_opex = read_table_set(
    "Fixed OPEX",
    "new entrant technologies after applying locational cost factors ($/kW sent out/year, real 2023 dollars)",
    title_range="F5:U5",
    note_ranges=("B2:B3", "F27:U32"),
    table_range="F6:U26",
)
show_table(fixed_opex_new_entrant_fixed_opex)
