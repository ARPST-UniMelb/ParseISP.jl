#src # NOTE: Purpose: Identify the source selection and meaning of the Data Centre Forecasts worksheet.
# # 2026 ISP: Data Centre Forecasts
#
# ## What this is
#
# `Data Centre Forecasts`. Forecast of electricity consumption from data centre growth.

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

# ### Consultant forecast mapping
#
# Table set ranges: title `Data Centre Forecasts!B6:E6`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B7:E8`.


data_centre_forecasts_consultant_forecast_mapping = parse_table_set(
    "Data Centre Forecasts",
    "Consultant forecast mapping";
    title_range = "B6:E6",
    note_ranges = ["B3:B4"],
    table_range = "B7:E8",
)
show_table(data_centre_forecasts_consultant_forecast_mapping)

# ### Data-centre demand (TWh) — Slower Growth
#
# Table set ranges: title `Data Centre Forecasts!B10:AF10`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B11:AF16`.


data_centre_forecasts_data_centre_demand_slower_growth = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Slower Growth";
    title_range = "B10:AF10",
    note_ranges = ["B3:B4"],
    table_range = "B11:AF16",
)
show_table(data_centre_forecasts_data_centre_demand_slower_growth)

# ### Data-centre demand (TWh) — Step Change
#
# Table set ranges: title `Data Centre Forecasts!B18:AF18`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B19:AF24`.


data_centre_forecasts_data_centre_demand_step_change = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Step Change";
    title_range = "B18:AF18",
    note_ranges = ["B3:B4"],
    table_range = "B19:AF24",
)
show_table(data_centre_forecasts_data_centre_demand_step_change)

# ### Data-centre demand (TWh) — Accelerated Transition
#
# Table set ranges: title `Data Centre Forecasts!B26:AF26`; notes `Data Centre Forecasts!B3:B4`; table `Data Centre Forecasts!B27:AF32`.


data_centre_forecasts_data_centre_demand_accelerated_transition = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Accelerated Transition";
    title_range = "B26:AF26",
    note_ranges = ["B3:B4"],
    table_range = "B27:AF32",
)
show_table(data_centre_forecasts_data_centre_demand_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
