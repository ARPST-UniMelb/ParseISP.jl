#src # NOTE: Purpose: Identify the source selection and meaning of the Network representation worksheet.
# # 2026 ISP: Network representation
#
# ## What this is
#
# `Network representation`. Description of [how the network is modelled](../../../analyses/network-map.md#Subregional-boundaries-and-flow-paths) in the capacity expansion models.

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
# Table set ranges: title `Network representation!B2:C2`; notes `Network representation!B3:C3`; table `Network representation!B5:C22`.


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
# Table set ranges: title `Network representation!B24:D24`; notes `Network representation!B42:D42`; table `Network representation!B26:D41`.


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
# Table set ranges: title `Network representation!B44:D44`; notes `Network representation!B45:D45`; table `Network representation!B46:D53`.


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
# Table set ranges: title `Network representation!B55:D55`; notes `Network representation!B63:D63`; table `Network representation!B57:D62`.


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
# Table set ranges: title `Network representation!B65:D65`; notes none; table `Network representation!B67:D82`.


network_representation_sub_regional_load_and_generation_representation = parse_table_set(
    "Network representation",
    "Sub-regional load and generation representation";
    title_range = "B65:D65",
    note_ranges = String[],
    table_range = "B67:D82",
)
show_table(network_representation_sub_regional_load_and_generation_representation)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
