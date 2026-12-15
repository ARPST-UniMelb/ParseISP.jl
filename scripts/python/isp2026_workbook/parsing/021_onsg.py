# %% [markdown]
# ## ONSG
#
# Other non-scheduled generation (ONSG) capacity forecast.

# %% [markdown]
# ### Sub-regional installed capacity (MW)
#
# Table set ranges: title `ONSG!B8:AH8`; notes `ONSG!B2:B4`, `ONSG!Q2:R2`; table `ONSG!B10:AH55`.

# %%
onsg_sub_regional_onsg_capacity = parse_table_set(
    "ONSG",
    "Sub-regional installed capacity (MW)",
    title_range="B8:AH8",
    note_ranges=("B2:B4", "Q2:R2"),
    table_range="B10:AH55",
)
show_table(onsg_sub_regional_onsg_capacity)

# %% [markdown]
# ### Regional installed capacity (MW)
#
# Table set ranges: title `ONSG!B57:AG57`; notes `ONSG!B2:B4`, `ONSG!Q2:R2`; table `ONSG!B59:AG74`.

# %%
onsg_regional_onsg_capacity = parse_table_set(
    "ONSG",
    "Regional installed capacity (MW)",
    title_range="B57:AG57",
    note_ranges=("B2:B4", "Q2:R2"),
    table_range="B59:AG74",
)
show_table(onsg_regional_onsg_capacity)
