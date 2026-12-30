#src # NOTE: Purpose: Identify the source selection and meaning of the Retirement worksheet.
# # 2024 ISP: Retirement
#
# ## What this is
#
# The `Retirement` worksheet gives the calendar year in which each generating unit is expected to close, and the retirement cost of each type of generator in \$/MW.
# For a unit without an announced closure, the year is the commissioning date plus the technical life of its technology (`Retirement!B3`).
# AEMO's model can retire a unit earlier (`Retirement!B4`).
# Eraring has 2025, because AEMO's modelling does not include the extension to August 2027 (`Retirement!B461`).
# `QEJP` in the table header stands for the Queensland Energy and Jobs Plan.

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

# ### Expected closure years
#
# The table is in `Retirement!B9:E460`, its title is in `B5:E5`, and its notes are in `B6:E7` and `B461:E461`.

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
# The table is in `Retirement!H9:I16`, its title is in `H5:I5`, and its notes are in `H6:I6`.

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
# The expected closure years show which thermal stations retire within the schedules, and AEMO's 2024 ISP PLEXOS models give the date of each unit in `Generator_n_sched` ([Retirements](../../../../../editions/isp2024-preprocessing.md#Retirements)).
# The DUIDs match the wind and solar farms to their units in the PLEXOS models.
# After a farm retires, `Generator_pmax_sched` no longer uses its trace, and `Generator_capacity_sched` still follows the Core outlook.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
