#src # NOTE: Purpose: Identify the source selection and meaning of the GPG emissions reduction - BioM worksheet.
# # 2026 ISP: GPG emissions reduction - BioM
#
# ## What this is
#
# The `GPG emissions reduction - BioM` worksheet gives the factors for the biomethane that AEMO expects in the gas network.
# AEMO multiplies the emissions of each gas generator in [`Emissions intensity`](emissions-intensity.md) by the factor (`GPG emissions reduction - BioM!B4`).
# The factor is the share of the emissions that remains, so 0.77 for Step Change in FY2049–50 lowers them by 23%.
# Every region has the same factor, because AEMO calculates one ratio of natural gas to biomethane for the whole NEM (`GPG emissions reduction - BioM!B5`).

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

# ### GPG biomethane-blending emissions factor
#
# The table is in `GPG emissions reduction - BioM!B8:AF11`, its title is in `B2:AF2`, and its notes are in `B3:AF6` and `B12:AF12`.


gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "GPG biomethane-blending emissions factor";
    title_range = "B2:AF2",
    note_ranges = ["B3:AF6", "B12:AF12"],
    table_range = "B8:AF11",
)
show_table(gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor)


# ## How ParseISP uses it
#
# For new gas generators, `Generator.co2` already includes the factor for Step Change in FY2033–34, so multiplying it by another factor counts the biomethane twice.
# For existing and planned gas generators, `Generator.co2` does not include a factor.
# [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the emissions of another scenario or year.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
