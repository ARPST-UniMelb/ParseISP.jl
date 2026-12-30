#src # NOTE: Purpose: Identify the source selection and meaning of the Existing Gen Data Summary worksheet.
# # 2024 ISP: Existing Gen Data Summary
#
# ## What this is
#
# The `Existing Gen Data Summary` worksheet summarises the location, technical data, and operating costs of each existing and planned power station and battery, calculated from other worksheets.
# The fuel prices, the emissions, and the ratings are only for the scenario and the year in the headers, and the short-run marginal cost (`SRMC`) uses that fuel price.
# Eraring, for example, has a rating of 0 MW, because the ratings are for FY2030–31, after it closes.
# The emissions of `SA Hydrogen Turbine` are for FY2027–28, although the header says `2041-42`.
# The heat rate is for each MWh generated, as in [`Heat rates`](heat-rates.md), although its header says sent out (`s.o.`).
# `Expected retirement year` is the year in which the first unit of a station closes (`Existing Gen Data Summary!B7`).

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
# The table is in `Existing Gen Data Summary!B10:U264`, and its title is in `B9`.

existing_gen_data_summary_table_01 = parse_table_set(
    "Existing Gen Data Summary",
    "Existing generators";
    title_range = "B9:B9",
    note_ranges = String[],
    table_range = "B10:U264",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_01)

# ### Committed generators
#
# The table is in `Existing Gen Data Summary!B268:U297`, and its title is in `B267`.

existing_gen_data_summary_table_02 = parse_table_set(
    "Existing Gen Data Summary",
    "Committed generators";
    title_range = "B267:B267",
    note_ranges = String[],
    table_range = "B268:U297",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_02)

# ### Anticipated projects
#
# The table is in `Existing Gen Data Summary!A301:U319`, and its title is in `B300`.

existing_gen_data_summary_table_03 = parse_table_set(
    "Existing Gen Data Summary",
    "Anticipated projects";
    title_range = "B300:B300",
    note_ranges = String[],
    table_range = "A301:U319",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_03)

# ### Existing, Committed and Anticipated batteries
#
# The table is in `Existing Gen Data Summary!B322:U378`, its title is in `B321`, and its notes are in `B2:B7`.

existing_gen_data_summary_existing_committed_and_anticipated_batteries = parse_table_set(
    "Existing Gen Data Summary",
    "Existing, Committed and Anticipated batteries";
    title_range = "B321:B321",
    note_ranges = ["B2:B7"],
    table_range = "B322:U378",
    header_rows = 3,
)
show_table(existing_gen_data_summary_existing_committed_and_anticipated_batteries)

# ### Additional projects
#
# The table is in `Existing Gen Data Summary!A382:U397`, and its title is in `B381`.

existing_gen_data_summary_table_05 = parse_table_set(
    "Existing Gen Data Summary",
    "Additional projects";
    title_range = "B381:B381",
    note_ranges = String[],
    table_range = "A382:U397",
    header_rows = 3,
)
show_table(existing_gen_data_summary_table_05)

# ## How ParseISP uses it
#
# For existing and planned thermal and hydro generators, ParseISP writes the costs to `Generator`: the fuel price to `cfuel`, the `SRMC` to `cvar`, the `VOM` to `cvom`, and the `FOM` to `cfom` (in \$/MW per year).
# The heat rate goes to `hrate`, and the auxiliary load to `aux`.
# `cfuel` and `cvar` therefore use the Green Energy Exports price of FY2041–42 in every scenario and year, except for `Kogan Gas` ([Fuel prices and outage rates](../../../../../editions/isp2024.md#Fuel-prices-and-outage-rates)).
# `Generator.co2` comes from [`Emissions intensity`](emissions-intensity.md) and does not include the biomethane factor of this summary.
# The static `capacity` and `pmax` of `LSPV_<subregion>` and `WIND_<subregion>` are both the sum of the maximum capacity of the existing solar or wind farms in the subregion.
# The subregion of each farm also decides which of these rows contains its output in `Generator_pmax_sched`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
