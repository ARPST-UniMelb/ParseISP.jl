#src # NOTE: Purpose: Identify the source selection and meaning of the Affine Heat rates worksheet.
# # 2024 ISP: Affine Heat rates
#
# ## What this is
#
# The `Affine Heat rates` worksheet divides the fuel use of each thermal unit into two parts, at the higher heating value (`Affine Heat rates!B3`).
# The no-load heat input applies in every hour that the unit is online, and the marginal heat rate applies to each MWh that it generates.
# A unit with a no-load heat input therefore uses more fuel per MWh at low output than at full output, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) gives the formula.
# For the steam turbine of a combined-cycle station, the marginal heat rate is for exhaust heat from the gas turbines, and not for fuel (`Affine Heat rates!B4`).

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

# ### Existing affine heat rates
#
# The table is in `Affine Heat rates!B7:F184`, its title is in `B6:F6`, and its notes are in `B3:B4` and `B185:F185`.

affine_heat_rates_existing_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "existing affine heat rates";
    title_range = "B6:F6",
    note_ranges = ["B3:B4", "B185:F185"],
    table_range = "B7:F184",
)
show_table(affine_heat_rates_existing_affine_heat_rates)

# ### New entrant affine heat rates
#
# The table is in `Affine Heat rates!H7:K13`, its title is in `H6:K6`, and its notes are in `B3` and `H14:K14`.

affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "new entrant affine heat rates";
    title_range = "H6:K6",
    note_ranges = ["B3:B3", "H14:K14"],
    table_range = "H7:K13",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)

# ### Committed anticipated affine heat rates
#
# The table is in `Affine Heat rates!B188:F193`, its title is in `B187:F187`, and its notes are in `B3` and `B194:F194`.

affine_heat_rates_committed_anticipated_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "committed anticipated affine heat rates";
    title_range = "B187:F187",
    note_ranges = ["B3:B3", "B194:F194"],
    table_range = "B188:F193",
)
show_table(affine_heat_rates_committed_anticipated_affine_heat_rates)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
