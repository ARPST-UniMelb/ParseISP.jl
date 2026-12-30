#src # NOTE: Purpose: Identify the source selection and meaning of the Flow Path Augmentation options worksheet.
# # 2024 ISP: Flow Path Augmentation options
#
# ## What this is
#
# The `Flow Path Augmentation options` worksheet gives the projects that can raise the transfer limits between subregions, with their cost and lead time.
# Each increase adds to the limits in [Network Capability](network-capability.md) (`Flow Path Augmentation options!B5`).
# The costs are in millions of real 2023 dollars, and AEMO assumes an operation and maintenance cost of 1% of the capital cost (`Flow Path Augmentation options!B102`).
# Most costs have class 5b, and can be 50% too low or too high (`Flow Path Augmentation options!B99`).
# The lead times start at the final 2024 ISP: short is 3 to 5 years, medium is 6 to 7 years, and long is more than 7 years (`Flow Path Augmentation options!B100`).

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

# ### Central Queensland (CQ) to North Queensland (NQ)
#
# The table is in `Flow Path Augmentation options!B11:O14`, and its title is in `B10`.

flow_path_augmentation_options_table_01 = parse_table_set(
    "Flow Path Augmentation options",
    "Central Queensland (CQ) to North Queensland (NQ)";
    title_range = "B10:B10",
    note_ranges = String[],
    table_range = "B11:O14",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_01)

# ### Central Queensland (CQ) to Gladstone Grid (GG)
#
# The table is in `Flow Path Augmentation options!B18:O20`, and its title is in `B17`.

flow_path_augmentation_options_table_02 = parse_table_set(
    "Flow Path Augmentation options",
    "Central Queensland (CQ) to Gladstone Grid (GG)";
    title_range = "B17:B17",
    note_ranges = String[],
    table_range = "B18:O20",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_02)

# ### Southern Queensland (SQ) to Central Queensland (CQ)
#
# The table is in `Flow Path Augmentation options!B23:O29`, and its title is in `B22`.

flow_path_augmentation_options_table_03 = parse_table_set(
    "Flow Path Augmentation options",
    "Southern Queensland (SQ) to Central Queensland (CQ)";
    title_range = "B22:B22",
    note_ranges = String[],
    table_range = "B23:O29",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_03)

# ### Northern NSW (NNSW) to Southern Queensland (SQ)
#
# The table is in `Flow Path Augmentation options!B32:O38`, and its title is in `B31`.
#
# Where a cost has two parts, the cost of the option is the sum of its NSW works and QLD works.

flow_path_augmentation_options_table_04 = parse_table_set(
    "Flow Path Augmentation options",
    "Northern NSW (NNSW) to Southern Queensland (SQ)";
    title_range = "B31:B31",
    note_ranges = String[],
    table_range = "B32:O38",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_04)

# ### Central NSW to Northern NSW
#
# The table is in `Flow Path Augmentation options!B41:O47`, and its title is in `B40`.

flow_path_augmentation_options_table_05 = parse_table_set(
    "Flow Path Augmentation options",
    "Central NSW to Northern NSW";
    title_range = "B40:B40",
    note_ranges = String[],
    table_range = "B41:O47",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_05)

# ### Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW)
#
# The table is in `Flow Path Augmentation options!B50:O62`, and its title is in `B49`.

flow_path_augmentation_options_table_06 = parse_table_set(
    "Flow Path Augmentation options",
    "Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW)";
    title_range = "B49:B49",
    note_ranges = String[],
    table_range = "B50:O62",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_06)

# ### Southern NSW to Central NSW
#
# The table is in `Flow Path Augmentation options!B65:O70`, and its title is in `B64`.

flow_path_augmentation_options_table_07 = parse_table_set(
    "Flow Path Augmentation options",
    "Southern NSW to Central NSW";
    title_range = "B64:B64",
    note_ranges = String[],
    table_range = "B65:O70",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_07)

# ### Victoria to Southern NSW
#
# The table is in `Flow Path Augmentation options!B73:O75`, and its title is in `B72`.

flow_path_augmentation_options_table_08 = parse_table_set(
    "Flow Path Augmentation options",
    "Victoria to Southern NSW";
    title_range = "B72:B72",
    note_ranges = String[],
    table_range = "B73:O75",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_08)

# ### Tasmania to Victoria
#
# The table is in `Flow Path Augmentation options!B78:O81`, and its title is in `B77`.
#
# When Project Marinus is built, AEMO also raises the capacity of hydro generators in Tasmania by 100 MW on the west coast, 150 MW for Tarraleah, and 90 MW for Gordon (`Flow Path Augmentation options!B101`).
# The costs leave out \$267 million for design and approval, which government grants and shareholder funding cover (`Flow Path Augmentation options!B104`).

flow_path_augmentation_options_table_09 = parse_table_set(
    "Flow Path Augmentation options",
    "Tasmania to Victoria";
    title_range = "B77:B77",
    note_ranges = String[],
    table_range = "B78:O81",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_09)

# ### Victoria to South East South Australia
#
# The table is in `Flow Path Augmentation options!B85:O88`, and its title is in `B84`.

flow_path_augmentation_options_table_10 = parse_table_set(
    "Flow Path Augmentation options",
    "Victoria to South East South Australia";
    title_range = "B84:B84",
    note_ranges = String[],
    table_range = "B85:O88",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_10)

# ### South East South Australia to Central South Australia
#
# The table is in `Flow Path Augmentation options!B92:O94`, and its title is in `B91`.

flow_path_augmentation_options_table_11 = parse_table_set(
    "Flow Path Augmentation options",
    "South East South Australia to Central South Australia";
    title_range = "B91:B91",
    note_ranges = String[],
    table_range = "B92:O94",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_11)

# ## How ParseISP uses it
#
# Each option is a row of `Line`, with its increases in `Line.fwcap` and `Line.rvcap`, and 0 MW where AEMO gives `NA`.
# In `Line_fwcap_sched` and `Line_rvcap_sched`, an option [stays at zero capacity until it is built](../../../tutorials/reading-schedules.md#A-step-from-a-network-upgrade).
# The Core outlook gives the financial year in which the development path builds an option in each scenario.
# The option starts on 1 July, unless AEMO's PLEXOS model raises the limits of the flow path on a later day of that financial year.
# An option that the development path does not build stays at 0 MW in every year.
# `SQ-CQ Option 3` and `NNSW–SQ Option 3` are batteries whose cost AEMO does not give, and have `false` in `Line.active` and `Line.investment`.
# `Line.n_tl` and `Line.n_cir` count the lines and circuits that the `Augmentation Description` adds between the two subregions ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
