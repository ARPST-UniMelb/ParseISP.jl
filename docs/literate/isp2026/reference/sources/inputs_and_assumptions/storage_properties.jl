#src # NOTE: Purpose: Identify the source selection and meaning of the Storage properties worksheet.
# # 2026 ISP: Storage properties
#
# ## What this is
#
# `Storage properties`. Battery storage to power ratio and round-trip efficiency.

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

# ### Battery properties
#
# Table set ranges: title `Storage properties!B2:J2`; notes `Storage properties!B14:J19`; table `Storage properties!B4:J13`.


storage_properties_battery_properties = parse_table_set(
    "Storage properties",
    "Battery properties";
    title_range = "B2:J2",
    note_ranges = ["B14:J19"],
    table_range = "B4:J13",
    header_rows = 2,
)
show_table(storage_properties_battery_properties)

# ### Existing pumped-hydro properties
#
# Table set ranges: title `Storage properties!B21:E21`; notes `Storage properties!B31:E35`; table `Storage properties!B23:E30`.


storage_properties_existing_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "Existing pumped-hydro properties";
    title_range = "B21:E21",
    note_ranges = ["B31:E35"],
    table_range = "B23:E30",
)
show_table(storage_properties_existing_pumped_hydro_properties)

# ### New entrant pumped-hydro properties
#
# Table set ranges: title `Storage properties!G21:J21`; notes `Storage properties!G22:J22`; table `Storage properties!G23:J27`.


storage_properties_new_entrant_pumped_hydro_properties = parse_table_set(
    "Storage properties",
    "New entrant pumped-hydro properties";
    title_range = "G21:J21",
    note_ranges = ["G22:J22"],
    table_range = "G23:J27",
)
show_table(storage_properties_new_entrant_pumped_hydro_properties)

# ### On-site diesel storage
#
# Table set ranges: title `Storage properties!B38:C38`; notes `Storage properties!B39:C39`, `Storage properties!B43:C45`; table `Storage properties!B41:C42`.


storage_properties_on_site_diesel_storage = parse_table_set(
    "Storage properties",
    "On-site diesel storage";
    title_range = "B38:C38",
    note_ranges = ["B39:C39", "B43:C45"],
    table_range = "B41:C42",
)
show_table(storage_properties_on_site_diesel_storage)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_battery_storage_properties`, `read_isp2026_existing_pumped_hydro_storage_properties`, `read_isp2026_new_entrant_pumped_hydro_storage_properties`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
