#src # NOTE: Purpose: Identify the source selection and meaning of the Network losses worksheet.
# # 2024 ISP: Network losses
#
# ## What this is
#
# The `Network losses` worksheet gives the equations for the power that is lost on each interconnector and on two flow paths in Queensland, and how the losses are divided between the two ends.
# In the equations, `Qd`, `Nd`, `Vd`, and `Sd` are the demand of Queensland, New South Wales, Victoria, and South Australia (`Network losses!B23`).
# A symbol that ends in `t` is a flow in MW: `NQt` is the flow from New South Wales to Queensland, and `CQ-NQt` is one symbol, the flow from CQ to NQ.
# The equation of an option with the same symbol, such as `CQ-NQ Option 1`, is for the total flow of the flow path after the option is built, although the option has its own row in `Line`.
# The `10-4` and `10-3` in the equations of Terranora, Murraylink, and Basslink are powers of ten, and `(VNt)2` and `P(receive)2` are squares.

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

# ### Existing flow paths
#
# The table is in `Network losses!B7:I20`, its title is in `B5`, and its notes are in `B2:B3`, `B6:I6`, and `B21:I23`.
#
# The note in the row of `CQ-GG` also applies to the four flow paths below it, which have no loss equation.

network_losses_existing_flow_paths = parse_table_set(
    "Network losses",
    "existing flow paths";
    title_range = "B5:B5",
    note_ranges = ["B2:B3", "B6:I6", "B21:I23"],
    table_range = "B7:I20",
)
show_table(network_losses_existing_flow_paths)

# ### Committed anticipated projects
#
# The table is in `Network losses!B27:I31`, its title is in `B25`, and its notes are in `B2:B3`, `B23`, `B26:I26`, and `B32:I34`.
#
# AEMO models Project EnergyConnect as an interconnector from South Australia to New South Wales, with the equation of the row with Note 2 (`Network losses!B34`).
# The two rows with Note 1 are for a model that adds the project to the interconnector between Victoria and South Australia (`Network losses!B33`).

network_losses_committed_anticipated_projects = parse_table_set(
    "Network losses",
    "committed anticipated projects";
    title_range = "B25:B25",
    note_ranges = ["B2:B3", "B23:B23", "B26:I26", "B32:I34"],
    table_range = "B27:I31",
)
show_table(network_losses_committed_anticipated_projects)

# ### Development options
#
# The table is in `Network losses!B38:I105`, its title is in `B36`, and its notes are in `B2:B3`, `B23`, `B37:I37`, and `B107:I117`.
#
# The equations assume that other projects are already built, such as HumeLink for the options of VIC1-NSW1 unless the row says otherwise (`Network losses!B108:B117`).

network_losses_development_options = parse_table_set(
    "Network losses",
    "development options";
    title_range = "B36:B36",
    note_ranges = ["B2:B3", "B23:B23", "B37:I37", "B107:I117"],
    table_range = "B38:I105",
)
show_table(network_losses_development_options)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
