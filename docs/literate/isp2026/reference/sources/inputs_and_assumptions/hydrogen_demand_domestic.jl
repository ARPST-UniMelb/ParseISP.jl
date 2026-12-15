#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen demand - Domestic worksheet.
# # 2026 ISP: Hydrogen demand - Domestic
#
# ## What this is
#
# `Hydrogen demand - Domestic`. Projections of domestic hydrogen demand.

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

# ### Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55
#
# Table set ranges: title `Hydrogen demand - Domestic!B2:AH2`; notes `Hydrogen demand - Domestic!B3:AH6`; table `Hydrogen demand - Domestic!B8:AH53`.


hydrogen_demand_domestic_domestic_hydrogen_demand = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH6"],
    table_range = "B8:AH53",
)
show_table(hydrogen_demand_domestic_domestic_hydrogen_demand)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
