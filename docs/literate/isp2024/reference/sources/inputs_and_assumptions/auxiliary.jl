#src # NOTE: Purpose: Identify the source selection and meaning of the Auxiliary worksheet.
# # 2024 ISP: Auxiliary
#
# ## What this is
#
# The `Auxiliary` worksheet gives the auxiliary load of each type of generator, which is the electricity that a power station uses on site.
# The worksheet labels the rates as a percentage of nameplate capacity, but AEMO's PLEXOS models apply them to the electricity generated ([Generator auxiliary load](../../../../isp2026/reference/output-tables.md#Generator-auxiliary-load)).
# Batteries have a rate of 0 because their round-trip efficiency already includes the auxiliary load (`Auxiliary!E31`).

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

# ### Existing, committed, anticipated, and additional generators auxiliary load
#
# The table is in `Auxiliary!B8:C20`, its title is in `B7:C7`, and its notes are in `B3:B4` and `B21:C23`.

auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "existing, committed, anticipated, and additional generators auxiliary load";
        title_range = "B7:C7",
        note_ranges = ["B3:B4", "B21:C23"],
        table_range = "B8:C20",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load;
    max_rows = 12,
)

# ### New entrant auxiliary load
#
# The table is in `Auxiliary!E8:F27`, its title is in `E7:F7`, and its notes are in `B3:B4` and `E28:F32`.

auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "new entrant auxiliary load";
    title_range = "E7:F7",
    note_ranges = ["B3:B4", "E28:F32"],
    table_range = "E8:F27",
)
show_table(auxiliary_new_entrant_auxiliary_load; max_rows = 19)

# ## How ParseISP uses it
#
# ParseISP writes the rates to `Generator.aux`.
# Existing and planned units have the rate of their fuel or technology type, and new thermal units have the new-entrant rate of their technology.
#
# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
