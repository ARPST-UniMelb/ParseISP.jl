#src # NOTE: Purpose: Identify the source selection and meaning of the REZ augmentations options worksheet.
# # 2026 ISP: REZ augmentations options
#
# ## What this is
#
# The `REZ augmentations options` worksheet gives the network upgrades that AEMO considers for each renewable energy zone, with the capacity that each one adds, its expected cost, and its lead time.
# The added capacity is the increase at times of high summer demand (`REZ augmentations options!B4`).
# The expected cost is that of Step Change in FY2025–26, in real 2025 dollars.
# [`REZ cost forecasts`](rez-cost-forecasts.md) gives the cost in the other scenarios and years.
# Eight options have a different cost there, and that page lists them.
#
# The `$M/MW` column divides the expected cost by the network capacity that the option adds, and not by the wind and solar capacity that the zone can hold, which [`Build limits - REZs`](build-limits-rezs.md) gives.
# Some rows are easy to misread:
#
# - **A `$M/MW` of 0:** Option 2 of Q5 uses the line that Option 1 pays for, and Option 5 of SWQLD1 costs \$947 million but does not raise the limit.
# - **Projects under two IDs:** Option 1 of N11 and N12, Option 2 of N5 and SWNSW2, Option 2a of N9b and HCC1, and Option 1 of WV1 and WV2 are four projects, so adding all eight rows counts each project twice.
# - **DN2 and DN3:** this worksheet uses DN2 for Marulan and DN3 for Yass, but [`Renewable energy zones`](renewable-energy-zones.md) uses DN2 for Yass and DN3 for Marulan.
#   Joining the two worksheets by ID gives each of these zones the project of the other.
#
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) describes the flow paths between subregions, whose upgrades are in [`Flow path augmentation options`](flow-path-augmentation-options.md).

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

# ### Queensland REZ augmentation options
#
# The table is in `REZ augmentations options!B11:O37`, its title is in `B10:O10`, and its notes are in `B4:B9`.


rez_augmentations_options_queensland_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "Queensland REZ augmentation options";
    title_range = "B10:O10",
    note_ranges = ["B4:B9"],
    table_range = "B11:O37",
)
show_table(rez_augmentations_options_queensland_rez_augmentation_options)

# ### New South Wales REZ augmentation options
#
# The table is in `REZ augmentations options!B40:O77`, its title is in `B39:O39`, and its notes are in `B4:B9`.


rez_augmentations_options_new_south_wales_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "New South Wales REZ augmentation options";
    title_range = "B39:O39",
    note_ranges = ["B4:B9"],
    table_range = "B40:O77",
)
show_table(rez_augmentations_options_new_south_wales_rez_augmentation_options)

# ### South Australia REZ augmentation options
#
# The table is in `REZ augmentations options!B80:O96`, its title is in `B79:O79`, and its notes are in `B4:B9`.


rez_augmentations_options_south_australia_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "South Australia REZ augmentation options";
    title_range = "B79:O79",
    note_ranges = ["B4:B9"],
    table_range = "B80:O96",
)
show_table(rez_augmentations_options_south_australia_rez_augmentation_options)

# ### Tasmania REZ augmentation options
#
# The table is in `REZ augmentations options!B99:O110`, its title is in `B98:O98`, and its notes are in `B4:B9`.


rez_augmentations_options_tasmania_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "Tasmania REZ augmentation options";
    title_range = "B98:O98",
    note_ranges = ["B4:B9"],
    table_range = "B99:O110",
)
show_table(rez_augmentations_options_tasmania_rez_augmentation_options)

# ### Victoria REZ augmentation options
#
# The table is in `REZ augmentations options!B113:O137`, its title is in `B112:O112`, and its notes are in `B4:B9`.


rez_augmentations_options_victoria_rez_augmentation_options = parse_table_set(
    "REZ augmentations options",
    "Victoria REZ augmentation options";
    title_range = "B112:O112",
    note_ranges = ["B4:B9"],
    table_range = "B113:O137",
)
show_table(rez_augmentations_options_victoria_rez_augmentation_options)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
