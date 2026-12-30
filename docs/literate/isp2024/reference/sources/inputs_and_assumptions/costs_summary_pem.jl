#src # NOTE: Purpose: Identify the source selection and meaning of the Costs Summary - PEM worksheet.
# # 2024 ISP: Costs Summary - PEM
#
# ## What this is
#
# The `Costs Summary - PEM` worksheet gives the build and operating costs of proton exchange membrane (PEM) electrolysers in each subregion, already multiplied by their locational cost factor.
# AEMO's file has Green Energy Exports selected, so the cost in another scenario is the cost in [Build Costs - PEM](build-costs-pem.md) multiplied by the factor in this worksheet.
# The build costs leave out the grid connection (`Costs Summary - PEM!B53`).
# The fixed operating cost is 3% of the build cost each year (`Costs Summary - PEM!B77`), and AEMO's formula leaves out the share of land and development (`Costs Summary - PEM!G80`).
# An electrolyser keeps the fixed operating cost of the year in which it is built (`Costs Summary - PEM!B77`).
# AEMO's model adds the discounted fixed operating cost over the project life to the build cost, but the build costs in this worksheet do not include it.
# The variable operating cost is 0 because AEMO includes it in the fixed operating cost (`Costs Summary - PEM!B103`).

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

# ### Locational cost factors
#
# The table is in `Costs Summary - PEM!B9:F24`, its title is in `B8`, and its notes are in `B25:B27`.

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
# The table is in `Costs Summary - PEM!B36:F37`, its title is in `B35`, and its notes are in `B38:B39`.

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
# The table is in `Costs Summary - PEM!B43:C50`, its title is in `B42`, and its notes are in `B5`.

costs_summary_pem_technology_specific_locational_cost_factors = parse_table_set(
    "Costs Summary - PEM",
    "Technology-specific locational cost factors";
    title_range = "B42:B42",
    note_ranges = ["B5:B5"],
    table_range = "B43:C50",
)
show_table(costs_summary_pem_technology_specific_locational_cost_factors)

# ### Hydrogen technology build costs, after application of locational cost factors (\$/kW) — technology and scenario drop-down selection
#
# The table is in `Costs Summary - PEM!B58:C59`, its title is in `B52`, and its notes are in `B53:B55`.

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
# The table is in `Costs Summary - PEM!B61:AL73`.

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
# The table is in `Costs Summary - PEM!B79:AL91`, its title is in `B76`, and its notes are in `B77` and `B92:B93`.

costs_summary_pem_fixed_opex = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Fixed OPEX, after application of locational cost factors (\\\$/kW/year) — for the saved drop-down selection (B59:C59)";
    title_range = "B76:B76",
    note_ranges = ["B77:B77", "B92:B93"],
    table_range = "B79:AL91",
)
show_table(costs_summary_pem_fixed_opex)

# ### Hydrogen technology Variable OPEX, after application of locational cost factors
#
# The table is in `Costs Summary - PEM!B98:Q100`, its title is in `B96`, and its notes are in `B101:B103`.

costs_summary_pem_variable_opex = parse_table_set(
    "Costs Summary - PEM",
    "Hydrogen technology Variable OPEX, after application of locational cost factors";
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
