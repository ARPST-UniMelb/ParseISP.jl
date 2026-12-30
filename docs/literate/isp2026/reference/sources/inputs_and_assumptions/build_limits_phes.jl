#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits - PHES worksheet.
# # 2026 ISP: Build limits - PHES
#
# ## What this is
#
# The `Build limits - PHES` worksheet gives the maximum capacity of new pumped hydro in each subregion.
# The limits do not include Snowy 2.0 and Borumba, which AEMO models as specific projects (`Build limits - PHES!B26:B27`).
# `BOTN - Cethana - 20h` is one project in Tasmania, with 750 MW and 20 hours of storage (`Storage properties!H24:I24`), so it is separate from the three storage durations.
#
# AEMO first simulates a few selected years, and can then leave out the options that are not built in them ([2025 ISP Methodology, p. 48](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=48)).
# Of the options in this worksheet, AEMO's published PLEXOS models can build only 24-hour pumped hydro in NNSW, CNSW, CQ, WNV, and TAS, the Cethana project, and in Accelerated Transition also 48-hour pumped hydro in TAS.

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
# The table is in `Build limits - PHES!B8:H24`, its title is in `B2:H2`, and its notes are in `B3:H6` and `B25:H27`.


build_limits_phes_pumped_hydro_build_limits = parse_table_set(
    "Build limits - PHES",
    "Pumped-hydro build limits (MW)";
    title_range = "B2:H2",
    note_ranges = ["B3:H6", "B25:H27"],
    table_range = "B8:H24",
    header_rows = 2,
)
show_table(build_limits_phes_pumped_hydro_build_limits; max_rows = 15)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
