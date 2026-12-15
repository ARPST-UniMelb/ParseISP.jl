# %% [markdown]
# ## Assumptions Summary
#
# Provides workbook metadata, worksheet descriptions, and supporting materials.

# %% [markdown]
# ### Version history
#
# Records workbook version numbers, dates, and descriptions.
#
# Table set ranges: title `Assumptions Summary!B6:D6`; notes none; table `Assumptions Summary!B7:D35`.

# %%
assumptions_summary_version_history = parse_table_set(
    "Assumptions Summary",
    "Version history",
    title_range="B6:D6",
    note_ranges=(),
    table_range="B7:D35",
)
show_table(assumptions_summary_version_history)

# %% [markdown]
# ### Worksheet descriptions
#
# Maps worksheets to assumption groups, descriptions, and sources.
#
# Table set ranges: title `Assumptions Summary!B37:E37`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B38:E119`.

# %%
assumptions_summary_worksheet_descriptions = parse_table_set(
    "Assumptions Summary",
    "Worksheet descriptions",
    title_range="B37:E37",
    note_ranges=("B3:B3",),
    table_range="B38:E119",
)
show_table(assumptions_summary_worksheet_descriptions)

# %% [markdown]
# ### Supporting materials
#
# Lists supporting source materials referenced by the workbook.
#
# Table set ranges: title `Assumptions Summary!B121:E121`; notes `Assumptions Summary!B3:B3`; table `Assumptions Summary!B122:E147`.

# %%
assumptions_summary_supporting_materials = parse_table_set(
    "Assumptions Summary",
    "Supporting materials",
    title_range="B121:E121",
    note_ranges=("B3:B3",),
    table_range="B122:E147",
)
show_table(assumptions_summary_supporting_materials)
