#src # NOTE: Purpose: Identify the source selection and meaning of the Auxiliary worksheet.
# # 2026 ISP: Auxiliary
#
# ## What this is
#
# `Auxiliary`. Auxiliary (self) load for each generator or generator class.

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

# ### Existing, committed, anticipated, and additional generators auxiliary load (% of generation)
#
# Table set ranges: title `Auxiliary!B5:E5`; notes `Auxiliary!B3:B3`, `Auxiliary!B733:E736`; table `Auxiliary!B6:E732`.


auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "Existing, committed, anticipated, and additional generators auxiliary load (% of generation)";
        title_range = "B5:E5",
        note_ranges = ["B3:B3", "B733:E736"],
        table_range = "B6:E732",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
)

# ### New entrant auxiliary load
#
# Table set ranges: title `Auxiliary!G5:H5`; notes `Auxiliary!B3:B3`, `Auxiliary!G28:H29`; table `Auxiliary!G6:H27`.


auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "New entrant auxiliary load";
    title_range = "G5:H5",
    note_ranges = ["B3:B3", "G28:H29"],
    table_range = "G6:H27",
)
show_table(auxiliary_new_entrant_auxiliary_load)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
