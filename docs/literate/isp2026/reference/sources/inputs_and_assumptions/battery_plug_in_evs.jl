#src # NOTE: Purpose: Identify the source selection and meaning of the Battery & Plug-in EVs worksheet.
# # 2026 ISP: Battery & Plug-in EVs
#
# ## What this is
#
# The `Battery & Plug-in EVs` worksheet gives the number of battery and plug-in hybrid electric vehicles in use, and the electricity that they use for driving.
# The electricity is the total of all charging types, and [`BEV_PHEV_Charge_Type (%)`](../iasr_ev/bev-phev-charge-type.md) gives the share of each type.
# The electricity does not include network losses, which AEMO's half-hourly `EV` trace includes ([Network losses](../../demand-components.md#Network-losses)).
# The `WEM` rows are for Western Australia, which is not in the NEM.
# [Electric vehicles](../../../../shared/source-material/electric-vehicles.md) explains the subject and how ParseISP uses it.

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
# The table is in `Battery & Plug-in EVs!B8:E9`, its title is in `B7:E7`, and its notes are in `L2:M2` and `B3:B4`.


battery_and_plug_in_evs_consultant_forecast_mapping = parse_table_set(
    "Battery & Plug-in EVs",
    "Consultant forecast mapping";
    title_range = "B7:E7",
    note_ranges = ["L2:M2", "B3:B4"],
    table_range = "B8:E9",
)
show_table(battery_and_plug_in_evs_consultant_forecast_mapping)

# ### BEV and PHEV energy
#
# The table is in `Battery & Plug-in EVs!B14:AH62`, its title is in `B11:AH11`, and its notes are in `B12:AH12`.


battery_and_plug_in_evs_bev_and_phev_energy = parse_table_set(
    "Battery & Plug-in EVs",
    "BEV and PHEV energy";
    title_range = "B11:AH11",
    note_ranges = ["B12:AH12"],
    table_range = "B14:AH62",
)
show_table(battery_and_plug_in_evs_bev_and_phev_energy)

# ### BEV and PHEV uptake
#
# The table is in `Battery & Plug-in EVs!B67:AH115`, its title is in `B64:AH64`, and its notes are in `B65:AH65`.


battery_and_plug_in_evs_bev_and_phev_uptake = parse_table_set(
    "Battery & Plug-in EVs",
    "BEV and PHEV uptake";
    title_range = "B64:AH64",
    note_ranges = ["B65:AH65"],
    table_range = "B67:AH115",
)
show_table(battery_and_plug_in_evs_bev_and_phev_uptake)

# ## How ParseISP uses it
#
# ParseISP divides AEMO's regional traces of EV charging on static profiles (`EV`) and coordinated EV charging (`EVVPP`) between the subregions of each region in proportion to the electricity in this worksheet ([EV charging by subregion](../../ev-charging-by-subregion.md)).
# The result for `EV` goes to the `DEM_<subregion>_EV` rows of `DER_pred_sched`.
# The result for `EVVPP` goes to `EVVPP_load_poe<poe>_sched`, and ParseISP subtracts it from AEMO's demand to calculate `Demand_load_poe<poe>_sched`.
# `EVVPP_energy_sched` and `EVVPP_lmax_sched` use the same shares.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
