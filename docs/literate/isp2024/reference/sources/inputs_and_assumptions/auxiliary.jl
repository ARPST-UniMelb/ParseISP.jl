#src # NOTE: Purpose: Identify the source selection and meaning of the Auxiliary worksheet.
# # 2024 ISP: Auxiliary
#
# ## What this is
#
# `Auxiliary`. Auxiliary (self) load for each generator or generator class.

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
# Text source ranges: title `Auxiliary!B2:B2`; notes `Auxiliary!B3:D4`.

auxiliary_overview_title = read_source_range("Auxiliary", "B2:B2");
auxiliary_overview_notes =
    [read_source_range("Auxiliary", cell_range) for cell_range in ["B3:D4"]];

# ### Existing, committed, anticipated, and additional generators auxiliary load
#
# Table set ranges: title `Auxiliary!B7:C7`; notes `Auxiliary!B3:B4`, `Auxiliary!B21:C23`; table `Auxiliary!B8:C20`.

auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "existing, committed, anticipated, and additional generators auxiliary load";
        title_range = "B7:C7",
        note_ranges = ["B3:B4", "B21:C23"],
        table_range = "B8:C20",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
)

# ### New entrant auxiliary load
#
# Table set ranges: title `Auxiliary!E7:F7`; notes `Auxiliary!B3:B4`, `Auxiliary!E28:F32`; table `Auxiliary!E8:F27`.

auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "new entrant auxiliary load";
    title_range = "E7:F7",
    note_ranges = ["B3:B4", "E28:F32"],
    table_range = "E8:F27",
)
show_table(auxiliary_new_entrant_auxiliary_load)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
