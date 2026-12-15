#src # NOTE: Purpose: Identify the source selection and meaning of the Regional Build Costs Summary worksheet.
# # 2024 ISP: Regional Build Costs Summary
#
# ## What this is
#
# `Regional Build Costs Summary`. Summary (calculated) of regional build costs for a selectable scenario / technology.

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

# ### Source notes 1
#
# Text source ranges: title `Regional Build Costs Summary!B2:B2`; notes `Regional Build Costs Summary!B3:B5`.

regional_build_costs_summary_text_01_title =
    read_source_range("Regional Build Costs Summary", "B2:B2");
regional_build_costs_summary_text_01_notes = [
    read_source_range("Regional Build Costs Summary", cell_range) for
    cell_range in ["B3:B5"]
];

# ### Large-scale renewables — technology and scenario drop-down selection
#
# Table set ranges: title `Regional Build Costs Summary!B7:B7`; notes none; table `Regional Build Costs Summary!B9:C10`.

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
# Table set ranges: title none; notes `Regional Build Costs Summary!B2:B4`; table `Regional Build Costs Summary!B12:AM55`.

regional_build_costs_summary_large_scale_renewables_build_costs = parse_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — regional build costs (\\\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)";
    title_range = nothing,
    note_ranges = ["B2:B4"],
    table_range = "B12:AM55",
)
show_table(regional_build_costs_summary_large_scale_renewables_build_costs)

# ### Technology helper list
#
# Source block: role `helper`; range `Regional Build Costs Summary!AY18:AY39`.

regional_build_costs_summary_helper =
    read_source_range("Regional Build Costs Summary", "AY18:AY39");

# ### Thermal generation and storage — technology and scenario drop-down selection
#
# Table set ranges: title `Regional Build Costs Summary!B58:B58`; notes none; table `Regional Build Costs Summary!B60:C61`.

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
# Table set ranges: title none; notes `Regional Build Costs Summary!B2:B4`; table `Regional Build Costs Summary!B63:AM75`.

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
