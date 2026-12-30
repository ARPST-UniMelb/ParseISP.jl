#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits worksheet.
# # 2024 ISP: Build limits
#
# ## What this is
#
# The `Build limits` worksheet gives how much wind and solar AEMO's model can build in each renewable energy zone (REZ), and how much power the network can transfer out of each zone.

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
# "Resource limits can be exceeded if a land use penalty factor is incurred by the model, up to an assumed land use limit" ([2023 ISP Methodology, p. 22](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=22)).
# The penalty is \$0.29 million per MW in the zones on land.
# Where the land use limit is lower than the resource limit, as for wind in N2, AEMO raises it to the resource limit.
# `High` and `Medium` are two classes of wind resource, each with its own limit, so the wind limit of a zone is their sum.
# Offshore, the worksheet gives limits for six zones, but AEMO's published PLEXOS models can build only fixed turbines, and only in V7 and V8, and in Green Energy Exports also in N11.
# For N11 (Illawarra Coast), the worksheet gives the limits that AEMO modelled, 148 MW of fixed and 5,696 MW of floating turbines. With the offshore wind area declared as of 15 June 2024, the limits would be 0 MW and 4,452 MW (`Build limits!B65`).
#
# The transmission limits are "total transmission limits rather than surplus hosting capacity" ([2023 Inputs, Assumptions and Scenarios Report, p. 135](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=135)), so existing farms use part of them.
# Q9 (Banana) has the subregion SQ here, but [Renewable Energy Zones](renewable-energy-zones.md) and AEMO's PLEXOS models give CQ.
#
# The table is in `Build limits!B6:Y50`, its title is in `B2`, and its notes are in `B3:B4` and `B51:B66`.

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
# Each increase adds to the limit of a zone or a group when its project is complete, so Project EnergyConnect raises the limit of S2 from 130 MW to 930 MW.
# For Central-West Orana (N3), the table gives the 3,000 MW that are possible before the Hunter Transmission Project, and [`REZ Augmentations Options`](rez-augmentations-options.md) gives 4,500 MW with it.
#
# The table is in `Build limits!B70:I79`, its title is in `B68`, and its notes are in `B80:B82`.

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
# In each group, the generation, loads, and flows, each multiplied by the factor in front of it, together stay within the limit of the group.
# A zone such as Q5 has its own limit and is also in a group, and then both limits apply.
#
# The table is in `Build limits!B86:I126`, its title is in `B84`, and its notes are in `B127:B129`.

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
# The table is in `Build limits!B133:I146`, its title is in `B131`, and its notes are in `B147:B150`.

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
# The table is in `Build limits!B154:I179`, its title is in `B152`, and its notes are in `B180:B181`.

build_limits_rez_secondary_transmission_limit_summary = parse_table_set(
    "Build limits",
    "REZ Secondary Transmission Limit Summary";
    title_range = "B152:B152",
    note_ranges = ["B180:B181"],
    table_range = "B154:I179",
    header_rows = 2,
)
show_table(build_limits_rez_secondary_transmission_limit_summary)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
