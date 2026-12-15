#src # NOTE: Purpose: Identify the source selection and meaning of the Maintenance worksheet.
# # 2024 ISP: Maintenance
#
# ## What this is
#
# `Maintenance`. The percentage of time per year that a generator is expected to be out of service for maintenance. De-rating applied to generators under maintenance, staged construction or to track age-related degradation.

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

# ### Overview
#
# Text source ranges: title `Maintenance!B2:B2`; notes `Maintenance!B3:B3`.

maintenance_overview_title = read_source_range("Maintenance", "B2:B2");
maintenance_overview_notes =
    [read_source_range("Maintenance", cell_range) for cell_range in ["B3:B3"]];

# ### Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators
#
# Table set ranges: title `Maintenance!B6:D6`; notes `Maintenance!B3:B3`, `Maintenance!B20:D25`; table `Maintenance!B7:D19`.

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
# Table set ranges: title `Maintenance!G6:I6`; notes `Maintenance!B3:B3`, `Maintenance!G27:I31`; table `Maintenance!G7:I26`.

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
