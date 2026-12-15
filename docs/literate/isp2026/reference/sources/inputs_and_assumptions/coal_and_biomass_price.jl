#src # NOTE: Purpose: Identify the source selection and meaning of the Coal and Biomass price worksheet.
# # 2026 ISP: Coal and Biomass price
#
# ## What this is
#
# `Coal and Biomass price`. Coal fuel price for each coal generator.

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

# ### Coal fuel price (\$/GJ, real Jun 2025 dollars)
#
# Table set ranges: title `Coal and Biomass price!B8:AG8`; notes `Coal and Biomass price!B2:B3`; table `Coal and Biomass price!B9:AG54`.


coal_and_biomass_price_coal_fuel_prices = parse_table_set(
    "Coal and Biomass price",
    "Coal fuel price (\$/GJ, real Jun 2025 dollars)";
    title_range = "B8:AG8",
    note_ranges = ["B2:B3"],
    table_range = "B9:AG54",
)
show_table(coal_and_biomass_price_coal_fuel_prices)

# ### Biomass fuel prices
#
# Table set ranges: title `Coal and Biomass price!B57:AG57`; notes `Coal and Biomass price!B4:B4`; table `Coal and Biomass price!B58:AG61`.


coal_and_biomass_price_biomass_fuel_prices = parse_table_set(
    "Coal and Biomass price",
    "Biomass fuel prices";
    title_range = "B57:AG57",
    note_ranges = ["B4:B4"],
    table_range = "B58:AG61",
)
show_table(coal_and_biomass_price_biomass_fuel_prices)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
