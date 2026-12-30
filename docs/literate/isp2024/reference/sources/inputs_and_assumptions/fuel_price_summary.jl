#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel Price Summary worksheet.
# # 2024 ISP: Fuel Price Summary
#
# ## What this is
#
# The `Fuel Price Summary` worksheet gives the fuel price of each generator in one scenario, calculated from AEMO's price forecasts, in real 2023 dollars per GJ.
# The published workbook selects Green Energy Exports (`Fuel Price Summary!C7`), and [Coal and Biomass price](coal-and-biomass-price.md) and [Gas, Liquid fuel, H2 price](gas-liquid-fuel-h2-price.md) give the prices of all scenarios.
# The prices of gas generators already include the biomethane that AEMO assumes in the gas network, so blending it again counts it twice.
# In FY2041–42, for example, the price of Tallawarra is \$15.93/GJ with biomethane and \$8.99/GJ for natural gas alone.
# The prices of `Kogan Gas` and `SA Hydrogen Turbine` include hydrogen instead of biomethane.
# A price of 0 for hydrogen engines before FY2025–26 means that AEMO gives no hydrogen price for those years.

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

# ### Selected fuel-price scenarios
#
# The table is in `Fuel Price Summary!B7:C10`, and its notes are in `B2:B3`.

fuel_price_summary_selected_scenarios = parse_table_set(
    "Fuel Price Summary",
    "selected fuel-price scenarios";
    title_range = nothing,
    note_ranges = ["B2:B3"],
    table_range = "B7:C10",
)
show_table(fuel_price_summary_selected_scenarios)

# ### Consultant scenario mapping
#
# The table is in `Fuel Price Summary!I7:Q10`.

fuel_price_summary_consultant_mapping = parse_table_set(
    "Fuel Price Summary",
    "consultant scenario mapping";
    title_range = nothing,
    note_ranges = String[],
    table_range = "I7:Q10",
    header_rows = 2,
)
show_table(fuel_price_summary_consultant_mapping)

# ### Fuel Price (\$/GJ) — Existing generators
#
# The table is in `Fuel Price Summary!B13:AL265`, its title is in `B12`, and its notes are in `B2:B3`.

fuel_price_summary_existing_generators = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Existing generators";
    title_range = "B12:B12",
    note_ranges = ["B2:B3"],
    table_range = "B13:AL265",
)
show_table(fuel_price_summary_existing_generators)

# ### Fuel Price (\$/GJ) — Committed generators
#
# The table is in `Fuel Price Summary!B268:AL295`, its title is in `B267`, and its notes are in `B2:B3`.

fuel_price_summary_committed_generators = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Committed generators";
    title_range = "B267:B267",
    note_ranges = ["B2:B3"],
    table_range = "B268:AL295",
)
show_table(fuel_price_summary_committed_generators)

# ### Fuel Price (\$/GJ) — Anticipated projects
#
# The table is in `Fuel Price Summary!B298:AL314`, its title is in `B297`, and its notes are in `B2:B3` and `B315`.

fuel_price_summary_anticipated_projects = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Anticipated projects";
    title_range = "B297:B297",
    note_ranges = ["B2:B3", "B315:B315"],
    table_range = "B298:AL314",
)
show_table(fuel_price_summary_anticipated_projects)

# ### Fuel Price (\$/GJ) — Existing, Committed and Anticipated batteries
#
# The table is in `Fuel Price Summary!B318:AL372`, its title is in `B317`, and its notes are in `B2`.

fuel_price_summary_existing_committed_and_anticipated_batteries = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Existing, Committed and Anticipated batteries";
    title_range = "B317:B317",
    note_ranges = ["B2:B2"],
    table_range = "B318:AL372",
)
show_table(fuel_price_summary_existing_committed_and_anticipated_batteries)

# ### Fuel Price (\$/GJ) — Additional projects
#
# The table is in `Fuel Price Summary!B375:AL388`, its title is in `B374`, and its notes are in `B2` and `B389`.

fuel_price_summary_additional_projects = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — Additional projects";
    title_range = "B374:B374",
    note_ranges = ["B2:B2", "B389:B389"],
    table_range = "B375:AL388",
)
show_table(fuel_price_summary_additional_projects)

# ### Fuel Price (\$/GJ) — New Entrant
#
# The table is in `Fuel Price Summary!B392:AL680`, its title is in `B391`, and its notes are in `B2:B3`.

fuel_price_summary_new_entrant = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — New Entrant";
    title_range = "B391:B391",
    note_ranges = ["B2:B3"],
    table_range = "B392:AL680",
)
show_table(fuel_price_summary_new_entrant)

# ## How ParseISP uses it
#
# ParseISP writes the price of FY2041–42, or of FY2047–48 for new entrants, to `Generator.cfuel`.
# These are the years that AEMO selects in [Existing Gen Data Summary](existing-gen-data-summary.md) and [New Entrant Data Summary](new-entrant-data-summary.md).
# `Generator.cvar` is AEMO's short-run marginal cost, which uses the same price.
# Both columns have one value for all scenarios and years, and [Operating cost](../../../tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the price of another scenario or year.
# `Kogan Gas` has a `cfuel` of 0, so its `cvar` contains no fuel cost ([Fuel prices and outage rates](../../../../../editions/isp2024.md#Fuel-prices-and-outage-rates)).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
