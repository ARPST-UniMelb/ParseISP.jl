# %% [markdown]
# ## Demand and Energy Forecasts
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Demand and Energy Forecasts
#
# Source text: title `B2:B2`; notes `none`.

# %%
demand_and_energy_forecasts_text_01 = read_text_section(
    "Demand and Energy Forecasts",
    "Demand and Energy Forecasts",
    title_range="B2:B2",
    note_ranges=(),
)
show_text_section(demand_and_energy_forecasts_text_01)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B4:B4`; notes `B5:E6`.

# %%
demand_and_energy_forecasts_text_02 = read_text_section(
    "Demand and Energy Forecasts",
    "source notes 2",
    title_range="B4:B4",
    note_ranges=("B5:E6",),
)
show_text_section(demand_and_energy_forecasts_text_02)

# %% [markdown]
# ### Source notes 3
#
# Source text: title `B8:B8`; notes `none`.

# %%
demand_and_energy_forecasts_text_03 = read_text_section(
    "Demand and Energy Forecasts", "source notes 3", title_range="B8:B8", note_ranges=()
)
show_text_section(demand_and_energy_forecasts_text_03)
