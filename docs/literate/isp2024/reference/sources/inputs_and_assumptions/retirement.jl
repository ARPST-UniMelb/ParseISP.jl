#src # NOTE: Purpose: Identify the source selection and meaning of the Retirement worksheet.
# # 2024 ISP: Retirement
#
# ## What this is
#
# `Retirement`. Expected closure years (calendar year; generator units used in ISP 2024 modelling).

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
# Text source ranges: title `Retirement!B2:I2`; notes `Retirement!B3:I4`.

retirement_description_title = read_source_range("Retirement", "B2:I2");
retirement_description_notes =
    [read_source_range("Retirement", cell_range) for cell_range in ["B3:I4"]];

# ### Expected closure years
#
# Table set ranges: title `Retirement!B5:E5`; notes `Retirement!B6:E7`, `Retirement!B461:E461`; table `Retirement!B9:E460`.

retirement_closure_years = parse_table_set(
    "Retirement",
    "expected closure years";
    title_range = "B5:E5",
    note_ranges = ["B6:E7", "B461:E461"],
    table_range = "B9:E460",
)
show_table(retirement_closure_years)

# ### Retirement costs
#
# Table set ranges: title `Retirement!H5:I5`; notes `Retirement!H6:I6`; table `Retirement!H9:I16`.

retirement_costs = parse_table_set(
    "Retirement",
    "retirement costs";
    title_range = "H5:I5",
    note_ranges = ["H6:I6"],
    table_range = "H9:I16",
)
show_table(retirement_costs)

# ## How ParseISP uses it
#
# `static`. Read by `generator_retirements`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
