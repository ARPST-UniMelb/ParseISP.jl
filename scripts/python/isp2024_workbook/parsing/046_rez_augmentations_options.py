# %% [markdown]
# ## REZ Augmentations Options
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### QLD
#
# Table set: title `B10:B10`; notes `B2:B9`; table `B11:M34`.

# %%
rez_augmentations_options_qld = read_table_set(
    "REZ Augmentations Options",
    "QLD",
    title_range="B10:B10",
    note_ranges=("B2:B9",),
    table_range="B11:M34",
)
show_table(rez_augmentations_options_qld)

# %% [markdown]
# ### NSW
#
# Table set: title `B36:B36`; notes `B2:B9`; table `B37:M66`.

# %%
rez_augmentations_options_nsw = read_table_set(
    "REZ Augmentations Options",
    "NSW",
    title_range="B36:B36",
    note_ranges=("B2:B9",),
    table_range="B37:M66",
)
show_table(rez_augmentations_options_nsw)

# %% [markdown]
# ### SA
#
# Table set: title `B68:B68`; notes `B2:B9`; table `B69:M91`.

# %%
rez_augmentations_options_sa = read_table_set(
    "REZ Augmentations Options",
    "SA",
    title_range="B68:B68",
    note_ranges=("B2:B9",),
    table_range="B69:M91",
)
show_table(rez_augmentations_options_sa)

# %% [markdown]
# ### TAS
#
# Table set: title `B92:B92`; notes `B2:B9`; table `B93:M102`.

# %%
rez_augmentations_options_tas = read_table_set(
    "REZ Augmentations Options",
    "TAS",
    title_range="B92:B92",
    note_ranges=("B2:B9",),
    table_range="B93:M102",
)
show_table(rez_augmentations_options_tas)

# %% [markdown]
# ### VIC
#
# Table set: title `B104:B104`; notes `B2:B9`; table `B105:M126`.

# %%
rez_augmentations_options_vic = read_table_set(
    "REZ Augmentations Options",
    "VIC",
    title_range="B104:B104",
    note_ranges=("B2:B9",),
    table_range="B105:M126",
)
show_table(rez_augmentations_options_vic)
