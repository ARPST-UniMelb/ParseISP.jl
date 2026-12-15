# %% [markdown]
# ## Build limits
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Initial Build limits (MW)
#
# Table set: title `B2:B2`; notes `B3:B4, B51:B66`; table `B6:Y50`.

# %%
build_limits_initial = read_table_set(
    "Build limits",
    "Initial Build limits (MW)",
    title_range="B2:B2",
    note_ranges=("B3:B4", "B51:B66"),
    table_range="B6:Y50",
)
show_table(build_limits_initial)

# %% [markdown]
# ### REZ transmission modifiers due to committed and anticipated network augmentations
#
# Table set: title `B68:B68`; notes `B80:B82`; table `B70:I79`.

# %%
build_limits_rez_transmission_modifiers = read_table_set(
    "Build limits",
    "REZ transmission modifiers due to committed and anticipated network augmentations",
    title_range="B68:B68",
    note_ranges=("B80:B82",),
    table_range="B70:I79",
)
show_table(build_limits_rez_transmission_modifiers)

# %% [markdown]
# ### REZ Group Constraints Summary
#
# Table set: title `B84:B84`; notes `B127:B129`; table `B86:I126`.

# %%
build_limits_rez_group_constraints_summary = read_table_set(
    "Build limits",
    "REZ Group Constraints Summary",
    title_range="B84:B84",
    note_ranges=("B127:B129",),
    table_range="B86:I126",
)
show_table(build_limits_rez_group_constraints_summary)

# %% [markdown]
# ### REZ Transmission Limit Constraint Summary
#
# Table set: title `B131:B131`; notes `B147:B150`; table `B133:I146`.

# %%
build_limits_rez_transmission_limit_constraint_summary = read_table_set(
    "Build limits",
    "REZ Transmission Limit Constraint Summary",
    title_range="B131:B131",
    note_ranges=("B147:B150",),
    table_range="B133:I146",
)
show_table(build_limits_rez_transmission_limit_constraint_summary)

# %% [markdown]
# ### REZ Secondary Transmission Limit Summary
#
# Table set: title `B152:B152`; notes `B180:B181`; table `B154:I179`.

# %%
build_limits_rez_secondary_transmission_limit_summary = read_table_set(
    "Build limits",
    "REZ Secondary Transmission Limit Summary",
    title_range="B152:B152",
    note_ranges=("B180:B181",),
    table_range="B154:I179",
)
show_table(build_limits_rez_secondary_transmission_limit_summary)


build_limits_secondary_notes = read_source_block(
    "Build limits", "secondary transmission notes", role="note", cell_range="B180:I181"
)
show_source_block(build_limits_secondary_notes)
