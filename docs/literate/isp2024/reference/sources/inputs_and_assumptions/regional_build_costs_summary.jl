#src # NOTE: Purpose: Identify the source selection and meaning of the Regional Build Costs Summary worksheet.
# # 2024 ISP: Regional Build Costs Summary
#
# ## What this is
#
# The `Regional Build Costs Summary` worksheet gives the [build cost](build-costs.md) of a selected technology in each place, already multiplied by its [locational cost factor](locational-cost-factors.md).
# AEMO's file has solar thermal in Green Energy Exports selected for large-scale renewables, and 8-hour pumped hydro in Progressive Change for thermal generation and storage.
# The cost of another technology or scenario is its cost in `Build costs` multiplied by its factor in `Locational Cost Factors`.
# The costs leave out the grid connection (`Regional Build Costs Summary!B3`).
# Pumped hydro has a cost of 0 in GG, SNW, and SESA because AEMO gives no pumped hydro factor for these subregions.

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

# ### Large-scale renewables — technology and scenario drop-down selection
#
# The table is in `Regional Build Costs Summary!B9:C10`, and its title is in `B7`.

regional_build_costs_summary_large_scale_renewables_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — technology and scenario drop-down selection";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B9:C10",
)
show_table(regional_build_costs_summary_large_scale_renewables_selection)

# ### Large-scale renewables — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)
#
# The table is in `Regional Build Costs Summary!B12:AM55`, and its notes are in `B2:B4`.

regional_build_costs_summary_large_scale_renewables_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — regional build costs (\\\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)";
    title_range = nothing,
    note_ranges = ["B2:B4"],
    table_range = "B12:AM55",
)
show_table(regional_build_costs_summary_large_scale_renewables_build_costs)

# ### Thermal generation and storage — technology and scenario drop-down selection
#
# The table is in `Regional Build Costs Summary!B60:C61`, and its title is in `B58`.

regional_build_costs_summary_thermal_generation_and_storage_selection = parse_table_set(
    "Regional Build Costs Summary",
    "Thermal generation and storage — technology and scenario drop-down selection";
    title_range = "B58:B58",
    note_ranges = String[],
    table_range = "B60:C61",
)
show_table(regional_build_costs_summary_thermal_generation_and_storage_selection)

# ### Thermal generation and storage — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)
#
# The table is in `Regional Build Costs Summary!B63:AM75`, and its notes are in `B2:B4`.

regional_build_costs_summary_thermal_generation_and_storage_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Thermal generation and storage — regional build costs (\\\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)";
    title_range = nothing,
    note_ranges = ["B2:B4"],
    table_range = "B63:AM75",
)
show_table(regional_build_costs_summary_thermal_generation_and_storage_build_costs)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
