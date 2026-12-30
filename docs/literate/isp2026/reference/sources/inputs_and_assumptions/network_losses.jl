#src # NOTE: Purpose: Identify the source selection and meaning of the Network losses worksheet.
# # 2026 ISP: Network losses
#
# ## What this is
#
# The `Network losses` worksheet gives the equations for the power that is lost on each flow path, and how the losses are divided between its two subregions.
# In the equations, `CQ-NQt` is one symbol, the flow from CQ to NQ, and all flows are in MW (`Network losses!B28`).
# The equation of an option with the same symbol, such as `CQ-NQ Option 4`, is for the total flow of the flow path after the option is built, although the option has its own row in `Line`.
# The `10-4` and `10-3` in the equations of Terranora, Murraylink, and Basslink are powers of ten.
# AEMO used the average demand forecast for FY2029–30 in the equations, so they depend only on the flow (`Network losses!B27`).
# `Demand_icl_poe<poe>_sched` is AEMO's own estimate of interconnector losses, so a model that adds it to demand and also calculates losses from these equations counts the interconnector losses twice ([Choosing demand schedules](../../../../../editions/isp2026-demand-schedules.md#Choosing-demand-schedules)).
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) gives an overview of flow paths, their limits, and upgrade options.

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

# ### Existing flow paths
#
# The table is in `Network losses!B7:J24`, its title is in `B5:J5`, and its notes are in `B2:J3`, `B6:J6`, and `B26:J28`.
#
# The equation of `CNSW-SNW` is for the total flow of the ParseISP lines `CNSW-SNW-NTH` and `CNSW-SNW-STH`.


network_losses_existing_flow_path_loss_equations = parse_table_set(
    "Network losses",
    "Existing flow paths";
    title_range = "B5:J5",
    note_ranges = ["B2:J3", "B6:J6", "B26:J28"],
    table_range = "B7:J24",
)
show_table(network_losses_existing_flow_path_loss_equations)

# ### Committed and anticipated projects
#
# The table is in `Network losses!B33:J34`, its title is in `B30:J30`, and its notes are in `B2:J3` and `B31:J32`.


network_losses_committed_and_anticipated_project_loss_equations = parse_table_set(
    "Network losses",
    "Committed and anticipated projects";
    title_range = "B30:J30",
    note_ranges = ["B2:J3", "B31:J32"],
    table_range = "B33:J34",
)
show_table(network_losses_committed_and_anticipated_project_loss_equations)

# ### Development options
#
# The table is in `Network losses!B39:J88`, its title is in `B36:J36`, and its notes are in `B2:J3` and `B37:J37`.


network_losses_development_option_loss_equations = parse_table_set(
    "Network losses",
    "Development options";
    title_range = "B36:J36",
    note_ranges = ["B2:J3", "B37:J37"],
    table_range = "B39:J88",
)
show_table(network_losses_development_option_loss_equations)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
