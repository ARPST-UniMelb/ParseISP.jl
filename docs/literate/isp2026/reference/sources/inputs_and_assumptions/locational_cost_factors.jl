#src # NOTE: Purpose: Identify the source selection and meaning of the Locational Cost Factors worksheet.
# # 2026 ISP: Locational Cost Factors
#
# ## What this is
#
# The `Locational Cost Factors` worksheet gives the factors that convert the [build cost](build-costs.md) of a new technology in a low-cost zone to its cost in another place (`Locational Cost Factors!B6`).
# The last table gives the factor of each technology, which is the sum of the factors of its cost components, each multiplied by the share of that component in the capital cost (`Locational Cost Factors!B5`).
# In this sum, the factor under `Equipment and installation costs` applies to the equipment share only, because installation has its own column.
# The `O&M costs` factor is for fixed and variable operating costs (`Locational Cost Factors!B79`).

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

# ### Non-pumped-hydro locational cost factors
#
# The table is in `Locational Cost Factors!B10:H75`, its title is in `B9:H9`, and its notes are in `B3`, `K10`, `K52:K53`, and `B76:H80`.


locational_cost_factors_non_pumped_hydro_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Non-pumped-hydro locational cost factors";
    title_range = "B9:H9",
    note_ranges = ["B3:B3", "K10:K10", "K52:K53", "B76:H80"],
    table_range = "B10:H75",
)
show_table(locational_cost_factors_non_pumped_hydro_locational_cost_factors)

# ### Pumped-hydro locational cost factors
#
# The table is in `Locational Cost Factors!B84:I129`, its title is in `B83:I83`, and its notes are in `B3:B4` and `B130:I132`.


locational_cost_factors_pumped_hydro_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Pumped-hydro locational cost factors";
    title_range = "B83:I83",
    note_ranges = ["B3:B4", "B130:I132"],
    table_range = "B84:I129",
)
show_table(locational_cost_factors_pumped_hydro_locational_cost_factors)

# ### Technology cost breakdown ratios
#
# The table is in `Locational Cost Factors!B135:G156`, its title is in `B134:G134`, and its notes are in `B5` and `B157:G158`.


locational_cost_factors_technology_cost_breakdown_ratios = parse_table_set(
    "Locational Cost Factors",
    "Technology cost breakdown ratios";
    title_range = "B134:G134",
    note_ranges = ["B5:B5", "B157:G158"],
    table_range = "B135:G156",
)
show_table(locational_cost_factors_technology_cost_breakdown_ratios)

# ### Technology-specific locational cost factors
#
# The table is in `Locational Cost Factors!B162:X227`, and its title is in `B161:X161`.


locational_cost_factors_technology_specific_locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Technology-specific locational cost factors";
    title_range = "B161:X161",
    note_ranges = String[],
    table_range = "B162:X227",
)
show_table(locational_cost_factors_technology_specific_locational_cost_factors)


# ## How ParseISP uses it
#
# For new thermal units, ParseISP multiplies the base values of [Fixed OPEX](fixed-opex.md) and [Variable OPEX](variable-opex.md) by the factor in the last table, as AEMO does in [New Entrant Data Summary](new-entrant-data-summary.md).
# The results are in `Generator.cfom` and `Generator.cvom`.
# AEMO's note in this worksheet names the `O&M costs` factor for these costs instead (`Locational Cost Factors!B79`).
# For a new CCGT in CQ, the factor is 1.10 in the last table and 1.25 under `O&M costs`.
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
