#src # NOTE: Purpose: Identify the source selection and meaning of the Maximum capacity worksheet.
# # 2024 ISP: Maximum capacity
#
# ## What this is
#
# The `Maximum capacity` worksheet gives the nameplate capacity of each power station and battery, and the unit size of new technologies.
# The nameplate capacity is for calculating operating costs, and [`Seasonal ratings`](seasonal-ratings.md) gives the power that is available for dispatch (`Maximum capacity!B3`).
# The energy of batteries is before degradation (`Maximum capacity!P64`).
# A commissioning date of 1 July 2025 can be AEMO's assumption for a project without a published date (`Maximum capacity!K25`).
# Where Marinus Link is built, AEMO adds hydro capacity in Tasmania that the table does not include: 100 MW across the west coast, 150 MW for Tarraleah, and 90 MW for Gordon (`Maximum capacity!B263`).
# The table also does not include the 30 MW upgrade of Mt Piper in 2027 (`Maximum capacity!B262`).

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

# ### Existing generators
#
# The table is in `Maximum capacity!B8:D260`, its title is in `B7:D7`, and its notes are in `B261:D263`.

maximum_capacity_existing = parse_table_set(
    "Maximum capacity",
    "existing generators";
    title_range = "B7:D7",
    note_ranges = ["B261:D263"],
    table_range = "B8:D260",
)
show_table(maximum_capacity_existing)

# ### Committed projects
#
# The table is in `Maximum capacity!F8:I35`, its title is in `F7:I7`, and its notes are in `F36:I36`.

maximum_capacity_committed = parse_table_set(
    "Maximum capacity",
    "committed projects";
    title_range = "F7:I7",
    note_ranges = ["F36:I36"],
    table_range = "F8:I35",
)
show_table(maximum_capacity_committed)

# ### Anticipated projects
#
# The table is in `Maximum capacity!K8:N24`, its title is in `K7:N7`, and its notes are in `K25:N25`.

maximum_capacity_anticipated = parse_table_set(
    "Maximum capacity",
    "anticipated projects";
    title_range = "K7:N7",
    note_ranges = ["K25:N25"],
    table_range = "K8:N24",
)
show_table(maximum_capacity_anticipated)

# ### Existing committed and anticipated batteries
#
# The table is in `Maximum capacity!P8:U62`, its title is in `P7:U7`, and its notes are in `P63:U64`.

maximum_capacity_batteries = parse_table_set(
    "Maximum capacity",
    "existing committed and anticipated batteries";
    title_range = "P7:U7",
    note_ranges = ["P63:U64"],
    table_range = "P8:U62",
)
show_table(maximum_capacity_batteries)

# ### Generator nameplate capacity — Additional projects
#
# The table is in `Maximum capacity!W8:AB21`, its title is in `W7:AB7`, and its notes are in `B2` and `W22:AB22`.

maximum_capacity_additional = parse_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — Additional projects";
    title_range = "W7:AB7",
    note_ranges = ["B2:B2", "W22:AB22"],
    table_range = "W8:AB21",
)
show_table(maximum_capacity_additional)

# ### Generator nameplate capacity — New generation technologies
#
# The table is in `Maximum capacity!AD8:AG27`, its title is in `AD7:AG7`, and its notes are in `B2`, `B5`, and `AD28:AG28`.

maximum_capacity_new_technologies = parse_table_set(
    "Maximum capacity",
    "Generator nameplate capacity — New generation technologies";
    title_range = "AD7:AG7",
    note_ranges = ["B2:B2", "B5:B5", "AD28:AG28"],
    table_range = "AD8:AG27",
)
show_table(maximum_capacity_new_technologies)

# ## How ParseISP uses it
#
# For batteries, the installed capacity sets `ESS.capacity`, and the energy sets `ESS.emax`.
# `ESS_n_sched` counts a planned battery from its commissioning date.
# For hydro stations, `Generator.capacity` is the installed capacity divided by the number of units.
# For pumped hydro other than Tumut 3, `ESS.capacity` and `ESS.emax` come from [`Storage properties`](storage-properties.md), so Shoalhaven has 240 MW in `ESS` and 247 MW in this worksheet.
# The capacity of existing and planned thermal units comes from [`CCGT Unit Max Capacity`](ccgt-unit-max-capacity.md) or from AEMO's PLEXOS model ([Existing and planned projects](../../../../../editions/isp2024-preprocessing.md#Existing-and-planned-projects)).
# The capacity of named solar and wind farms and the commissioning dates of planned thermal units also come from the PLEXOS model.
# New thermal units have the unit size of their technology.
# `Generator_capacity_sched` includes the upgrade of Mt Piper.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
