#src # NOTE: Purpose: Identify the source selection and meaning of the Costs Summary - PEM worksheet.
# # 2024 ISP: Costs Summary - PEM
#
# ## What this is
#
# `Costs Summary - PEM`.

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

# ### Locational Cost Factors - Hydrogen Technologies
#
# Text source ranges: title `Costs Summary - PEM!B2:B2`; notes `Costs Summary - PEM!B3:B6`.

costs_summary_pem_text_01_title = read_source_range("Costs Summary - PEM", "B2:B2");
costs_summary_pem_text_01_notes =
    [read_source_range("Costs Summary - PEM", cell_range) for cell_range in ["B3:B6"]];

# ### Locational cost factors
#
# Table set ranges: title `Costs Summary - PEM!B8:B8`; notes `Costs Summary - PEM!B25:B27`; table `Costs Summary - PEM!B9:F24`.

costs_summary_pem_locational_cost_factors = parse_table_set(
    "Costs Summary - PEM",
    "Locational cost factors";
    title_range = "B8:B8",
    note_ranges = ["B25:B27"],
    table_range = "B9:F24",
)
show_table(costs_summary_pem_locational_cost_factors)

# ### Technology cost breakdown ratios
#
# Table set ranges: title `Costs Summary - PEM!B35:B35`; notes `Costs Summary - PEM!B38:B39`; table `Costs Summary - PEM!B36:F37`.

costs_summary_pem_technology_cost_breakdown_ratios = parse_table_set(
    "Costs Summary - PEM",
    "Technology cost breakdown ratios";
    title_range = "B35:B35",
    note_ranges = ["B38:B39"],
    table_range = "B36:F37",
)
show_table(costs_summary_pem_technology_cost_breakdown_ratios)

# ### Technology-specific locational cost factors
#
# Table set ranges: title `Costs Summary - PEM!B42:B42`; notes `Costs Summary - PEM!B5:B5`, `Costs Summary - PEM!C43:C43`; table `Costs Summary - PEM!B44:C50`.

costs_summary_pem_technology_specific_locational_cost_factors = parse_table_set(
    "Costs Summary - PEM",
    "Technology-specific locational cost factors";
    title_range = "B42:B42",
    note_ranges = ["B5:B5", "C43:C43"],
    table_range = "B44:C50",
)
show_table(costs_summary_pem_technology_specific_locational_cost_factors)

# ### Hydrogen technology build costs, after application of locational cost factors (\$/kW) — technology and scenario drop-down selection
#
# Table set ranges: title `Costs Summary - PEM!B52:B52`; notes `Costs Summary - PEM!B53:B55`; table `Costs Summary - PEM!B58:C59`.

costs_summary_pem_build_cost_selection = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology build costs, after application of locational cost factors (\\\$/kW) — technology and scenario drop-down selection";
    title_range = "B52:B52",
    note_ranges = ["B53:B55"],
    table_range = "B58:C59",
)
show_table(costs_summary_pem_build_cost_selection)

# ### Hydrogen technology build costs, after application of locational cost factors (\$/kW) — build costs by location for the saved drop-down selection (B59:C59)
#
# Table set ranges: title none; notes none; table `Costs Summary - PEM!B61:AL73`.

costs_summary_pem_build_costs_by_location = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology build costs, after application of locational cost factors (\\\$/kW) — build costs by location for the saved drop-down selection (B59:C59)";
    title_range = nothing,
    note_ranges = String[],
    table_range = "B61:AL73",
)
show_table(costs_summary_pem_build_costs_by_location)

# ### Hydrogen technology Fixed OPEX, after application of locational cost factors (\$/kW/year) — for the saved drop-down selection (B59:C59)
#
# Table set ranges: title `Costs Summary - PEM!B76:B76`; notes `Costs Summary - PEM!B77:B77`, `Costs Summary - PEM!B92:B93`; table `Costs Summary - PEM!B79:AL91`.

costs_summary_pem_fixed_opex = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Fixed OPEX, after application of locational cost factors (\\\$/kW/year) — for the saved drop-down selection (B59:C59)";
    title_range = "B76:B76",
    note_ranges = ["B77:B77", "B92:B93"],
    table_range = "B79:AL91",
)
show_table(costs_summary_pem_fixed_opex)

# ### Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states \$/MWh sent out; column header C98 states \$/kW/year)
#
# Table set ranges: title `Costs Summary - PEM!B96:B96`; notes `Costs Summary - PEM!B101:B103`; table `Costs Summary - PEM!B98:Q100`.

costs_summary_pem_variable_opex = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states \\\$/MWh sent out; column header C98 states \\\$/kW/year)";
    title_range = "B96:B96",
    note_ranges = ["B101:B103"],
    table_range = "B98:Q100",
    header_rows = 2,
)
show_table(costs_summary_pem_variable_opex)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
