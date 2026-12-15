# %% [markdown]
# ## Electrification
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Electrification (TWh)
#
# Source text: title `B2:L2`; notes `B3:B6`.

# %%
electrification_text_01 = read_text_section(
    "Electrification",
    "Electrification (TWh)",
    title_range="B2:L2",
    note_ranges=("B3:B6",),
)
show_text_section(electrification_text_01)

# %% [markdown]
# ### Consultant forecast mapping
#
# Table set: title `B8:B8`; notes `B2:B6, K2:L2`; table `B9:F10`.

# %%
electrification_consultant_forecast_mapping = read_table_set(
    "Electrification",
    "Consultant forecast mapping",
    title_range="B8:B8",
    note_ranges=("B2:B6", "K2:L2"),
    table_range="B9:F10",
)
show_table(electrification_consultant_forecast_mapping)

# %% [markdown]
# ### Electrification (TWh) — Progressive Change
#
# Table set: title `B12:B12`; notes `B2:B6, K2:L2`; table `B13:AG18`.

# %%
electrification_progressive_change = read_table_set(
    "Electrification",
    "Electrification (TWh) — Progressive Change",
    title_range="B12:B12",
    note_ranges=("B2:B6", "K2:L2"),
    table_range="B13:AG18",
)
show_table(electrification_progressive_change)

# %% [markdown]
# ### Electrification (TWh) — Step Change
#
# Table set: title `B20:B20`; notes `B2:B6, K2:L2`; table `B21:AG26`.

# %%
electrification_step_change = read_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change",
    title_range="B20:B20",
    note_ranges=("B2:B6", "K2:L2"),
    table_range="B21:AG26",
)
show_table(electrification_step_change)

# %% [markdown]
# ### Electrification (TWh) — Green Energy Exports
#
# Table set: title `B28:B28`; notes `B2:B6, K2:L2`; table `B29:AG34`.

# %%
electrification_green_energy_exports = read_table_set(
    "Electrification",
    "Electrification (TWh) — Green Energy Exports",
    title_range="B28:B28",
    note_ranges=("B2:B6", "K2:L2"),
    table_range="B29:AG34",
)
show_table(electrification_green_energy_exports)

# %% [markdown]
# ### Electrification (TWh) — Electrification Alternatives (Sensitivity)
#
# Table set: title `B36:B36`; notes `B2:B6, K2:L2`; table `B37:AG42`.

# %%
electrification_alternatives_sensitivity = read_table_set(
    "Electrification",
    "Electrification (TWh) — Electrification Alternatives (Sensitivity)",
    title_range="B36:B36",
    note_ranges=("B2:B6", "K2:L2"),
    table_range="B37:AG42",
)
show_table(electrification_alternatives_sensitivity)
