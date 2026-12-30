#src # NOTE: Purpose: Identify the source selection and meaning of the GPG Min Stable Level worksheet.
# # 2026 ISP: GPG Min Stable Level
#
# ## What this is
#
# The `GPG Min Stable Level` worksheet gives the minimum stable level of all thermal units except coal units, for AEMO's time-sequential model.
# The level usually follows a local limit on air pollution, and a gas turbine can run below it for less than an hour (`GPG Min Stable Level!B4`).
# [Generator operating assumptions](../../../../shared/source-material/generator-operation.md) lists the other operating limits of thermal units.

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
# The table is in `GPG Min Stable Level!B11:E150`, and its title is in `B10:E10`.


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
# The table gives fractions, although its heading says `% of nameplate`, so 0.46 for a CCGT means 46%.
#
# The table is in `GPG Min Stable Level!G11:H32`, its title is in `G10:H10`, and its notes are in `G33:H35`.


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
# ParseISP writes the levels of thermal units to `Generator.pmin`, and multiplies the new-entrant fractions by the unit size.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
