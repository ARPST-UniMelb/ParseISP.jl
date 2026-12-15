#src # NOTE: Purpose: Identify the source selection and meaning of the Build Cost - Hydrogen pipeline worksheet.
# # 2026 ISP: Build Cost - Hydrogen pipeline
#
# ## What this is
#
# `Build Cost - Hydrogen pipeline`. Projections of cost to build hydrogen pipelines in a given REZ.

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

# ### Hydrogen pipeline build costs (workbook unit conflict: \$/kW versus \$/MW)
#
# Table set ranges: title `Build Cost - Hydrogen pipeline!B2:AJ2`; notes `Build Cost - Hydrogen pipeline!B3:AJ4`, `Build Cost - Hydrogen pipeline!B6:AJ6`; table `Build Cost - Hydrogen pipeline!B7:AJ156`.


build_cost_hydrogen_pipeline_hydrogen_pipeline_build_costs = parse_table_set(
    "Build Cost - Hydrogen pipeline",
    "Hydrogen pipeline build costs (workbook unit conflict: \$/kW versus \$/MW)";
    title_range = "B2:AJ2",
    note_ranges = ["B3:AJ4", "B6:AJ6"],
    table_range = "B7:AJ156",
)
show_table(build_cost_hydrogen_pipeline_hydrogen_pipeline_build_costs)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
