#src # NOTE: Purpose: Identify the source selection and meaning of the Elec. Retail Price Indices worksheet.
# # 2026 ISP: Elec. Retail Price Indices
#
# ## What this is
#
# `Elec. Retail Price Indices`. Provides residential electricity retail price indices relative to the base year.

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
# Provides residential retail price indices by ISP scenario.
#
# Table set ranges: title `Elec. Retail Price Indices!B8:AG8`; notes `Elec. Retail Price Indices!B3:B6`, `Elec. Retail Price Indices!B13:B13`; table `Elec. Retail Price Indices!B9:AG12`.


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
