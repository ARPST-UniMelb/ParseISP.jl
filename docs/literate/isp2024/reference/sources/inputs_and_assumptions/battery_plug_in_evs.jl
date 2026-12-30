#src # NOTE: Purpose: Identify the source selection and meaning of the Battery & Plug-in EVs worksheet.
# # 2024 ISP: Battery & Plug-in EVs
#
# ## What this is
#
# The `Battery & Plug-in EVs` worksheet gives the number of battery and plug-in hybrid electric vehicles in use, and the electricity that they use for driving.
# The demand schedules already contain this electricity, because the charging is "already accounted for in AEMO's forecast demand traces" ([2023 ISP Methodology, p. 35](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=35)).
# [`Sub-regional demand allocation`](sub-regional-demand-allocation.md) gives each subregion's share of this electricity.
# The `DEM_<subregion>_EV` rows of `DER` come from the 2023 IASR EV workbook, which divides the forecast by vehicle type and charging type ([Demand-side participation, EVs, and rooftop PV](../../../../../editions/isp2024.md#Demand-side-participation,-EVs,-and-rooftop-PV)).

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

# ### Consultant forecast mapping
#
# The table is in `Battery & Plug-in EVs!B8:E9`, and its title is in `B7`.

battery_and_plug_in_evs_consultant_forecast_mapping = parse_table_set(
    "Battery & Plug-in EVs",
    "Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(battery_and_plug_in_evs_consultant_forecast_mapping)

# ### Aggregated BEV and PHEV (Energy, GWh) — Progressive Change
#
# The table is in `Battery & Plug-in EVs!B15:AH20`, its title is in `B14`, and its notes are in `P2:Q2`, `B3:B4`, and `B11:B12`.

battery_and_plug_in_evs_energy_progressive_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Progressive Change";
    title_range = "B14:B14",
    note_ranges = ["P2:Q2", "B3:B4", "B11:B12"],
    table_range = "B15:AH20",
)
show_table(battery_and_plug_in_evs_energy_progressive_change)

# ### Aggregated BEV and PHEV (Energy, GWh) — Step Change
#
# The table is in `Battery & Plug-in EVs!B23:AH28`, its title is in `B22`, and its notes are in `P2:Q2`, `B3:B4`, and `B11:B12`.

battery_and_plug_in_evs_energy_step_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Step Change";
    title_range = "B22:B22",
    note_ranges = ["P2:Q2", "B3:B4", "B11:B12"],
    table_range = "B23:AH28",
)
show_table(battery_and_plug_in_evs_energy_step_change)

# ### Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports
#
# The table is in `Battery & Plug-in EVs!B31:AH36`, its title is in `B30`, and its notes are in `P2:Q2`, `B3:B4`, and `B11:B12`.

battery_and_plug_in_evs_energy_green_energy_exports = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports";
    title_range = "B30:B30",
    note_ranges = ["P2:Q2", "B3:B4", "B11:B12"],
    table_range = "B31:AH36",
)
show_table(battery_and_plug_in_evs_energy_green_energy_exports)

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change
#
# The table is in `Battery & Plug-in EVs!B42:AH47`, its title is in `B41`, and its notes are in `P2:Q2`, `B3:B4`, and `B38:B39`.

battery_and_plug_in_evs_uptake_progressive_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change";
    title_range = "B41:B41",
    note_ranges = ["P2:Q2", "B3:B4", "B38:B39"],
    table_range = "B42:AH47",
)
show_table(battery_and_plug_in_evs_uptake_progressive_change)

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change
#
# The table is in `Battery & Plug-in EVs!B50:AH55`, its title is in `B49`, and its notes are in `P2:Q2`, `B3:B4`, and `B38:B39`.

battery_and_plug_in_evs_uptake_step_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change";
    title_range = "B49:B49",
    note_ranges = ["P2:Q2", "B3:B4", "B38:B39"],
    table_range = "B50:AH55",
)
show_table(battery_and_plug_in_evs_uptake_step_change)

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports
#
# The table is in `Battery & Plug-in EVs!B58:AH63`, its title is in `B57`, and its notes are in `P2:Q2`, `B3:B4`, and `B38:B39`.

battery_and_plug_in_evs_uptake_green_energy_exports = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports";
    title_range = "B57:B57",
    note_ranges = ["P2:Q2", "B3:B4", "B38:B39"],
    table_range = "B58:AH63",
)
show_table(battery_and_plug_in_evs_uptake_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
