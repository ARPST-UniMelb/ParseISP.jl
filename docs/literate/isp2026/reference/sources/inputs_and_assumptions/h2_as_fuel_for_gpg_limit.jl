#src # NOTE: Purpose: Identify the source selection and meaning of the H2 as fuel for GPG Limit worksheet.
# # 2026 ISP: H2 as fuel for GPG Limit
#
# ## What this is
#
# `H2 as fuel for GPG Limit`. Maximum fuel limit applied to hydrogen for GPG.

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

# ### Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year
#
# Table set ranges: title `H2 as fuel for GPG Limit!B2:AG2`; notes `H2 as fuel for GPG Limit!B3:AG4`; table `H2 as fuel for GPG Limit!B6:AG21`.


h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit = parse_table_set(
    "H2 as fuel for GPG Limit",
    "Maximum hydrogen consumption as a fuel for GPG (Mt of H2/annum) by region, scenario and financial year";
    title_range = "B2:AG2",
    note_ranges = ["B3:AG4"],
    table_range = "B6:AG21",
)
show_table(h2_as_fuel_for_gpg_limit_hydrogen_as_gpg_fuel_limit)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
