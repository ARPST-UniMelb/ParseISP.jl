#src # NOTE: Purpose: Identify the source selection and meaning of the Emissions intensity worksheet.
# # 2024 ISP: Emissions intensity
#
# ## What this is
#
# The `Emissions intensity` worksheet gives the Scope 1 emissions of each generator, in kg CO₂-e for each MWh generated.
# The values of gas generators do not include the biomethane that AEMO expects in the gas network (`Emissions intensity!B78`).
# AEMO's ISP model multiplies them by the factor of each scenario and year in [`GPG emissions reduction - BioM`](gpg-emissions-reduction-biom.md).
# `Kogan Gas` and `SA Hydrogen Turbine` have their own factors for hydrogen in [`H2 GPG_emissions reduction`](h2-gpg-emissions-reduction.md) (`Emissions intensity!B79`).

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

# ### Existing emissions intensity
#
# The table is in `Emissions intensity!B7:D73`, its title is in `B4:D4`, and its notes are in `B5:D5` and `B74:D79`.

emissions_intensity_existing_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "existing emissions intensity";
    title_range = "B4:D4",
    note_ranges = ["B5:D5", "B74:D79"],
    table_range = "B7:D73",
)
show_table(emissions_intensity_existing_emissions_intensity)

# ### New entrant emissions intensity
#
# The table is in `Emissions intensity!F7:G26`, its title is in `F4:I4`, and its notes are in `F5:I5` and `F27:I27`.

emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "new entrant emissions intensity";
    title_range = "F4:I4",
    note_ranges = ["F5:I5", "F27:I27"],
    table_range = "F7:G26",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)

# ## How ParseISP uses it
#
# ParseISP writes the values to `Generator.co2`.
# For new gas generators, `Generator.co2` also includes AEMO's biomethane factor for Green Energy Exports in FY2051–52.
# [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) lists the generators whose `co2` needs a correction, and shows how to get the emissions of another scenario or year.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
