#src # NOTE: Purpose: Identify the source selection and meaning of the Storage properties worksheet.
# # 2024 ISP: Storage properties
#
# ## What this is
#
# `Storage properties`. [Battery storage to power ratio and round-trip efficiency](../../../analyses/storage-characteristics.md#Source-fields).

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

# ### Battery properties
#
# Table set ranges: title `Storage properties!B2:B2`; notes `Storage properties!B14:B18`; table `Storage properties!B4:H13`.

storage_properties_table_01 = parse_table_set(
    "Storage properties",
    "Battery properties";
    title_range = "B2:B2",
    note_ranges = ["B14:B18"],
    table_range = "B4:H13",
)
show_table(storage_properties_table_01)

# ### Pumped hydro properties
#
# Table set ranges: title `Storage properties!B20:B20`; notes `Storage properties!B27:B31`; table `Storage properties!B22:K26`.

storage_properties_table_02 = parse_table_set(
    "Storage properties",
    "Pumped hydro properties";
    title_range = "B20:B20",
    note_ranges = ["B27:B31"],
    table_range = "B22:K26",
    header_rows = 2,
)
show_table(storage_properties_table_02)

# ## How ParseISP uses it
#
# `static`. Read by `bess_storage_properties`, `pumped_storage_properties`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
