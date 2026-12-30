#src # NOTE: Purpose: Identify the source selection and meaning of the Capacity Factors worksheet.
# # 2024 ISP: Capacity Factors
#
# ## What this is
#
# The `Capacity Factors` worksheet gives approximate capacity factors of new solar and wind farms, based on the quality of the sun and wind.
# The factors do not depend on the year in which a farm is built, because AEMO does not model better technology or a decline as the best sites are used (`Capacity Factors!B4`).
# A technology has no values in the zones where its build limit is 0 MW (`Capacity Factors!B5`).
# [Solar and wind by reference year](../../../analyses/solar-and-wind-by-reference-year.md) compares the reference years in AEMO's traces.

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

# ### Capacity factors for new large-scale renewables — Wind High
#
# The table is in `Capacity Factors !B8:R48`, its title is in `B7:R7`, and its notes are in `B2:B5`.

capacity_factors_wind_high = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Wind High";
    title_range = "B7:R7",
    note_ranges = ["B2:B5"],
    table_range = "B8:R48",
    header_rows = 2,
)
show_table(capacity_factors_wind_high)

# ### Capacity factors for new large-scale renewables — Wind Medium
#
# The table is in `Capacity Factors !T8:AJ48`, its title is in `T7:AJ7`, and its notes are in `B2:B5`.

capacity_factors_wind_medium = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Wind Medium";
    title_range = "T7:AJ7",
    note_ranges = ["B2:B5"],
    table_range = "T8:AJ48",
    header_rows = 2,
)
show_table(capacity_factors_wind_medium)

# ### Capacity factors for new large-scale renewables — Solar PV
#
# The table is in `Capacity Factors !B51:R91`, its title is in `B50:R50`, and its notes are in `B2:B5`.

capacity_factors_solar_pv = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Solar PV";
    title_range = "B50:R50",
    note_ranges = ["B2:B5"],
    table_range = "B51:R91",
    header_rows = 2,
)
show_table(capacity_factors_solar_pv)

# ### Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage)
#
# The table is in `Capacity Factors !T51:AJ91`, its title is in `T50:AJ50`, and its notes are in `B2:B5`.

capacity_factors_solar_thermal = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage)";
    title_range = "T50:AJ50",
    note_ranges = ["B2:B5"],
    table_range = "T51:AJ91",
    header_rows = 2,
)
show_table(capacity_factors_solar_thermal)

# ### Capacity factors for new large-scale renewables — Offshore Wind - Fixed
#
# The table is in `Capacity Factors !B94:R102`, its title is in `B93:R93`, and its notes are in `B2:B5`.

capacity_factors_offshore_fixed = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Offshore Wind - Fixed";
    title_range = "B93:R93",
    note_ranges = ["B2:B5"],
    table_range = "B94:R102",
    header_rows = 2,
)
show_table(capacity_factors_offshore_fixed)

# ### Capacity factors for new large-scale renewables — Offshore Wind - Floating
#
# The table is in `Capacity Factors !T94:AJ102`, its title is in `T93:AJ93`, and its notes are in `B2:B5`.

capacity_factors_offshore_floating = parse_table_set(
    "Capacity Factors ",
    "Capacity factors for new large-scale renewables — Offshore Wind - Floating";
    title_range = "T93:AJ93",
    note_ranges = ["B2:B5"],
    table_range = "T94:AJ102",
    header_rows = 2,
)
show_table(capacity_factors_offshore_floating)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
