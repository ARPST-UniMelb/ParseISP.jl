#src # NOTE: Purpose: Identify the source selection and meaning of the Network representation worksheet.
# # 2024 ISP: Network representation
#
# ## What this is
#
# `Network representation`. Description of how the network is modelled in the capacity expansion models.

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
# Table set ranges: title `Network representation!B2:B2`; notes none; table `Network representation!B3:C17`.

network_representation_sub_regional_flow_path_representation = parse_table_set(
    "Network representation",
    "sub-regional flow-path representation";
    title_range = "B2:B2",
    note_ranges = String[],
    table_range = "B3:C17",
)
show_table(network_representation_sub_regional_flow_path_representation)

# ### Sub-regional representation visual
#
# Text source ranges: title `Network representation!E2:E2`; notes none.

network_representation_sub_regional_representation_visual_title =
    read_source_range("Network representation", "E2:E2");

# ### Sub-regional reference nodes
#
# Table set ranges: title `Network representation!B20:B20`; notes `Network representation!B34:D34`; table `Network representation!B21:D33`.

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
# Table set ranges: title `Network representation!B37:B37`; notes `Network representation!B38:D38`; table `Network representation!B39:D49`.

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
# Table set ranges: title `Network representation!B52:B52`; notes `Network representation!B59:D59`; table `Network representation!B53:D58`.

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
# Table set ranges: title `Network representation!B62:B62`; notes none; table `Network representation!B63:D75`.

network_representation_sub_regional_load_and_generation_representation = parse_table_set(
    "Network representation",
    "sub-regional load and generation representation";
    title_range = "B62:B62",
    note_ranges = String[],
    table_range = "B63:D75",
)
show_table(network_representation_sub_regional_load_and_generation_representation)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
