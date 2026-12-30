#src # NOTE: Purpose: Identify the source selection and meaning of the Summary Mapping worksheet.
# # 2026 ISP: Summary Mapping
#
# ## What this is
#
# The `Summary Mapping` worksheet lists the identifiers, technology, location, status, and worksheet lookup keys of generators, storage, consumer energy resources, and new entrant electrolysers.
# AEMO's capacity outlook model gave several committed and anticipated batteries the fixed operating cost of another duration, and this worksheet has the corrected durations (`Summary Mapping!C733`).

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
# The table is in `Summary Mapping!B4:AF732`, its title is in `B2:AF2`, and its notes are in `B733:AF733`.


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
# The data is in `Summary Mapping!B737:AF786`, its header is in `B4:AF6`, and its title is in `B734:AF734`.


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
# The data is in `Summary Mapping!B793:AF1316`, its header is in `B4:AF6`, and its title is in `B790:AF790`.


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
# The data is in `Summary Mapping!B1322:AF1381`, its header is in `B4:AF6`, and its title is in `B1319:AF1319`.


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
# The named-asset and new-entrant sections give the identities, locations, and classifications of the assets in `Generator` and `ESS`.
# They also link each asset to its parameter rows in the other worksheets ([Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md)).

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
