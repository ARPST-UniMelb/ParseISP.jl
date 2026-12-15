# %% [markdown]
# ## Build limits - PHES
#
# Modelled limitations for PHES impacting build constraints within the expansion modelling.

# %% [markdown]
# ### Pumped-hydro build limits (MW)
#
# Table set ranges: title `Build limits - PHES!B2:H2`; notes `Build limits - PHES!B3:H6`, `Build limits - PHES!B25:H27`; table `Build limits - PHES!B8:H24`.

# %%
build_limits_phes_pumped_hydro_build_limits = parse_table_set(
    "Build limits - PHES",
    "Pumped-hydro build limits (MW)",
    title_range="B2:H2",
    note_ranges=("B3:H6", "B25:H27"),
    table_range="B8:H24",
    header_rows=2,
)
show_table(build_limits_phes_pumped_hydro_build_limits)
