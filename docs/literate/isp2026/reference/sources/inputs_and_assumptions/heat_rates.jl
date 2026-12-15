#src # NOTE: Purpose: Identify the source selection and meaning of the Heat rates worksheet.
# # 2026 ISP: Heat rates
#
# ## What this is
#
# `Heat rates`. Efficiency of conversion of fuel to output for thermal generators.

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

# ### Existing generator heat rates
#
# Table set ranges: title `Heat rates!B7:E7`; notes none; table `Heat rates!B8:E740`.


heat_rates_existing_generator_heat_rates = parse_table_set(
    "Heat rates",
    "Existing generator heat rates";
    title_range = "B7:E7",
    note_ranges = String[],
    table_range = "B8:E740",
)
show_table(heat_rates_existing_generator_heat_rates)

# ### New entrant heat rates
#
# Table set ranges: title `Heat rates!H7:I7`; notes `Heat rates!H30:I31`; table `Heat rates!H8:I29`.


heat_rates_new_entrant_heat_rates = parse_table_set(
    "Heat rates",
    "New entrant heat rates";
    title_range = "H7:I7",
    note_ranges = ["H30:I31"],
    table_range = "H8:I29",
)
show_table(heat_rates_new_entrant_heat_rates)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
