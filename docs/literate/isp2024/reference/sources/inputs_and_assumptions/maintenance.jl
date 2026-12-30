#src # NOTE: Purpose: Identify the source selection and meaning of the Maintenance worksheet.
# # 2024 ISP: Maintenance
#
# ## What this is
#
# The `Maintenance` worksheet gives the share of the year in which each type of generator is expected to be out of service for maintenance.
# Solar PV and wind have 0 because AEMO includes their maintenance in the generation profiles (`Maintenance!B22`), and new batteries have 0 because their outage rate includes it (`Maintenance!G31`).
#
# > "As for maintenance events, it is assumed that they are able to be distributed throughout the year such that they do not limit generating capacity at times when it is most required." ([2023 ISP Methodology, p. 32](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=32))
#
# AEMO's capacity outlook models therefore do not lower the capacity of generators for maintenance, but its time-sequential modelling includes maintenance outages.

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

# ### Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators
#
# The table is in `Maintenance!B7:D19`, its title is in `B6:D6`, and its notes are in `B3` and `B20:D25`.

maintenance_existing_generator_maintenance = parse_table_set(
    "Maintenance",
    "Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators";
    title_range = "B6:D6",
    note_ranges = ["B3:B3", "B20:D25"],
    table_range = "B7:D19",
)
show_table(maintenance_existing_generator_maintenance)

# ### Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies
#
# The table is in `Maintenance!G7:I26`, its title is in `G6:I6`, and its notes are in `B3` and `G27:I31`.

maintenance_new_entrant_maintenance = parse_table_set(
    "Maintenance",
    "Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies";
    title_range = "G6:I6",
    note_ranges = ["B3:B3", "G27:I31"],
    table_range = "G7:I26",
)
show_table(maintenance_new_entrant_maintenance)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
