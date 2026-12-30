#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits - REZs worksheet.
# # 2026 ISP: Build limits - REZs
#
# ## What this is
#
# The `Build limits - REZs` worksheet gives how much wind and solar AEMO's model can build in each renewable energy zone (REZ), and how much power the network can transfer out of each zone.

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

# ### Initial REZ resource limits
#
# "Resource limits can be exceeded if a land use penalty factor is incurred by the model, up to an assumed land use limit" ([2025 ISP Methodology, p. 21](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=21)).
# The penalty is \$0.3 million per MW in the zones on land, and \$1 million per MW in N0 and V0, which are not REZs and have a resource limit of 0.
# Where the land use limit is lower than the resource limit, as for wind in N2, AEMO raises it to the resource limit.
# `High` and `Medium` are two classes of wind resource, each with its own limit, so the wind limit of a zone is their sum.
# Offshore, the worksheet gives limits for five zones, but AEMO's published PLEXOS models can build only in V8 and V9, and in Accelerated Transition also in N10 and N11.
#
# Until the end of FY2029–30, the connections pipeline is also a build limit for new farms, including committed and anticipated ones.
# AEMO's note says that the limit includes existing farms too (`Build limits - REZs!B62`), but its PLEXOS models do not count them, and N4 has a limit of 0 although it contains existing farms.
# Q8a, Q8b, and Q8c share one pipeline limit, and so do N9a and N9b, so adding their rows counts the same projects more than once.
#
# The table is in `Build limits - REZs!B6:Q59`, its title is in `B2:Q2`, and its notes are in `B3:Q4` and `B60:Q62`.


build_limits_rezs_initial_rez_resource_limits = parse_table_set(
    "Build limits - REZs",
    "Initial REZ resource limits";
    title_range = "B2:Q2",
    note_ranges = ["B3:Q4", "B60:Q62"],
    table_range = "B6:Q59",
    header_rows = 2,
)
show_table(build_limits_rezs_initial_rez_resource_limits)

# ### Initial REZ transmission limits
#
# These are "total transmission limits rather than surplus hosting capacity" ([2025 Inputs, Assumptions and Scenarios Report, p. 172](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=172)), so existing farms use part of them.
#
# The table is in `Build limits - REZs!B66:N115`, its title is in `B64:N64`, and its notes are in `B116:N119`.


build_limits_rezs_initial_rez_transmission_limits = parse_table_set(
    "Build limits - REZs",
    "Initial REZ transmission limits";
    title_range = "B64:N64",
    note_ranges = ["B116:N119"],
    table_range = "B66:N115",
    header_rows = 2,
)
show_table(build_limits_rezs_initial_rez_transmission_limits)

# ### REZ transmission modifiers
#
# Each increase adds to the limit of a zone or a group when its project is complete, so Project EnergyConnect raises the limit of S2 from 130 MW to 930 MW.
# For CopperString 2032, the table gives 1,500 MW, but [`REZ augmentations options`](rez-augmentations-options.md) and AEMO's PLEXOS models give 1,400 MW.
#
# The table is in `Build limits - REZs!B123:F132`, and its title is in `B121:F121`.


build_limits_rezs_rez_transmission_modifiers = parse_table_set(
    "Build limits - REZs",
    "REZ transmission modifiers";
    title_range = "B121:F121",
    note_ranges = String[],
    table_range = "B123:F132",
)
show_table(build_limits_rezs_rez_transmission_modifiers)

# ### REZ group constraints
#
# In each group, the generation, loads, and flows, each multiplied by the factor in front of it, together stay within the limit of the group.
# A zone such as Q1 has its own limit and is also in a group, and then both limits apply.
#
# The table is in `Build limits - REZs!B138:K265`, and its title is in `B136:K136`.


build_limits_rezs_rez_group_constraints = parse_table_set(
    "Build limits - REZs",
    "REZ group constraints";
    title_range = "B136:K136",
    note_ranges = String[],
    table_range = "B138:K265",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_group_constraints)

# ### REZ transmission limit constraints
#
# The table is in `Build limits - REZs!B269:K317`, and its title is in `B267:K267`.


build_limits_rezs_rez_transmission_limit_constraints = parse_table_set(
    "Build limits - REZs",
    "REZ transmission limit constraints";
    title_range = "B267:K267",
    note_ranges = String[],
    table_range = "B269:K317",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_transmission_limit_constraints)

# ### REZ secondary transmission limits
#
# The table is in `Build limits - REZs!B321:K335`, and its title is in `B319:K319`.


build_limits_rezs_rez_secondary_transmission_limits = parse_table_set(
    "Build limits - REZs",
    "REZ secondary transmission limits";
    title_range = "B319:K319",
    note_ranges = String[],
    table_range = "B321:K335",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_secondary_transmission_limits)

# ### Non-REZ connections pipeline build limits
#
# These limits apply until the end of FY2029–30, and they include committed, anticipated, and other new projects outside the REZs.
# AEMO's note says that they include existing projects too (`Build limits - REZs!B356`), but its PLEXOS models do not count the existing solar and wind farms.
#
# The table is in `Build limits - REZs!B338:E354`, its title is in `B337:E337`, and its notes are in `B355:E356`.


build_limits_rezs_non_rez_connections_pipeline_build_limits = parse_table_set(
    "Build limits - REZs",
    "Non-REZ connections pipeline build limits";
    title_range = "B337:E337",
    note_ranges = ["B355:E356"],
    table_range = "B338:E354",
    header_rows = 2,
)
show_table(build_limits_rezs_non_rez_connections_pipeline_build_limits)

# ### REZ technology-specific access-right limits
#
# The three limits of N5 add up to 4,265 MW, more than the 3.56 GW of access rights, because AEMO counts hybrid projects under more than one technology (`Build limits - REZs!B366`).
#
# The table is in `Build limits - REZs!B360:G363`, its title is in `B358:G358`, and its notes are in `B364:G368`.


build_limits_rezs_rez_technology_specific_access_right_limits = parse_table_set(
    "Build limits - REZs",
    "REZ technology-specific access-right limits";
    title_range = "B358:G358",
    note_ranges = ["B364:G368"],
    table_range = "B360:G363",
    header_rows = 2,
)
show_table(build_limits_rezs_rez_technology_specific_access_right_limits)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
