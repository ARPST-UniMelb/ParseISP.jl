#src # NOTE: Purpose: Identify the source selection and meaning of the Coal and Biomass price worksheet.
# # 2024 ISP: Coal and Biomass price
#
# ## What this is
#
# `Coal and Biomass price`. Coal fuel price for each coal generator.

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

# ### Price-source description
#
# Text source ranges: title `Coal and Biomass price!B2:B2`; notes `Coal and Biomass price!B3:C4`.

coal_and_biomass_price_description_title =
    read_source_range("Coal and Biomass price", "B2:B2");
coal_and_biomass_price_description_notes =
    [read_source_range("Coal and Biomass price", cell_range) for cell_range in ["B3:C4"]];

# ### Consultant scenario mapping from modelling scenario to fuel cost scenario
#
# Table set ranges: title `Coal and Biomass price!H4:K4`; notes none; table `Coal and Biomass price!H5:K6`.

coal_and_biomass_price_mapping = parse_table_set(
    "Coal and Biomass price",
    "consultant scenario mapping from modelling scenario to fuel cost scenario";
    title_range = "H4:K4",
    note_ranges = String[],
    table_range = "H5:K6",
)
show_table(coal_and_biomass_price_mapping)

# ### Modelling-scenario label
#
# Source block: role `helper`; range `Coal and Biomass price!B6:B6`.

coal_and_biomass_price_scenario_label = read_source_range("Coal and Biomass price", "B6:B6");

# ### Coal price (\$/GJ, real 2023 dollars) — Progressive Change
#
# Table set ranges: title `Coal and Biomass price!B8:B8`; notes `Coal and Biomass price!B2:B4`; table `Coal and Biomass price!A9:AI24`.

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
# Table set ranges: title `Coal and Biomass price!B26:B26`; notes `Coal and Biomass price!B2:B4`; table `Coal and Biomass price!A27:AI42`.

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
# Table set ranges: title `Coal and Biomass price!B44:B44`; notes `Coal and Biomass price!B2:B4`; table `Coal and Biomass price!A45:AI60`.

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
# Table set ranges: title `Coal and Biomass price!B63:B63`; notes `Coal and Biomass price!B4:B4`; table `Coal and Biomass price!B64:AI67`.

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
