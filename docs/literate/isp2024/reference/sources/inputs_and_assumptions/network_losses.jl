#src # NOTE: Purpose: Identify the source selection and meaning of the Network losses worksheet.
# # 2024 ISP: Network losses
#
# ## What this is
#
# `Network losses`. Proportion of interconnector losses applied to regional reference nodes and loss equations.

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

# ### Overview
#
# Text source ranges: title `Network losses!B2:B2`; notes `Network losses!B3:B3`.

network_losses_overview_title = read_source_range("Network losses", "B2:B2");
network_losses_overview_notes =
    [read_source_range("Network losses", cell_range) for cell_range in ["B3:B3"]];

# ### Existing flow paths
#
# Table set ranges: title `Network losses!B5:B5`; notes `Network losses!B2:B3`, `Network losses!B6:I6`, `Network losses!B21:I23`; table `Network losses!B7:I20`.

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
# Table set ranges: title `Network losses!B25:B25`; notes `Network losses!B2:B3`, `Network losses!B23:B23`, `Network losses!B26:I26`, `Network losses!B32:I34`; table `Network losses!B27:I31`.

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
# Table set ranges: title `Network losses!B36:B36`; notes `Network losses!B2:B3`, `Network losses!B23:B23`, `Network losses!B37:I37`, `Network losses!B107:I117`; table `Network losses!B38:I105`.

network_losses_development_options = parse_table_set(
    "Network losses",
    "development options";
    title_range = "B36:B36",
    note_ranges = ["B2:B3", "B23:B23", "B37:I37", "B107:I117"],
    table_range = "B38:I105",
)
show_table(network_losses_development_options)

# ### Equation notation
#
# Text source ranges: title `Network losses!B107:B107`; notes `Network losses!B108:B117`.

network_losses_equation_notation_title = read_source_range("Network losses", "B107:B107");
network_losses_equation_notation_notes =
    [read_source_range("Network losses", cell_range) for cell_range in ["B108:B117"]];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
