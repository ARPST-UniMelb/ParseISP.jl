#src # NOTE: Purpose: Identify the source selection and meaning of the Fuel Price Summary worksheet.
# # 2024 ISP: Fuel Price Summary
#
# ## What this is
#
# `Fuel Price Summary`. Summary (calculated) of generator fuel costs.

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
# Table set ranges: title none; notes `Fuel Price Summary!B2:B3`; table `Fuel Price Summary!B7:C10`.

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
# Table set ranges: title none; notes none; table `Fuel Price Summary!I7:Q10`.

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
# Table set ranges: title `Fuel Price Summary!B12:B12`; notes `Fuel Price Summary!B2:B3`; table `Fuel Price Summary!B13:AL265`.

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
# Table set ranges: title `Fuel Price Summary!B267:B267`; notes `Fuel Price Summary!B2:B3`; table `Fuel Price Summary!B268:AL295`.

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
# Table set ranges: title `Fuel Price Summary!B297:B297`; notes `Fuel Price Summary!B2:B3`, `Fuel Price Summary!B315:B315`; table `Fuel Price Summary!B298:AL314`.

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
# Table set ranges: title `Fuel Price Summary!B317:B317`; notes `Fuel Price Summary!B2:B2`; table `Fuel Price Summary!B318:AL372`.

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
# Table set ranges: title `Fuel Price Summary!B374:B374`; notes `Fuel Price Summary!B2:B2`, `Fuel Price Summary!B389:B389`; table `Fuel Price Summary!B375:AL388`.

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
# Table set ranges: title `Fuel Price Summary!B391:B391`; notes `Fuel Price Summary!B2:B3`; table `Fuel Price Summary!B392:AL680`.

fuel_price_summary_new_entrant = parse_table_set(
    "Fuel Price Summary",
    "Fuel Price (\\\$/GJ) — New Entrant";
    title_range = "B391:B391",
    note_ranges = ["B2:B3"],
    table_range = "B392:AL680",
)
show_table(fuel_price_summary_new_entrant)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
