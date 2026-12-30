#src # NOTE: Purpose: Identify the source selection and meaning of the Max Ramp Rates worksheet.
# # 2024 ISP: Max Ramp Rates
#
# ## What this is
#
# The `Max Ramp Rates` worksheet gives the maximum rates at which thermal units can raise and lower their output, for AEMO's time-sequential model.
# The rates of existing coal units come from the 90th percentile of the ramp rates in their bids from April 2020 to March 2023 (`Max Ramp Rates!B3`).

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

# ### Existing maximum ramp rates
#
# The table is in `Max Ramp Rates!B8:F72`, and its title is in `B7:F7`.

max_ramp_rates_existing_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "existing maximum ramp rates";
    title_range = "B7:F7",
    note_ranges = String[],
    table_range = "B8:F72",
)
show_table(max_ramp_rates_existing_maximum_ramp_rates)

# ### New entrant maximum ramp rates
#
# The table is in `Max Ramp Rates!H8:J14`, its title is in `H7:J7`, and its notes are in `B4:B5` and `H15:J15`.

max_ramp_rates_new_entrant_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "new entrant maximum ramp rates";
    title_range = "H7:J7",
    note_ranges = ["B4:B5", "H15:J15"],
    table_range = "H8:J14",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)

# ## How ParseISP uses it
#
# ParseISP writes the rates to `Generator.rup` and `Generator.rdw`.
# AEMO applies the rate of a combined-cycle station to its gas turbines only (`Max Ramp Rates!B4`), and ParseISP also gives it to the steam turbine.
# Other units that the worksheet does not list have 9999 MW/min, because AEMO assumes that their ramp rate does not limit dispatch (`Max Ramp Rates!B5`).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
