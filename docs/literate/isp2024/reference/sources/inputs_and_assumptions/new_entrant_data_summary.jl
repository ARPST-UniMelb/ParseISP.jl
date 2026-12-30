#src # NOTE: Purpose: Identify the source selection and meaning of the New Entrant Data Summary worksheet.
# # 2024 ISP: New Entrant Data Summary
#
# ## What this is
#
# The `New Entrant Data Summary` worksheet summarises the location, technical data, and costs of each new generation and storage option, calculated from other worksheets.
# The build cost, the fuel price, and the emissions are for Green Energy Exports, but each for a different year, which the header gives.
# The build cost, the `FOM`, and the `VOM` already include the locational cost factor, so multiplying them by the factor again counts it twice.
# The emissions of gas generators already include the biomethane factor of FY2051–52, although the note says that they are for natural gas only (`New Entrant Data Summary!B6`).
# The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).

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

# ### New entrant generators
#
# The table is in `New Entrant Data Summary!B9:X299`, its title is in `B8`, and its notes are in `B3:B6`.

new_entrant_data_summary_generators = parse_table_set(
    "New Entrant Data Summary",
    "New entrant generators";
    title_range = "B8:B8",
    note_ranges = ["B3:B6"],
    table_range = "B9:X299",
    header_rows = 3,
)
show_table(new_entrant_data_summary_generators)

# ## How ParseISP uses it
#
# For new thermal generators, `Generator` contains the operating costs and three technical values of this summary.
# The costs are the fuel price in `cfuel`, the `SRMC` in `cvar`, the `VOM` in `cvom`, and the `FOM` in `cfom` (in \$/MW per year).
# The technical values are the emissions in `co2`, the heat rate in `hrate`, and the auxiliary load in `aux`.
# In every scenario and year, `cfuel` is therefore the Green Energy Exports price of FY2047–48, and the `co2` of gas generators includes the biomethane factor of that scenario for FY2051–52 ([Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs)).
# The `LSPV_<subregion>` and `WIND_<subregion>` rows also have the auxiliary load of new solar and wind farms from this summary.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
