#src # NOTE: Purpose: Identify the source selection and meaning of the Network representation worksheet.
# # 2026 ISP: Network representation
#
# ## What this is
#
# The `Network representation` worksheet describes [the network of AEMO's capacity outlook model](../../../analyses/network-map.md#Subregional-boundaries-and-flow-paths).
# It gives the lines that cross each boundary between subregions, the reference node of each subregion, and the load and generation that belong to the subregion.
# The limits in [Network capability](network-capability.md) apply between the reference nodes of two subregions (`Network representation!B42`).

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Sub-regional flow-path representation
#
# The table is in `Network representation!B5:C22`, its title is in `B2:C2`, and its notes are in `B3:C3`.


network_representation_sub_regional_flow_path_representation = parse_table_set(
    "Network representation",
    "Sub-regional flow-path representation";
    title_range = "B2:C2",
    note_ranges = ["B3:C3"],
    table_range = "B5:C22",
)
show_table(network_representation_sub_regional_flow_path_representation)

# ### Sub-regional reference nodes
#
# The table is in `Network representation!B26:D41`, its title is in `B24:D24`, and its notes are in `B42:D42`.


network_representation_sub_regional_reference_nodes = parse_table_set(
    "Network representation",
    "Sub-regional reference nodes";
    title_range = "B24:D24",
    note_ranges = ["B42:D42"],
    table_range = "B26:D41",
)
show_table(network_representation_sub_regional_reference_nodes)

# ### Regional topology representation
#
# The table is in `Network representation!B46:D53`, its title is in `B44:D44`, and its notes are in `B45:D45`.


network_representation_regional_topology_representation = parse_table_set(
    "Network representation",
    "Regional topology representation";
    title_range = "B44:D44",
    note_ranges = ["B45:D45"],
    table_range = "B46:D53",
)
show_table(network_representation_regional_topology_representation)

# ### Regional reference nodes
#
# The table is in `Network representation!B57:D62`, its title is in `B55:D55`, and its notes are in `B63:D63`.


network_representation_regional_reference_nodes = parse_table_set(
    "Network representation",
    "Regional reference nodes";
    title_range = "B55:D55",
    note_ranges = ["B63:D63"],
    table_range = "B57:D62",
)
show_table(network_representation_regional_reference_nodes)

# ### Sub-regional load and generation representation
#
# The table is in `Network representation!B67:D82`, and its title is in `B65:D65`.


network_representation_sub_regional_load_and_generation_representation = parse_table_set(
    "Network representation",
    "Sub-regional load and generation representation";
    title_range = "B65:D65",
    note_ranges = String[],
    table_range = "B67:D82",
)
show_table(network_representation_sub_regional_load_and_generation_representation)


# ## How ParseISP uses it
#
# Each subregion is a row of `Bus`, and `Bus.ref` is `true` for the subregions in the table `Regional reference nodes`.
# `Line.n_tl` and `Line.n_cir` count the lines and circuits that the first table lists for each flow path ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
