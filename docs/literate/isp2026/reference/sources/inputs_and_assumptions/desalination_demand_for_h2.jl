#src # NOTE: Purpose: Identify the source selection and meaning of the Desalination demand for H2 worksheet.
# # 2026 ISP: Desalination demand for H2
#
# ## What this is
#
# `Desalination demand for H2`. Projections of electricity required for water treatment associated with electrolytic hydrogen production.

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

# ### Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios
#
# Table set ranges: title `Desalination demand for H2!B2:AH2`; notes `Desalination demand for H2!B3:AH5`; table `Desalination demand for H2!B7:AH52`.


desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen = parse_table_set(
    "Desalination demand for H2",
    "Desalination electricity demand for hydrogen (GWh/annum) — Slower Growth, Step Change and Accelerated Transition scenarios";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH5"],
    table_range = "B7:AH52",
)
show_table(desalination_demand_for_h2_desalination_electricity_demand_for_hydrogen)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
