#src # NOTE: Purpose: Identify the source selection and meaning of the Lead time and project life worksheet.
# # 2024 ISP: Lead time and project life
#
# ## What this is
#
# `Lead time and project life`. Modelled limitations impacting build timings within the expansion modelling.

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

# ### Development, construction and total lead times, and economic and technical lives by technology (years)
#
# Table set ranges: title `Lead time and project life!B2:B2`; notes `Lead time and project life!B3:B5`, `Lead time and project life!B27:B34`; table `Lead time and project life!B7:H26`.

lead_time_and_project_life = parse_table_set(
    "Lead time and project life",
    "development, construction and total lead times, and economic and technical lives by technology (years)";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B27:B34"],
    table_range = "B7:H26",
)
show_table(lead_time_and_project_life)

# ### Source notes 1
#
# Text source ranges: title `Lead time and project life!B31:B31`; notes `Lead time and project life!B32:B34`.

lead_time_and_project_life_text_01_title =
    read_source_range("Lead time and project life", "B31:B31");
lead_time_and_project_life_text_01_notes = [
    read_source_range("Lead time and project life", cell_range) for
    cell_range in ["B32:B34"]
];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
