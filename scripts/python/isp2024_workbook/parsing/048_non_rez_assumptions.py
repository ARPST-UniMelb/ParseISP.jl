# %% [markdown]
# ## Non-REZ Assumptions
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Non-REZ Connection Assumptions
#
# Source text: title `B2:B2`; notes `B3:B3`.

# %%
non_rez_assumptions_text_01 = read_text_section(
    "Non-REZ Assumptions",
    "Non-REZ Connection Assumptions",
    title_range="B2:B2",
    note_ranges=("B3:B3",),
)
show_text_section(non_rez_assumptions_text_01)

# %% [markdown]
# ### Candidates for connection of VRE outside REZs
#
# Table set: title `B7:B7`; notes `B2:B3, B19:B20`; table `B8:H11`.

# %%
non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs = read_table_set(
    "Non-REZ Assumptions",
    "Candidates for connection of VRE outside REZs",
    title_range="B7:B7",
    note_ranges=("B2:B3", "B19:B20"),
    table_range="B8:H11",
)
show_table(non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs)

# %% [markdown]
# ### Connection Costs for Wind and Solar outside REZs
#
# Table set: title `B14:B14`; notes `B2:B3, B19:B19, B21:B21`; table `B15:I17`.

# %%
non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs = read_table_set(
    "Non-REZ Assumptions",
    "Connection Costs for Wind and Solar outside REZs",
    title_range="B14:B14",
    note_ranges=("B2:B3", "B19:B19", "B21:B21"),
    table_range="B15:I17",
)
show_table(non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B19:B19`; notes `B20:B21`.

# %%
non_rez_assumptions_text_02 = read_text_section(
    "Non-REZ Assumptions",
    "source notes 2",
    title_range="B19:B19",
    note_ranges=("B20:B21",),
)
show_text_section(non_rez_assumptions_text_02)
