# %% [markdown]
# ## Variable OPEX
#
# Variable operating cost per MWh of output for each generator or generator class.

# %% [markdown]
# ### Existing generator variable OPEX
#
# Table set ranges: title `Variable OPEX!B5:E5`; notes `Variable OPEX!B734:E738`; table `Variable OPEX!B6:E733`.

# %%
variable_opex_existing_generator_variable_opex = parse_table_set(
    "Variable OPEX",
    "Existing generator variable OPEX",
    title_range="B5:E5",
    note_ranges=("B734:E738",),
    table_range="B6:E733",
)
show_table(variable_opex_existing_generator_variable_opex)

# %% [markdown]
# ### New entrant variable OPEX
#
# Table set ranges: title `Variable OPEX!G5:H5`; notes none; table `Variable OPEX!G6:H32`.

# %%
variable_opex_new_entrant_variable_opex = parse_table_set(
    "Variable OPEX",
    "New entrant variable OPEX",
    title_range="G5:H5",
    note_ranges=(),
    table_range="G6:H32",
)
show_table(variable_opex_new_entrant_variable_opex)
