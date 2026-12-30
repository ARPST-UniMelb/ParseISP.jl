#src # NOTE: Purpose: Identify the source selection and meaning of the Seasonal ratings worksheet.
# # 2024 ISP: Seasonal ratings
#
# ## What this is
#
# The `Seasonal ratings` worksheet gives the power that each generator and storage unit can dispatch on a hot day (Summer Peak), on other summer days (Summer Typical), and in winter.
# Existing and planned units have ratings in MW, and new technologies have a percentage of the nameplate capacity.
# [Seasonal ratings and timeslices](../../../../../editions/seasonal-ratings-and-timeslices.md) explains which rating applies on each date.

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

# ### New generation technologies
#
# The table is in `Seasonal ratings!B12:E31`, its title is in `B10`, and its notes are in `B2:B8` and `B32:B35`.

seasonal_ratings_new_generation_technologies = parse_table_set(
    "Seasonal ratings",
    "New generation technologies";
    title_range = "B10:B10",
    note_ranges = ["B2:B8", "B32:B35"],
    table_range = "B12:E31",
)
show_table(seasonal_ratings_new_generation_technologies)

# ### Existing generators
#
# The table is in `Seasonal ratings!B41:AH492`, its title is in `B40`, and its notes are in `B2:B8`.

seasonal_ratings_existing_generators = parse_table_set(
    "Seasonal ratings",
    "Existing generators";
    title_range = "B40:B40",
    note_ranges = ["B2:B8"],
    table_range = "B41:AH492",
    header_rows = 2,
)
show_table(seasonal_ratings_existing_generators)

# ### Committed generators
#
# The table is in `Seasonal ratings!B495:AH531`, its title is in `B494`, and its notes are in `B2:B8`.

seasonal_ratings_committed_generators = parse_table_set(
    "Seasonal ratings",
    "Committed generators";
    title_range = "B494:B494",
    note_ranges = ["B2:B8"],
    table_range = "B495:AH531",
    header_rows = 2,
)
show_table(seasonal_ratings_committed_generators)

# ### Anticipated projects
#
# The table is in `Seasonal ratings!B534:AH551`, its title is in `B533`, and its notes are in `B2:B8`.

seasonal_ratings_anticipated_projects = parse_table_set(
    "Seasonal ratings",
    "Anticipated projects";
    title_range = "B533:B533",
    note_ranges = ["B2:B8"],
    table_range = "B534:AH551",
    header_rows = 2,
)
show_table(seasonal_ratings_anticipated_projects)

# ### Existing, Committed and Anticipated batteries
#
# The table is in `Seasonal ratings!B554:AH609`, its title is in `B553`, and its notes are in `B2:B8`.

seasonal_ratings_existing_committed_and_anticipated_batteries = parse_table_set(
    "Seasonal ratings",
    "Existing, Committed and Anticipated batteries";
    title_range = "B553:B553",
    note_ranges = ["B2:B8"],
    table_range = "B554:AH609",
    header_rows = 2,
)
show_table(seasonal_ratings_existing_committed_and_anticipated_batteries)

# ### Additional projects
#
# The table is in `Seasonal ratings!B612:AH626`, its title is in `B611`, and its notes are in `B2:B8` and `B627`.

seasonal_ratings_additional_projects = parse_table_set(
    "Seasonal ratings",
    "Additional projects";
    title_range = "B611:B611",
    note_ranges = ["B2:B8", "B627:B627"],
    table_range = "B612:AH626",
    header_rows = 2,
)
show_table(seasonal_ratings_additional_projects)

# ## How ParseISP uses it
#
# The ratings set `Generator_pmax_sched` for thermal and hydro generators, and `ESS_pmax_sched` for batteries and pumped hydro.
# The static `Generator.pmax` and `ESS.pmax` contain the highest rating of one year, or the rated power of a unit that has no rating or is not yet in service (`n = 0`) ([ParseISP schedule dates and year labels](../../../../../editions/seasonal-ratings-and-timeslices.md#ParseISP-schedule-dates-and-year-labels)).
# For solar and wind, ParseISP uses AEMO's availability traces, which already include the effect of the season (`Seasonal ratings!B35`).
#
# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
