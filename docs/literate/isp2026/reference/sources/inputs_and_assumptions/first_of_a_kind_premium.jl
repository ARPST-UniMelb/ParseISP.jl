#src # NOTE: Purpose: Identify the source selection and meaning of the First-of-a-kind premium worksheet.
# # 2026 ISP: First-of-a-kind premium
#
# ## What this is
#
# The `First-of-a-kind premium` worksheet gives the extra cost that AEMO adds to the [build cost](build-costs.md) of four emerging technologies, because first projects tend to cost more than estimated (`First-of-a-kind premium!B3`).
# The values are fractions of the build cost, so 0.63 adds 63%.
# The two years in the table are the first years in which AEMO's model builds the technology, and not calendar years:
#
# > "The factors will be applied to the capacity of each relevant technology on the first year they are developed in the modelling, before halving in the second year and finally reducing to zero for all subsequent developments." ([2025 Inputs, Assumptions and Scenarios Report, p. 134](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=134))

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

# ### First-of-a-kind premium factors
#
# The table is in `First-of-a-kind premium!B7:D11`, its title is in `B2:D2`, and its notes are in `B3:D5`.


first_of_a_kind_premium_first_of_a_kind_premium_factors = parse_table_set(
    "First-of-a-kind premium",
    "First-of-a-kind premium factors";
    title_range = "B2:D2",
    note_ranges = ["B3:D5"],
    table_range = "B7:D11",
)
show_table(first_of_a_kind_premium_first_of_a_kind_premium_factors)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
