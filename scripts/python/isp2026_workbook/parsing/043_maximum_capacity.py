# %% [markdown]
# ## Maximum capacity
#
# Installed capacity of existing, committed and anticipated generators.

# %% [markdown]
# ### Existing, committed, anticipated, and additional generator capacity
#
# Table set ranges: title `Maximum capacity!B9:J9`; notes `Maximum capacity!B737:J750`; table `Maximum capacity!B10:J736`.

# %%
maximum_capacity_existing_committed_anticipated_and_additional_generator_capacity = (
    parse_table_set(
        "Maximum capacity",
        "Existing, committed, anticipated, and additional generator capacity",
        title_range="B9:J9",
        note_ranges=("B737:J750",),
        table_range="B10:J736",
    )
)
show_table(
    maximum_capacity_existing_committed_anticipated_and_additional_generator_capacity
)

# %% [markdown]
# ### New generation technology capacity
#
# Table set ranges: title `Maximum capacity!L9:O9`; notes none; table `Maximum capacity!L10:O31`.

# %%
maximum_capacity_new_generation_technology_capacity = parse_table_set(
    "Maximum capacity",
    "New generation technology capacity",
    title_range="L9:O9",
    note_ranges=(),
    table_range="L10:O31",
)
show_table(maximum_capacity_new_generation_technology_capacity)
