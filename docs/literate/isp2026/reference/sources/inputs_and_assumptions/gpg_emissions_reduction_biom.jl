#src # NOTE: Purpose: Identify the source selection and meaning of the GPG emissions reduction - BioM worksheet.
# # 2026 ISP: GPG emissions reduction - BioM
#
# ## What this is
#
# `GPG emissions reduction - BioM`. Factors projecting emissions reduction from GPG due to blending of biomethane into fuel gas.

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
# Table set ranges: title `GPG emissions reduction - BioM!B2:AF2`; notes `GPG emissions reduction - BioM!B3:AF6`, `GPG emissions reduction - BioM!B12:AF12`; table `GPG emissions reduction - BioM!B8:AF11`.


gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor = parse_table_set(
    "GPG emissions reduction - BioM",
    "GPG biomethane-blending emissions factor";
    title_range = "B2:AF2",
    note_ranges = ["B3:AF6", "B12:AF12"],
    table_range = "B8:AF11",
)
show_table(gpg_emissions_reduction_biom_gpg_biomethane_blending_emissions_factor)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
