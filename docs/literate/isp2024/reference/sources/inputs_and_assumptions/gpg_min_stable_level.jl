#src # NOTE: Purpose: Identify the source selection and meaning of the GPG Min Stable Level worksheet.
# # 2024 ISP: GPG Min Stable Level
#
# ## What this is
#
# `GPG Min Stable Level`. Minimum Stable Level (Time-Sequential Model) — Existing generators (minimum stable level, MW; existing CCGT and gas-fired steam turbine units).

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

# ### Overview
#
# Text source ranges: title `GPG Min Stable Level!B2:B2`; notes `GPG Min Stable Level!B3:C6`.

gpg_min_stable_level_overview_title = read_source_range("GPG Min Stable Level", "B2:B2");
gpg_min_stable_level_overview_notes =
    [read_source_range("GPG Min Stable Level", cell_range) for cell_range in ["B3:C6"]];

# ### Existing minimum stable levels
#
# Table set ranges: title `GPG Min Stable Level!B8:E8`; notes none; table `GPG Min Stable Level!B9:E34`.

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
# Table set ranges: title `GPG Min Stable Level!G8:H8`; notes `GPG Min Stable Level!B5:B5`, `GPG Min Stable Level!G13:H13`; table `GPG Min Stable Level!G9:H12`.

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
# `static`. Read by `gpg_minimum_stable_generation`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
