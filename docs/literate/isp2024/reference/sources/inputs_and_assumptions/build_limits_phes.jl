#src # NOTE: Purpose: Identify the source selection and meaning of the Build limits - PHES worksheet.
# # 2024 ISP: Build limits - PHES
#
# ## What this is
#
# `Build limits - PHES`. Modelled limitations for PHES impacting build constraints within the expansion modelling.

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
# Table set ranges: title `Build limits - PHES!B2:B2`; notes `Build limits - PHES!B3:B6`, `Build limits - PHES!B22:K30`; table `Build limits - PHES!B8:H21`.

build_limits_phes_initial = parse_table_set(
    "Build limits - PHES",
    "Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B6", "B22:K30"],
    table_range = "B8:H21",
    header_rows = 2,
)
show_table(build_limits_phes_initial)

# ### Source notes 1
#
# Text source ranges: title `Build limits - PHES!B25:B25`; notes none.

build_limits_phes_text_01_title = read_source_range("Build limits - PHES", "B25:B25");

# ### Source notes 2
#
# Text source ranges: title `Build limits - PHES!B27:B27`; notes none.

build_limits_phes_text_02_title = read_source_range("Build limits - PHES", "B27:B27");

# ### Source notes 3
#
# Text source ranges: title `Build limits - PHES!B29:B29`; notes `Build limits - PHES!B30:B30`.

build_limits_phes_text_03_title = read_source_range("Build limits - PHES", "B29:B29");
build_limits_phes_text_03_notes =
    [read_source_range("Build limits - PHES", cell_range) for cell_range in ["B30:B30"]];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
