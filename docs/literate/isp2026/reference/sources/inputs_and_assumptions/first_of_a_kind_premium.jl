#src # NOTE: Purpose: Identify the source selection and meaning of the First-of-a-kind premium worksheet.
# # 2026 ISP: First-of-a-kind premium
#
# ## What this is
#
# `First-of-a-kind premium`. Premiums applied to emerging generation technologies to reflect the tendency of first-of-a-kind installations to exceed estimated costs.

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
# Table set ranges: title `First-of-a-kind premium!B2:D2`; notes `First-of-a-kind premium!B3:D5`; table `First-of-a-kind premium!B7:D11`.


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
