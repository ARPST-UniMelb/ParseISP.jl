#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen consumption locations worksheet.
# # 2026 ISP: Hydrogen consumption locations
#
# ## What this is
#
# The `Hydrogen consumption locations` worksheet gives the places where AEMO assumes that hydrogen is used, and the candidate hydrogen hubs and export ports.
# These places are not necessarily where the electrolysers are, because AEMO's modelling chooses the electrolyser locations (`Hydrogen consumption locations!B2`).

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

# ### Regional hydrogen consumption allocation rule
#
# AEMO assigns hydrogen demand for green commodities and exports to a candidate hub, or to a candidate port if the region has no hub.
#
# The table is in `Hydrogen consumption locations!B7:D9`, its title is in `B6:D6`, and its notes are in `B2:B3` and `B10:D12`.


hydrogen_consumption_locations_regional_allocation_rule = parse_table_set(
    "Hydrogen consumption locations",
    "Regional hydrogen consumption allocation rule";
    title_range = "B6:D6",
    note_ranges = ["B2:B3", "B10:D12"],
    table_range = "B7:D9",
)
show_table(hydrogen_consumption_locations_regional_allocation_rule)

# ### Subregional hydrogen consumption allocation rule
#
# Within each subregion, AEMO assigns domestic hydrogen demand to a candidate hub first, then a candidate port, then the subregional reference node if neither is available.
#
# The table is in `Hydrogen consumption locations!B15:D18`, its title is in `B14:D14`, and its notes are in `B2:B3` and `B19:D21`.


hydrogen_consumption_locations_subregional_allocation_rule = parse_table_set(
    "Hydrogen consumption locations",
    "Subregional hydrogen consumption allocation rule";
    title_range = "B14:D14",
    note_ranges = ["B2:B3", "B19:D21"],
    table_range = "B15:D18",
)
show_table(hydrogen_consumption_locations_subregional_allocation_rule)

# ### Hydrogen consumption allocation
#
# The table applies the two rules above to each ISP subregion.
# `SRRN` is the subregional reference node.
#
# The table is in `Hydrogen consumption locations!B24:F40`, its title is in `B23:F23`, and its notes are in `B2:B3` and `B19:D21`.


hydrogen_consumption_locations_hydrogen_consumption_allocation = parse_table_set(
    "Hydrogen consumption locations",
    "Hydrogen consumption allocation";
    title_range = "B23:F23",
    note_ranges = ["B2:B3", "B19:D21"],
    table_range = "B24:F40",
    header_rows = 2,
)
show_table(hydrogen_consumption_locations_hydrogen_consumption_allocation)

# ### Hydrogen and commodity export ports
#
# The table is in `Hydrogen consumption locations!B50:D57`, its title is in `B46:D46`, and its notes are in `B2:B3` and `B47:D49`.


hydrogen_consumption_locations_hydrogen_and_commodity_export_ports = parse_table_set(
    "Hydrogen consumption locations",
    "Hydrogen and commodity export ports";
    title_range = "B46:D46",
    note_ranges = ["B2:B3", "B47:D49"],
    table_range = "B50:D57",
)
show_table(hydrogen_consumption_locations_hydrogen_and_commodity_export_ports)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
