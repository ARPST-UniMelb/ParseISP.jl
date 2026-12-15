# %% [markdown]
# ## Network Capability
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Flow Path Transfer Capability (MW)
#
# Table set: title `B2:B2`; notes `B3:B4, B22:B34`; table `B6:J21`.

# %%
network_capability_table_01 = read_table_set(
    "Network Capability",
    "Flow Path Transfer Capability (MW)",
    title_range="B2:B2",
    note_ranges=("B3:B4", "B22:B34"),
    table_range="B6:J21",
)
show_table(network_capability_table_01)

# %% [markdown]
# ### Interconnector Transfer Capability (MW)
#
# Table set: title `B36:B36`; notes `B37:J37, B47:J53`; table `B39:J46`.

# %%
network_capability_interconnector_transfer_capability = read_table_set(
    "Network Capability",
    "Interconnector Transfer Capability (MW)",
    title_range="B36:B36",
    note_ranges=("B37:J37", "B47:J53"),
    table_range="B39:J46",
)
show_table(network_capability_interconnector_transfer_capability)

# %% [markdown]
# ### Notional transfer capability uplift between the sub-regions for committed and anticipated projects
#
# Table set: title `B55:B55`; notes `B66:B72`; table `B57:H65`.

# %%
network_capability_notional_transfer_capability_uplift = read_table_set(
    "Network Capability",
    "Notional transfer capability uplift between the sub-regions for committed and anticipated projects",
    title_range="B55:B55",
    note_ranges=("B66:B72",),
    table_range="B57:H65",
)
show_table(network_capability_notional_transfer_capability_uplift)

# %% [markdown]
# ### Common reference temperature and summer typical temperature
#
# Table set: title `B74:B74`; notes `B75:B75, B83:B83`; table `B77:E82`.

# %%
network_capability_common_reference_temperature_and_summer_typical_temperature = (
    read_table_set(
        "Network Capability",
        "Common reference temperature and summer typical temperature",
        title_range="B74:B74",
        note_ranges=("B75:B75", "B83:B83"),
        table_range="B77:E82",
    )
)
show_table(
    network_capability_common_reference_temperature_and_summer_typical_temperature
)

# %% [markdown]
# ### Transfer Capability - Dynamic - Temperature dependent
#
# Source text: title `B85:B85`; notes `B86:B86`.

# %%
network_capability_text_01 = read_text_section(
    "Network Capability",
    "Transfer Capability - Dynamic - Temperature dependent",
    title_range="B85:B85",
    note_ranges=("B86:B86",),
)
show_text_section(network_capability_text_01)

# %% [markdown]
# ### Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)
#
# Table set: title `C88:C88`; notes `B85:B86, B105:B106`; table `B89:D104`.

# %%
network_capability_vic_sa_murraylink = read_table_set(
    "Network Capability",
    "Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)",
    title_range="C88:C88",
    note_ranges=("B85:B86", "B105:B106"),
    table_range="B89:D104",
)
show_table(network_capability_vic_sa_murraylink)

# %% [markdown]
# ### Basslink Static Daily Energy Throughput Limit
#
# Table set: title `B108:B108`; notes `B109:B109`; table `B111:C123`.

# %%
network_capability_basslink_static_daily_energy_throughput_limit = read_table_set(
    "Network Capability",
    "Basslink Static Daily Energy Throughput Limit",
    title_range="B108:B108",
    note_ranges=("B109:B109",),
    table_range="B111:C123",
)
show_table(network_capability_basslink_static_daily_energy_throughput_limit)

# %% [markdown]
# ### Committed and anticipated project timing
#
# Table set: title `B125:B125`; notes `B126:B126, B142:B145`; table `B128:C141`.

# %%
network_capability_committed_and_anticipated_project_timing = read_table_set(
    "Network Capability",
    "Committed and anticipated project timing",
    title_range="B125:B125",
    note_ranges=("B126:B126", "B142:B145"),
    table_range="B128:C141",
)
show_table(network_capability_committed_and_anticipated_project_timing)
