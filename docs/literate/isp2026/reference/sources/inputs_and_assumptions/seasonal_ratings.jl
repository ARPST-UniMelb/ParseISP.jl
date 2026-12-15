#src # NOTE: Purpose: Identify the source selection and meaning of the Seasonal ratings worksheet.
# # 2026 ISP: Seasonal ratings
#
# ## What this is
#
# `Seasonal ratings`. Winter and summer ratings for existing, committed, advanced and new entrant generators.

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

# ### New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)
#
# Table set ranges: title `Seasonal ratings!B9:E9`; notes `Seasonal ratings!B6:B7`, `Seasonal ratings!C11:E11`, `Seasonal ratings!B33:E36`; table `Seasonal ratings!B11:E32`.


seasonal_ratings_new_generation_technology_seasonal_ratings = parse_table_set(
    "Seasonal ratings",
    "New generation technology seasonal ratings (% of nameplate); seasonal definitions apply to columns C:E, and the hot-day rule applies to Summer Peak (column C)";
    title_range = "B9:E9",
    note_ranges = ["B6:B7", "C11:E11", "B33:E36"],
    table_range = "B11:E32",
)
show_table(seasonal_ratings_new_generation_technology_seasonal_ratings)

# ### Existing, committed, anticipated, and additional generator seasonal ratings
#
# Table set ranges: title `Seasonal ratings!B42:AI42`; notes none; table `Seasonal ratings!B43:AI770`.


seasonal_ratings_existing_committed_anticipated_and_additional_generator_seasonal_ratings =
    parse_table_set(
        "Seasonal ratings",
        "Existing, committed, anticipated, and additional generator seasonal ratings";
        title_range = "B42:AI42",
        note_ranges = String[],
        table_range = "B43:AI770",
        header_rows = 2,
    )
show_table(
    seasonal_ratings_existing_committed_anticipated_and_additional_generator_seasonal_ratings,
)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
