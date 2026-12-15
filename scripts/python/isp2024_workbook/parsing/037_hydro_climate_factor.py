# %% [markdown]
# ## Hydro Climate Factor
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Hydro Climate Factor
#
# Source text: title `B2:B2`; notes `B3:B4`.

# %%
hydro_climate_factor_text_01 = read_text_section(
    "Hydro Climate Factor",
    "Hydro Climate Factor",
    title_range="B2:B2",
    note_ranges=("B3:B4",),
)
show_text_section(hydro_climate_factor_text_01)

# %% [markdown]
# ### Median Projections — North Queensland
#
# Table set: title `B6:B6`; notes `B3:B4`; table `B8:AH11`.

# %%
hydro_climate_factor_median_north_queensland = read_table_set(
    "Hydro Climate Factor",
    "Median Projections — North Queensland",
    title_range="B6:B6",
    note_ranges=("B3:B4",),
    table_range="B8:AH11",
)
show_table(hydro_climate_factor_median_north_queensland)

# %% [markdown]
# ### Median Projections — South QLD, NSW, VIC
#
# Table set: title `B6:B6`; notes `B3:B4`; table `B13:AH16`.

# %%
hydro_climate_factor_median_south_qld_nsw_vic = read_table_set(
    "Hydro Climate Factor",
    "Median Projections — South QLD, NSW, VIC",
    title_range="B6:B6",
    note_ranges=("B3:B4",),
    table_range="B13:AH16",
)
show_table(hydro_climate_factor_median_south_qld_nsw_vic)

# %% [markdown]
# ### Median Projections — Tasmania
#
# Table set: title `B6:B6`; notes `B3:B4`; table `B18:AH21`.

# %%
hydro_climate_factor_median_tasmania = read_table_set(
    "Hydro Climate Factor",
    "Median Projections — Tasmania",
    title_range="B6:B6",
    note_ranges=("B3:B4",),
    table_range="B18:AH21",
)
show_table(hydro_climate_factor_median_tasmania)
