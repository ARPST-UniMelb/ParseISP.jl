# %% [markdown]
# ## Power System Constraints
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Power System Constraints - Synchronous Generating Units
#
# Source text: title `B2:B2`; notes `B3:B3`.

# %%
power_system_constraints_text_01 = read_text_section(
    "Power System Constraints",
    "Power System Constraints - Synchronous Generating Units",
    title_range="B2:B2",
    note_ranges=("B3:B3",),
)
show_text_section(power_system_constraints_text_01)

# %% [markdown]
# ### Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports
#
# Table set: title `B6:B6`; notes `B2:B3, B38:B42`; table `B7:G20`.

# %%
power_system_constraints_all_scenarios_except_green_energy_exports = read_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports",
    title_range="B6:B6",
    note_ranges=("B2:B3", "B38:B42"),
    table_range="B7:G20",
)
show_table(power_system_constraints_all_scenarios_except_green_energy_exports)

# %% [markdown]
# ### Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports

# %%
power_system_constraints_green_energy_exports = read_table_set(
    "Power System Constraints",
    "Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports",
    title_range="B22:B22",
    note_ranges=("B2:B3", "B38:B42"),
    table_range="B23:G36",
)
show_table(power_system_constraints_green_energy_exports)

# %% [markdown]
# ### Notes

# %%
power_system_constraints_notes = read_text_section(
    "Power System Constraints", "notes", title_range="B38:B38", note_ranges=("B39:G43",)
)
show_text_section(power_system_constraints_notes)
