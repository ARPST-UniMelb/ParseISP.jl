#src # NOTE: Purpose: Identify the source selection and meaning of the Electrification worksheet.
# # 2026 ISP: Electrification
#
# ## What this is
#
# `Electrification`. Electrification in all sectors excluding road transportation.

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

# ### Consultant forecast mapping
#
# Table set ranges: title `Electrification!B7:E7`; notes `Electrification!B2:B5`, `Electrification!B10:E10`; table `Electrification!B8:E9`.


electrification_consultant_forecast_mapping = parse_table_set(
    "Electrification",
    "Consultant forecast mapping";
    title_range = "B7:E7",
    note_ranges = ["B2:B5", "B10:E10"],
    table_range = "B8:E9",
)
show_table(electrification_consultant_forecast_mapping)

# ### Electrification (TWh) — Slower Growth
#
# Table set ranges: title `Electrification!B12:AF12`; notes `Electrification!B2:B5`; table `Electrification!B13:AF19`.


electrification_electrification_slower_growth = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Slower Growth";
    title_range = "B12:AF12",
    note_ranges = ["B2:B5"],
    table_range = "B13:AF19",
)
show_table(electrification_electrification_slower_growth)

# ### Electrification (TWh) — Step Change
#
# Table set ranges: title `Electrification!B21:AF21`; notes `Electrification!B2:B5`; table `Electrification!B22:AF28`.


electrification_electrification_step_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change";
    title_range = "B21:AF21",
    note_ranges = ["B2:B5"],
    table_range = "B22:AF28",
)
show_table(electrification_electrification_step_change)

# ### Electrification (TWh) — Accelerated Transition, with the WEM row using High-scenario data based on Green Energy Exports
#
# Table set ranges: title `Electrification!B30:AF30`; notes `Electrification!B2:B5`, `Electrification!B10:E10`; table `Electrification!B31:AF37`.


electrification_electrification_accelerated_transition = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Accelerated Transition, with the WEM row using High-scenario data based on Green Energy Exports";
    title_range = "B30:AF30",
    note_ranges = ["B2:B5", "B10:E10"],
    table_range = "B31:AF37",
)
show_table(electrification_electrification_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
