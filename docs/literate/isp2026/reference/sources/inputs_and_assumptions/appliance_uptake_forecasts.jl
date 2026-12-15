#src # NOTE: Purpose: Identify the source selection and meaning of the Appliance Uptake Forecasts worksheet.
# # 2026 ISP: Appliance Uptake Forecasts
#
# ## What this is
#
# `Appliance Uptake Forecasts`. Residential appliance uptake forecasts, impacts relative to base year.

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

# ### Residential appliance uptake forecasts (TWh) — Slower Growth
#
# Table set ranges: title `Appliance Uptake Forecasts!B13:AG13`; notes `Appliance Uptake Forecasts!B3:B6`, `Appliance Uptake Forecasts!B8:B8`, `Appliance Uptake Forecasts!B10:B11`; table `Appliance Uptake Forecasts!B14:AG20`.


appliance_uptake_forecasts_residential_appliance_uptake_slower_growth = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Slower Growth";
    title_range = "B13:AG13",
    note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
    table_range = "B14:AG20",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_slower_growth)

# ### Residential appliance uptake forecasts (TWh) — Step Change
#
# Table set ranges: title `Appliance Uptake Forecasts!B22:AG22`; notes `Appliance Uptake Forecasts!B3:B6`, `Appliance Uptake Forecasts!B8:B8`, `Appliance Uptake Forecasts!B10:B11`; table `Appliance Uptake Forecasts!B23:AG29`.


appliance_uptake_forecasts_residential_appliance_uptake_step_change = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Step Change";
    title_range = "B22:AG22",
    note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
    table_range = "B23:AG29",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_step_change)

# ### Residential appliance uptake forecasts (TWh) — Accelerated Transition; the WEM* row is qualified by the High-scenario note
#
# Table set ranges: title `Appliance Uptake Forecasts!B31:AG31`; notes `Appliance Uptake Forecasts!B3:B6`, `Appliance Uptake Forecasts!B8:B8`, `Appliance Uptake Forecasts!B10:B11`, `Appliance Uptake Forecasts!B38:B38`, `Appliance Uptake Forecasts!B39:B39`; table `Appliance Uptake Forecasts!B32:AG38`.


appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition =
    parse_table_set(
        "Appliance Uptake Forecasts",
        "Residential appliance uptake forecasts (TWh) — Accelerated Transition; the WEM* row is qualified by the High-scenario note";
        title_range = "B31:AG31",
        note_ranges = ["B3:B6", "B8:B8", "B10:B11", "B38:B38", "B39:B39"],
        table_range = "B32:AG38",
    )
show_table(appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
