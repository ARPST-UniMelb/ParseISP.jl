#src # NOTE: Purpose: Identify the source selection and meaning of the Demand and Energy Forecasts worksheet.
# # 2024 ISP: Demand and Energy Forecasts
#
# ## What this is
#
# `Demand and Energy Forecasts`. Points readers to AEMO demand and energy forecasts; it does not embed a forecast data table.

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

# ### Demand and Energy Forecasts
#
# Text source ranges: title `Demand and Energy Forecasts!B2:B2`; notes none.

demand_and_energy_forecasts_text_01_title =
    read_source_range("Demand and Energy Forecasts", "B2:B2");

# ### Source notes 2
#
# Text source ranges: title `Demand and Energy Forecasts!B4:B4`; notes `Demand and Energy Forecasts!B5:E6`.

demand_and_energy_forecasts_text_02_title =
    read_source_range("Demand and Energy Forecasts", "B4:B4");
demand_and_energy_forecasts_text_02_notes = [
    read_source_range("Demand and Energy Forecasts", cell_range) for cell_range in ["B5:E6"]
];

# ### Source notes 3
#
# Text source ranges: title `Demand and Energy Forecasts!B8:B8`; notes none.

demand_and_energy_forecasts_text_03_title =
    read_source_range("Demand and Energy Forecasts", "B8:B8");

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
