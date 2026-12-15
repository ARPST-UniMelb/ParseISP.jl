# %% [markdown]
# ## DSP
#
# Demand side participation forecast.

# %% [markdown]
# ### Summer demand-side participation
#
# Table set ranges: title `DSP!B7:AI7`; notes none; table `DSP!B9:AI84`.

# %%
dsp_summer_demand_side_participation = parse_table_set(
    "DSP",
    "Summer demand-side participation",
    title_range="B7:AI7",
    note_ranges=(),
    table_range="B9:AI84",
)
show_table(dsp_summer_demand_side_participation)

# %% [markdown]
# ### Winter demand-side participation
#
# Table set ranges: title `DSP!B87:AI87`; notes none; table `DSP!B89:AI164`.

# %%
dsp_winter_demand_side_participation = parse_table_set(
    "DSP",
    "Winter demand-side participation",
    title_range="B87:AI87",
    note_ranges=(),
    table_range="B89:AI164",
)
show_table(dsp_winter_demand_side_participation)
