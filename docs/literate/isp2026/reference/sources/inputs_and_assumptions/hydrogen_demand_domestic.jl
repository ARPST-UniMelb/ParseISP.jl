#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen demand - Domestic worksheet.
# # 2026 ISP: Hydrogen demand - Domestic
#
# ## What this is
#
# The `Hydrogen demand - Domestic` worksheet gives the projected additional domestic hydrogen consumption.
# The values leave out existing consumption (`Hydrogen demand - Domestic!B4`) and the hydrogen for green commodities.
# AEMO assumes that electrolysers in REZs make all of this hydrogen (`Hydrogen demand - Domestic!B5`), so its electricity in TWh is the consumption in Mt multiplied by the rate in kWh/kg of [Other hydrogen assumptions](other-hydrogen-assumptions.md).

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

# ### Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum)
#
# The table is in `Hydrogen demand - Domestic!B8:AH53`, its title is in `B2:AH2`, and its notes are in `B3:AH6`.


hydrogen_demand_domestic_domestic_hydrogen_demand = parse_table_set(
    "Hydrogen demand - Domestic",
    "Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55";
    title_range = "B2:AH2",
    note_ranges = ["B3:AH6"],
    table_range = "B8:AH53",
)
show_table(hydrogen_demand_domestic_domestic_hydrogen_demand)


# ## How ParseISP uses it
#
# ParseISP converts this hydrogen to electricity and writes it to `Electrolyser_energy_sched`, in MWh for each month ([Electrolysers and arc furnaces](../../../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)).
# Each month gets a share in proportion to its number of days.
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
