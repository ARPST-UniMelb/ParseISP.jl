#src # NOTE: Purpose: Define the edition's scenario, location, terminology, and source mappings.
# # 2026 ISP: Parameters and mappings
#
# ParseISP combines values published by AEMO with package-defined identifiers, defaults, aliases, and source-to-output mappings.
# This page gives the scenario IDs and the buses, and points to the weather-year sequence of the rolling trace `5000`.

using ParseISP
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
nothing #hide

# ## Scenario identifiers and source labels
#
# The `scenarios` keyword and the `scenario` column of every schedule use the ID.
# The names of AEMO's Core workbooks and PLEXOS models contain the label, and the names of its demand traces contain the label in upper case with underscores.
# `ParseISP.isp2026_scenario_id("Step Change")` returns the ID of a label, and `ParseISP.isp2026_scenario_label(2)` returns the label of an ID.

scenario_spec = ParseISP.source_spec(:scenarios_scenario_parameters, 2026)
inputs_path = ParseISP.source_path(download_root, scenario_spec)
source_labels = ParseISP.read_xlsx_cells(inputs_path, scenario_spec)[1, 2:end]
scenario_mappings = sort!(
    DataFrame(
        scenario_id = [ParseISP.isp2026_scenario_id(label) for label in source_labels],
        scenario_label = source_labels,
        demand_trace_token = [
            uppercase(replace(label, " " => "_")) for label in source_labels
        ],
    ),
    :scenario_id,
)
@assert Set(scenario_mappings.scenario_id) == Set((s.id for s in ParseISP.ISP26_SCENARIOS)) #hide
scenario_mappings
#-

# ## Bus and area constants
#
# Each of the 15 subregions is one bus.
# The name, alias, region, and reference node of each bus come from AEMO's workbook ([Network representation](sources/inputs_and_assumptions/network-representation.md#Sub-regional-reference-nodes), cells `B26:D41`).
# The coordinates are those of the reference node, from the Geoscience Australia National Electricity Infrastructure substation layer.
# `output_order` and `area_id` are ParseISP's own numbers, which the outputs give as `Bus.id_bus` and `Bus.id_area`.

node_spec = ParseISP.source_spec(:network_representation_sub_regional_reference_nodes, 2026)
node_cells = ParseISP.read_xlsx_cells(inputs_path, node_spec)
regions = Dict(
    "Queensland" => "QLD",
    "New South Wales" => "NSW",
    "Victoria" => "VIC",
    "South Australia" => "SA",
    "Tasmania" => "TAS",
)
source_nodes = DataFrame(
    region = String[],
    name = String[],
    alias = String[],
    reference_node = String[],
)
let region = ""
    for (region_label, label, node) in eachrow(node_cells[2:end, :])
        ismissing(region_label) || (region = regions[region_label])
        name = ParseISP.subregion_code(label)
        alias = strip(replace(label, r"\s+\([^)]+\)$" => ""))
        push!(source_nodes, (region, name, alias, node))
    end
end
configured = DataFrame(collect(ParseISP.ISP26_BUS_CONVENTION))
rename!(configured, :nem_region => :region)
fields = [:name, :alias, :region, :reference_node]
@assert sort(select(source_nodes, fields), :name) == sort(select(configured, fields), :name) #hide
coordinates =
    select(configured, :name, :output_order, :id_area => :area_id, :latitude, :longitude)
bus_area_mappings = innerjoin(source_nodes, coordinates; on = :name)
sort!(bus_area_mappings, :output_order)
select!(
    bus_area_mappings,
    :output_order,
    :name,
    :alias,
    :region,
    :area_id,
    :reference_node,
    :latitude,
    :longitude,
)
bus_area_mappings
#-

# [Output data model](../../../editions/output-data-model.md#Reference-nodes) explains `Bus.ref`, which is `true` for one bus in each region.
# `Line.latitude` and `Line.longitude` give the coordinates of the two buses of an existing corridor, and are empty for the upgrade options.
# The [subregional network map](../analyses/network-map.md) shows the corridors.

# ## Reference trace 5000 weather-year mapping
#
# With `reftrace = [5000]`, each financial year has the weather of one historical year.
# [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) gives the sequence, AEMO's source table, and the years in which rooftop PV and hydro inflow use another historical year.
# `ParseISP.ISP26_REFTRACE5000_SEQUENCE` gives the sequence in Julia.

# ## Related pages
#
# [2026 ISP: Build-out defaults](buildout-defaults.md) explains how the new capacity in the Core outlook becomes rows and schedules.
# [2026 ISP: Source data](source-data.md) lists the worksheet and cell range of each table.
