#src # NOTE: Purpose: Identify the source selection and meaning of the Maximum capacity worksheet.
# # 2024 ISP: Maximum capacity
#
# ## What this is
#
# `Maximum capacity`. Installed capacity of existing, committed and anticipated generators.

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

# ### Workbook description
#
# Text source ranges: title `Maximum capacity!B2:B2`; notes `Maximum capacity!B3:B5`.

maximum_capacity_description_title = read_source_range("Maximum capacity", "B2:B2");
maximum_capacity_description_notes =
    [read_source_range("Maximum capacity", cell_range) for cell_range in ["B3:B5"]];

# ### Existing generators
#
# Table set ranges: title `Maximum capacity!B7:D7`; notes `Maximum capacity!B261:D263`; table `Maximum capacity!B8:D260`.

maximum_capacity_existing = parse_table_set(
    "Maximum capacity",
    "existing generators";
    title_range = "B7:D7",
    note_ranges = ["B261:D263"],
    table_range = "B8:D260",
)
show_table(maximum_capacity_existing)

# ### Committed projects
#
# Table set ranges: title `Maximum capacity!F7:I7`; notes `Maximum capacity!F36:I36`; table `Maximum capacity!F8:I35`.

maximum_capacity_committed = parse_table_set(
    "Maximum capacity",
    "committed projects";
    title_range = "F7:I7",
    note_ranges = ["F36:I36"],
    table_range = "F8:I35",
)
show_table(maximum_capacity_committed)

# ### Anticipated projects
#
# Table set ranges: title `Maximum capacity!K7:N7`; notes `Maximum capacity!K25:N25`; table `Maximum capacity!K8:N24`.

maximum_capacity_anticipated = parse_table_set(
    "Maximum capacity",
    "anticipated projects";
    title_range = "K7:N7",
    note_ranges = ["K25:N25"],
    table_range = "K8:N24",
)
show_table(maximum_capacity_anticipated)

# ### Existing committed and anticipated batteries
#
# Table set ranges: title `Maximum capacity!P7:U7`; notes `Maximum capacity!P63:U64`; table `Maximum capacity!P8:U62`.

maximum_capacity_batteries = parse_table_set(
    "Maximum capacity",
    "existing committed and anticipated batteries";
    title_range = "P7:U7",
    note_ranges = ["P63:U64"],
    table_range = "P8:U62",
)
show_table(maximum_capacity_batteries)

# ### Generator nameplate capacity — Additional projects
#
# Table set ranges: title `Maximum capacity!W7:AB7`; notes `Maximum capacity!B2:B2`, `Maximum capacity!W22:AB22`; table `Maximum capacity!W8:AB21`.

maximum_capacity_additional = parse_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — Additional projects";
    title_range = "W7:AB7",
    note_ranges = ["B2:B2", "W22:AB22"],
    table_range = "W8:AB21",
)
show_table(maximum_capacity_additional)

# ### Generator nameplate capacity — New generation technologies
#
# Table set ranges: title `Maximum capacity!AD7:AG7`; notes `Maximum capacity!B2:B2`, `Maximum capacity!B5:B5`, `Maximum capacity!AD28:AG28`; table `Maximum capacity!AD8:AG27`.

maximum_capacity_new_technologies = parse_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — New generation technologies";
    title_range = "AD7:AG7",
    note_ranges = ["B2:B2", "B5:B5", "AD28:AG28"],
    table_range = "AD8:AG27",
)
show_table(maximum_capacity_new_technologies)

# ## How ParseISP uses it
#
# `static`. Read by `anticipated_generator_maximum_capacity`, `bess_maximum_capacity`, `committed_generator_maximum_capacity`, `existing_generator_maximum_capacity`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
