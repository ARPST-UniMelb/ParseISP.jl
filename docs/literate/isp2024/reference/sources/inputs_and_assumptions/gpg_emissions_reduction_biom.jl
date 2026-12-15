#src # NOTE: Purpose: Identify the source selection and meaning of the GPG emissions reduction - BioM worksheet.
# # 2024 ISP: GPG emissions reduction - BioM
#
# ## What this is
#
# `GPG emissions reduction - BioM`. Factors projecting emissions reduction from GPG due to blending of biomethane into fuel gas.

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
# Table set ranges: title `GPG emissions reduction - BioM!B2:B2`; notes `GPG emissions reduction - BioM!B3:B6`; table `GPG emissions reduction - BioM!B8:AH11`.

gpg_emissions_reduction_biom_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "Gas fired generation emissions reduction factor from biomethane";
    title_range = "B2:B2",
    note_ranges = ["B3:B6"],
    table_range = "B8:AH11",
)
show_table(gpg_emissions_reduction_biom_factor)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
