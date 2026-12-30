#src # NOTE: Purpose: Identify the source selection and meaning of the Locational Cost Factors worksheet.
# # 2024 ISP: Locational Cost Factors
#
# ## What this is
#
# The `Locational Cost Factors` worksheet gives the factors that convert the [build cost](build-costs.md) of a new technology in a low-cost zone to its cost in another place (`Locational Cost Factors!B7`).
# The last table gives the factor of each technology, which is the sum of the factors of its cost components, each multiplied by the share of that component in the capital cost (`Locational Cost Factors!B6`).
# [Renewable Energy Zones](renewable-energy-zones.md) gives the cost zone of each REZ (`Locational Cost Factors!B8`).
# Pumped hydro has a factor for each subregion instead, relative to its cost in VIC (`Locational Cost Factors!B84`).
# The `O&M costs` factor is for operating costs (`Locational Cost Factors!B30`), and [Fixed OPEX](fixed-opex.md) and [Variable OPEX](variable-opex.md) already include it.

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
# The table is in `Locational Cost Factors!B11:G26`, its title is in `B10`, and its notes are in `B27:B30`.

locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Locational cost factors";
    title_range = "B10:B10",
    note_ranges = ["B27:B30"],
    table_range = "B11:G26",
)
show_table(locational_cost_factors)

# ### Technology cost breakdown ratios
#
# The table is in `Locational Cost Factors!B33:F48`, its title is in `B32`, and its notes are in `B49:B50`.

locational_cost_factors_technology_cost_breakdown_ratios = parse_table_set(
    "Locational Cost Factors",
    "Technology cost breakdown ratios";
    title_range = "B32:B32",
    note_ranges = ["B49:B50"],
    table_range = "B33:F48",
)
show_table(locational_cost_factors_technology_cost_breakdown_ratios)

# ### Technology-specific locational cost factors
#
# The table is in `Locational Cost Factors!B55:U82`, its title is in `B54`, and its notes are in `B6` and `B83:B84`.

locational_cost_factors_technology_specific = parse_table_set(
    "Locational Cost Factors",
    "Technology-specific locational cost factors";
    title_range = "B54:B54",
    note_ranges = ["B6:B6", "B83:B84"],
    table_range = "B55:U82",
)
show_table(locational_cost_factors_technology_specific)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
