#src # NOTE: Purpose: Identify the source selection and meaning of the Water for Hydrogen worksheet.
# # 2026 ISP: Water for Hydrogen
#
# ## What this is
#
# `Water for Hydrogen`. Projections of treated water required for electrolytic hydrogen production.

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

# ### Water required for hydrogen production (ML of water/annum)
#
# Table set ranges: title `Water for Hydrogen!B2:AH2`; notes `Water for Hydrogen!B3:AH5`; table `Water for Hydrogen!B7:AH52`.


water_for_hydrogen_water_required_for_hydrogen_production = parse_table_set(
    "Water for Hydrogen",
    "Water required for hydrogen production (ML of water/annum)";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH5"],
    table_range = "B7:AH52",
)
show_table(water_for_hydrogen_water_required_for_hydrogen_production)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
