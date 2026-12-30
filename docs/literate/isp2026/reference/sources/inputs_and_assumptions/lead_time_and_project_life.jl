#src # NOTE: Purpose: Identify the source selection and meaning of the Lead time and project life worksheet.
# # 2026 ISP: Lead time and project life
#
# ## What this is
#
# The `Lead time and project life` worksheet gives the shortest time before a new project of each technology can operate (`Lead time and project life!B3`), and the length of its life.
# The total lead time is the sum of the development, lead, and construction times, rounded to whole years (`Lead time and project life!B32`).
# AEMO counts it from the date of its Generation Information, the list of projects that the ISP uses (`Lead time and project life!B35`).
# Onshore wind, batteries, and large-scale solar PV have a development time of 0 because of the existing development activity in these technologies (`Lead time and project life!B30`).
# The economic life is the time in which a project pays off its build cost, and the technical life is the time before it needs a refurbishment or retires (`Lead time and project life!B33:B34`).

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
# The table is in `Lead time and project life!B6:H27`, its title is in `B2:H2`, and its notes are in `B3:H4` and `B28:H35`.


lead_time_and_project_life_lead_times_and_project_lives = parse_table_set(
    "Lead time and project life",
    "Lead times and project lives";
    title_range = "B2:H2",
    note_ranges = ["B3:H4", "B28:H35"],
    table_range = "B6:H27",
)
show_table(lead_time_and_project_life_lead_times_and_project_lives)


# ## How ParseISP uses it
#
# ParseISP uses the technical life of batteries, 20 years, and their annual degradation to calculate the average energy of New Entrant batteries in `ESS_emax_sched` ([Generic BESS energy derating](../../output-tables.md#Generic-BESS-energy-derating)).
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
