#src # NOTE: Purpose: Define the edition's scenario, location, terminology, and source mappings.
# # 2024 ISP: Parameters and mappings
#
# ParseISP combines values published by AEMO with package-defined identifiers, defaults, aliases, and source-to-output mappings.
# This page gives the scenario IDs, the buses, and the historical year that the rolling trace `4006` uses for each financial year.

using ParseISP
using DataFrames
using Dates

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
nothing #hide

# ## Scenario identifiers and source labels
#
# The `scenarios` keyword and the `scenario` column of every schedule use the ID.
# AEMO's trace files use other names for two of the scenarios.
# Progressive Change is `NetZero2050` in the hydro files, and Green Energy Exports is `HydrogenSuperpower` in the hydro files and `HYDROGEN_EXPORT` in the demand files.

scenario_spec = ParseISP.source_spec(:scenarios_scenario_definitions, 2024)
inputs_path = ParseISP.source_path(download_root, scenario_spec)
source_labels = ParseISP.read_xlsx_cells(inputs_path, scenario_spec)[1, 2:end]
scenario_mappings = sort!(
    DataFrame(
        scenario_id = [
            ParseISP.ISP24_SCENARIO_ID_BY_NAME[label] for label in source_labels
        ],
        scenario_name = source_labels,
        hydro_label = [
            ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO[label] for label in source_labels
        ],
        demand_trace_label = [
            ParseISP.ISP24_DEMAND_LABEL_BY_SCENARIO[label] for label in source_labels
        ],
    ),
    :scenario_id,
)
@assert Set(scenario_mappings.scenario_id) == Set(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)) #hide
scenario_mappings
#-

# ## Bus and area constants
#
# Each of the 12 subregions is one bus.
# ParseISP sets the bus IDs, the area IDs, and the coordinates.
# The coordinates are one representative point in each subregion, and not always AEMO's reference node.
# For TAS, for example, the coordinates are in Hobart, while the reference node is George Town 220 kV ([`Network representation`](sources/inputs_and_assumptions/network-representation.md)).

bus_aliases = collect(keys(ParseISP.NAME_BY_BUS))
bus_area_mappings = DataFrame([
    (
        bus_id = index,
        name = alias,
        alias = ParseISP.NAME_BY_BUS[alias],
        area = ParseISP.AREA_BY_BUS[alias],
        area_id = ParseISP.AREA_ID_BY_NAME[Symbol(ParseISP.AREA_BY_BUS[alias])],
        latitude = ParseISP.COORDINATES_BY_BUS[alias][1],
        longitude = ParseISP.COORDINATES_BY_BUS[alias][2],
    ) for (index, alias) in enumerate(bus_aliases)
])
bus_area_mappings
#-

# ## Reference trace 4006 weather-year mapping
#
# With `reftrace = [4006]`, each financial year has the weather of one historical year.
# AEMO explains this method in the [2024 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5), and gives the sequence in [Table 1 on p. 6](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6).
# The table below gives the historical year for demand, rooftop PV, solar, and wind.
# ParseISP names each historical year by the calendar year in which it ends: `2019` is AEMO's `2018-19`, and gives the weather from 1 July 2024 to 30 June 2025.
#
# The same historical year repeats across several financial years.
# FY2029–30, FY2034–35, FY2043–44, and FY2048–49 all have the weather of `2015`, so a difference between two of these years does not come from solar or wind weather.
#
# Hydro inflow uses the same years, except that FY2029–30 and FY2043–44 have the dry year FY2006–07.
# [Creating RefYear4006](../../../editions/isp2024-preprocessing.md#Creating-RefYear4006) gives the source of each kind of trace, and `ParseISP.ISP24_REFTRACE4006_SEQUENCE` gives the sequence in Julia.

schedule_start, schedule_end = ParseISP._isp_schedule_bounds(ISP24())
weather_year_mapping = DataFrame([
    (
        financial_year_start = Date(y, 7, 1),
        financial_year_end = Date(y + 1, 6, 30),
        reference_year_ending = ParseISP._isp_reftrace_selector(
            ISP24(),
            Date(y, 7, 1),
            :reference,
        ),
    ) for y = year(schedule_start):(year(schedule_end)-1)
])
weather_year_mapping
#-

# ## Related pages
#
# [2024 ISP build-out defaults](buildout-defaults.md) gives the values that ParseISP uses for the technologies in a build-out workbook.
# [2024 ISP: Source data](source-data.md) lists the worksheet and cell range of each table, and [2024 ISP: Sources, parameters, and mappings](../../shared/source-material/coverage-and-ownership.md) lists the other parameters and mappings.
