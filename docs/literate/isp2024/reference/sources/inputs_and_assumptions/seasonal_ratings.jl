#src # NOTE: Purpose: Identify the source selection and meaning of the Seasonal ratings worksheet.
# # 2024 ISP: Seasonal ratings
#
# ## What this is
#
# `Seasonal ratings`. Winter and summer ratings for existing, committed, advanced and new entrant generators.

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

# ### Seasonal ratings (available for dispatch in each season)
#
# Text source ranges: title `Seasonal ratings!B2:B2`; notes `Seasonal ratings!B3:B8`.

seasonal_ratings_text_01_title = read_source_range("Seasonal ratings", "B2:B2");
seasonal_ratings_text_01_notes =
    [read_source_range("Seasonal ratings", cell_range) for cell_range in ["B3:B8"]];

# ### New generation technologies
#
# Table set ranges: title `Seasonal ratings!B10:B10`; notes `Seasonal ratings!B2:B8`, `Seasonal ratings!B32:B35`; table `Seasonal ratings!B12:E31`.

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
# Table set ranges: title `Seasonal ratings!B40:B40`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B41:AH492`.

seasonal_ratings_existing_generators = parse_table_set(
    "Seasonal ratings",
    "Existing generators";
    title_range = "B40:B40",
    note_ranges = ["B2:B8"],
    table_range = "B41:AH492",
    header_rows = 2,
)
show_table(seasonal_ratings_existing_generators)

# ### Committed generators 1
#
# Table set ranges: title `Seasonal ratings!B494:B494`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B495:AH531`.

seasonal_ratings_committed_generators = parse_table_set(
    "Seasonal ratings",
    "Committed generators 1";
    title_range = "B494:B494",
    note_ranges = ["B2:B8"],
    table_range = "B495:AH531",
    header_rows = 2,
)
show_table(seasonal_ratings_committed_generators)

# ### Anticipated projects
#
# Table set ranges: title `Seasonal ratings!B533:B533`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B534:AH551`.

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
# Table set ranges: title `Seasonal ratings!B553:B553`; notes `Seasonal ratings!B2:B8`; table `Seasonal ratings!B554:AH609`.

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
# Table set ranges: title `Seasonal ratings!B611:B611`; notes `Seasonal ratings!B2:B8`, `Seasonal ratings!B627:B627`; table `Seasonal ratings!B612:AH626`.

seasonal_ratings_additional_projects = parse_table_set(
    "Seasonal ratings",
    "Additional projects";
    title_range = "B611:B611",
    note_ranges = ["B2:B8", "B627:B627"],
    table_range = "B612:AH626",
    header_rows = 2,
)
show_table(seasonal_ratings_additional_projects)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
