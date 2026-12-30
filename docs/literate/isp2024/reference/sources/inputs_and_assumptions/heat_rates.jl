#src # NOTE: Purpose: Identify the source selection and meaning of the Heat rates worksheet.
# # 2024 ISP: Heat rates
#
# ## What this is
#
# The `Heat rates` worksheet gives the average fuel use of thermal generators for each MWh generated, at the higher heating value (`Heat rates!B3`).
# At low output, most generators use more fuel per MWh, and [`Affine Heat rates`](affine-heat-rates.md) gives the values for that calculation (`Heat rates!B4`).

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

# ### Existing, committed, anticipated, and additional generators
#
# The table is in `Heat rates!B8:D69`, its title is in `B7:D7`, and its notes are in `B3:B4` and `B70:D73`.

heat_rates_existing_committed_anticipated_and_additional_generators = parse_table_set(
    "Heat rates",
    "existing, committed, anticipated, and additional generators";
    title_range = "B7:D7",
    note_ranges = ["B3:B4", "B70:D73"],
    table_range = "B8:D69",
)
show_table(heat_rates_existing_committed_anticipated_and_additional_generators)

# ### New entrant heat rates
#
# The table is in `Heat rates!F8:G14`, its title is in `F7:G7`, and its notes are in `B3:B4` and `F15:G16`.

heat_rates_new_entrant_heat_rates = parse_table_set(
    "Heat rates",
    "new entrant heat rates";
    title_range = "F7:G7",
    note_ranges = ["B3:B4", "F15:G16"],
    table_range = "F8:G14",
)
show_table(heat_rates_new_entrant_heat_rates)

# ## How ParseISP uses it
#
# `Generator.hrate` contains these values, and [Generator gas consumption](../../../../isp2026/reference/output-tables.md#Generator-gas-consumption) shows how to calculate the fuel use from them.
#
# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
