#src # NOTE: Purpose: Identify the source selection and meaning of the GPG Min Stable Level worksheet.
# # 2024 ISP: GPG Min Stable Level
#
# ## What this is
#
# The `GPG Min Stable Level` worksheet gives the minimum stable level of combined-cycle units, gas-fired steam turbines, and one open-cycle gas turbine (`QPS5`), for AEMO's time-sequential model.
# [`Generation limits`](generation-limits.md) gives the levels of coal units (`GPG Min Stable Level!B5`).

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

# ### Existing minimum stable levels
#
# The table is in `GPG Min Stable Level!B9:E34`, and its title is in `B8:E8`.

gpg_min_stable_level_existing_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "existing minimum stable levels";
    title_range = "B8:E8",
    note_ranges = String[],
    table_range = "B9:E34",
)
show_table(gpg_min_stable_level_existing_minimum_stable_levels)

# ### New entrant minimum stable levels (% of nameplate)
#
# The table gives fractions, although its heading says `% of nameplate`, so 0.46 for a CCGT means 46%.
#
# The table is in `GPG Min Stable Level!G9:H12`, its title is in `G8:H8`, and its notes are in `B5` and `G13:H13`.

gpg_min_stable_level_new_entrant_minimum_stable_levels = parse_table_set(
    "GPG Min Stable Level",
    "new entrant minimum stable levels (% of nameplate)";
    title_range = "G8:H8",
    note_ranges = ["B5:B5", "G13:H13"],
    table_range = "G9:H12",
)
show_table(gpg_min_stable_level_new_entrant_minimum_stable_levels)

# ## How ParseISP uses it
#
# ParseISP writes the levels to `Generator.pmin`, and multiplies the new-entrant fractions by the unit size.
# Some existing and planned units are in neither this worksheet nor `Generation limits`, and ParseISP assumes their level.
# Units with `fuel` `Natural Gas` and `tech` `OCGT` have 33% of `capacity`, units with `fuel` `Diesel` or `Water` have 20%, and the others have 0.
# New open-cycle gas turbines also have 0.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
