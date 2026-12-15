#src # NOTE: Purpose: Identify the source selection and meaning of the Affine Heat rates worksheet.
# # 2024 ISP: Affine Heat rates
#
# ## What this is
#
# `Affine Heat rates`. Heat rate curves for large thermal units.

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

# ### Overview
#
# Text source ranges: title `Affine Heat rates!B2:B2`; notes `Affine Heat rates!B3:B4`.

affine_heat_rates_overview_title = read_source_range("Affine Heat rates", "B2:B2");
affine_heat_rates_overview_notes =
    [read_source_range("Affine Heat rates", cell_range) for cell_range in ["B3:B4"]];

# ### Existing affine heat rates
#
# Table set ranges: title `Affine Heat rates!B6:F6`; notes `Affine Heat rates!B3:B4`, `Affine Heat rates!B185:F185`; table `Affine Heat rates!B7:F184`.

affine_heat_rates_existing_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "existing affine heat rates";
    title_range = "B6:F6",
    note_ranges = ["B3:B4", "B185:F185"],
    table_range = "B7:F184",
)
show_table(affine_heat_rates_existing_affine_heat_rates)

# ### New entrant affine heat rates
#
# Table set ranges: title `Affine Heat rates!H6:K6`; notes `Affine Heat rates!B3:B3`, `Affine Heat rates!H14:K14`; table `Affine Heat rates!H7:K13`.

affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "new entrant affine heat rates";
    title_range = "H6:K6",
    note_ranges = ["B3:B3", "H14:K14"],
    table_range = "H7:K13",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)

# ### Committed anticipated affine heat rates
#
# Table set ranges: title `Affine Heat rates!B187:F187`; notes `Affine Heat rates!B3:B3`, `Affine Heat rates!B194:F194`; table `Affine Heat rates!B188:F193`.

affine_heat_rates_committed_anticipated_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "committed anticipated affine heat rates";
    title_range = "B187:F187",
    note_ranges = ["B3:B3", "B194:F194"],
    table_range = "B188:F193",
)
show_table(affine_heat_rates_committed_anticipated_affine_heat_rates)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
