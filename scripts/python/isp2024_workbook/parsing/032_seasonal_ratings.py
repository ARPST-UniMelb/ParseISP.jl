# %% [markdown]
# ## Seasonal ratings
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Seasonal ratings (available for dispatch in each season)
#
# Source text: title `B2:B2`; notes `B3:B8`.

# %%
seasonal_ratings_text_01 = read_text_section(
    "Seasonal ratings",
    "Seasonal ratings (available for dispatch in each season)",
    title_range="B2:B2",
    note_ranges=("B3:B8",),
)
show_text_section(seasonal_ratings_text_01)

# %% [markdown]
# ### New generation technologies
#
# Table set: title `B10:B10`; notes `B2:B8, B32:B35`; table `B12:E31`.

# %%
seasonal_ratings_new_generation_technologies = read_table_set(
    "Seasonal ratings",
    "New generation technologies",
    title_range="B10:B10",
    note_ranges=("B2:B8", "B32:B35"),
    table_range="B12:E31",
)
show_table(seasonal_ratings_new_generation_technologies)

# %% [markdown]
# ### Existing generators
#
# Table set: title `B40:B40`; notes `B2:B8`; table `B41:AH492`.

# %%
seasonal_ratings_existing_generators = read_table_set(
    "Seasonal ratings",
    "Existing generators",
    title_range="B40:B40",
    note_ranges=("B2:B8",),
    table_range="B41:AH492",
)
show_table(seasonal_ratings_existing_generators)

# %% [markdown]
# ### Committed generators 1
#
# Table set: title `B494:B494`; notes `B2:B8`; table `B495:AH531`.

# %%
seasonal_ratings_committed_generators = read_table_set(
    "Seasonal ratings",
    "Committed generators 1",
    title_range="B494:B494",
    note_ranges=("B2:B8",),
    table_range="B495:AH531",
)
show_table(seasonal_ratings_committed_generators)

# %% [markdown]
# ### Anticipated projects
#
# Table set: title `B533:B533`; notes `B2:B8`; table `B534:AH551`.

# %%
seasonal_ratings_anticipated_projects = read_table_set(
    "Seasonal ratings",
    "Anticipated projects",
    title_range="B533:B533",
    note_ranges=("B2:B8",),
    table_range="B534:AH551",
)
show_table(seasonal_ratings_anticipated_projects)

# %% [markdown]
# ### Existing, Committed and Anticipated batteries
#
# Table set: title `B553:B553`; notes `B2:B8`; table `B554:AH609`.

# %%
seasonal_ratings_existing_committed_and_anticipated_batteries = read_table_set(
    "Seasonal ratings",
    "Existing, Committed and Anticipated batteries",
    title_range="B553:B553",
    note_ranges=("B2:B8",),
    table_range="B554:AH609",
)
show_table(seasonal_ratings_existing_committed_and_anticipated_batteries)

# %% [markdown]
# ### Additional projects
#
# Table set: title `B611:B611`; notes `B2:B8, B627:B627`; table `B612:AH626`.

# %%
seasonal_ratings_additional_projects = read_table_set(
    "Seasonal ratings",
    "Additional projects",
    title_range="B611:B611",
    note_ranges=("B2:B8", "B627:B627"),
    table_range="B612:AH626",
)
show_table(seasonal_ratings_additional_projects)
