#src # NOTE: Purpose: Identify the source selection and meaning of the Affine Heat rates worksheet.
# # 2026 ISP: Affine Heat rates
#
# ## What this is
#
# The `Affine Heat rates` worksheet divides the fuel use of each thermal unit into two parts, at the higher heating value (`Affine Heat rates!B3`).
# The no-load heat input applies in every hour that the unit is online, and the marginal heat rate applies to each MWh that it generates.
# A unit with a no-load heat input therefore uses more fuel per MWh at low output than at full output, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) gives the formula.
# For the steam turbine of a combined-cycle station, the marginal heat rate is for exhaust heat from the gas turbines, and not for fuel (`Affine Heat rates!B4`).
# The worksheet also labels Newport and Torrens Island B `CCGT - Steam Turbine`, but they are not combined-cycle stations, and their values are for gas ([Gas and steam generators](../../../../../editions/output-data-model.md#Gas-and-steam-generators)).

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

# ### Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)
#
# The table is in `Affine Heat rates!B7:F190`, its title is in `B6:F6`, and its notes are in `B3:B4` and `B191:F192`.


affine_heat_rates_existing_generator_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)";
    title_range = "B6:F6",
    note_ranges = ["B3:B4", "B191:F192"],
    table_range = "B7:F190",
)
show_table(affine_heat_rates_existing_generator_affine_heat_rates)

# ### New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)
#
# The no-load heat input is for one unit of the nominal capacity in this table.
# New large OCGTs and new CCGTs have a larger unit size in [`Maximum capacity`](maximum-capacity.md) and in `Generator`, such as 265 MW instead of 244.3 MW for a large OCGT.
#
# The table is in `Affine Heat rates!H7:K28`, its title is in `H6:K6`, and its notes are in `B3` and `H29:K29`.


affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)";
    title_range = "H6:K6",
    note_ranges = ["B3:B3", "H29:K29"],
    table_range = "H7:K28",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
