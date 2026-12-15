#src # NOTE: Purpose: Identify the source selection and meaning of the Marginal Loss Factors worksheet.
# # 2024 ISP: Marginal Loss Factors
#
# ## What this is
#
# `Marginal Loss Factors`. Marginal loss factors for each generator.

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
# Text source ranges: title `Marginal Loss Factors!B2:B2`; notes `Marginal Loss Factors!B3:B4`.

marginal_loss_factors_overview_title = read_source_range("Marginal Loss Factors", "B2:B2");
marginal_loss_factors_overview_notes =
    [read_source_range("Marginal Loss Factors", cell_range) for cell_range in ["B3:B4"]];

# ### Existing generators
#
# Table set ranges: title `Marginal Loss Factors!B7:C7`; notes `Marginal Loss Factors!B3:B3`, `Marginal Loss Factors!B4:B4`; table `Marginal Loss Factors!B8:C260`.

marginal_loss_factors_existing_generators = parse_table_set(
    "Marginal Loss Factors",
    "existing generators";
    title_range = "B7:C7",
    note_ranges = ["B3:B3", "B4:B4"],
    table_range = "B8:C260",
)
show_table(marginal_loss_factors_existing_generators)

# ### Committed projects
#
# Table set ranges: title `Marginal Loss Factors!E7:G7`; notes `Marginal Loss Factors!B3:B3`, `Marginal Loss Factors!E36:G37`; table `Marginal Loss Factors!E8:G35`.

marginal_loss_factors_committed_projects = parse_table_set(
    "Marginal Loss Factors",
    "committed projects";
    title_range = "E7:G7",
    note_ranges = ["B3:B3", "E36:G37"],
    table_range = "E8:G35",
)
show_table(marginal_loss_factors_committed_projects)

# ### Generic new entrants
#
# Table set ranges: title `Marginal Loss Factors!I7:K7`; notes `Marginal Loss Factors!B3:B3`, `Marginal Loss Factors!I104:K104`; table `Marginal Loss Factors!I8:K103`.

marginal_loss_factors_generic_new_entrants = parse_table_set(
    "Marginal Loss Factors",
    "generic new entrants";
    title_range = "I7:K7",
    note_ranges = ["B3:B3", "I104:K104"],
    table_range = "I8:K103",
)
show_table(marginal_loss_factors_generic_new_entrants)

# ### Anticipated projects
#
# Table set ranges: title `Marginal Loss Factors!M7:O7`; notes `Marginal Loss Factors!B3:B3`; table `Marginal Loss Factors!M8:O24`.

marginal_loss_factors_anticipated_projects = parse_table_set(
    "Marginal Loss Factors",
    "anticipated projects";
    title_range = "M7:O7",
    note_ranges = ["B3:B3"],
    table_range = "M8:O24",
)
show_table(marginal_loss_factors_anticipated_projects)

# ### Batteries
#
# Table set ranges: title `Marginal Loss Factors!Q7:S7`; notes `Marginal Loss Factors!B3:B3`, `Marginal Loss Factors!Q63:S63`; table `Marginal Loss Factors!Q8:S62`.

marginal_loss_factors_batteries = parse_table_set(
    "Marginal Loss Factors",
    "batteries";
    title_range = "Q7:S7",
    note_ranges = ["B3:B3", "Q63:S63"],
    table_range = "Q8:S62",
)
show_table(marginal_loss_factors_batteries)

# ### Additional projects
#
# Table set ranges: title `Marginal Loss Factors!U7:X7`; notes `Marginal Loss Factors!B3:B3`, `Marginal Loss Factors!U22:X22`; table `Marginal Loss Factors!U8:X21`.

marginal_loss_factors_additional_projects = parse_table_set(
    "Marginal Loss Factors",
    "additional projects";
    title_range = "U7:X7",
    note_ranges = ["B3:B3", "U22:X22"],
    table_range = "U8:X21",
)
show_table(marginal_loss_factors_additional_projects)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
