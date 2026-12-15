# %% [markdown]
# ## Retirement
#
# Announced and end-of-technical-life generator retirement.

# %% [markdown]
# ### Expected generator closure years
#
# Table set ranges: title `Retirement!B8:F8`; notes `Retirement!B9:F10`; table `Retirement!B12:F738`.

# %%
retirement_expected_generator_closure_years = parse_table_set(
    "Retirement",
    "Expected generator closure years",
    title_range="B8:F8",
    note_ranges=("B9:F10",),
    table_range="B12:F738",
)
show_table(retirement_expected_generator_closure_years)

# %% [markdown]
# ### Generator retirement costs ($/MW)
#
# Table set ranges: title `Retirement!H8:I8`; notes `Retirement!B6:B6`, `Retirement!H9:I9`, `Retirement!H44:H50`; table `Retirement!H12:I43`.

# %%
retirement_generator_retirement_costs = parse_table_set(
    "Retirement",
    "Generator retirement costs ($/MW)",
    title_range="H8:I8",
    note_ranges=("B6:B6", "H9:I9", "H44:H50"),
    table_range="H12:I43",
)
show_table(retirement_generator_retirement_costs)
