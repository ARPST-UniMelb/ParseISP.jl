#src # NOTE: Purpose: Identify the source selection and meaning of the REZ Augmentations Options worksheet.
# # 2024 ISP: REZ Augmentations Options
#
# ## What this is
#
# `REZ Augmentations Options`.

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
# Table set ranges: title `REZ Augmentations Options!B10:B10`; notes `REZ Augmentations Options!B2:B9`; table `REZ Augmentations Options!B11:M34`.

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
# Table set ranges: title `REZ Augmentations Options!B36:B36`; notes `REZ Augmentations Options!B2:B9`; table `REZ Augmentations Options!B37:M66`.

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
# Table set ranges: title `REZ Augmentations Options!B68:B68`; notes `REZ Augmentations Options!B2:B9`; table `REZ Augmentations Options!B69:M91`.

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
# Table set ranges: title `REZ Augmentations Options!B92:B92`; notes `REZ Augmentations Options!B2:B9`; table `REZ Augmentations Options!B93:M102`.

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
# Table set ranges: title `REZ Augmentations Options!B104:B104`; notes `REZ Augmentations Options!B2:B9`; table `REZ Augmentations Options!B105:M126`.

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
