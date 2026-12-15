# %% [markdown]
# ## Gas, Liquid fuel, H2 price
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Gas-price description
#
# Source text: title `B2:B2`; notes `B3:E4`.

# %%
gas_liquid_fuel_h2_price_description = read_text_section(
    "Gas, Liquid fuel, H2 price",
    "gas-price description",
    title_range="B2:B2",
    note_ranges=("B3:E4",),
)
show_text_section(gas_liquid_fuel_h2_price_description)

# %% [markdown]
# ### Consultant scenario mapping

# %%
gas_liquid_fuel_h2_price_mapping = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "consultant scenario mapping",
    title_range="G3:L3",
    note_ranges=(),
    table_range="G4:L7",
)
show_table(gas_liquid_fuel_h2_price_mapping)

# %% [markdown]
# ### Gas powered generation fuel costs

# %%
gas_liquid_fuel_h2_price_gpg_title = read_text_section(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs",
    title_range="B7:E7",
    note_ranges=(),
)
show_text_section(gas_liquid_fuel_h2_price_gpg_title)

# %% [markdown]
# ### Gas powered generation fuel costs ($/GJ, real July 2023 dollars) — Step Change
#
# Table set: title `B9:B9`; notes `B2:B4, B7:E7`; table `B10:AI59`.

# %%
gas_liquid_fuel_h2_price_gas_powered_generation_step_change = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs ($/GJ, real July 2023 dollars) — Step Change",
    title_range="B9:B9",
    note_ranges=("B2:B4", "B7:E7"),
    table_range="B10:AI59",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_step_change)

# %% [markdown]
# ### Gas powered generation fuel costs ($/GJ, real July 2023 dollars) — Progressive Change
#
# Table set: title `B61:B61`; notes `B2:B4, B7:E7`; table `B62:AI111`.

# %%
gas_liquid_fuel_h2_price_gas_powered_generation_progressive_change = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs ($/GJ, real July 2023 dollars) — Progressive Change",
    title_range="B61:B61",
    note_ranges=("B2:B4", "B7:E7"),
    table_range="B62:AI111",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_progressive_change)

# %% [markdown]
# ### Gas powered generation fuel costs ($/GJ, real July 2023 dollars) — Green Energy Exports
#
# Table set: title `B113:B113`; notes `B2:B4, B7:E7`; table `B114:AI163`.

# %%
gas_liquid_fuel_h2_price_gas_powered_generation_green_energy_exports = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Gas powered generation fuel costs ($/GJ, real July 2023 dollars) — Green Energy Exports",
    title_range="B113:B113",
    note_ranges=("B2:B4", "B7:E7"),
    table_range="B114:AI163",
)
show_table(gas_liquid_fuel_h2_price_gas_powered_generation_green_energy_exports)

# %% [markdown]
# ### Industrial fuel costs
#
# Source text: title `B167:B167`; notes `B168:B168`.

# %%
gas_liquid_fuel_h2_price_text_01 = read_text_section(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs",
    title_range="B167:B167",
    note_ranges=("B168:B168",),
)
show_text_section(gas_liquid_fuel_h2_price_text_01)

# %% [markdown]
# ### Industrial fuel costs ($/GJ, real July 2023 dollars) — Step Change
#
# Table set: title `B170:B170`; notes `B2:B4, B167:B168`; table `B171:AI177`.

# %%
gas_liquid_fuel_h2_price_industrial_step_change = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs ($/GJ, real July 2023 dollars) — Step Change",
    title_range="B170:B170",
    note_ranges=("B2:B4", "B167:B168"),
    table_range="B171:AI177",
)
show_table(gas_liquid_fuel_h2_price_industrial_step_change)

# %% [markdown]
# ### Industrial fuel costs ($/GJ, real July 2023 dollars) — Progressive Change
#
# Table set: title `B179:B179`; notes `B2:B4, B167:B168`; table `B180:AI186`.

# %%
gas_liquid_fuel_h2_price_industrial_progressive_change = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs ($/GJ, real July 2023 dollars) — Progressive Change",
    title_range="B179:B179",
    note_ranges=("B2:B4", "B167:B168"),
    table_range="B180:AI186",
)
show_table(gas_liquid_fuel_h2_price_industrial_progressive_change)

# %% [markdown]
# ### Industrial fuel costs ($/GJ, real July 2023 dollars) — Green Energy Exports
#
# Table set: title `B188:B188`; notes `B2:B4, B167:B168`; table `B189:AI195`.

# %%
gas_liquid_fuel_h2_price_industrial_green_energy_exports = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Industrial fuel costs ($/GJ, real July 2023 dollars) — Green Energy Exports",
    title_range="B188:B188",
    note_ranges=("B2:B4", "B167:B168"),
    table_range="B189:AI195",
)
show_table(gas_liquid_fuel_h2_price_industrial_green_energy_exports)

# %% [markdown]
# ### Liquid fuel price ($/GJ, real 2023 dollars)
#
# Source text: title `B199:B199`; notes `B200:B200`.

# %%
gas_liquid_fuel_h2_price_text_02 = read_text_section(
    "Gas, Liquid fuel, H2 price",
    "Liquid fuel price ($/GJ, real 2023 dollars)",
    title_range="B199:B199",
    note_ranges=("B200:B200",),
)
show_text_section(gas_liquid_fuel_h2_price_text_02)

# %% [markdown]
# ### Liquid fuel price ($/GJ, real 2023 dollars) — All modelling scenarios
#
# Table set: title `B202:B202`; notes `B199:B200`; table `B203:AI207`.

# %%
gas_liquid_fuel_h2_price_liquid_fuel_all_modelling_scenarios = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Liquid fuel price ($/GJ, real 2023 dollars) — All modelling scenarios",
    title_range="B202:B202",
    note_ranges=("B199:B200",),
    table_range="B203:AI207",
)
show_table(gas_liquid_fuel_h2_price_liquid_fuel_all_modelling_scenarios)

# %% [markdown]
# ### Hydrogen price ($/GJ, real 2023 dollars)
#
# Table set: title `B211:B211`; notes `B212:B212`; table `B214:AI218`.

# %%
gas_liquid_fuel_h2_price_hydrogen_price = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Hydrogen price ($/GJ, real 2023 dollars)",
    title_range="B211:B211",
    note_ranges=("B212:B212",),
    table_range="B214:AI218",
)
show_table(gas_liquid_fuel_h2_price_hydrogen_price)

# %% [markdown]
# ### Biomethane price ($/GJ, real 2023 dollars)
#
# Table set: title `B221:B221`; notes `B222:B222`; table `B224:AI228`.

# %%
gas_liquid_fuel_h2_price_biomethane_price = read_table_set(
    "Gas, Liquid fuel, H2 price",
    "Biomethane price ($/GJ, real 2023 dollars)",
    title_range="B221:B221",
    note_ranges=("B222:B222",),
    table_range="B224:AI228",
)
show_table(gas_liquid_fuel_h2_price_biomethane_price)
