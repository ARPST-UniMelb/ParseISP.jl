# %% [markdown]
# ## GPG Min Stable Level
#
# Minimum operating levels for large GPG units.

# %% [markdown]
# ### Existing GPG minimum stable levels
#
# Table set ranges: title `GPG Min Stable Level!B10:E10`; notes none; table `GPG Min Stable Level!B11:E150`.

# %%
gpg_min_stable_level_existing_gpg_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "Existing GPG minimum stable levels",
    title_range="B10:E10",
    note_ranges=(),
    table_range="B11:E150",
)
show_table(gpg_min_stable_level_existing_gpg_minimum_stable_levels)

# %% [markdown]
# ### New entrant GPG minimum stable levels
#
# Table set ranges: title `GPG Min Stable Level!G10:H10`; notes `GPG Min Stable Level!G33:H35`; table `GPG Min Stable Level!G11:H32`.

# %%
gpg_min_stable_level_new_entrant_gpg_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "New entrant GPG minimum stable levels",
    title_range="G10:H10",
    note_ranges=("G33:H35",),
    table_range="G11:H32",
)
show_table(gpg_min_stable_level_new_entrant_gpg_minimum_stable_levels)
