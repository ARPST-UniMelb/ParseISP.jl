# %% [markdown]
# ## Coal and Biomass price
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Price-source description
#
# Source text: title `B2:B2`; notes `B3:C4`.

# %%
coal_and_biomass_price_description = read_text_section(
    "Coal and Biomass price",
    "price-source description",
    title_range="B2:B2",
    note_ranges=("B3:C4",),
)
show_text_section(coal_and_biomass_price_description)

# %% [markdown]
# ### Consultant scenario mapping from modelling scenario to fuel cost scenario

# %%
coal_and_biomass_price_mapping = read_table_set(
    "Coal and Biomass price",
    "consultant scenario mapping from modelling scenario to fuel cost scenario",
    title_range="H4:K4",
    note_ranges=(),
    table_range="H5:K6",
)
show_table(coal_and_biomass_price_mapping)

# %% [markdown]
# ### Modelling-scenario label

# %%
coal_and_biomass_price_scenario_label = read_source_block(
    "Coal and Biomass price",
    "modelling-scenario label",
    role="helper",
    cell_range="B6:B6",
)
show_source_block(coal_and_biomass_price_scenario_label)

# %% [markdown]
# ### Coal price ($/GJ, real 2023 dollars) — Progressive Change
#
# Table set: title `B8:B8`; notes `B2:B4`; table `A9:AI24`.

# %%
coal_and_biomass_price_progressive_change = read_table_set(
    "Coal and Biomass price",
    "Coal price ($/GJ, real 2023 dollars) — Progressive Change",
    title_range="B8:B8",
    note_ranges=("B2:B4",),
    table_range="A9:AI24",
)
show_table(coal_and_biomass_price_progressive_change)

# %% [markdown]
# ### Coal price ($/GJ, real 2023 dollars) — Step Change
#
# Table set: title `B26:B26`; notes `B2:B4`; table `A27:AI42`.

# %%
coal_and_biomass_price_step_change = read_table_set(
    "Coal and Biomass price",
    "Coal price ($/GJ, real 2023 dollars) — Step Change",
    title_range="B26:B26",
    note_ranges=("B2:B4",),
    table_range="A27:AI42",
)
show_table(coal_and_biomass_price_step_change)

# %% [markdown]
# ### Coal price ($/GJ, real 2023 dollars) — Green Energy Exports
#
# Table set: title `B44:B44`; notes `B2:B4`; table `A45:AI60`.

# %%
coal_and_biomass_price_green_energy_exports = read_table_set(
    "Coal and Biomass price",
    "Coal price ($/GJ, real 2023 dollars) — Green Energy Exports",
    title_range="B44:B44",
    note_ranges=("B2:B4",),
    table_range="A45:AI60",
)
show_table(coal_and_biomass_price_green_energy_exports)

# %% [markdown]
# ### Biomass price — All scenarios (No updates)
#
# Table set: title `B63:B63`; notes `B4:B4`; table `B64:AI67`.

# %%
coal_and_biomass_price_all_scenarios = read_table_set(
    "Coal and Biomass price",
    "Biomass price — All scenarios (No updates)",
    title_range="B63:B63",
    note_ranges=("B4:B4",),
    table_range="B64:AI67",
)
show_table(coal_and_biomass_price_all_scenarios)
