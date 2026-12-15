# %% [markdown]
# ## Fixed OPEX
#
# Fixed operating cost regardless of output for each generator or generator class.

# %% [markdown]
# ### Existing generator fixed OPEX
#
# Table set ranges: title `Fixed OPEX!B5:E5`; notes `Fixed OPEX!B734:E739`; table `Fixed OPEX!B6:E733`.

# %%
fixed_opex_existing_generator_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "Existing generator fixed OPEX",
    title_range="B5:E5",
    note_ranges=("B734:E739",),
    table_range="B6:E733",
)
show_table(fixed_opex_existing_generator_fixed_opex)

# %% [markdown]
# ### New entrant fixed OPEX
#
# Table set ranges: title `Fixed OPEX!G5:I5`; notes `Fixed OPEX!G29:I32`; table `Fixed OPEX!G6:I28`.

# %%
fixed_opex_new_entrant_fixed_opex = parse_table_set(
    "Fixed OPEX",
    "New entrant fixed OPEX",
    title_range="G5:I5",
    note_ranges=("G29:I32",),
    table_range="G6:I28",
)
show_table(fixed_opex_new_entrant_fixed_opex)
