#src # NOTE: Purpose: Identify the source selection and meaning of the Coal and Biomass price worksheet.
# # 2024 ISP: Coal and Biomass price
#
# ## What this is
#
# The `Coal and Biomass price` worksheet gives the coal price of each coal power station and one price for biomass, in real 2023 dollars per GJ.
# AEMO calls the coal prices of Progressive Change `High price`, of Step Change `Central`, and of Green Energy Exports `Low price`.
# The biomass price is AEMO's own assumption, and is the same in every scenario and year (`Coal and Biomass price!B4`).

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

# ### Consultant scenario mapping from modelling scenario to fuel cost scenario
#
# The table is in `Coal and Biomass price!H5:K6`, and its title is in `H4:K4`.

coal_and_biomass_price_mapping = parse_table_set(
    "Coal and Biomass price",
    "consultant scenario mapping from modelling scenario to fuel cost scenario";
    title_range = "H4:K4",
    note_ranges = String[],
    table_range = "H5:K6",
)
show_table(coal_and_biomass_price_mapping)

# ### Coal price (\$/GJ, real 2023 dollars) — Progressive Change
#
# The table is in `Coal and Biomass price!A9:AI24`, its title is in `B8`, and its notes are in `B2:B4`.

coal_and_biomass_price_progressive_change = parse_table_set(
    "Coal and Biomass price",
    "Coal price (\\\$/GJ, real 2023 dollars) — Progressive Change";
    title_range = "B8:B8",
    note_ranges = ["B2:B4"],
    table_range = "A9:AI24",
)
show_table(coal_and_biomass_price_progressive_change)

# ### Coal price (\$/GJ, real 2023 dollars) — Step Change
#
# The table is in `Coal and Biomass price!A27:AI42`, its title is in `B26`, and its notes are in `B2:B4`.

coal_and_biomass_price_step_change = parse_table_set(
    "Coal and Biomass price",
    "Coal price (\\\$/GJ, real 2023 dollars) — Step Change";
    title_range = "B26:B26",
    note_ranges = ["B2:B4"],
    table_range = "A27:AI42",
)
show_table(coal_and_biomass_price_step_change)

# ### Coal price (\$/GJ, real 2023 dollars) — Green Energy Exports
#
# The table is in `Coal and Biomass price!A45:AI60`, its title is in `B44`, and its notes are in `B2:B4`.

coal_and_biomass_price_green_energy_exports = parse_table_set(
    "Coal and Biomass price",
    "Coal price (\\\$/GJ, real 2023 dollars) — Green Energy Exports";
    title_range = "B44:B44",
    note_ranges = ["B2:B4"],
    table_range = "A45:AI60",
)
show_table(coal_and_biomass_price_green_energy_exports)

# ### Biomass price — All scenarios (No updates)
#
# The table is in `Coal and Biomass price!B64:AI67`, its title is in `B63`, and its notes are in `B4`.

coal_and_biomass_price_all_scenarios = parse_table_set(
    "Coal and Biomass price",
    "Biomass price — All scenarios (No updates)";
    title_range = "B63:B63",
    note_ranges = ["B4:B4"],
    table_range = "B64:AI67",
)
show_table(coal_and_biomass_price_all_scenarios)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
