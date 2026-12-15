# %% [markdown]
# ## Network capability
#
# Maximum forward and reverse flow path capability for capacity expansion modelling.

# %% [markdown]
# ### Flow-path transfer capability
#
# Contains the 18 verified flow-path capability data rows; workbook headers are in rows 6–7.
#
# Table set ranges: title `Network capability!B2:K2`; notes `Network capability!B3:K4`; table `Network capability!B6:K25`.

# %%
network_capability_flow_path_transfer_capability = parse_table_set(
    "Network capability",
    "Flow-path transfer capability",
    title_range="B2:K2",
    note_ranges=("B3:K4",),
    table_range="B6:K25",
    header_rows=2,
    expected_rows=18,
    expected_cols=10,
)
show_table(network_capability_flow_path_transfer_capability)

# %% [markdown]
# ### Interconnector transfer capability
#
# Table set ranges: title `Network capability!B31:K31`; notes `Network capability!B32:K32`, `Network capability!B43:B46`; table `Network capability!B34:K42`.

# %%
network_capability_interconnector_transfer_capability = parse_table_set(
    "Network capability",
    "Interconnector transfer capability",
    title_range="B31:K31",
    note_ranges=("B32:K32", "B43:B46"),
    table_range="B34:K42",
    header_rows=2,
)
show_table(network_capability_interconnector_transfer_capability)

# %% [markdown]
# ### Committed-project transfer capability uplift
#
# Table set ranges: title `Network capability!B49:N49`; notes none; table `Network capability!B51:N60`.

# %%
network_capability_committed_project_transfer_capability_uplift = parse_table_set(
    "Network capability",
    "Committed-project transfer capability uplift",
    title_range="B49:N49",
    note_ranges=(),
    table_range="B51:N60",
)
show_table(network_capability_committed_project_transfer_capability_uplift)

# %% [markdown]
# ### Sydney Ring generator coefficients
#
# Table set ranges: title `Network capability!B72:V72`; notes `Network capability!B73:V73`; table `Network capability!B75:V84`.

# %%
network_capability_sydney_ring_generator_coefficients = parse_table_set(
    "Network capability",
    "Sydney Ring generator coefficients",
    title_range="B72:V72",
    note_ranges=("B73:V73",),
    table_range="B75:V84",
    header_rows=3,
)
show_table(network_capability_sydney_ring_generator_coefficients)

# %% [markdown]
# ### Reference temperatures
#
# Table set ranges: title `Network capability!B86:E86`; notes `Network capability!B87:E87`, `Network capability!B95:E95`; table `Network capability!B89:E94`.

# %%
network_capability_reference_temperatures = parse_table_set(
    "Network capability",
    "Reference temperatures",
    title_range="B86:E86",
    note_ranges=("B87:E87", "B95:E95"),
    table_range="B89:E94",
)
show_table(network_capability_reference_temperatures)

# %% [markdown]
# ### Murraylink dynamic temperature-dependent transfer capability
#
# Table set ranges: title `Network capability!B97:B97`; notes `Network capability!B98:B98`, `Network capability!C99:D99`, `Network capability!B116:B117`; table `Network capability!B100:D115`.

# %%
network_capability_murraylink_dynamic_temperature_dependent_transfer_capability = (
    parse_table_set(
        "Network capability",
        "Murraylink dynamic temperature-dependent transfer capability",
        title_range="B97:B97",
        note_ranges=("B98:B98", "C99:D99", "B116:B117"),
        table_range="B100:D115",
    )
)
show_table(
    network_capability_murraylink_dynamic_temperature_dependent_transfer_capability
)

# %% [markdown]
# ### Basslink static daily energy throughput limit
#
# Table set ranges: title `Network capability!B119:C119`; notes `Network capability!B120:C120`; table `Network capability!B122:C134`.

# %%
network_capability_basslink_static_daily_energy_throughput_limit = parse_table_set(
    "Network capability",
    "Basslink static daily energy throughput limit",
    title_range="B119:C119",
    note_ranges=("B120:C120",),
    table_range="B122:C134",
)
show_table(network_capability_basslink_static_daily_energy_throughput_limit)

# %% [markdown]
# ### Committed and anticipated project timing
#
# Table set ranges: title `Network capability!B136:C136`; notes `Network capability!B137:C137`; table `Network capability!B139:C148`.

# %%
network_capability_committed_and_anticipated_project_timing = parse_table_set(
    "Network capability",
    "Committed and anticipated project timing",
    title_range="B136:C136",
    note_ranges=("B137:C137",),
    table_range="B139:C148",
)
show_table(network_capability_committed_and_anticipated_project_timing)
