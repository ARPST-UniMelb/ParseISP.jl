#src # NOTE: Purpose: Identify the source selection and meaning of the Hydro Climate Factor worksheet.
# # 2024 ISP: Hydro Climate Factor
#
# ## What this is
#
# The `Hydro Climate Factor` worksheet gives the projected change in hydro inflow as a fraction of the historical inflow, so `-0.03` lowers the inflow by 3%.
# AEMO's 2024 ISP hydro traces and annual energy limits already contain this hydro climate factor, so multiplying them by `1 + factor` again counts the climate effect twice.
# By default, `Generator_inflow_sched` and `ESS_inflow_sched` contain the factor once, also in the Snowy inflow, which the [`Hydro Scheme Inflows`](hydro-scheme-inflows.md) worksheet gives without it.
# An annual energy limit contains the factor of the next financial year, as in AEMO's files.
# With `climate_factor_hydro_inflow = false`, both schedules leave the factor out ([Hydro climate factor](../../../../../api.md#Hydro-climate-factor)).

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

# ### Median Projections — North Queensland
#
# The table is in `Hydro Climate Factor!B8:AH11`, its title is in `B6`, and its notes are in `B3:B4`.

hydro_climate_factor_median_north_queensland = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — North Queensland";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B8:AH11",
)
show_table(hydro_climate_factor_median_north_queensland)

# ### Median Projections — South QLD, NSW, VIC
#
# The table is in `Hydro Climate Factor!B13:AH16`, its title is in `B6`, and its notes are in `B3:B4`.

hydro_climate_factor_median_south_qld_nsw_vic = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — South QLD, NSW, VIC";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B13:AH16",
)
show_table(hydro_climate_factor_median_south_qld_nsw_vic)

# ### Median Projections — Tasmania
#
# The table is in `Hydro Climate Factor!B18:AH21`, its title is in `B6`, and its notes are in `B3:B4`.

hydro_climate_factor_median_tasmania = parse_table_set(
    "Hydro Climate Factor",
    "Median Projections — Tasmania";
    title_range = "B6:B6",
    note_ranges = ["B3:B4"],
    table_range = "B18:AH21",
)
show_table(hydro_climate_factor_median_tasmania)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
