#src # NOTE: Purpose: Identify the source selection and meaning of the Locational Cost Factors worksheet.
# # 2024 ISP: Locational Cost Factors
#
# ## What this is
#
# `Locational Cost Factors`. Locational cost factors provide an indication of the variation in new entrants generators cost based on the shift in labour, equipment and shipping/delivery cost between regions.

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
# Text source ranges: title `Locational Cost Factors!B2:B2`; notes `Locational Cost Factors!B3:B8`.

locational_cost_factors_text_01_title =
    read_source_range("Locational Cost Factors", "B2:B2");
locational_cost_factors_text_01_notes =
    [read_source_range("Locational Cost Factors", cell_range) for cell_range in ["B3:B8"]];

# ### Locational cost factors
#
# Table set ranges: title `Locational Cost Factors!B10:B10`; notes `Locational Cost Factors!B27:B30`; table `Locational Cost Factors!B11:G26`.

locational_cost_factors = parse_table_set(
    "Locational Cost Factors",
    "Locational cost factors";
    title_range = "B10:B10",
    note_ranges = ["B27:B30"],
    table_range = "B11:G26",
)
show_table(locational_cost_factors)

# ### Layout artifact
#
# Source block: role `helper`; range `Locational Cost Factors!H13:H13`.

locational_cost_factors_layout_artifact =
    read_source_range("Locational Cost Factors", "H13:H13");

# ### Technology cost breakdown ratios
#
# Table set ranges: title `Locational Cost Factors!B32:B32`; notes `Locational Cost Factors!B49:B50`; table `Locational Cost Factors!B33:F48`.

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
# Table set ranges: title `Locational Cost Factors!B54:B54`; notes `Locational Cost Factors!B6:B6`, `Locational Cost Factors!B83:B84`; table `Locational Cost Factors!B55:U82`.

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
