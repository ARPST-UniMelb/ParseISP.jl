# %% [markdown]
# ## Desalination demand for H2
#
# Projections of electricity required for water treatment associated with electrolytic hydrogen production.

# %% [markdown]
# ### Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios
#
# Table set ranges: title `Desalination demand for H2!B2:AH2`; notes `Desalination demand for H2!B3:AH5`; table `Desalination demand for H2!B7:AH52`.

# %%
desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen = parse_table_set(
    "Desalination demand for H2",
    "Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios",
    title_range="B2:AH2",
    note_ranges=("B3:AH5",),
    table_range="B7:AH52",
)
show_table(desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen)
