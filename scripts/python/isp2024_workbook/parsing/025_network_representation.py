# %% [markdown]
# ## Network representation

network_representation_sub_regional_flow_path_representation = read_table_set(
    "Network representation",
    "sub-regional flow-path representation",
    title_range="B2:B2",
    note_ranges=(),
    table_range="B3:C17",
)
show_table(network_representation_sub_regional_flow_path_representation)

network_representation_sub_regional_representation_visual = read_text_section(
    "Network representation",
    "sub-regional representation visual",
    title_range="E2:E2",
    note_ranges=(),
)
show_text_section(network_representation_sub_regional_representation_visual)

network_representation_sub_regional_reference_nodes = read_table_set(
    "Network representation",
    "sub-regional reference nodes",
    title_range="B20:B20",
    note_ranges=("B34:D34",),
    table_range="B21:D33",
)
show_table(network_representation_sub_regional_reference_nodes)

network_representation_regional_topology_representation = read_table_set(
    "Network representation",
    "regional topology representation",
    title_range="B37:B37",
    note_ranges=("B38:D38",),
    table_range="B39:D49",
)
show_table(network_representation_regional_topology_representation)

network_representation_regional_reference_nodes = read_table_set(
    "Network representation",
    "regional reference nodes",
    title_range="B52:B52",
    note_ranges=("B59:D59",),
    table_range="B53:D58",
)
show_table(network_representation_regional_reference_nodes)

network_representation_sub_regional_load_and_generation_representation = read_table_set(
    "Network representation",
    "sub-regional load and generation representation",
    title_range="B62:B62",
    note_ranges=(),
    table_range="B63:D75",
)
show_table(network_representation_sub_regional_load_and_generation_representation)
