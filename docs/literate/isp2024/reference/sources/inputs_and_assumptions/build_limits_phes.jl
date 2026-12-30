#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits - PHES worksheet.
# # 2024 ISP: Build limits - PHES
#
# ## What this is
#
# The `Build limits - PHES` worksheet gives the maximum capacity of new pumped hydro in each subregion.
# The limits do not include Snowy 2.0 and Borumba, which AEMO models as specific projects (`Build limits - PHES!B23` and `B29`).
# AEMO combines the 6-hour and 12-hour options of the Entura report into one 8-hour option (`Build limits - PHES!B6`).
# `BOTN - Cethana` is one project in Tasmania, with 750 MW and 20 hours of storage (`Storage properties!H24:H25`), so it is separate from the three storage durations.
# Some limits are higher than the estimates in the Entura report, because AEMO raised them so that proposed projects fit (`Build limits - PHES!B25` and `B30`).
#
# AEMO first simulates a few selected years, and can then leave out the options that are not built in them ([2023 ISP Methodology, p. 47](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=47)).
# Of the options in this worksheet, AEMO's published PLEXOS models can build no 8-hour pumped hydro, except in NNSW and CQ in Progressive Change.
# For 24-hour pumped hydro, they allow more than this worksheet in two subregions: 1,500 MW instead of 700 MW in VIC, and up to 400 MW instead of 0 in CQ.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)
#
# The table is in `Build limits - PHES!B8:H21`, its title is in `B2`, and its notes are in `B3:B6` and `B22:K30`.

build_limits_phes_initial = parse_table_set(
    "Build limits - PHES",
    "Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B6", "B22:K30"],
    table_range = "B8:H21",
    header_rows = 2,
)
show_table(build_limits_phes_initial; max_rows = 12)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
