#src # NOTE: Purpose: Identify the source selection and meaning of the Hydro Scheme Inflows worksheet.
# # 2026 ISP: Hydro Scheme Inflows
#
# ## What this is
#
# The `Hydro Scheme Inflows` worksheet gives the monthly inflows, outflows, or releases of hydro schemes in historical reference years.
# The Hydro Tasmania values are in GWh, and all other values are in GL.
# The Snowy values show only how the weather changes the inflow and are "not a complete or accurate representation of the data used in AEMO's modelling" (`Hydro Scheme Inflows!B144`).
# Many of the highest outflows of Barron Gorge come from extreme tropical weather and spill, so converting all of the water to energy overstates the generation (`Hydro Scheme Inflows!B121`).
# [Hydro inflows and energy constraints](../../../../shared/source-material/hydro-inflows-and-energy-constraints.md) explains how ParseISP builds the hydro schedules from AEMO's traces and energy limits.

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

# ### Secondary hydro scheme releases and outflows
#
# The four tables are for Blowering, Hume, Eildon, and Dartmouth, in that order.


hydro_scheme_inflows_secondary_hydro_scheme_releases_and_outflows = [
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 1";
        title_range = "B9:T9",
        note_ranges = ["B5:T7"],
        table_range = "B10:O25",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 2";
        title_range = "B27:T27",
        note_ranges = ["B5:T7"],
        table_range = "B28:O43",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 3";
        title_range = "B45:T45",
        note_ranges = ["B5:T7"],
        table_range = "B46:O61",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Secondary hydro scheme 4";
        title_range = "B63:T63",
        note_ranges = ["B5:T7"],
        table_range = "B64:O79",
    ),
]
show_table(hydro_scheme_inflows_secondary_hydro_scheme_releases_and_outflows)

# ### Run-of-river hydro outflows


hydro_scheme_inflows_run_of_river_hydro_outflows = [
    parse_table_set(
        "Hydro Scheme Inflows",
        "Kareeya run-of-river hydro outflows";
        title_range = "B86:T86",
        note_ranges = ["B82:T84"],
        table_range = "B87:O102",
    ),
    parse_table_set(
        "Hydro Scheme Inflows",
        "Barron Gorge run-of-river hydro outflows";
        title_range = "B104:T104",
        note_ranges = ["B82:T84", "B121:T121"],
        table_range = "B105:O120",
    ),
]
show_table(hydro_scheme_inflows_run_of_river_hydro_outflows)

# ### Hydro Tasmania scheme


hydro_scheme_inflows_hydro_tasmania_scheme = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydro Tasmania scheme";
    title_range = "B123:T123",
    note_ranges = ["B124:T125"],
    table_range = "B126:O141",
)
show_table(hydro_scheme_inflows_hydro_tasmania_scheme)

# ### Snowy Hydro weather-variability representation


hydro_scheme_inflows_snowy_hydro_weather_variability_representation = parse_table_set(
    "Hydro Scheme Inflows",
    "Snowy Hydro weather-variability representation";
    title_range = "B143:T143",
    note_ranges = ["B144:T146"],
    table_range = "B147:O162",
)
show_table(hydro_scheme_inflows_snowy_hydro_weather_variability_representation)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
