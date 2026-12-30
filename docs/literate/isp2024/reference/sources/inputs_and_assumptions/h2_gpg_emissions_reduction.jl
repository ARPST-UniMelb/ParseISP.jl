#src # NOTE: Purpose: Identify the source selection and meaning of the H2 GPG_emissions reduction worksheet.
# # 2024 ISP: H2 GPG_emissions reduction
#
# ## What this is
#
# The `H2 GPG_emissions reduction` worksheet gives the emissions factors of `Kogan Gas` and `SA Hydrogen Turbine`, which burn a blend of natural gas and hydrogen.
# AEMO multiplies the emissions of these two generators in [`Emissions intensity`](emissions-intensity.md) by the factor (`H2 GPG_emissions reduction!B4`).
# AEMO assumes zero greenhouse gas emissions from burning hydrogen (`H2 GPG_emissions reduction!B6`), so a factor of 1 represents natural gas alone and 0 represents hydrogen alone.
# `Generator.co2` of both generators is for natural gas only, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to apply the factor.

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

# ### Gas fired generation emissions reduction factor from hydrogen — Kogan Gas
#
# The table is in `H2 GPG_emissions reduction !A8:AH11`, its title is in `B2`, and its notes are in `B3:B7`.

h2_gpg_emissions_reduction_kogan_gas = parse_table_set(
    "H2 GPG_emissions reduction ",
    "Gas fired generation emissions reduction factor from hydrogen — Kogan Gas";
    title_range = "B2:B2",
    note_ranges = ["B3:B7"],
    table_range = "A8:AH11",
)
show_table(h2_gpg_emissions_reduction_kogan_gas)

# ### Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine
#
# The table is in `H2 GPG_emissions reduction !A15:AH18`, its title is in `B2`, and its notes are in `B3:B7`.

h2_gpg_emissions_reduction_sa_hydrogen_turbine = parse_table_set(
    "H2 GPG_emissions reduction ",
    "Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine";
    title_range = "B2:B2",
    note_ranges = ["B3:B7"],
    table_range = "A15:AH18",
)
show_table(h2_gpg_emissions_reduction_sa_hydrogen_turbine)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
