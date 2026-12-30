#src # NOTE: Purpose: Identify the source selection and meaning of the Appliance Uptake Forecasts worksheet.
# # 2026 ISP: Appliance Uptake Forecasts
#
# ## What this is
#
# The `Appliance Uptake Forecasts` worksheet gives the change in household electricity use since FY2024–25 that comes from the number, size, and use of appliances, so a negative value is a decrease (`Appliance Uptake Forecasts!B11`).
# The values leave out efficiency gains and the change from gas to electricity, which AEMO forecasts separately in [`Energy Efficiency`](energy-efficiency.md) and [`Electrification`](electrification.md) ([Electricity Demand Forecasting Methodology, pp. 78–79](../../../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=78)).
# AEMO uses the values to forecast the growth of demand, so the demand schedules already include their effect ([Growth, heating, and cooling](../../demand-components.md#Growth,-heating,-and-cooling)).
# The `WEM` rows are for Western Australia, which is not in the NEM, and in Accelerated Transition they are based on another scenario, Green Energy Exports (`Appliance Uptake Forecasts!B39`).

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
# The table is in `Appliance Uptake Forecasts!B14:AG20`, its title is in `B13:AG13`, and its notes are in `B3:B6`, `B8`, and `B10:B11`.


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
# The table is in `Appliance Uptake Forecasts!B23:AG29`, its title is in `B22:AG22`, and its notes are in `B3:B6`, `B8`, and `B10:B11`.


appliance_uptake_forecasts_residential_appliance_uptake_step_change = parse_table_set(
    "Appliance Uptake Forecasts",
    "Residential appliance uptake forecasts (TWh) — Step Change";
    title_range = "B22:AG22",
    note_ranges = ["B3:B6", "B8:B8", "B10:B11"],
    table_range = "B23:AG29",
)
show_table(appliance_uptake_forecasts_residential_appliance_uptake_step_change)

# ### Residential appliance uptake forecasts (TWh) — Accelerated Transition
#
# The table is in `Appliance Uptake Forecasts!B32:AG38`, its title is in `B31:AG31`, and its notes are in `B3:B6`, `B8`, `B10:B11`, `B38`, and `B39`.


appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition =
    parse_table_set(
        "Appliance Uptake Forecasts",
        "Residential appliance uptake forecasts (TWh) — Accelerated Transition";
        title_range = "B31:AG31",
        note_ranges = ["B3:B6", "B8:B8", "B10:B11", "B38:B38", "B39:B39"],
        table_range = "B32:AG38",
    )
show_table(appliance_uptake_forecasts_residential_appliance_uptake_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
