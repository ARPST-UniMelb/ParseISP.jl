#src # NOTE: Purpose: Identify the source selection and meaning of the Distribution cost forecasts worksheet.
# # 2026 ISP: Distribution cost forecasts
#
# ## What this is
#
# `Distribution cost forecasts`. Forecast of the distribution augmentation tranche costs.
# [Demand and distributed resources](../../../../shared/source-material/demand-and-distributed-resources.md) explains the subject and how ParseISP uses it.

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

# ### Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)
#
# Table set ranges: title `Distribution cost forecasts!B5:AJ5`; notes `Distribution cost forecasts!B2:B3`; table `Distribution cost forecasts!B6:AJ84`.


distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast = parse_table_set(
    "Distribution cost forecasts",
    "Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)";
    title_range = "B5:AJ5",
    note_ranges = ["B2:B3"],
    table_range = "B6:AJ84",
)
show_table(distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
