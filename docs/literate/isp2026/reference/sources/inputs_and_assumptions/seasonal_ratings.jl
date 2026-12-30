#src # NOTE: Purpose: Identify the source selection and meaning of the Seasonal ratings worksheet.
# # 2026 ISP: Seasonal ratings
#
# ## What this is
#
# The `Seasonal ratings` worksheet gives the power that each generator and storage unit can dispatch on a hot day (Summer Peak), on other summer days (Summer Typical), and in winter.
# Existing and planned units have ratings in MW, and new technologies have a percentage of the nameplate capacity.
# [Seasonal ratings and timeslices](../../../../../editions/seasonal-ratings-and-timeslices.md) explains which rating applies on each date.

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

# ### New generation technologies (% of nameplate)
#
# The table is in `Seasonal ratings!B11:E32`, its title is in `B9:E9`, and its notes are in `B6:B7`, `C11:E11`, and `B33:E36`.


seasonal_ratings_new_generation_technology_seasonal_ratings = parse_table_set(
    "Seasonal ratings",
    "New generation technologies (% of nameplate)";
    title_range = "B9:E9",
    note_ranges = ["B6:B7", "C11:E11", "B33:E36"],
    table_range = "B11:E32",
)
show_table(seasonal_ratings_new_generation_technology_seasonal_ratings)

# ### Existing, committed, anticipated, and additional generator seasonal ratings
#
# The table is in `Seasonal ratings!B43:AI770`, and its title is in `B42:AI42`.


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


# ## How ParseISP uses it
#
# The ratings set `Generator_pmax_sched` for thermal and hydro generators, and `ESS_pmax_sched` for batteries and pumped hydro.
# The static `Generator.pmax` and `ESS.pmax` contain the highest rating of one year, or the rated power of a unit that has no rating or is not yet in service (`n = 0`) ([ParseISP schedule dates and year labels](../../../../../editions/seasonal-ratings-and-timeslices.md#ParseISP-schedule-dates-and-year-labels)).
# For solar and wind, ParseISP uses AEMO's availability traces, which already include the effect of the season (`Seasonal ratings!B36`).
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
