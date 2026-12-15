#src # NOTE: Purpose: Identify the source selection and meaning of the Affine Heat rates worksheet.
# # 2026 ISP: Affine Heat rates
#
# ## What this is
#
# `Affine Heat rates`. Heat rate curves for large thermal units.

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

# ### Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)
#
# Table set ranges: title `Affine Heat rates!B6:F6`; notes `Affine Heat rates!B3:B4`, `Affine Heat rates!B191:F192`; table `Affine Heat rates!B7:F190`.


affine_heat_rates_existing_generator_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)";
    title_range = "B6:F6",
    note_ranges = ["B3:B4", "B191:F192"],
    table_range = "B7:F190",
)
show_table(affine_heat_rates_existing_generator_affine_heat_rates)

# ### New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)
#
# Table set ranges: title `Affine Heat rates!H6:K6`; notes `Affine Heat rates!B3:B3`, `Affine Heat rates!H29:K29`; table `Affine Heat rates!H7:K28`.


affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)";
    title_range = "H6:K6",
    note_ranges = ["B3:B3", "H29:K29"],
    table_range = "H7:K28",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
