# %% [markdown]
# ## Network losses

network_losses_overview = read_text_section(
    "Network losses", "overview", title_range="B2:B2", note_ranges=("B3:B3",)
)
show_text_section(network_losses_overview)

network_losses_existing_flow_paths = read_table_set(
    "Network losses",
    "existing flow paths",
    title_range="B5:B5",
    note_ranges=("B2:B3", "B6:I6", "B21:I23"),
    table_range="B7:I20",
)
show_table(network_losses_existing_flow_paths)

network_losses_committed_anticipated_projects = read_table_set(
    "Network losses",
    "committed anticipated projects",
    title_range="B25:B25",
    note_ranges=("B2:B3", "B23:B23", "B26:I26", "B32:I34"),
    table_range="B27:I31",
)
show_table(network_losses_committed_anticipated_projects)

network_losses_development_options = read_table_set(
    "Network losses",
    "development options",
    title_range="B36:B36",
    note_ranges=("B2:B3", "B23:B23", "B37:I37", "B107:I117"),
    table_range="B38:I105",
)
show_table(network_losses_development_options)

network_losses_equation_notation = read_text_section(
    "Network losses",
    "equation notation",
    title_range="B107:B107",
    note_ranges=("B108:B117",),
)
show_text_section(network_losses_equation_notation)
