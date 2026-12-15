# %% [markdown]
# ## Marginal Loss Factors

marginal_loss_factors_overview = read_text_section(
    "Marginal Loss Factors", "overview", title_range="B2:B2", note_ranges=("B3:B4",)
)
show_text_section(marginal_loss_factors_overview)

marginal_loss_factors_existing_generators = read_table_set(
    "Marginal Loss Factors",
    "existing generators",
    title_range="B7:C7",
    note_ranges=("B3:B3", "B4:B4"),
    table_range="B8:C260",
)
show_table(marginal_loss_factors_existing_generators)

marginal_loss_factors_committed_projects = read_table_set(
    "Marginal Loss Factors",
    "committed projects",
    title_range="E7:G7",
    note_ranges=("B3:B3", "E36:G37"),
    table_range="E8:G35",
)
show_table(marginal_loss_factors_committed_projects)

marginal_loss_factors_generic_new_entrants = read_table_set(
    "Marginal Loss Factors",
    "generic new entrants",
    title_range="I7:K7",
    note_ranges=("B3:B3", "I104:K104"),
    table_range="I8:K103",
)
show_table(marginal_loss_factors_generic_new_entrants)

marginal_loss_factors_anticipated_projects = read_table_set(
    "Marginal Loss Factors",
    "anticipated projects",
    title_range="M7:O7",
    note_ranges=("B3:B3",),
    table_range="M8:O24",
)
show_table(marginal_loss_factors_anticipated_projects)

marginal_loss_factors_batteries = read_table_set(
    "Marginal Loss Factors",
    "batteries",
    title_range="Q7:S7",
    note_ranges=("B3:B3", "Q63:S63"),
    table_range="Q8:S62",
)
show_table(marginal_loss_factors_batteries)

marginal_loss_factors_additional_projects = read_table_set(
    "Marginal Loss Factors",
    "additional projects",
    title_range="U7:X7",
    note_ranges=("B3:B3", "U22:X22"),
    table_range="U8:X21",
)
show_table(marginal_loss_factors_additional_projects)
