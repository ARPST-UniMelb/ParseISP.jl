#src # NOTE: Purpose: Identify the source selection and meaning of the Capacity Factors worksheet.
# # 2024 ISP: Capacity Factors
#
# ## What this is
#
# `Capacity Factors`. Capacity factors for renewable generators in the renewable energy zones.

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

# ### Workbook description
#
# Text source ranges: title `Capacity Factors !B2:B2`; notes `Capacity Factors !B3:B5`.

capacity_factors_description_title = read_source_range("Capacity Factors ", "B2:B2");
capacity_factors_description_notes =
    [read_source_range("Capacity Factors ", cell_range) for cell_range in ["B3:B5"]];

# ### Capacity factors for new large-scale renewables — Wind High
#
# Table set ranges: title `Capacity Factors !B7:R7`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !B8:R48`.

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
# Table set ranges: title `Capacity Factors !T7:AJ7`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !T8:AJ48`.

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
# Table set ranges: title `Capacity Factors !B50:R50`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !B51:R91`.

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
# Table set ranges: title `Capacity Factors !T50:AJ50`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !T51:AJ91`.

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
# Table set ranges: title `Capacity Factors !B93:R93`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !B94:R102`.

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
# Table set ranges: title `Capacity Factors !T93:AJ93`; notes `Capacity Factors !B2:B5`; table `Capacity Factors !T94:AJ102`.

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
