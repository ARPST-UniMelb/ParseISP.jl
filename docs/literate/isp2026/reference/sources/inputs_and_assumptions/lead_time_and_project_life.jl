#src # NOTE: Purpose: Identify the source selection and meaning of the Lead time and project life worksheet.
# # 2026 ISP: Lead time and project life
#
# ## What this is
#
# `Lead time and project life`. Modelled limitations impacting build timings within the expansion modelling.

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

# ### Lead times and project lives
#
# Table set ranges: title `Lead time and project life!B2:H2`; notes `Lead time and project life!B3:H4`, `Lead time and project life!B28:H35`; table `Lead time and project life!B6:H27`.


lead_time_and_project_life_lead_times_and_project_lives = parse_table_set(
    "Lead time and project life",
    "Lead times and project lives";
    title_range = "B2:H2",
    note_ranges = ["B3:H4", "B28:H35"],
    table_range = "B6:H27",
)
show_table(lead_time_and_project_life_lead_times_and_project_lives)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
