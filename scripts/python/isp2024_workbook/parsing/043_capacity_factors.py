# %% [markdown]
# ## Capacity Factors
#
# The worksheet contains three pairs of side-by-side physical tables separated
# by blank column `S`.

# %% [markdown]
# ### Workbook description

# %%
capacity_factors_description = read_text_section(
    "Capacity Factors ",
    "workbook description",
    title_range="B2:B2",
    note_ranges=("B3:B5",),
)
show_text_section(capacity_factors_description)

# %% [markdown]
# ### Capacity factors for new large-scale renewables — Wind High

# %%
capacity_factors_wind_high = read_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Wind High",
    title_range="B7:R7",
    note_ranges=("B2:B5",),
    table_range="B8:R48",
)
show_table(capacity_factors_wind_high)

# %% [markdown]
# ### Capacity factors for new large-scale renewables — Wind Medium

# %%
capacity_factors_wind_medium = read_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Wind Medium",
    title_range="T7:AJ7",
    note_ranges=("B2:B5",),
    table_range="T8:AJ48",
)
show_table(capacity_factors_wind_medium)

# %% [markdown]
# ### Capacity factors for new large-scale renewables — Solar PV

# %%
capacity_factors_solar_pv = read_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Solar PV",
    title_range="B50:R50",
    note_ranges=("B2:B5",),
    table_range="B51:R91",
)
show_table(capacity_factors_solar_pv)

# %% [markdown]
# ### Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage)

# %%
capacity_factors_solar_thermal = read_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage)",
    title_range="T50:AJ50",
    note_ranges=("B2:B5",),
    table_range="T51:AJ91",
)
show_table(capacity_factors_solar_thermal)

# %% [markdown]
# ### Capacity factors for new large-scale renewables — Offshore Wind - Fixed

# %%
capacity_factors_offshore_fixed = read_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Offshore Wind - Fixed",
    title_range="B93:R93",
    note_ranges=("B2:B5",),
    table_range="B94:R102",
)
show_table(capacity_factors_offshore_fixed)

# %% [markdown]
# ### Capacity factors for new large-scale renewables — Offshore Wind - Floating

# %%
capacity_factors_offshore_floating = read_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Offshore Wind - Floating",
    title_range="T93:AJ93",
    note_ranges=("B2:B5",),
    table_range="T94:AJ102",
)
show_table(capacity_factors_offshore_floating)
