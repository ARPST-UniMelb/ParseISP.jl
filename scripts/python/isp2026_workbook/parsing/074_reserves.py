# %% [markdown]
# ## Reserves
#
# Minimum reserve levels for reliable regional supply.

# %% [markdown]
# ### Initial regional reserve requirements (MW)
#
# Table set ranges: title `Reserves!B2:C2`; notes `Reserves!B3:C6`, `Reserves!B14:C14`; table `Reserves!B8:C13`.

# %%
reserves_initial_regional_reserves = parse_table_set(
    "Reserves",
    "Initial regional reserve requirements (MW)",
    title_range="B2:C2",
    note_ranges=("B3:C6", "B14:C14"),
    table_range="B8:C13",
)
show_table(reserves_initial_regional_reserves)
