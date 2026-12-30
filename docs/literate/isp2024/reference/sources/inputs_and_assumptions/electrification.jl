#src # NOTE: Purpose: Identify the source selection and meaning of the Electrification worksheet.
# # 2024 ISP: Electrification
#
# ## What this is
#
# The `Electrification` worksheet gives the electricity that replaces other fuels, such as gas for heating, cooking, and industrial processes.
# The values include transport (`Electrification!B4`), so adding the EV energy of the [`Battery & Plug-in EVs`](battery-plug-in-evs.md) worksheet counts road transport twice.
# The demand traces already contain electrification ([2023 ISP Methodology, p. 15](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=15)), so adding the values to the demand schedule counts it twice.
# The `Electrification Alternatives` sensitivity is Step Change with slower and less widespread electrification of industry (`Electrification!B6`).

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

# ### Consultant forecast mapping
#
# The table is in `Electrification!B9:F10`, its title is in `B8`, and its notes are in `B2:B6` and `K2:L2`.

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
# The table is in `Electrification!B13:AG18`, its title is in `B12`, and its notes are in `B2:B6` and `K2:L2`.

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
# The table is in `Electrification!B21:AG26`, its title is in `B20`, and its notes are in `B2:B6` and `K2:L2`.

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
# The table is in `Electrification!B29:AG34`, its title is in `B28`, and its notes are in `B2:B6` and `K2:L2`.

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
# The table is in `Electrification!B37:AG42`, its title is in `B36`, and its notes are in `B2:B6` and `K2:L2`.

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
