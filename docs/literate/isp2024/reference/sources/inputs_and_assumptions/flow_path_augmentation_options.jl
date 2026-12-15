#src # NOTE: Purpose: Identify the source selection and meaning of the Flow Path Augmentation options worksheet.
# # 2024 ISP: Flow Path Augmentation options
#
# ## What this is
#
# `Flow Path Augmentation options`. Flow path augmentation options (forward/reverse capability increments, MW; indicative cost estimates, \$2023 million; lead times).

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

# ### Flow path augmentation options
#
# Text source ranges: title `Flow Path Augmentation options!B2:J2`; notes `Flow Path Augmentation options!B3:B8`.

flow_path_augmentation_options_text_01_title =
    read_source_range("Flow Path Augmentation options", "B2:J2");
flow_path_augmentation_options_text_01_notes = [
    read_source_range("Flow Path Augmentation options", cell_range) for
    cell_range in ["B3:B8"]
];

# ### Central Queensland (CQ) to North Queensland (NQ)
#
# Table set ranges: title `Flow Path Augmentation options!B10:B10`; notes none; table `Flow Path Augmentation options!B11:O14`.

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
# Table set ranges: title `Flow Path Augmentation options!B17:B17`; notes none; table `Flow Path Augmentation options!B18:O20`.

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
# Table set ranges: title `Flow Path Augmentation options!B22:B22`; notes none; table `Flow Path Augmentation options!B23:O29`.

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
# Table set ranges: title `Flow Path Augmentation options!B31:B31`; notes none; table `Flow Path Augmentation options!B32:O38`.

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
# Table set ranges: title `Flow Path Augmentation options!B40:B40`; notes none; table `Flow Path Augmentation options!B41:O47`.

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
# Table set ranges: title `Flow Path Augmentation options!B49:B49`; notes none; table `Flow Path Augmentation options!B50:O62`.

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
# Table set ranges: title `Flow Path Augmentation options!B64:B64`; notes none; table `Flow Path Augmentation options!B65:O70`.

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
# Table set ranges: title `Flow Path Augmentation options!B72:B72`; notes none; table `Flow Path Augmentation options!B73:O75`.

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
# Table set ranges: title `Flow Path Augmentation options!B77:B77`; notes none; table `Flow Path Augmentation options!B78:O81`.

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
# Table set ranges: title `Flow Path Augmentation options!B84:B84`; notes none; table `Flow Path Augmentation options!B85:O88`.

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
# Table set ranges: title `Flow Path Augmentation options!B91:B91`; notes none; table `Flow Path Augmentation options!B92:O94`.

flow_path_augmentation_options_table_11 = parse_table_set(
    "Flow Path Augmentation options",
    "South East South Australia to Central South Australia";
    title_range = "B91:B91",
    note_ranges = String[],
    table_range = "B92:O94",
    header_rows = 2,
)
show_table(flow_path_augmentation_options_table_11)

# ### Source notes 2
#
# Text source ranges: title `Flow Path Augmentation options!B97:B97`; notes `Flow Path Augmentation options!B98:B109`.

flow_path_augmentation_options_text_02_title =
    read_source_range("Flow Path Augmentation options", "B97:B97");
flow_path_augmentation_options_text_02_notes = [
    read_source_range("Flow Path Augmentation options", cell_range) for
    cell_range in ["B98:B109"]
];

# ### Layout artifact
#
# Source block: role `helper`; range `Flow Path Augmentation options!J1:J1`.

flow_path_augmentation_options_layout_artifact =
    read_source_range("Flow Path Augmentation options", "J1:J1");

# ## How ParseISP uses it
#
# `static`. Read by `flow_path_augmentation_options`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
