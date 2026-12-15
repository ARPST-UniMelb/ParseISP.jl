# %% [markdown]
# ## Seasonal ratings
#
# Winter and summer ratings for existing, committed, advanced and new entrant generators.

# %% [markdown]
# ### New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)
#
# Table set ranges: title `Seasonal ratings!B9:E9`; notes `Seasonal ratings!B6:B7`, `Seasonal ratings!C11:E11`, `Seasonal ratings!B33:E36`; table `Seasonal ratings!B11:E32`.

# %%
seasonal_ratings_new_generation_technology_seasonal_ratings = parse_table_set(
    "Seasonal ratings",
    "New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)",
    title_range="B9:E9",
    note_ranges=("B6:B7", "C11:E11", "B33:E36"),
    table_range="B11:E32",
)
show_table(seasonal_ratings_new_generation_technology_seasonal_ratings)

# %% [markdown]
# ### Existing, committed, anticipated, and additional generator seasonal ratings
#
# Table set ranges: title `Seasonal ratings!B42:AI42`; notes none; table `Seasonal ratings!B43:AI770`.

# %%
seasonal_ratings_existing_committed_anticipated_and_additional_generator_seasonal_ratings = parse_table_set(
    "Seasonal ratings",
    "Existing, committed, anticipated, and additional generator seasonal ratings",
    title_range="B42:AI42",
    note_ranges=(),
    table_range="B43:AI770",
    header_rows=2,
)
show_table(
    seasonal_ratings_existing_committed_anticipated_and_additional_generator_seasonal_ratings
)
