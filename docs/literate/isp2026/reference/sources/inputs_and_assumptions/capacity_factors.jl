#src # NOTE: Purpose: Identify the source selection and meaning of the Capacity Factors worksheet.
# # 2026 ISP: Capacity Factors
#
# ## What this is
#
# The `Capacity Factors` worksheet gives approximate capacity factors of new solar and wind farms, based on the quality of the sun and wind.
# The factors do not depend on the year in which a farm is built, because AEMO does not model better technology or a decline as the best sites are used (`Capacity Factors!B4`).
# A technology has no values in the zones where its build limit is 0 MW (`Capacity Factors!B5`).
# [Solar and wind by reference year](../../../analyses/solar-and-wind-by-reference-year.md) compares the reference years in AEMO's traces.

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

# ### Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year
#
# The table is in `Capacity Factors !B7:V214`, its title is in `B2:V2`, and its notes are in `B3:V5`.


capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology =
    parse_table_set(
        "Capacity Factors ",
        "Capacity Factors, New renewable capacity factors by REZ or subregion, technology and reference year";
        title_range = "B2:V2",
        note_ranges = ["B3:V5"],
        table_range = "B7:V214",
    )
show_table(
    capacity_factors_new_renewable_capacity_factors_by_rez_or_subregion_and_technology,
)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
