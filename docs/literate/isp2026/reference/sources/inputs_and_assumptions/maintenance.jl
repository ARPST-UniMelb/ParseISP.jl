#src # NOTE: Purpose: Identify the source selection and meaning of the Maintenance worksheet.
# # 2026 ISP: Maintenance
#
# ## What this is
#
# `Maintenance`. The percentage of time per year that a generator is expected to be out of service for maintenance. De-rating applied to generators under maintenance, staged construction or to track age-related degradation.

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
# Table set ranges: title `Maintenance!B5:D5`; notes `Maintenance!B2:B3`, `Maintenance!B24:D29`; table `Maintenance!B6:D23`.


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
# Table set ranges: title `Maintenance!G5:I5`; notes `Maintenance!B2:B3`, `Maintenance!G28:I32`; table `Maintenance!G6:I27`.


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
