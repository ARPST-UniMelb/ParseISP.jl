# %% [markdown]
# ## Hydrogen export ports
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B2:B2`; notes `none`.

# %%
hydrogen_export_ports_text_01 = read_text_section(
    "Hydrogen export ports", "source notes 1", title_range="B2:B2", note_ranges=()
)
show_text_section(hydrogen_export_ports_text_01)

# %% [markdown]
# ### Export Ports
#
# Table set: title `B4:B4`; notes `B2:B2, B5:B7, B15:B15`; table `B9:C14`.

# %%
hydrogen_export_ports = read_table_set(
    "Hydrogen export ports",
    "Export Ports",
    title_range="B4:B4",
    note_ranges=("B2:B2", "B5:B7", "B15:B15"),
    table_range="B9:C14",
)
show_table(hydrogen_export_ports)

# %% [markdown]
# ### Candidate hydrogen export ports and REZs
#
# Source text: title `F4:F4`; notes `none`.

# %%
hydrogen_export_ports_text_03 = read_text_section(
    "Hydrogen export ports",
    "Candidate hydrogen export ports and REZs",
    title_range="F4:F4",
    note_ranges=(),
)
show_text_section(hydrogen_export_ports_text_03)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `F50:F50`; notes `none`.

# %%
hydrogen_export_ports_text_02 = read_text_section(
    "Hydrogen export ports", "source notes 2", title_range="F50:F50", note_ranges=()
)
show_text_section(hydrogen_export_ports_text_02)
