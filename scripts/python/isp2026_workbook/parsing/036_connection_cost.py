# %% [markdown]
# ## Connection cost
#
# Cost to connect different generation technologies.

# %% [markdown]
# ### Initial connection costs ($/kW), Wind and solar connection costs
#
# Table set ranges: title `Connection cost!B6:J6`; notes `Connection cost!B2:B4`, `Connection cost!B58:J61`; table `Connection cost!B7:J57`.

# %%
connection_cost_wind_and_solar_connection_costs = parse_table_set(
    "Connection cost",
    "Initial connection costs ($/kW), Wind and solar connection costs",
    title_range="B6:J6",
    note_ranges=("B2:B4", "B58:J61"),
    table_range="B7:J57",
)
show_table(connection_cost_wind_and_solar_connection_costs)

# %% [markdown]
# ### Initial other-generation regional connection costs ($/kW) by region. Row 64 records table note markers by technology column (C/E: 2; G/H/N: 3).
#
# Table set ranges: title `Connection cost!B62:R62`; notes `Connection cost!B2:B4`, `Connection cost!B64:R64`, `Connection cost!B70:R73`; table `Connection cost!B63:R69`.

# %%
connection_cost_other_generation_regional_connection_costs = parse_table_set(
    "Connection cost",
    "Initial other-generation regional connection costs ($/kW) by region. Row 64 records table note markers by technology column (C/E: 2; G/H/N: 3).",
    title_range="B62:R62",
    note_ranges=("B2:B4", "B64:R64", "B70:R73"),
    table_range="B63:R69",
)
show_table(connection_cost_other_generation_regional_connection_costs)
