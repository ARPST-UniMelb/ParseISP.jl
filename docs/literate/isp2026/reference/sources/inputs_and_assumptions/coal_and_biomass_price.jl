#src # NOTE: Purpose: Identify the source selection and meaning of the Coal and Biomass price worksheet.
# # 2026 ISP: Coal and Biomass price
#
# ## What this is
#
# The `Coal and Biomass price` worksheet gives the coal price of each coal power station and one price for biomass, in real June 2025 dollars per GJ.
# The biomass price is AEMO's own assumption, and is the same in every scenario and year (`Coal and Biomass price!B4`).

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
# The table is in `Coal and Biomass price!B9:AG54`, its title is in `B8:AG8`, and its notes are in `B2:B3`.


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
# The table is in `Coal and Biomass price!B58:AG61`, its title is in `B57:AG57`, and its notes are in `B4`.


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
