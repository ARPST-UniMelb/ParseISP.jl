# %% [markdown]
# ## Network representation
#
# Description of how the network is modelled in the capacity expansion models.

# %% [markdown]
# ### Sub-regional flow-path representation
#
# Table set ranges: title `Network representation!B2:C2`; notes `Network representation!B3:C3`; table `Network representation!B5:C22`.

# %%
network_representation_sub_regional_flow_path_representation = parse_table_set(
    "Network representation",
    "Sub-regional flow-path representation",
    title_range="B2:C2",
    note_ranges=("B3:C3",),
    table_range="B5:C22",
)
show_table(network_representation_sub_regional_flow_path_representation)

# %% [markdown]
# ### Sub-regional reference nodes
#
# Table set ranges: title `Network representation!B24:D24`; notes `Network representation!B42:D42`; table `Network representation!B26:D41`.

# %%
network_representation_sub_regional_reference_nodes = parse_table_set(
    "Network representation",
    "Sub-regional reference nodes",
    title_range="B24:D24",
    note_ranges=("B42:D42",),
    table_range="B26:D41",
)
show_table(network_representation_sub_regional_reference_nodes)

# %% [markdown]
# ### Regional topology representation
#
# Table set ranges: title `Network representation!B44:D44`; notes `Network representation!B45:D45`; table `Network representation!B46:D53`.

# %%
network_representation_regional_topology_representation = parse_table_set(
    "Network representation",
    "Regional topology representation",
    title_range="B44:D44",
    note_ranges=("B45:D45",),
    table_range="B46:D53",
)
show_table(network_representation_regional_topology_representation)

# %% [markdown]
# ### Regional reference nodes
#
# Table set ranges: title `Network representation!B55:D55`; notes `Network representation!B63:D63`; table `Network representation!B57:D62`.

# %%
network_representation_regional_reference_nodes = parse_table_set(
    "Network representation",
    "Regional reference nodes",
    title_range="B55:D55",
    note_ranges=("B63:D63",),
    table_range="B57:D62",
)
show_table(network_representation_regional_reference_nodes)

# %% [markdown]
# ### Sub-regional load and generation representation
#
# Table set ranges: title `Network representation!B65:D65`; notes none; table `Network representation!B67:D82`.

# %%
network_representation_sub_regional_load_and_generation_representation = (
    parse_table_set(
        "Network representation",
        "Sub-regional load and generation representation",
        title_range="B65:D65",
        note_ranges=(),
        table_range="B67:D82",
    )
)
show_table(network_representation_sub_regional_load_and_generation_representation)
