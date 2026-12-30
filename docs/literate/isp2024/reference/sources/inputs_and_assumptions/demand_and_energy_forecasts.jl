#src # NOTE: Purpose: Identify the source selection and meaning of the Demand and Energy Forecasts worksheet.
# # 2024 ISP: Demand and Energy Forecasts
#
# ## What this is
#
# The `Demand and Energy Forecasts` worksheet contains no forecast values.
# It points to [AEMO's forecasting portal](https://forecasting.aemo.com.au/), which gives the energy consumption and the seasonal maximum demand of all scenarios (`Demand and Energy Forecasts!B4`).
# ParseISP's demand schedule comes from AEMO's half-hourly demand traces ([2024 ISP: Demand](../../../../../editions/isp2024.md#Demand)).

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

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
