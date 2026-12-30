#src # NOTE: Purpose: Identify the source selection and meaning of the Flow path augmentation options worksheet.
# # 2026 ISP: Flow path augmentation options
#
# ## What this is
#
# The `Flow path augmentation options` worksheet gives the projects that can raise the transfer limits between subregions, with their cost and lead time.
# Each increase adds to the limits in [Network capability](network-capability.md) (`Flow path augmentation options!B5`).
# The costs are in millions of real 2025 dollars, and AEMO assumes an operation and maintenance cost of 1% of the capital cost (`Flow path augmentation options!B133`).
# The lead times start at the final 2026 ISP (`Flow path augmentation options!B132`).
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

# ### Options for each flow path
#
# Each table gives the options of one flow path, and an option can need the projects in the column `Pre-requisite options` first.
# The \$1,850 million of `CQ-NQ Option 4` is the full cost, and AEMO models about half of it ([Flow path cost forecasts](flow-path-cost-forecasts.md)).


flow_path_augmentation_options_flow_path_augmentation_options = [
    parse_table_set(
        "Flow path augmentation options",
        "Options for CQ-NQ";
        title_range = "B11:Q11",
        note_ranges = ["B3:Q8"],
        table_range = "B12:Q15",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for CQ-GG";
        title_range = "B17:Q17",
        note_ranges = ["B3:Q8"],
        table_range = "B18:Q23",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for SQ-CQ";
        title_range = "B25:Q25",
        note_ranges = ["B3:Q8"],
        table_range = "B26:Q34",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for NNSW-SQ";
        title_range = "B36:Q36",
        note_ranges = ["B3:Q8"],
        table_range = "B37:Q43",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for CNSW-NNSW";
        title_range = "B45:Q45",
        note_ranges = ["B3:Q8"],
        table_range = "B46:Q51",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for CNSW-SNW";
        title_range = "B53:Q53",
        note_ranges = ["B3:Q8"],
        table_range = "B54:Q65",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for SNSW-CNSW";
        title_range = "B67:Q67",
        note_ranges = ["B3:Q8"],
        table_range = "B68:Q74",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for WNV-SNSW";
        title_range = "B76:Q76",
        note_ranges = ["B3:Q8"],
        table_range = "B77:Q79",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for TAS-SEV";
        title_range = "B81:Q81",
        note_ranges = ["B3:Q8"],
        table_range = "B82:Q86",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for WNV-SESA";
        title_range = "B88:Q88",
        note_ranges = ["B3:Q8"],
        table_range = "B89:Q93",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for SESA-CSA";
        title_range = "B95:Q95",
        note_ranges = ["B3:Q8"],
        table_range = "B96:Q101",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for CSA-NSA";
        title_range = "B103:Q103",
        note_ranges = ["B3:Q8"],
        table_range = "B104:Q110",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for MEL-WNV";
        title_range = "B112:Q112",
        note_ranges = ["B3:Q8"],
        table_range = "B113:Q118",
        header_rows = 2,
        expand_merged_data = true,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Options for SEV-MEL";
        title_range = "B120:Q120",
        note_ranges = ["B3:Q8"],
        table_range = "B121:Q127",
        header_rows = 2,
        expand_merged_data = true,
    ),
]
show_table(flow_path_augmentation_options_flow_path_augmentation_options)

# ## How ParseISP uses it
#
# Each option that raises a limit is a row of `Line`, with its increases in `Line.fwcap` and `Line.rvcap`, and 0 MW where AEMO gives `NA`.
# An option that does not raise a limit, such as `CNSW-SNW Option 2d`, has no row.
# HumeLink also has no row, because the [uplift table](network-capability.md#Committed-project-transfer-capability-uplift) already adds its increase to the SNSW-CNSW line.
# In `Line_fwcap_sched` and `Line_rvcap_sched`, an option [stays at zero capacity until it is built](../../../tutorials/reading-schedules.md#A-step-from-a-network-upgrade).
# [Network augmentations](../../buildout-defaults.md#Network-augmentations) gives the source of the build dates, which depend on the scenario.
# Project Marinus Stage 1 and the New England REZ Network Infrastructure Project (`CNSW-NNSW Option 1`) are the exception, and start on their service date in every scenario.
# An option that the development path does not build stays at 0 MW in every year.
# `SQ-CQ Option 7` adds 685 MW at peak demand and on typical summer days but 250 MW in winter, as in AEMO's PLEXOS models, although the worksheet gives one increase for all seasons.
# `Line.n_tl` and `Line.n_cir` count the lines and circuits that the `Augmentation description` adds between the two subregions ([Line and circuit counts](../../output-tables.md#Line-and-circuit-counts)).

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
