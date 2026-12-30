#src # NOTE: Purpose: Identify the source selection and meaning of the Lead time and project life worksheet.
# # 2024 ISP: Lead time and project life
#
# ## What this is
#
# The `Lead time and project life` worksheet gives the shortest time before a new project of each technology can operate (`Lead time and project life!B3`), and the length of its life.
# The total lead time is the sum of the development, lead, and construction times, rounded to whole years (`Lead time and project life!B32`).
# Onshore wind, batteries, and large-scale solar PV have a development time of 0 because of the existing development activity in these technologies (`Lead time and project life!B29`).
# The economic life is the time in which a project pays off its build cost, and the technical life is the time before it needs a refurbishment or retires (`Lead time and project life!B33:B34`).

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
# The table is in `Lead time and project life!B7:H26`, its title is in `B2`, and its notes are in `B3:B5` and `B27:B34`.

lead_time_and_project_life = parse_table_set(
    "Lead time and project life",
    "development, construction and total lead times, and economic and technical lives by technology (years)";
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B27:B34"],
    table_range = "B7:H26",
)
show_table(lead_time_and_project_life)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
