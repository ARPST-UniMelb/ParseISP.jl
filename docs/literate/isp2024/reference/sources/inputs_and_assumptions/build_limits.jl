#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits worksheet.
# # 2024 ISP: Build limits
#
# ## What this is
#
# `Build limits`.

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

# ### Initial Build limits (MW)
#
# Table set ranges: title `Build limits!B2:B2`; notes `Build limits!B3:B4`, `Build limits!B51:B66`; table `Build limits!B6:Y50`.

build_limits_initial = parse_table_set(
    "Build limits",
    "Initial Build limits (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B4", "B51:B66"],
    table_range = "B6:Y50",
    header_rows = 2,
)
show_table(build_limits_initial)

# ### REZ transmission modifiers due to committed and anticipated network augmentations
#
# Table set ranges: title `Build limits!B68:B68`; notes `Build limits!B80:B82`; table `Build limits!B70:I79`.

build_limits_rez_transmission_modifiers = parse_table_set(
    "Build limits",
    "REZ transmission modifiers due to committed and anticipated network augmentations";
    title_range = "B68:B68",
    note_ranges = ["B80:B82"],
    table_range = "B70:I79",
    header_rows = 2,
)
show_table(build_limits_rez_transmission_modifiers)

# ### REZ Group Constraints Summary
#
# Table set ranges: title `Build limits!B84:B84`; notes `Build limits!B127:B129`; table `Build limits!B86:I126`.

build_limits_rez_group_constraints_summary = parse_table_set(
    "Build limits",
    "REZ Group Constraints Summary";
    title_range = "B84:B84",
    note_ranges = ["B127:B129"],
    table_range = "B86:I126",
    header_rows = 2,
)
show_table(build_limits_rez_group_constraints_summary)

# ### REZ Transmission Limit Constraint Summary
#
# Table set ranges: title `Build limits!B131:B131`; notes `Build limits!B147:B150`; table `Build limits!B133:I146`.

build_limits_rez_transmission_limit_constraint_summary = parse_table_set(
    "Build limits",
    "REZ Transmission Limit Constraint Summary";
    title_range = "B131:B131",
    note_ranges = ["B147:B150"],
    table_range = "B133:I146",
    header_rows = 2,
)
show_table(build_limits_rez_transmission_limit_constraint_summary)

# ### REZ Secondary Transmission Limit Summary
#
# Table set ranges: title `Build limits!B152:B152`; notes `Build limits!B180:B181`; table `Build limits!B154:I179`.

build_limits_rez_secondary_transmission_limit_summary = parse_table_set(
    "Build limits",
    "REZ Secondary Transmission Limit Summary";
    title_range = "B152:B152",
    note_ranges = ["B180:B181"],
    table_range = "B154:I179",
    header_rows = 2,
)
show_table(build_limits_rez_secondary_transmission_limit_summary)

# ### Secondary transmission notes
#
# Source block: role `note`; range `Build limits!B180:I181`.

build_limits_secondary_notes = read_source_range("Build limits", "B180:I181");

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
