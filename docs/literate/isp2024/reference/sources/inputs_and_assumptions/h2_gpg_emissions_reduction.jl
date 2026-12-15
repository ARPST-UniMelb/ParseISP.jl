#src # NOTE: Purpose: Identify the source selection and meaning of the H2 GPG_emissions reduction worksheet.
# # 2024 ISP: H2 GPG_emissions reduction
#
# ## What this is
#
# `H2 GPG_emissions reduction`.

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
# Table set ranges: title `H2 GPG_emissions reduction !B2:B2`; notes `H2 GPG_emissions reduction !B3:B7`; table `H2 GPG_emissions reduction !A8:AH11`.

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
# Table set ranges: title `H2 GPG_emissions reduction !B2:B2`; notes `H2 GPG_emissions reduction !B3:B7`; table `H2 GPG_emissions reduction !A15:AH18`.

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
