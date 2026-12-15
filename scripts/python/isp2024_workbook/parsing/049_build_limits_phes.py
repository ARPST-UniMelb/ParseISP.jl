# %% [markdown]
# ## Build limits - PHES
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)
#
# Table set: title `B2:B2`; notes `B3:B6, B22:K30`; table `B8:H21`.

# %%
build_limits_phes_initial = read_table_set(
    "Build limits - PHES",
    "Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)",
    title_range="B2:B2",
    note_ranges=("B3:B6", "B22:K30"),
    table_range="B8:H21",
)
show_table(build_limits_phes_initial)

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B25:B25`; notes `none`.

# %%
build_limits_phes_text_01 = read_text_section(
    "Build limits - PHES", "source notes 1", title_range="B25:B25", note_ranges=()
)
show_text_section(build_limits_phes_text_01)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B27:B27`; notes `none`.

# %%
build_limits_phes_text_02 = read_text_section(
    "Build limits - PHES", "source notes 2", title_range="B27:B27", note_ranges=()
)
show_text_section(build_limits_phes_text_02)

# %% [markdown]
# ### Source notes 3
#
# Source text: title `B29:B29`; notes `B30:B30`.

# %%
build_limits_phes_text_03 = read_text_section(
    "Build limits - PHES",
    "source notes 3",
    title_range="B29:B29",
    note_ranges=("B30:B30",),
)
show_text_section(build_limits_phes_text_03)
