#src # NOTE: Purpose: Identify the source selection and meaning of the End use fuel consumption data worksheet.
# # 2026 ISP: End use fuel consumption data
#
# ## What this is
#
# `End use fuel consumption data`. Data for end-use fuel consumption by scenario across the NEM chart, identified by multi-sectoral modelling conducted by CSIRO (Figure 1 in IASR).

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

# ### End-use fuel consumption by scenario (petajoules [PJ]/year) — Slower Growth
#
# Table set ranges: title `End use fuel consumption data!B4:AF4`; notes `End use fuel consumption data!B2:B2`, `End use fuel consumption data!B39:B39`; table `End use fuel consumption data!B6:AF15`.


end_use_fuel_consumption_data_end_use_fuel_consumption_slower_growth = parse_table_set(
    "End use fuel consumption data",
    "End-use fuel consumption by scenario (petajoules [PJ]/year) — Slower Growth";
    title_range = "B4:AF4",
    note_ranges = ["B2:B2", "B39:B39"],
    table_range = "B6:AF15",
)
show_table(end_use_fuel_consumption_data_end_use_fuel_consumption_slower_growth)

# ### End-use fuel consumption by scenario (petajoules [PJ]/year) — Step Change
#
# Table set ranges: title `End use fuel consumption data!B4:AF4`; notes `End use fuel consumption data!B2:B2`, `End use fuel consumption data!B39:B39`; table `End use fuel consumption data!B17:AF26`.


end_use_fuel_consumption_data_end_use_fuel_consumption_step_change = parse_table_set(
    "End use fuel consumption data",
    "End-use fuel consumption by scenario (petajoules [PJ]/year) — Step Change";
    title_range = "B4:AF4",
    note_ranges = ["B2:B2", "B39:B39"],
    table_range = "B17:AF26",
)
show_table(end_use_fuel_consumption_data_end_use_fuel_consumption_step_change)

# ### End-use fuel consumption by scenario (petajoules [PJ]/year) — Accelerated Transition
#
# Table set ranges: title `End use fuel consumption data!B4:AF4`; notes `End use fuel consumption data!B2:B2`, `End use fuel consumption data!B39:B39`; table `End use fuel consumption data!B28:AF37`.


end_use_fuel_consumption_data_end_use_fuel_consumption_accelerated_transition =
    parse_table_set(
        "End use fuel consumption data",
        "End-use fuel consumption by scenario (petajoules [PJ]/year) — Accelerated Transition";
        title_range = "B4:AF4",
        note_ranges = ["B2:B2", "B39:B39"],
        table_range = "B28:AF37",
    )
show_table(end_use_fuel_consumption_data_end_use_fuel_consumption_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
