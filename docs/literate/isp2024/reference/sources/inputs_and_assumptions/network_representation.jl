#src # NOTE: Purpose: Identify the source selection and meaning of the Network representation worksheet.
# # 2024 ISP: Network representation
#
# ## What this is
#
# The `Network representation` worksheet describes the network of AEMO's capacity outlook model.
# It gives the lines that cross each boundary between subregions, the reference node of each subregion, and the load and generation that belong to the subregion.
# The limits in [Network Capability](network-capability.md) apply between the reference nodes of two subregions (`Network representation!B34`).

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Sub-regional flow-path representation
#
# The table is in `Network representation!B3:C17`, and its title is in `B2`.

network_representation_sub_regional_flow_path_representation = parse_table_set(
    "Network representation",
    "sub-regional flow-path representation";
    title_range = "B2:B2",
    note_ranges = String[],
    table_range = "B3:C17",
)
show_table(network_representation_sub_regional_flow_path_representation)

# ### Sub-regional reference nodes
#
# The table is in `Network representation!B21:D33`, its title is in `B20`, and its notes are in `B34:D34`.
#
# The table abbreviates CSA as `SA` and SESA as `CESA`.

network_representation_sub_regional_reference_nodes = parse_table_set(
    "Network representation",
    "sub-regional reference nodes";
    title_range = "B20:B20",
    note_ranges = ["B34:D34"],
    table_range = "B21:D33",
)
show_table(network_representation_sub_regional_reference_nodes)

# ### Regional topology representation
#
# The table is in `Network representation!B39:D49`, its title is in `B37`, and its notes are in `B38:D38`.

network_representation_regional_topology_representation = parse_table_set(
    "Network representation",
    "regional topology representation";
    title_range = "B37:B37",
    note_ranges = ["B38:D38"],
    table_range = "B39:D49",
)
show_table(network_representation_regional_topology_representation)

# ### Regional reference nodes
#
# The table is in `Network representation!B53:D58`, its title is in `B52`, and its notes are in `B59:D59`.

network_representation_regional_reference_nodes = parse_table_set(
    "Network representation",
    "regional reference nodes";
    title_range = "B52:B52",
    note_ranges = ["B59:D59"],
    table_range = "B53:D58",
)
show_table(network_representation_regional_reference_nodes)

# ### Sub-regional load and generation representation
#
# The table is in `Network representation!B63:D75`, and its title is in `B62`.

network_representation_sub_regional_load_and_generation_representation = parse_table_set(
    "Network representation",
    "sub-regional load and generation representation";
    title_range = "B62:B62",
    note_ranges = String[],
    table_range = "B63:D75",
)
show_table(network_representation_sub_regional_load_and_generation_representation)

# ## How ParseISP uses it
#
# Each subregion is a row of `Bus`, and `Bus.ref` is `true` for the subregions in the table `Regional reference nodes`.
# `Line.n_tl` and `Line.n_cir` count the lines and circuits that the first table lists for each flow path ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
