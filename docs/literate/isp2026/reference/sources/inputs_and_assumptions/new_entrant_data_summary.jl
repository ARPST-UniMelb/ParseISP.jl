#src # NOTE: Purpose: Identify the source selection and meaning of the New Entrant Data Summary worksheet.
# # 2026 ISP: New Entrant Data Summary
#
# ## What this is
#
# The `New Entrant Data Summary` worksheet summarises the location, technical data, and costs of each new generation and storage option, calculated from other worksheets.
# The build cost, the fuel price, and the emissions are for Step Change, but each for a different year, which the header gives, and the WACC is for Accelerated Transition.
# The operating costs, the build cost, the connection cost, and the system strength cost already include the factor in the column `Locational Cost Factors`, so multiplying them by it again counts it twice.
# Only the build cost of `BOTN - Cethana - 20h` does not include it.
# The build cost is also reduced by the auxiliary load, so it is lower than the cost in [Build costs](build-costs.md) multiplied by the factor.
# The emissions of gas generators already include the biomethane factor.
# The outage rates and the WACC are fractions although their headers say `%`, so 0.08 is 8%.
# The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).
# [Existing generation and storage](../../../../shared/source-material/existing-generation-and-storage.md) explains the subject and how ParseISP uses it.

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

# ### New entrant data summary
#
# The table is in `New Entrant Data Summary!B9:BB535`, its title is in `B3:BB3`, and its notes are in `B4:BB5`.


new_entrant_data_summary_new_entrant_data_summary = parse_table_set(
    "New Entrant Data Summary",
    "New entrant data summary";
    title_range = "B3:BB3",
    note_ranges = ["B4:BB5"],
    table_range = "B9:BB535",
    header_rows = 3,
)
show_table(new_entrant_data_summary_new_entrant_data_summary)


# ## How ParseISP uses it
#
# For new thermal generators, `Generator` contains the operating costs and three technical values of this summary.
# The costs are the fuel price in `cfuel`, the `SRMC` in `cvar`, the `VOM` in `cvom`, and the `FOM` in `cfom` (in \$/MW per year).
# The technical values are the emissions in `co2`, the heat rate in `hrate`, and the auxiliary load in `aux`.
# In every scenario and year, `cfuel` is therefore the Step Change price of FY2025–26, and the `co2` of gas generators includes the biomethane factor of that scenario for FY2033–34 ([Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs)).

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
