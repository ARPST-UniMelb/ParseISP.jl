# %% [markdown]
# ## Hydro Scheme Inflows
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Hydroelectric Storage Inflows (GWh)
#
# Source text: title `B2:B2`; notes `none`.

# %%
hydro_scheme_inflows_text_01 = read_text_section(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh)",
    title_range="B2:B2",
    note_ranges=(),
)
show_text_section(hydro_scheme_inflows_text_01)

# %% [markdown]
# ### Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes
#
# Table set: title `B4:B4`; notes `B2:B2, B5:B5`; table `B6:O11`.

# %%
hydro_scheme_inflows_queensland_and_victoria_schemes = read_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes",
    title_range="B4:B4",
    note_ranges=("B2:B2", "B5:B5"),
    table_range="B6:O11",
)
show_table(hydro_scheme_inflows_queensland_and_victoria_schemes)

# %% [markdown]
# ### Queensland
#
# Source text: title `B13:J13`; notes `none`.

# %%
hydro_scheme_inflows_text_02 = read_text_section(
    "Hydro Scheme Inflows", "Queensland", title_range="B13:J13", note_ranges=()
)
show_text_section(hydro_scheme_inflows_text_02)

# %% [markdown]
# ### Snowy scheme
#
# Table set: title `B31:B31`; notes `B32:B33`; table `B34:O47`.

# %%
hydro_scheme_inflows_table_02 = read_table_set(
    "Hydro Scheme Inflows",
    "Snowy scheme",
    title_range="B31:B31",
    note_ranges=("B32:B33",),
    table_range="B34:O47",
)
show_table(hydro_scheme_inflows_table_02)

# %% [markdown]
# ### Snowy
#
# Source text: title `B49:B49`; notes `none`.

# %%
hydro_scheme_inflows_text_03 = read_text_section(
    "Hydro Scheme Inflows", "Snowy", title_range="B49:B49", note_ranges=()
)
show_text_section(hydro_scheme_inflows_text_03)

# %% [markdown]
# ### Hydroelectric Storage Inflows (GWh) — Tasmania
#
# Table set: title `B67:B67`; notes `B2:B2, B68:B68`; table `B69:O82`.

# %%
hydro_scheme_inflows_tasmania = read_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Tasmania",
    title_range="B67:B67",
    note_ranges=("B2:B2", "B68:B68"),
    table_range="B69:O82",
)
show_table(hydro_scheme_inflows_tasmania)

# %% [markdown]
# ### Tasmania
#
# Source text: title `B84:B84`; notes `none`.

# %%
hydro_scheme_inflows_text_04 = read_text_section(
    "Hydro Scheme Inflows", "Tasmania", title_range="B84:B84", note_ranges=()
)
show_text_section(hydro_scheme_inflows_text_04)
