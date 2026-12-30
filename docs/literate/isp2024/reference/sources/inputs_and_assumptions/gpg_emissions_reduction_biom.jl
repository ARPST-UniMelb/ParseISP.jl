#src # NOTE: Purpose: Identify the source selection and meaning of the GPG emissions reduction - BioM worksheet.
# # 2024 ISP: GPG emissions reduction - BioM
#
# ## What this is
#
# The `GPG emissions reduction - BioM` worksheet gives the factors for the biomethane that AEMO expects in the gas network.
# AEMO multiplies the emissions of each gas generator in [`Emissions intensity`](emissions-intensity.md) by the factor (`GPG emissions reduction - BioM!B4`).
# The factor is the share of the emissions that remains, so 0.46 for Green Energy Exports in FY2051–52 lowers them by 54%.
# Every region has the same factor, because AEMO calculates one ratio of natural gas to biomethane for the whole NEM (`GPG emissions reduction - BioM!B5`).
# `Kogan Gas` and `SA Hydrogen Turbine` have their own factors for hydrogen in [`H2 GPG_emissions reduction`](h2-gpg-emissions-reduction.md).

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

# ### Gas fired generation emissions reduction factor from biomethane
#
# The table is in `GPG emissions reduction - BioM!B8:AH11`, its title is in `B2`, and its notes are in `B3:B6`.

gpg_emissions_reduction_biom_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "Gas fired generation emissions reduction factor from biomethane";
    title_range = "B2:B2",
    note_ranges = ["B3:B6"],
    table_range = "B8:AH11",
)
show_table(gpg_emissions_reduction_biom_factor)

# ## How ParseISP uses it
#
# For new gas generators, `Generator.co2` already includes the factor for Green Energy Exports in FY2051–52, so multiplying it by another factor counts the biomethane twice.
# For existing and planned gas generators, `Generator.co2` does not include a factor.
# [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the emissions of another scenario or year.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
