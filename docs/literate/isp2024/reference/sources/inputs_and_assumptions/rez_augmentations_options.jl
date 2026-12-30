#src # NOTE: Purpose: Identify the source selection and meaning of the REZ Augmentations Options worksheet.
# # 2024 ISP: REZ Augmentations Options
#
# ## What this is
#
# The `REZ Augmentations Options` worksheet gives the network upgrades that AEMO considers for each renewable energy zone, with the capacity that each one adds, its expected cost, and its lead time.
# The added capacity is the increase at times of high summer demand (`REZ Augmentations Options!B4`).
# The expected cost is in real 2023 dollars, for the first year in [`REZ Costs forecast`](rez-costs-forecast.md), which also gives the cost in later years.
#
# The `$M/MW` column divides the expected cost by the network capacity that the option adds, and not by the wind and solar capacity that the zone can hold, which [`Build limits`](build-limits.md) gives.
# It leaves out the system strength cost in the last column, which AEMO's model adds where that column gives a number, such as \$0.137 million per MW for N1.
# In seven rows, AEMO combines the option with another one:
#
# - **Option 1 of Q2 and of Q5:** AEMO divides the cost by the capacity of Options 1 and 2 together, because Option 2 energises the second circuit of the line at no extra cost.
#   Option 1 of Q2 costs \$651 million for 500 MW, or \$1.30 million per MW, and the column gives \$0.43 million per MW.
# - **Options 1A, 2A, 2B, 3A, and 3B of SWV1:** the `$M/MW` column adds the \$64 million of SWV1 Option 1, which they require, to the expected cost.
#   The expected cost column does not include it.
#
# For Option 1 of T3, the `$M/MW` column uses the cost without Marinus Link, \$434 million.
# With Marinus Link, the option costs \$201 million, or \$0.29 million per MW.
# Two projects are listed under two IDs, so adding both rows counts one project twice: Option 1 of N11 and of N12, and Option 1 of S8 and Option 2 of NSA1.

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

# ### QLD
#
# The table is in `REZ Augmentations Options!B11:M34`, its title is in `B10`, and its notes are in `B2:B9`.

rez_augmentations_options_qld = parse_table_set(
    "REZ Augmentations Options",
    "QLD";
    title_range = "B10:B10",
    note_ranges = ["B2:B9"],
    table_range = "B11:M34",
)
show_table(rez_augmentations_options_qld)

# ### NSW
#
# The table is in `REZ Augmentations Options!B37:M66`, its title is in `B36`, and its notes are in `B2:B9`.

rez_augmentations_options_nsw = parse_table_set(
    "REZ Augmentations Options",
    "NSW";
    title_range = "B36:B36",
    note_ranges = ["B2:B9"],
    table_range = "B37:M66",
)
show_table(rez_augmentations_options_nsw)

# ### SA
#
# The table is in `REZ Augmentations Options!B69:M91`, its title is in `B68`, and its notes are in `B2:B9`.

rez_augmentations_options_sa = parse_table_set(
    "REZ Augmentations Options",
    "SA";
    title_range = "B68:B68",
    note_ranges = ["B2:B9"],
    table_range = "B69:M91",
)
show_table(rez_augmentations_options_sa)

# ### TAS
#
# The table is in `REZ Augmentations Options!B93:M102`, its title is in `B92`, and its notes are in `B2:B9`.

rez_augmentations_options_tas = parse_table_set(
    "REZ Augmentations Options",
    "TAS";
    title_range = "B92:B92",
    note_ranges = ["B2:B9"],
    table_range = "B93:M102",
)
show_table(rez_augmentations_options_tas)

# ### VIC
#
# The table is in `REZ Augmentations Options!B105:M126`, its title is in `B104`, and its notes are in `B2:B9`.

rez_augmentations_options_vic = parse_table_set(
    "REZ Augmentations Options",
    "VIC";
    title_range = "B104:B104",
    note_ranges = ["B2:B9"],
    table_range = "B105:M126",
)
show_table(rez_augmentations_options_vic)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
