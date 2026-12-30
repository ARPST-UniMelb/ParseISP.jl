#src # NOTE: Purpose: Identify the source selection and meaning of the Hydrogen monthly profiles worksheet.
# # 2026 ISP: Hydrogen monthly profiles
#
# ## What this is
#
# The `Hydrogen monthly profiles` worksheet gives the share of annual hydrogen consumption in each month, for exports and green commodities.
# The profiles do not apply to domestic hydrogen, which AEMO assumes is not seasonal (`Hydrogen monthly profiles!B4`).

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

# ### NEM monthly hydrogen consumption profiles (%)
#
# The table is in `Hydrogen monthly profiles!B8:AG44`, its title is in `B2:AG2`, and its notes are in `B3:AG6`.


hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles (%)";
    title_range = "B2:AG2",
    note_ranges = ["B3:AG6"],
    table_range = "B8:AG44",
)
show_table(hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles)


# ## How ParseISP uses it
#
# ParseISP uses these monthly shares to divide annual green-commodities hydrogen demand across calendar months in `Electrolyser_energy_sched` ([Monthly hydrogen energy](../../../../../editions/output-data-model.md#Monthly-hydrogen-energy)).
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
