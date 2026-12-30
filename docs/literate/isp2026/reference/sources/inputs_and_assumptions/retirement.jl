#src # NOTE: Purpose: Identify the source selection and meaning of the Retirement worksheet.
# # 2026 ISP: Retirement
#
# ## What this is
#
# The `Retirement` worksheet gives the calendar year in which each generating unit is expected to close, and the retirement cost of each type of generator in \$/MW.
# For a unit without an announced closure, the year is the commissioning date plus the technical life of its technology (`Retirement!B4`).
# AEMO's model can retire a unit earlier (`Retirement!B5`).
# For coal units, the retirement costs do not include the cost of replacing the fault level contribution, which is in [`Power System Security`](power-system-security.md) (`Retirement!B6`).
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
# The table is in `Retirement!B12:F738`, its title is in `B8:F8`, and its notes are in `B9:F10`.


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
# The table is in `Retirement!H12:I43`, its title is in `H8:I8`, and its notes are in `B6`, `H9:I9`, and `H44:H50`.


retirement_generator_retirement_costs = parse_table_set(
    "Retirement",
    "Generator retirement costs (\$/MW)";
    title_range = "H8:I8",
    note_ranges = ["B6:B6", "H9:I9", "H44:H50"],
    table_range = "H12:I43",
)
show_table(retirement_generator_retirement_costs)


# ## How ParseISP uses it
#
# The expected closure years show which stations retire within the schedules when the Core outlook does not list them.
# AEMO's 2026 ISP PLEXOS models give the date of each unit in `Generator_n_sched` ([Retirements](../../../../../editions/isp2026-preprocessing.md#Retirements)).
# After a wind or solar farm retires, `Generator_pmax_sched` no longer uses its trace, and `Generator_capacity_sched` still follows the Core outlook.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
