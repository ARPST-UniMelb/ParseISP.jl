#src # NOTE: Purpose: Identify the source selection and meaning of the Generation limits worksheet.
# # 2024 ISP: Generation limits
#
# ## What this is
#
# The `Generation limits` worksheet gives the minimum stable level of each existing coal unit, from AEMO's analysis of past generation and operation (`Generation limits!B4`).
# [`GPG Min Stable Level`](gpg-min-stable-level.md) gives the levels of gas units (`Generation limits!B5`).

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

# ### Coal minimum stable level
#
# The table is in `Generation limits!B8:D52`, and its title is in `B7`.

generation_limits_table_01 = parse_table_set(
    "Generation limits",
    "Coal minimum stable level";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:D52",
)
show_table(generation_limits_table_01)

# ## How ParseISP uses it
#
# ParseISP writes the levels to `Generator.pmin`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
