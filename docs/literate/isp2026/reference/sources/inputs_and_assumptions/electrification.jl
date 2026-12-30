#src # NOTE: Purpose: Identify the source selection and meaning of the Electrification worksheet.
# # 2026 ISP: Electrification
#
# ## What this is
#
# The `Electrification` worksheet gives the electricity that replaces other fuels, such as gas for heating, cooking, and industrial processes.
# The values exclude road transport (`Electrification!B4`), and the [`Battery & Plug-in EVs`](battery-plug-in-evs.md) worksheet gives the energy of EVs.
# The demand traces already contain electrification, as `ELECTRIFICATION_BUS` and `ELECTRIFICATION_RES`, so adding the values to a demand schedule counts it twice ([Demand components](../../demand-components.md#Demand-components)).
# The `WEM` rows are for Western Australia, which is not in the NEM, and in Accelerated Transition they are based on another scenario, Green Energy Exports (`Electrification!B10`).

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
# The table is in `Electrification!B8:E9`, its title is in `B7:E7`, and its notes are in `B2:B5` and `B10:E10`.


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
# The table is in `Electrification!B13:AF19`, its title is in `B12:AF12`, and its notes are in `B2:B5`.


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
# The table is in `Electrification!B22:AF28`, its title is in `B21:AF21`, and its notes are in `B2:B5`.


electrification_electrification_step_change = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Step Change";
    title_range = "B21:AF21",
    note_ranges = ["B2:B5"],
    table_range = "B22:AF28",
)
show_table(electrification_electrification_step_change)

# ### Electrification (TWh) — Accelerated Transition
#
# The table is in `Electrification!B31:AF37`, its title is in `B30:AF30`, and its notes are in `B2:B5` and `B10:E10`.


electrification_electrification_accelerated_transition = parse_table_set(
    "Electrification",
    "Electrification (TWh) — Accelerated Transition";
    title_range = "B30:AF30",
    note_ranges = ["B2:B5", "B10:E10"],
    table_range = "B31:AF37",
)
show_table(electrification_electrification_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
