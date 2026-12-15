#src # NOTE: Purpose: Identify the source selection and meaning of the Flow path augmentation options worksheet.
# # 2026 ISP: Flow path augmentation options
#
# ## What this is
#
# `Flow path augmentation options`. Capability, cost and timing for flow path augmentation options.
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
using ParseISP #hide
using DataFrames #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Physical flow-path option tables
#
# Each repeated block is a separate table set with its own local title and two-row table header.


flow_path_augmentation_options_flow_path_augmentation_options = [
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 01";
        title_range = "B11:Q11",
        note_ranges = ["B3:Q8"],
        table_range = "B12:Q15",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 02";
        title_range = "B17:Q17",
        note_ranges = ["B3:Q8"],
        table_range = "B18:Q23",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 03";
        title_range = "B25:Q25",
        note_ranges = ["B3:Q8"],
        table_range = "B26:Q34",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 04";
        title_range = "B36:Q36",
        note_ranges = ["B3:Q8"],
        table_range = "B37:Q43",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 05";
        title_range = "B45:Q45",
        note_ranges = ["B3:Q8"],
        table_range = "B46:Q51",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 06";
        title_range = "B53:Q53",
        note_ranges = ["B3:Q8"],
        table_range = "B54:Q65",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 07";
        title_range = "B67:Q67",
        note_ranges = ["B3:Q8"],
        table_range = "B68:Q74",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 08";
        title_range = "B76:Q76",
        note_ranges = ["B3:Q8"],
        table_range = "B77:Q79",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 09";
        title_range = "B81:Q81",
        note_ranges = ["B3:Q8"],
        table_range = "B82:Q86",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 10";
        title_range = "B88:Q88",
        note_ranges = ["B3:Q8"],
        table_range = "B89:Q93",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 11";
        title_range = "B95:Q95",
        note_ranges = ["B3:Q8"],
        table_range = "B96:Q101",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 12";
        title_range = "B103:Q103",
        note_ranges = ["B3:Q8"],
        table_range = "B104:Q110",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 13";
        title_range = "B112:Q112",
        note_ranges = ["B3:Q8"],
        table_range = "B113:Q118",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 14";
        title_range = "B120:Q120",
        note_ranges = ["B3:Q8"],
        table_range = "B121:Q127",
        header_rows = 2,
        expand_merged_data = true,
    ),
]
show_table(flow_path_augmentation_options_flow_path_augmentation_options)

# ### Reader selection
#
# The option blocks above are read as one window rather than block by block.
# The selection and the option-row total come from the registered `SourceSpec`
# and the parsed blocks themselves.

flow_path_augmentation_options_selection = let
    spec = ParseISP.source_spec(:flow_path_augmentation_options, 2026)
    blocks = flow_path_augmentation_options_flow_path_augmentation_options
    (
        frame -> rename(
            frame,
            Pair.(names(frame), ["Reader selection", "Option blocks", "Option rows"]),
        )
    )(
        DataFrame(
            selection = ["$(spec.worksheet)!$(spec.cell_range)"],
            blocks = [length(blocks)],
            option_rows = [sum(size(block)[1] for block in blocks)],
        ),
    )
end

# ## How ParseISP uses it
#
# `static+schedule`. Read by `read_isp2026_flow_path_augmentation_options`.
#
# Each option with a nonzero direct transfer contribution becomes its own Line, separate
# from every baseline Line. HumeLink, whose increase the [uplift table](network-capability.md#Committed-project-transfer-capability-uplift) already applies to
# the baseline Line, and options with no direct transfer contribution are not represented
# as separate Lines. An option [stays at zero capacity until it is built](../../../tutorials/reading-schedules.md#A-step-from-a-network-upgrade), then takes its
# increase on the build date. Committed and anticipated options in the project timing
# table (Project Marinus Stage 1 and the New England REZ Network Infrastructure Project)
# are built on their service date in every scenario; other options are built when the
# selected Core CDP commissions them. An option the CDP never selects stays zero for the
# whole horizon. SQ-CQ Option 7 adds 685 MW in peak and summer but 250 MW in winter,
# following the 2026 ISP PLEXOS models rather than the same increase in every season.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
