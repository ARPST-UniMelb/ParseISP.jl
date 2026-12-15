# %% [markdown]
# ## Variable OPEX

variable_opex_overview = read_text_section(
    "Variable OPEX", "overview", title_range="B2:B2", note_ranges=("B3:B3",)
)
show_text_section(variable_opex_overview)

variable_opex_existing_committed_anticipated_and_additional_generators = read_table_set(
    "Variable OPEX",
    "existing, committed, anticipated, and additional generators ($/MWh sent out, real 2023 dollars)",
    title_range="B5:D5",
    note_ranges=("B2:B3", "B78:D83"),
    table_range="B6:D77",
)
show_table(variable_opex_existing_committed_anticipated_and_additional_generators)

variable_opex_new_entrant_variable_opex = read_table_set(
    "Variable OPEX",
    "new entrant technologies after applying locational cost factors ($/MWh sent out, real 2023 dollars)",
    title_range="F5:U5",
    note_ranges=("B2:B3", "F27:U31"),
    table_range="F6:U26",
)
show_table(variable_opex_new_entrant_variable_opex)
