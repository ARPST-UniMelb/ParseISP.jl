#src # NOTE: Purpose: Identify the source selection and meaning of the Retirement worksheet.
# # 2026 ISP: Retirement
#
# ## What this is
#
# `Retirement`. Announced and end-of-technical-life generator retirement.
# [Generator reliability and retirement](../../../../shared/source-material/generator-reliability-and-retirement.md) explains the subject and how ParseISP uses it.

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

# ### Expected generator closure years
#
# Table set ranges: title `Retirement!B8:F8`; notes `Retirement!B9:F10`; table `Retirement!B12:F738`.


retirement_expected_generator_closure_years = parse_table_set(
    "Retirement",
    "Expected generator closure years";
    title_range = "B8:F8",
    note_ranges = ["B9:F10"],
    table_range = "B12:F738",
)
show_table(retirement_expected_generator_closure_years)

# ### Generator retirement costs (\$/MW)
#
# Table set ranges: title `Retirement!H8:I8`; notes `Retirement!B6:B6`, `Retirement!H9:I9`, `Retirement!H44:H50`; table `Retirement!H12:I43`.


retirement_generator_retirement_costs = parse_table_set(
    "Retirement",
    "Generator retirement costs (\$/MW)";
    title_range = "H8:I8",
    note_ranges = ["B6:B6", "H9:I9", "H44:H50"],
    table_range = "H12:I43",
)
show_table(retirement_generator_retirement_costs)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
