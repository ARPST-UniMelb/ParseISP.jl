#src # NOTE: Purpose: Identify the source selection and meaning of the Hydro Climate Factor worksheet.
# # 2024 ISP: Hydro Climate Factor
#
# ## What this is
#
# `Hydro Climate Factor`.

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

# ### Hydro Climate Factor
#
# Text source ranges: title `Hydro Climate Factor!B2:B2`; notes `Hydro Climate Factor!B3:B4`.

hydro_climate_factor_text_01_title = read_source_range("Hydro Climate Factor", "B2:B2");
hydro_climate_factor_text_01_notes =
    [read_source_range("Hydro Climate Factor", cell_range) for cell_range in ["B3:B4"]];

# ### Median Projections — North Queensland
#
# Table set ranges: title `Hydro Climate Factor!B6:B6`; notes `Hydro Climate Factor!B3:B4`; table `Hydro Climate Factor!B8:AH11`.

hydro_climate_factor_median_north_queensland = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — North Queensland";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B8:AH11",
)
show_table(hydro_climate_factor_median_north_queensland)

# ### Median Projections — South QLD, NSW, VIC
#
# Table set ranges: title `Hydro Climate Factor!B6:B6`; notes `Hydro Climate Factor!B3:B4`; table `Hydro Climate Factor!B13:AH16`.

hydro_climate_factor_median_south_qld_nsw_vic = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — South QLD, NSW, VIC";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B13:AH16",
)
show_table(hydro_climate_factor_median_south_qld_nsw_vic)

# ### Median Projections — Tasmania
#
# Table set ranges: title `Hydro Climate Factor!B6:B6`; notes `Hydro Climate Factor!B3:B4`; table `Hydro Climate Factor!B18:AH21`.

hydro_climate_factor_median_tasmania = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — Tasmania";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B18:AH21",
)
show_table(hydro_climate_factor_median_tasmania)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
