#src # NOTE: Purpose: Identify the source selection and meaning of the Auxiliary worksheet.
# # 2026 ISP: Auxiliary
#
# ## What this is
#
# The `Auxiliary` worksheet gives the auxiliary load of each generator, which is the electricity that a power station uses on site.
# The rates are a percentage of the electricity generated, and [Generator auxiliary load](../../output-tables.md#Generator-auxiliary-load) shows how to calculate the power that is left to meet demand.

using DataFrames
using ParseISP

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

# ### Existing, committed, anticipated, and additional generators auxiliary load (% of generation)
#
# The table is in `Auxiliary!B6:E732`, its title is in `B5:E5`, and its notes are in `B3` and `B733:E736`.


auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load =
    parse_table_set(
        "Auxiliary",
        "Existing, committed, anticipated, and additional generators auxiliary load (% of generation)";
        title_range = "B5:E5",
        note_ranges = ["B3:B3", "B733:E736"],
        table_range = "B6:E732",
    )
show_table(
    auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
)

# > "Auxiliary load values are averaged by technology and then applied uniformly across all assets of the same technology." (`Auxiliary!B734`)
#
# The next table gives the range of these rates by technology.

rates = ParseISP.read_isp2026_generator_auxiliary_load(
    ParseISP.read_isp2026_inputs_workbook(workbook_path),
)
RATE = "Auxiliary load (% of generation)"
rate_range = combine(
    groupby(dropmissing(rates, ["Technology", RATE]), "Technology"),
    nrow => "Units",
    RATE => (values -> round(minimum(values); digits = 2)) => "Lowest (%)",
    RATE => (values -> round(maximum(values); digits = 2)) => "Highest (%)",
)
@assert count(rate_range[:, 3] .< rate_range[:, 4]) == 5 #hide
rate_range
#-

# The rates differ within five technologies, although the note says that they are uniform.
# `Steam Sub Critical` units, for example, have 5.79% in NSW, 6.67% in QLD, and 8.37% in VIC.

# ### New entrant auxiliary load
#
# [Battery auxiliary load](storage-properties.md#Battery-auxiliary-load) explains how AEMO uses the rates of batteries.
# AEMO's PLEXOS models give electrolysers no auxiliary load, so the 5% of `Alkaline Electrolyser` is not an additional load ([Electrolysers and arc furnaces](../../../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)).
#
# The table is in `Auxiliary!G6:H27`, its title is in `G5:H5`, and its notes are in `B3` and `G28:H29`.


auxiliary_new_entrant_auxiliary_load = parse_table_set(
    "Auxiliary",
    "New entrant auxiliary load";
    title_range = "G5:H5",
    note_ranges = ["B3:B3", "G28:H29"],
    table_range = "G6:H27",
)
show_table(auxiliary_new_entrant_auxiliary_load; max_rows = 21)


# ## How ParseISP uses it
#
# ParseISP writes the rates to `Generator.aux`.
# Named thermal and hydro units have their own rate, and new thermal units have the new-entrant rate of their technology.
# The wind and utility-scale solar rows have the new-entrant rates too, although they also contain existing farms ([Wind and utility-scale solar](../../output-tables.md#Wind-and-utility-scale-solar)).
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
