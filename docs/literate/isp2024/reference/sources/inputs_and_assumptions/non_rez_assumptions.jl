#src # NOTE: Purpose: Identify the source selection and meaning of the Non-REZ Assumptions worksheet.
# # 2024 ISP: Non-REZ Assumptions
#
# ## What this is
#
# `Non-REZ Assumptions`.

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

# ### Non-REZ Connection Assumptions
#
# Text source ranges: title `Non-REZ Assumptions!B2:B2`; notes `Non-REZ Assumptions!B3:B3`.

non_rez_assumptions_text_01_title = read_source_range("Non-REZ Assumptions", "B2:B2");
non_rez_assumptions_text_01_notes =
    [read_source_range("Non-REZ Assumptions", cell_range) for cell_range in ["B3:B3"]];

# ### Candidates for connection of VRE outside REZs
#
# Table set ranges: title `Non-REZ Assumptions!B7:B7`; notes `Non-REZ Assumptions!B2:B3`, `Non-REZ Assumptions!B19:B20`; table `Non-REZ Assumptions!B8:H11`.

non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs = parse_table_set(
    "Non-REZ Assumptions",
    "Candidates for connection of VRE outside REZs";
    title_range = "B7:B7",
    note_ranges = ["B2:B3", "B19:B20"],
    table_range = "B8:H11",
    header_rows = 2,
)
show_table(non_rez_assumptions_candidates_for_connection_of_vre_outside_rezs)

# ### Connection Costs for Wind and Solar outside REZs
#
# Table set ranges: title `Non-REZ Assumptions!B14:B14`; notes `Non-REZ Assumptions!B2:B3`, `Non-REZ Assumptions!B19:B19`, `Non-REZ Assumptions!B21:B21`; table `Non-REZ Assumptions!B15:I17`.

non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs = parse_table_set(
    "Non-REZ Assumptions",
    "Connection Costs for Wind and Solar outside REZs";
    title_range = "B14:B14",
    note_ranges = ["B2:B3", "B19:B19", "B21:B21"],
    table_range = "B15:I17",
)
show_table(non_rez_assumptions_connection_costs_for_wind_and_solar_outside_rezs)

# ### Source notes 2
#
# Text source ranges: title `Non-REZ Assumptions!B19:B19`; notes `Non-REZ Assumptions!B20:B21`.

non_rez_assumptions_text_02_title = read_source_range("Non-REZ Assumptions", "B19:B19");
non_rez_assumptions_text_02_notes =
    [read_source_range("Non-REZ Assumptions", cell_range) for cell_range in ["B20:B21"]];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
