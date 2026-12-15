# %% [markdown]
# ## Summary Mapping
#
# Mapping between source workbook records and model asset/technology names.
#
# The workbook has one three-row header at `B4:AF6`. The three later mapping blocks
# do not repeat it, so they declare that shared header explicitly rather than
# pretending their section-title rows are column headers.

# %% [markdown]
# ### Existing, committed, and anticipated asset mapping
#
# Table set ranges: title `B2:AF2`; notes `B733:AF733`; table `B4:AF732`.

# %%
summary_mapping_existing_committed_and_anticipated_asset_mapping = parse_table_set(
    "Summary Mapping",
    "Existing, committed, and anticipated asset mapping",
    title_range="B2:AF2",
    note_ranges=("B733:AF733",),
    table_range="B4:AF732",
    header_rows=3,
    require_first_column=True,
)
show_table(summary_mapping_existing_committed_and_anticipated_asset_mapping)

# %% [markdown]
# ### Consumer energy resource mapping
#
# Table set ranges: title `B734:AF734`; notes none; data `B737:AF786` with shared header `B4:AF6`.

# %%
summary_mapping_consumer_energy_resource_mapping = parse_table_set(
    "Summary Mapping",
    "Consumer energy resource mapping",
    title_range="B734:AF734",
    note_ranges=(),
    table_range="B737:AF786",
    header_rows=3,
    shared_header_range="B4:AF6",
    require_first_column=True,
)
show_table(summary_mapping_consumer_energy_resource_mapping)

# %% [markdown]
# ### New entrant asset mapping
#
# Table set ranges: title `B790:AF790`; notes none; data `B793:AF1316` with shared header `B4:AF6`.

# %%
summary_mapping_new_entrant_asset_mapping = parse_table_set(
    "Summary Mapping",
    "New entrant asset mapping",
    title_range="B790:AF790",
    note_ranges=(),
    table_range="B793:AF1316",
    header_rows=3,
    shared_header_range="B4:AF6",
    require_first_column=True,
)
show_table(summary_mapping_new_entrant_asset_mapping)

# %% [markdown]
# ### New entrant electrolyser mapping
#
# Table set ranges: title `B1319:AF1319`; notes none; data `B1322:AF1381` with shared header `B4:AF6`.

# %%
summary_mapping_new_entrant_electrolyser_mapping = parse_table_set(
    "Summary Mapping",
    "New entrant electrolyser mapping",
    title_range="B1319:AF1319",
    note_ranges=(),
    table_range="B1322:AF1381",
    header_rows=3,
    shared_header_range="B4:AF6",
    require_first_column=True,
)
show_table(summary_mapping_new_entrant_electrolyser_mapping)
