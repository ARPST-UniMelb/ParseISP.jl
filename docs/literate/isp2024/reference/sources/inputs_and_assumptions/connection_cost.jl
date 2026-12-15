#src # NOTE: Purpose: Identify the source selection and meaning of the Connection cost worksheet.
# # 2024 ISP: Connection cost
#
# ## What this is
#
# `Connection cost`. Cost to connect different generation technologies.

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

# ### Initial connection costs (\$/kW)
#
# Text source ranges: title `Connection cost!B2:B2`; notes `Connection cost!B3:B4`.

connection_cost_text_01_title = read_source_range("Connection cost", "B2:B2");
connection_cost_text_01_notes =
    [read_source_range("Connection cost", cell_range) for cell_range in ["B3:B4"]];

# ### Initial connection costs (\$/kW) — Connection Costs for Wind and Solar
#
# Table set ranges: title `Connection cost!B6:B6`; notes `Connection cost!B2:B4`, `Connection cost!B53:B56`; table `Connection cost!B7:I51`.

connection_cost_wind_and_solar = parse_table_set(
    "Connection cost",
    "Initial connection costs (\\\$/kW) — Connection Costs for Wind and Solar";
    title_range = "B6:B6",
    note_ranges = ["B2:B4", "B53:B56"],
    table_range = "B7:I51",
)
show_table(connection_cost_wind_and_solar)

# ### Source notes 2
#
# Text source ranges: title `Connection cost!B53:B53`; notes `Connection cost!B54:B56`.

connection_cost_text_02_title = read_source_range("Connection cost", "B53:B53");
connection_cost_text_02_notes =
    [read_source_range("Connection cost", cell_range) for cell_range in ["B54:B56"]];

# ### Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW)
#
# Table set ranges: title `Connection cost!B58:B58`; notes `Connection cost!B2:B4`, `Connection cost!B66:B69`; table `Connection cost!B59:Q64`.

connection_cost_other_generation_regional = parse_table_set(
    "Connection cost",
    "Initial connection costs (\\\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\\\$/kW)";
    title_range = "B58:B58",
    note_ranges = ["B2:B4", "B66:B69"],
    table_range = "B59:Q64",
)
show_table(connection_cost_other_generation_regional)

# ### Source notes 3
#
# Text source ranges: title `Connection cost!B66:B66`; notes `Connection cost!B67:B69`.

connection_cost_text_03_title = read_source_range("Connection cost", "B66:B66");
connection_cost_text_03_notes =
    [read_source_range("Connection cost", cell_range) for cell_range in ["B67:B69"]];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
