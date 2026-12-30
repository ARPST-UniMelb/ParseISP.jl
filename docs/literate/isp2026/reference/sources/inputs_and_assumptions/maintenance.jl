#src # NOTE: Purpose: Identify the source selection and meaning of the Maintenance worksheet.
# # 2026 ISP: Maintenance
#
# ## What this is
#
# The `Maintenance` worksheet gives the share of the year in which each type of generator is expected to be out of service for maintenance.
# Solar PV and wind have 0 because AEMO includes their maintenance in the generation profiles (`Maintenance!B26`), and new batteries have 0 because their outage rate includes it (`Maintenance!G31`).
# Existing hydro has 1 day per year, although a note says that it uses the rate of new pumped hydro, which is 11 days (`Maintenance!B27`).
#
# > "As for maintenance events, it is assumed that they are able to be distributed throughout the year such that they do not limit generating capacity at times when it is most required." ([2025 ISP Methodology, p. 31](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31))
#
# AEMO's capacity outlook models therefore do not lower the capacity of generators for maintenance, but its time-sequential modelling includes maintenance outages.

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

# ### Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage
#
# The table is in `Maintenance!B6:D23`, its title is in `B5:D5`, and its notes are in `B2:B3` and `B24:D29`.


maintenance_existing_generator_maintenance_rates = parse_table_set(
    "Maintenance",
    "Existing generator maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage";
    title_range = "B5:D5",
    note_ranges = ["B2:B3", "B24:D29"],
    table_range = "B6:D23",
)
show_table(maintenance_existing_generator_maintenance_rates)

# ### New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage
#
# The table is in `Maintenance!G6:I27`, its title is in `G5:I5`, and its notes are in `B2:B3` and `G28:I32`.


maintenance_new_entrant_maintenance_rates = parse_table_set(
    "Maintenance",
    "New entrant maintenance rates: proportion of time out (%) and equivalent average days per year on planned outage";
    title_range = "G5:I5",
    note_ranges = ["B2:B3", "G28:I32"],
    table_range = "G6:I27",
)
show_table(maintenance_new_entrant_maintenance_rates)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
