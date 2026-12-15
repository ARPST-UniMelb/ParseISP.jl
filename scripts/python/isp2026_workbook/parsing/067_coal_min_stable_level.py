# %% [markdown]
# ## Coal Min Stable Level
#
# Coal generator minimum stable levels.

# %% [markdown]
# ### Coal generator minimum stable levels
#
# Table set ranges: title `Coal Min Stable Level!B2:G2`; notes `Coal Min Stable Level!B3:G8`, `Coal Min Stable Level!B10:G10`, `Coal Min Stable Level!B58:G63`; table `Coal Min Stable Level!B12:G57`.

# %%
coal_min_stable_level_coal_generator_minimum_stable_levels = parse_table_set(
    "Coal Min Stable Level",
    "Coal generator minimum stable levels",
    title_range="B2:G2",
    note_ranges=("B3:G8", "B10:G10", "B58:G63"),
    table_range="B12:G57",
    header_rows=2,
)
show_table(coal_min_stable_level_coal_generator_minimum_stable_levels)
