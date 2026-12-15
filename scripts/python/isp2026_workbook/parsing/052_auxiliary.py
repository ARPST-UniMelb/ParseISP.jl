# %% [markdown]
# ## Auxiliary
#
# Auxiliary (self) load for each generator or generator class.

# %% [markdown]
# ### Existing, committed, anticipated, and additional generators auxiliary load (% of generation)
#
# Table set ranges: title `Auxiliary!B5:E5`; notes `Auxiliary!B3:B3`, `Auxiliary!B733:E736`; table `Auxiliary!B6:E732`.

# %%
auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load = parse_table_set(
    "Auxiliary",
    "Existing, committed, anticipated, and additional generators auxiliary load (% of generation)",
    title_range="B5:E5",
    note_ranges=("B3:B3", "B733:E736"),
    table_range="B6:E732",
)
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load
)

# %% [markdown]
# ### New entrant auxiliary load
#
# Table set ranges: title `Auxiliary!G5:H5`; notes `Auxiliary!B3:B3`, `Auxiliary!G28:H29`; table `Auxiliary!G6:H27`.

# %%
auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "New entrant auxiliary load",
    title_range="G5:H5",
    note_ranges=("B3:B3", "G28:H29"),
    table_range="G6:H27",
)
show_table(auxiliary_new_entrant_auxiliary_load)
