#src # NOTE: Purpose: Identify the source selection and meaning of the Max Ramp Rates worksheet.
# # 2026 ISP: Max Ramp Rates
#
# ## What this is
#
# `Max Ramp Rates`. Maximum rates of change for thermal unit output up and down.
# [Generator operating assumptions](../../../../shared/source-material/generator-operation.md) explains the subject and how ParseISP uses it.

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

# ### Existing thermal generator maximum ramp rates
#
# Table set ranges: title `Max Ramp Rates!B7:F7`; notes none; table `Max Ramp Rates!B8:F191`.


max_ramp_rates_existing_thermal_generator_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "Existing thermal generator maximum ramp rates";
    title_range = "B7:F7",
    note_ranges = String[],
    table_range = "B8:F191",
)
show_table(max_ramp_rates_existing_thermal_generator_maximum_ramp_rates)

# ### New entrant maximum ramp rates
#
# Table set ranges: title `Max Ramp Rates!H7:J7`; notes `Max Ramp Rates!H30:J30`; table `Max Ramp Rates!H8:J29`.


max_ramp_rates_new_entrant_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "New entrant maximum ramp rates";
    title_range = "H7:J7",
    note_ranges = ["H30:J30"],
    table_range = "H8:J29",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_generator_max_ramp_rates`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
