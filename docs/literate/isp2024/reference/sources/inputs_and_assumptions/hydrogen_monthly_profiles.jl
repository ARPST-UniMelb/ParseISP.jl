#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen monthly profiles worksheet.
# # 2024 ISP: Hydrogen monthly profiles
#
# ## What this is
#
# The `Hydrogen monthly profiles` worksheet gives the share of annual domestic hydrogen consumption in each month.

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

# ### NEM monthly hydrogen consumption profiles — Consultant forecast mapping
#
# The table is in `Hydrogen monthly profiles!B8:E9`, its title is in `B7`, and its notes are in `B2:B5`.

hydrogen_monthly_profiles_consultant_forecast_mapping = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = ["B2:B5"],
    table_range = "B8:E9",
)
show_table(hydrogen_monthly_profiles_consultant_forecast_mapping)

# ### NEM monthly hydrogen consumption profiles — Progressive Change
#
# The table is in `Hydrogen monthly profiles!B12:AH24`, its title is in `B11`, and its notes are in `B2:B5`.

hydrogen_monthly_profiles_progressive_change = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Progressive Change";
    title_range = "B11:B11",
    note_ranges = ["B2:B5"],
    table_range = "B12:AH24",
)
show_table(hydrogen_monthly_profiles_progressive_change)

# ### NEM monthly hydrogen consumption profiles — Step Change
#
# The table is in `Hydrogen monthly profiles!B28:AH40`, its title is in `B27`, and its notes are in `B2:B5`.

hydrogen_monthly_profiles_step_change = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Step Change";
    title_range = "B27:B27",
    note_ranges = ["B2:B5"],
    table_range = "B28:AH40",
)
show_table(hydrogen_monthly_profiles_step_change)

# ### NEM monthly hydrogen consumption profiles — Green Energy Exports
#
# The table is in `Hydrogen monthly profiles!B44:AH56`, its title is in `B43`, and its notes are in `B2:B5`.

hydrogen_monthly_profiles_green_energy_exports = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles — Green Energy Exports";
    title_range = "B43:B43",
    note_ranges = ["B2:B5"],
    table_range = "B44:AH56",
)
show_table(hydrogen_monthly_profiles_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
