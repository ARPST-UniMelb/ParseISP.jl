#src # NOTE: Purpose: Identify the source selection and meaning of the Electrification worksheet.
# # 2024 ISP: Electrification
#
# ## What this is
#
# `Electrification`. Electrification in all sectors excluding road transportation.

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

# ### Electrification (TWh)
#
# Text source ranges: title `Electrification!B2:L2`; notes `Electrification!B3:B6`.

electrification_text_01_title = read_source_range("Electrification", "B2:L2");
electrification_text_01_notes =
    [read_source_range("Electrification", cell_range) for cell_range in ["B3:B6"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Electrification!B8:B8`; notes `Electrification!B2:B6`, `Electrification!K2:L2`; table `Electrification!B9:F10`.

electrification_consultant_forecast_mapping = parse_table_set(
    "Electrification",
    "Consultant forecast mapping";
    title_range = "B8:B8",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B9:F10",
)
show_table(electrification_consultant_forecast_mapping)

# ### Electrification (TWh) — Progressive Change
#
# Table set ranges: title `Electrification!B12:B12`; notes `Electrification!B2:B6`, `Electrification!K2:L2`; table `Electrification!B13:AG18`.

electrification_progressive_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Progressive Change";
    title_range = "B12:B12",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B13:AG18",
)
show_table(electrification_progressive_change)

# ### Electrification (TWh) — Step Change
#
# Table set ranges: title `Electrification!B20:B20`; notes `Electrification!B2:B6`, `Electrification!K2:L2`; table `Electrification!B21:AG26`.

electrification_step_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change";
    title_range = "B20:B20",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B21:AG26",
)
show_table(electrification_step_change)

# ### Electrification (TWh) — Green Energy Exports
#
# Table set ranges: title `Electrification!B28:B28`; notes `Electrification!B2:B6`, `Electrification!K2:L2`; table `Electrification!B29:AG34`.

electrification_green_energy_exports = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Green Energy Exports";
    title_range = "B28:B28",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B29:AG34",
)
show_table(electrification_green_energy_exports)

# ### Electrification (TWh) — Electrification Alternatives (Sensitivity)
#
# Table set ranges: title `Electrification!B36:B36`; notes `Electrification!B2:B6`, `Electrification!K2:L2`; table `Electrification!B37:AG42`.

electrification_alternatives_sensitivity = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Electrification Alternatives (Sensitivity)";
    title_range = "B36:B36",
    note_ranges = ["B2:B6", "K2:L2"],
    table_range = "B37:AG42",
)
show_table(electrification_alternatives_sensitivity)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
