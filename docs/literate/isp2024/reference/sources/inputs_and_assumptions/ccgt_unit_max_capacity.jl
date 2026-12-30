#src # NOTE: Purpose: Identify the source selection and meaning of the CCGT Unit Max Capacity worksheet.
# # 2024 ISP: CCGT Unit Max Capacity
#
# ## What this is
#
# The `CCGT Unit Max Capacity` worksheet gives the capacity of each gas turbine and steam turbine in the six combined-cycle stations that AEMO's time-sequential model divides into turbines.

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

# ### CCGTs Modelled as separate gas and steam turbines (Time-Sequential Model) — Existing generators
#
# The table is in `CCGT Unit Max Capacity!B7:E23`, its title is in `B6`, and its notes are in `B2:B4`.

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
# ParseISP writes these capacities to `Generator.capacity` in the rows of the gas turbines (`type` `CCGT-GT`) and the steam turbines (`CCGT-ST`).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
