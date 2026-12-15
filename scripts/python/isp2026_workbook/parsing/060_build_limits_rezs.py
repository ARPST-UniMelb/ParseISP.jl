# %% [markdown]
# ## Build limits - REZs
#
# Modelled limitations for REZs impacting build constraints within the expansion modelling.

# %% [markdown]
# ### Initial REZ resource limits
#
# Table set ranges: title `Build limits - REZs!B2:Q2`; notes `Build limits - REZs!B3:Q4`, `Build limits - REZs!B60:Q62`; table `Build limits - REZs!B6:Q59`.

# %%
build_limits_rezs_initial_rez_resource_limits = parse_table_set(
    "Build limits - REZs",
    "Initial REZ resource limits",
    title_range="B2:Q2",
    note_ranges=("B3:Q4", "B60:Q62"),
    table_range="B6:Q59",
    header_rows=2,
)
show_table(build_limits_rezs_initial_rez_resource_limits)

# %% [markdown]
# ### Initial REZ transmission limits
#
# Table set ranges: title `Build limits - REZs!B64:N64`; notes `Build limits - REZs!B116:N119`; table `Build limits - REZs!B66:N115`.

# %%
build_limits_rezs_initial_rez_transmission_limits = parse_table_set(
    "Build limits - REZs",
    "Initial REZ transmission limits",
    title_range="B64:N64",
    note_ranges=("B116:N119",),
    table_range="B66:N115",
    header_rows=2,
)
show_table(build_limits_rezs_initial_rez_transmission_limits)

# %% [markdown]
# ### REZ transmission modifiers
#
# Table set ranges: title `Build limits - REZs!B121:F121`; notes none; table `Build limits - REZs!B123:F132`.

# %%
build_limits_rezs_rez_transmission_modifiers = parse_table_set(
    "Build limits - REZs",
    "REZ transmission modifiers",
    title_range="B121:F121",
    note_ranges=(),
    table_range="B123:F132",
)
show_table(build_limits_rezs_rez_transmission_modifiers)

# %% [markdown]
# ### REZ group constraints
#
# Table set ranges: title `Build limits - REZs!B136:K136`; notes none; table `Build limits - REZs!B138:K265`.

# %%
build_limits_rezs_rez_group_constraints = parse_table_set(
    "Build limits - REZs",
    "REZ group constraints",
    title_range="B136:K136",
    note_ranges=(),
    table_range="B138:K265",
    header_rows=2,
)
show_table(build_limits_rezs_rez_group_constraints)

# %% [markdown]
# ### REZ transmission limit constraints
#
# Table set ranges: title `Build limits - REZs!B267:K267`; notes none; table `Build limits - REZs!B269:K317`.

# %%
build_limits_rezs_rez_transmission_limit_constraints = parse_table_set(
    "Build limits - REZs",
    "REZ transmission limit constraints",
    title_range="B267:K267",
    note_ranges=(),
    table_range="B269:K317",
    header_rows=2,
)
show_table(build_limits_rezs_rez_transmission_limit_constraints)

# %% [markdown]
# ### REZ secondary transmission limits
#
# Table set ranges: title `Build limits - REZs!B319:K319`; notes none; table `Build limits - REZs!B321:K335`.

# %%
build_limits_rezs_rez_secondary_transmission_limits = parse_table_set(
    "Build limits - REZs",
    "REZ secondary transmission limits",
    title_range="B319:K319",
    note_ranges=(),
    table_range="B321:K335",
    header_rows=2,
)
show_table(build_limits_rezs_rez_secondary_transmission_limits)

# %% [markdown]
# ### Non-REZ connections pipeline build limits
#
# Table set ranges: title `Build limits - REZs!B337:E337`; notes `Build limits - REZs!B355:E356`; table `Build limits - REZs!B338:E354`.

# %%
build_limits_rezs_non_rez_connections_pipeline_build_limits = parse_table_set(
    "Build limits - REZs",
    "Non-REZ connections pipeline build limits",
    title_range="B337:E337",
    note_ranges=("B355:E356",),
    table_range="B338:E354",
    header_rows=2,
)
show_table(build_limits_rezs_non_rez_connections_pipeline_build_limits)

# %% [markdown]
# ### REZ technology-specific access-right limits
#
# Table set ranges: title `Build limits - REZs!B358:G358`; notes `Build limits - REZs!B364:G368`; table `Build limits - REZs!B360:G363`.

# %%
build_limits_rezs_rez_technology_specific_access_right_limits = parse_table_set(
    "Build limits - REZs",
    "REZ technology-specific access-right limits",
    title_range="B358:G358",
    note_ranges=("B364:G368",),
    table_range="B360:G363",
    header_rows=2,
)
show_table(build_limits_rezs_rez_technology_specific_access_right_limits)
