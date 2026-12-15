#src # NOTE: Purpose: Identify the source selection and meaning of the Maximum capacity worksheet.
# # 2026 ISP: Maximum capacity
#
# ## What this is
#
# `Maximum capacity`. Installed capacity of existing, committed and anticipated generators.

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

# ### Existing, committed, anticipated, and additional generator capacity
#
# Table set ranges: title `Maximum capacity!B9:J9`; notes `Maximum capacity!B737:J750`; table `Maximum capacity!B10:J736`.


maximum_capacity_existing_committed_anticipated_and_additional_generator_capacity =
    parse_table_set(
        "Maximum capacity",
        "Existing, committed, anticipated, and additional generator capacity";
        title_range = "B9:J9",
        note_ranges = ["B737:J750"],
        table_range = "B10:J736",
    )
show_table(
    maximum_capacity_existing_committed_anticipated_and_additional_generator_capacity,
)

# ### New generation technology capacity
#
# Table set ranges: title `Maximum capacity!L9:O9`; notes none; table `Maximum capacity!L10:O31`.


maximum_capacity_new_generation_technology_capacity = parse_table_set(
    "Maximum capacity",
    "New generation technology capacity";
    title_range = "L9:O9",
    note_ranges = String[],
    table_range = "L10:O31",
)
show_table(maximum_capacity_new_generation_technology_capacity)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_generator_maximum_capacity`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
