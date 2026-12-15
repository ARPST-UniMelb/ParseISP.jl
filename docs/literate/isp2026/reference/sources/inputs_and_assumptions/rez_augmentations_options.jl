#src # NOTE: Purpose: Identify the source selection and meaning of the REZ augmentations options worksheet.
# # 2026 ISP: REZ augmentations options
#
# ## What this is
#
# `REZ augmentations options`. Capability, cost and timing for REZ augmentation options.
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.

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
# Table set ranges: title `REZ augmentations options!B10:O10`; notes `REZ augmentations options!B4:B9`; table `REZ augmentations options!B11:O37`.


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
# Table set ranges: title `REZ augmentations options!B39:O39`; notes `REZ augmentations options!B4:B9`; table `REZ augmentations options!B40:O77`.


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
# Table set ranges: title `REZ augmentations options!B79:O79`; notes `REZ augmentations options!B4:B9`; table `REZ augmentations options!B80:O96`.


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
# Table set ranges: title `REZ augmentations options!B98:O98`; notes `REZ augmentations options!B4:B9`; table `REZ augmentations options!B99:O110`.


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
# Table set ranges: title `REZ augmentations options!B112:O112`; notes `REZ augmentations options!B4:B9`; table `REZ augmentations options!B113:O137`.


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
