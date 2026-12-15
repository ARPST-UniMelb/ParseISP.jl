#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen demand-Export&Commod worksheet.
# # 2026 ISP: Hydrogen demand-Export&Commod
#
# ## What this is
#
# `Hydrogen demand-Export&Commod`. Projections of demand for export hydrogen and green commodities production.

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

# ### Total REZ-based hydrogen export from NEM electrolysers (Mt of H2/annum)
#
# Table set ranges: title `Hydrogen demand-Export&Commod!B2:AH2`; notes `Hydrogen demand-Export&Commod!B3:AH5`; table `Hydrogen demand-Export&Commod!B7:AH52`.


hydrogen_demand_export_and_commod_hydrogen_export_demand = parse_table_set(
    "Hydrogen demand-Export&Commod",
    "Total REZ-based hydrogen export from NEM electrolysers (Mt of H2/annum)";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH5"],
    table_range = "B7:AH52",
)
show_table(hydrogen_demand_export_and_commod_hydrogen_export_demand)

# ### Additional REZ-based hydrogen demand for green commodities (Mt of H2/annum)
#
# Table set ranges: title `Hydrogen demand-Export&Commod!B54:AH54`; notes `Hydrogen demand-Export&Commod!B55:AH58`; table `Hydrogen demand-Export&Commod!B60:AH105`.


hydrogen_demand_export_and_commod_hydrogen_demand_for_green_commodities = parse_table_set(
    "Hydrogen demand-Export&Commod",
    "Additional REZ-based hydrogen demand for green commodities (Mt of H2/annum)";
    title_range = "B54:AH54",
    note_ranges = ["B55:AH58"],
    table_range = "B60:AH105",
)
show_table(hydrogen_demand_export_and_commod_hydrogen_demand_for_green_commodities)

# ### REZ-based Electricity demand for green steel production (TWh/annum)
#
# Table set ranges: title `Hydrogen demand-Export&Commod!B107:AH107`; notes `Hydrogen demand-Export&Commod!B108:AH109`; table `Hydrogen demand-Export&Commod!B111:AH156`.


hydrogen_demand_export_and_commod_electricity_demand_for_green_steel = parse_table_set(
    "Hydrogen demand-Export&Commod",
    "REZ-based Electricity demand for green steel production (TWh/annum)";
    title_range = "B107:AH107",
    note_ranges = ["B108:AH109"],
    table_range = "B111:AH156",
)
show_table(hydrogen_demand_export_and_commod_electricity_demand_for_green_steel)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
