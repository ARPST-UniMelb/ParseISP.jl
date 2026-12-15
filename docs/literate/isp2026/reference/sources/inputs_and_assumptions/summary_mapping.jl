#src # NOTE: Purpose: Identify the source selection and meaning of the Summary Mapping worksheet.
# # 2026 ISP: Summary Mapping
#
# ## What this is
#
# `Summary Mapping`. Master look-up table for generator, storage, and electrolyser assets.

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

# ### Existing, committed, and anticipated asset mapping
#
# Table set ranges: title `B2:AF2`; notes `B733:AF733`; table `B4:AF732`.


summary_mapping_existing_committed_and_anticipated_asset_mapping = parse_table_set(
    "Summary Mapping",
    "Existing, committed, and anticipated asset mapping";
    title_range = "B2:AF2",
    note_ranges = ["B733:AF733"],
    table_range = "B4:AF732",
    header_rows = 3,
    require_first_column = true,
)
show_table(summary_mapping_existing_committed_and_anticipated_asset_mapping)

# ### Consumer energy resource mapping
#
# Table set ranges: title `B734:AF734`; notes none; data `B737:AF786` with shared header `B4:AF6`.


summary_mapping_consumer_energy_resource_mapping = parse_table_set(
    "Summary Mapping",
    "Consumer energy resource mapping";
    title_range = "B734:AF734",
    note_ranges = String[],
    table_range = "B737:AF786",
    header_rows = 3,
    shared_header_range = "B4:AF6",
    require_first_column = true,
)
show_table(summary_mapping_consumer_energy_resource_mapping)

# ### New entrant asset mapping
#
# Table set ranges: title `B790:AF790`; notes none; data `B793:AF1316` with shared header `B4:AF6`.


summary_mapping_new_entrant_asset_mapping = parse_table_set(
    "Summary Mapping",
    "New entrant asset mapping";
    title_range = "B790:AF790",
    note_ranges = String[],
    table_range = "B793:AF1316",
    header_rows = 3,
    shared_header_range = "B4:AF6",
    require_first_column = true,
)
show_table(summary_mapping_new_entrant_asset_mapping)

# ### New entrant electrolyser mapping
#
# Table set ranges: title `B1319:AF1319`; notes none; data `B1322:AF1381` with shared header `B4:AF6`.


summary_mapping_new_entrant_electrolyser_mapping = parse_table_set(
    "Summary Mapping",
    "New entrant electrolyser mapping";
    title_range = "B1319:AF1319",
    note_ranges = String[],
    table_range = "B1322:AF1381",
    header_rows = 3,
    shared_header_range = "B4:AF6",
    require_first_column = true,
)
show_table(summary_mapping_new_entrant_electrolyser_mapping)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_generator_summary_mapping`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
