#src # NOTE: Purpose: Identify the source selection and meaning of the CCGT Unit Max Capacity worksheet.
# # 2024 ISP: CCGT Unit Max Capacity
#
# ## What this is
#
# `CCGT Unit Max Capacity`.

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

# ### CCGTs Modelled as separate gas and steam turbines  (Time-Sequential Model)
#
# Text source ranges: title `CCGT Unit Max Capacity!B2:B2`; notes `CCGT Unit Max Capacity!B3:B4`.

ccgt_unit_max_capacity_text_01_title = read_source_range("CCGT Unit Max Capacity", "B2:B2");
ccgt_unit_max_capacity_text_01_notes =
    [read_source_range("CCGT Unit Max Capacity", cell_range) for cell_range in ["B3:B4"]];

# ### CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators
#
# Table set ranges: title `CCGT Unit Max Capacity!B6:B6`; notes `CCGT Unit Max Capacity!B2:B4`; table `CCGT Unit Max Capacity!B7:E23`.

ccgt_unit_max_capacity_existing_generators = parse_table_set(
    "CCGT Unit Max Capacity",
    "CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators";
    title_range = "B6:B6",
    note_ranges = ["B2:B4"],
    table_range = "B7:E23",
)
show_table(ccgt_unit_max_capacity_existing_generators)

# ## How ParseISP uses it
#
# `static`. Read by `ccgt_unit_maximum_capacity`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
