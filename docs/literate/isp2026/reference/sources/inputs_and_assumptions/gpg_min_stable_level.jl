#src # NOTE: Purpose: Identify the source selection and meaning of the GPG Min Stable Level worksheet.
# # 2026 ISP: GPG Min Stable Level
#
# ## What this is
#
# `GPG Min Stable Level`. Minimum operating levels for large GPG units.
# [Generator operating assumptions](../../../../shared/source-material/generator-operation.md) explains the subject and how ParseISP uses it.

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

# ### Existing GPG minimum stable levels
#
# Table set ranges: title `GPG Min Stable Level!B10:E10`; notes none; table `GPG Min Stable Level!B11:E150`.


gpg_min_stable_level_existing_gpg_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "Existing GPG minimum stable levels";
    title_range = "B10:E10",
    note_ranges = String[],
    table_range = "B11:E150",
)
show_table(gpg_min_stable_level_existing_gpg_minimum_stable_levels)

# ### New entrant GPG minimum stable levels
#
# Table set ranges: title `GPG Min Stable Level!G10:H10`; notes `GPG Min Stable Level!G33:H35`; table `GPG Min Stable Level!G11:H32`.


gpg_min_stable_level_new_entrant_gpg_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "New entrant GPG minimum stable levels";
    title_range = "G10:H10",
    note_ranges = ["G33:H35"],
    table_range = "G11:H32",
)
show_table(gpg_min_stable_level_new_entrant_gpg_minimum_stable_levels)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_gpg_minimum_stable_level`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
