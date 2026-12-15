#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen consumption locations worksheet.
# # 2026 ISP: Hydrogen consumption locations
#
# ## What this is
#
# `Hydrogen consumption locations`. Location of hydrogen consumption and candidate hydrogen hubs and ports.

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
# Defines the priority rule used to locate regional hydrogen consumption for green commodities and export.
#
# Table set ranges: title `Hydrogen consumption locations!B6:D6`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B10:D12`; table `Hydrogen consumption locations!B7:D9`.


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
# Defines the priority rule used to locate domestic hydrogen consumption within subregions.
#
# Table set ranges: title `Hydrogen consumption locations!B14:D14`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B19:D21`; table `Hydrogen consumption locations!B15:D18`.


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
# Applies the allocation rules to green-commodity, export, and domestic hydrogen consumption by ISP subregion.
#
# Table set ranges: title `Hydrogen consumption locations!B23:F23`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B19:D21`; table `Hydrogen consumption locations!B24:F40`.


hydrogen_consumption_locations_hydrogen_consumption_allocation = parse_table_set(
    "Hydrogen consumption locations",
    "Hydrogen consumption allocation";
    title_range = "B23:F23",
    note_ranges = ["B2:B3", "B19:D21"],
    table_range = "B24:F40",
    header_rows = 2,
)
show_table(hydrogen_consumption_locations_hydrogen_consumption_allocation)

# ### Hydrogen hubs
#
# Text source ranges: title `Hydrogen consumption locations!B42:B42`; notes `Hydrogen consumption locations!B43:B44`.


hydrogen_consumption_locations_hydrogen_hubs_title =
    read_source_range("Hydrogen consumption locations", "B42:B42")
hydrogen_consumption_locations_hydrogen_hubs_notes = [
    read_source_range("Hydrogen consumption locations", cell_range) for
    cell_range in ["B43:B44"]
]

# ### Hydrogen and commodity export ports
#
# Table set ranges: title `Hydrogen consumption locations!B46:D46`; notes `Hydrogen consumption locations!B2:B3`, `Hydrogen consumption locations!B47:D49`; table `Hydrogen consumption locations!B50:D57`.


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
