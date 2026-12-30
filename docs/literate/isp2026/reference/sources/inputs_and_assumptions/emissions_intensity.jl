#src # NOTE: Purpose: Identify the source selection and meaning of the Emissions intensity worksheet.
# # 2026 ISP: Emissions intensity
#
# ## What this is
#
# The `Emissions intensity` worksheet gives the Scope 1 emissions of each generator, in kg CO₂-e for each MWh generated.
# The values of gas generators do not include the biomethane that AEMO expects in the gas network (`Emissions intensity!B743`).
# AEMO's ISP model multiplies them by the factor of each scenario and year in [`GPG emissions reduction - BioM`](gpg-emissions-reduction-biom.md).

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

# ### Existing generator emissions intensity
#
# The table is in `Emissions intensity!B8:E734`, its title is in `B4:E4`, and its notes are in `B5:E5` and `B735:E744`.


emissions_intensity_existing_generator_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "Existing generator emissions intensity";
    title_range = "B4:E4",
    note_ranges = ["B5:E5", "B735:E744"],
    table_range = "B8:E734",
)
show_table(emissions_intensity_existing_generator_emissions_intensity)

# ### New entrant emissions intensity
#
# The table is in `Emissions intensity!G8:H29`, its title is in `G4:H4`, and its notes are in `G5:H5`.


emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "New entrant emissions intensity";
    title_range = "G4:H4",
    note_ranges = ["G5:H5"],
    table_range = "G8:H29",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)

# ## How ParseISP uses it
#
# ParseISP writes the values to `Generator.co2`.
# For new gas generators, `Generator.co2` also includes AEMO's biomethane factor for Step Change in FY2033–34.
# [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the emissions of another scenario or year.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
