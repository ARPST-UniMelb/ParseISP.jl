#src # NOTE: Purpose: Identify the source selection and meaning of the Elec. Retail Price Indices worksheet.
# # 2026 ISP: Elec. Retail Price Indices
#
# ## What this is
#
# The `Elec. Retail Price Indices` worksheet gives the residential electricity price of the NEM as an index, with FY2024–25 equal to 1.
# The index is an average of the regions, weighted by household consumption (`Elec. Retail Price Indices!B13`).
# AEMO uses the indices to estimate how consumption responds to prices ([2025 IASR, p. 117](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117)), so its demand forecasts already include this response.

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

# ### NEM residential electricity price index
#
# The table is in `Elec. Retail Price Indices!B9:AG12`, its title is in `B8:AG8`, and its notes are in `B3:B6` and `B13`.


elec_retail_price_indices_nem_residential_electricity_price_index = parse_table_set(
    "Elec. Retail Price Indices",
    "NEM residential electricity price index";
    title_range = "B8:AG8",
    note_ranges = ["B3:B6", "B13:B13"],
    table_range = "B9:AG12",
)
show_table(elec_retail_price_indices_nem_residential_electricity_price_index)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
