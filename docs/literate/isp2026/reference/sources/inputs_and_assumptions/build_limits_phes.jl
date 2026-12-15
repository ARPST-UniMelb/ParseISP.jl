#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits - PHES worksheet.
# # 2026 ISP: Build limits - PHES
#
# ## What this is
#
# `Build limits - PHES`. Modelled limitations for PHES impacting build constraints within the expansion modelling.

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

# ### Pumped-hydro build limits (MW)
#
# Table set ranges: title `Build limits - PHES!B2:H2`; notes `Build limits - PHES!B3:H6`, `Build limits - PHES!B25:H27`; table `Build limits - PHES!B8:H24`.


build_limits_phes_pumped_hydro_build_limits = parse_table_set(
    "Build limits - PHES",
    "Pumped-hydro build limits (MW)";
    title_range = "B2:H2",
    note_ranges = ["B3:H6", "B25:H27"],
    table_range = "B8:H24",
    header_rows = 2,
)
show_table(build_limits_phes_pumped_hydro_build_limits)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
