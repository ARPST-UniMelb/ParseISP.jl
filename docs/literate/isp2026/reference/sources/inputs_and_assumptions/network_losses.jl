#src # NOTE: Purpose: Identify the source selection and meaning of the Network losses worksheet.
# # 2026 ISP: Network losses
#
# ## What this is
#
# `Network losses`. Proportion of interconnector losses applied to regional reference nodes and loss equations.
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.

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

# ### Inter-regional existing flow-path loss equations and regional loss proportions
#
# Table set ranges: title `Network losses!B5:J5`; notes `Network losses!B2:J3`, `Network losses!B6:J6`, `Network losses!B26:J28`; table `Network losses!B7:J24`.


network_losses_existing_flow_path_loss_equations = parse_table_set(
    "Network losses",
    "Inter-regional existing flow-path loss equations and regional loss proportions";
    title_range = "B5:J5",
    note_ranges = ["B2:J3", "B6:J6", "B26:J28"],
    table_range = "B7:J24",
)
show_table(network_losses_existing_flow_path_loss_equations)

# ### Inter-regional committed and anticipated project loss equations and regional loss proportions
#
# Table set ranges: title `Network losses!B30:J30`; notes `Network losses!B2:J3`, `Network losses!B31:J32`; table `Network losses!B33:J34`.


network_losses_committed_and_anticipated_project_loss_equations = parse_table_set(
    "Network losses",
    "Inter-regional committed and anticipated project loss equations and regional loss proportions";
    title_range = "B30:J30",
    note_ranges = ["B2:J3", "B31:J32"],
    table_range = "B33:J34",
)
show_table(network_losses_committed_and_anticipated_project_loss_equations)

# ### Inter-regional development-option loss equations and regional loss proportions
#
# Table set ranges: title `Network losses!B36:J36`; notes `Network losses!B2:J3`, `Network losses!B37:J37`; table `Network losses!B39:J88`.


network_losses_development_option_loss_equations = parse_table_set(
    "Network losses",
    "Inter-regional development-option loss equations and regional loss proportions";
    title_range = "B36:J36",
    note_ranges = ["B2:J3", "B37:J37"],
    table_range = "B39:J88",
)
show_table(network_losses_development_option_loss_equations)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
