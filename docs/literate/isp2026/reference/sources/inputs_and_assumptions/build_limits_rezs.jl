#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits - REZs worksheet.
# # 2026 ISP: Build limits - REZs
#
# ## What this is
#
# `Build limits - REZs`. Modelled limitations for REZs impacting build constraints within the expansion modelling.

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
# Table set ranges: title `Build limits - REZs!B2:Q2`; notes `Build limits - REZs!B3:Q4`, `Build limits - REZs!B60:Q62`; table `Build limits - REZs!B6:Q59`.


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
# Table set ranges: title `Build limits - REZs!B64:N64`; notes `Build limits - REZs!B116:N119`; table `Build limits - REZs!B66:N115`.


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
# Table set ranges: title `Build limits - REZs!B121:F121`; notes none; table `Build limits - REZs!B123:F132`.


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
# Table set ranges: title `Build limits - REZs!B136:K136`; notes none; table `Build limits - REZs!B138:K265`.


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
# Table set ranges: title `Build limits - REZs!B267:K267`; notes none; table `Build limits - REZs!B269:K317`.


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
# Table set ranges: title `Build limits - REZs!B319:K319`; notes none; table `Build limits - REZs!B321:K335`.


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
# Table set ranges: title `Build limits - REZs!B337:E337`; notes `Build limits - REZs!B355:E356`; table `Build limits - REZs!B338:E354`.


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
# Table set ranges: title `Build limits - REZs!B358:G358`; notes `Build limits - REZs!B364:G368`; table `Build limits - REZs!B360:G363`.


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
