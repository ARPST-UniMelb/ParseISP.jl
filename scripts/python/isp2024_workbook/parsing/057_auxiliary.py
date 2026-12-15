# %% [markdown]
# ## Auxiliary

auxiliary_overview = read_text_section(
    "Auxiliary", "overview", title_range="B2:B2", note_ranges=("B3:D4",)
)
show_text_section(auxiliary_overview)

auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load = (
    read_table_set(
        "Auxiliary",
        "existing, committed, anticipated, and additional generators auxiliary load",
        title_range="B7:C7",
        note_ranges=("B3:B4", "B21:C23"),
        table_range="B8:C20",
    )
)
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load
)

auxiliary_new_entrant_auxiliary_load = read_table_set(
    "Auxiliary",
    "new entrant auxiliary load",
    title_range="E7:F7",
    note_ranges=("B3:B4", "E28:F32"),
    table_range="E8:F27",
)
show_table(auxiliary_new_entrant_auxiliary_load)
