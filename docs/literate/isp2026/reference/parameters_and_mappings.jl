#src # NOTE: Purpose: Define the edition's scenario, location, terminology, and source mappings.
# # 2026 ISP: Parameters and mappings
#
# ParseISP combines values published by AEMO with package-defined identifiers, defaults, aliases, and source-to-output mappings.

using ParseISP
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
nothing #hide

# ## AEMO values and ParseISP conventions
#
# AEMO source values remain attributable to the workbook, model archive, report, or trace that publishes them.
# ParseISP conventions are maintained in package parameter files and parser-local mappings.
# Parsed representations are mechanical normalisations or runtime joins derived from those sources rather than independent external facts.

classification_roles = DataFrame([
    (
        classification = "AEMO raw source",
        authority = "AEMO publication",
        meaning = "A value or record read directly from an AEMO workbook, model archive, trace, or report-backed source.",
    ),
    (
        classification = "Parsed representation",
        authority = "ParseISP transformation",
        meaning = "A normalised label, runtime lookup, or join derived from source records.",
    ),
    (
        classification = "ParseISP-generated intermediate",
        authority = "ParseISP preprocessing",
        meaning = "A file in `Auxiliary` that ParseISP writes from the Core outlook workbooks and other AEMO sources and that the parser reads.",
    ),
    (
        classification = "ParseISP package convention",
        authority = "ParseISP package",
        meaning = "A maintained identifier, default, alias, allocation rule, or source-file convention.",
    ),
    (
        classification = "ParseISP output",
        authority = "ParseISP data model",
        meaning = "A generated table, field, or schema contract exposed to dataset users.",
    ),
])
classification_roles
#-

# [AEMO ISP source coverage and ownership](../../shared/source-material/coverage-and-ownership.md) pairs each package parameter file and mapping family with the subject page that explains it.

# ## Scenario identifiers and source labels
#
# `ParseISP.ISP26_SCENARIOS` defines the package's 2026 ISP scenario IDs and their AEMO labels.
# `ParseISP.isp2026_scenario_label` and `ParseISP.isp2026_scenario_id` convert between the two, and the 2026 readers use the label to select each scenario's Core outlook workbook, PLEXOS model files, and traces.
# The demand trace readers match the label in filenames as an upper-case token with spaces replaced by underscores.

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
# `ParseISP.ISP26_BUS_CONVENTION` gives the package's stable spatial identifiers, names, area assignments, reference nodes, and representative coordinates.
# The subregion names, aliases, regions, and reference nodes follow [Network representation](sources/inputs_and_assumptions/network-representation.md#Sub-regional-reference-nodes), cells `B26:D41`.
# The coordinates are taken from the Geoscience Australia National Electricity Infrastructure substation layer.
# The area IDs are ParseISP's own numbering in `ParseISP.AREA_ID_BY_NAME`, not an AEMO-published identifier, and `output_order` sets the order of the `Bus` rows.
# Source rows are assigned to these identifiers during parsing, so the area IDs and the `Bus` row order are part of the ParseISP data contract, while the names come from the workbook.
# The shared area catalogue also assigns NT=6 (Northern Territory) for gas membership; it adds no NT electricity Bus or sixth NEM forecast region.
# Gas facility tables use vectors of area IDs and matching full `area_name` values, while `Bus.id_area` remains scalar.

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

# [Output data model](../../../editions/output-data-model.md#Reference-node-buses-and-interconnector-losses) explains which bus of each region carries `Bus.ref`.
# Baseline `Line.latitude/longitude` join the two Bus reference-substation coordinates. The [subregional network map](../analyses/network-map.md) shows this model connectivity and its source attribution.

# ## Reference trace 5000 weather-year mapping
#
# The composite trace `5000` maps each financial-year interval to a historical reference year.
# `ParseISP.ISP26_REFTRACE5000_SEQUENCE` holds the sequence, and `ParseISP.ISP26_REFTRACE5000_FAMILIES` sets which reference-year clock each trace family follows and whether ParseISP composes it from historical traces or reads AEMO's published `5000` traces.
# [Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000) gives the sequence, the family rules, and AEMO's source table.

# ## Reliability fields represented in static schemas
#
# ParseISP's static schemas distinguish full outages, partial outages, derating, repair time, and state-dependent output where the asset table supports them.
# The 2026 ISP values come from the inputs workbook's [Generator Reliability Settings](sources/inputs_and_assumptions/generator-reliability-settings.md) and [Transmission Reliability](sources/inputs_and_assumptions/transmission-reliability.md) worksheets.
# [Generator reliability and retirement](../../shared/source-material/generator-reliability-and-retirement.md) and [Network and transmission assumptions](../../shared/source-material/network-and-transmission.md) describe the subjects.

function reliability_fields(table)
    columns =
        [column for column in names(table) if occursin(r"forate|out|derate|mttr"i, column)]
    return join(columns, ", ")
end

ts = ParseISP.ParseISPtimeStatic()
reliability_schema = DataFrame([
    (asset_table = "Generator", fields = reliability_fields(ts.gen)),
    (asset_table = "ESS", fields = reliability_fields(ts.ess)),
    (asset_table = "Line", fields = reliability_fields(ts.line)),
])
reliability_schema
#-

# ## Using the mappings
#
# Scenario labels, source-specific aliases, bus assignments, weather-year mappings, technology groupings, and retirement schedules are modelling inputs rather than incidental filenames.
# Changes to these mappings can change generated datasets without any change to the downloaded source files.
#
# The 2026 ISP takes new-entrant capacity from the Core outlook; [2026 ISP: Build-out defaults](buildout-defaults.md) describes the reconstruction.
#
# Rooftop PV and utility-scale renewable capacity fields require special care.
# The time-varying schedule is the relevant maximum-output series for solar and wind; the static `pmax` field is not a universal capacity-factor denominator.
# See [Assumptions and scope](@ref).
#
# The [2026 ISP source-data reference](source-data.md) describes the workbook selections for operating capacity, storage, renewable energy zones, and other source subjects.
# This page covers package-defined parameters and mappings.

# ## Gas offtake membership
#
# `src/parameters/gas2026ISP.jl` records the released 2026 model Generator → Fuel → daily gas-limit Constraint joins, identical across scenarios.
# The fixed map uses source generator keys; the static stage resolves final `Generator.id_gen` values, including grouped units and zero-count New Entrants.
# [Appendix A10, Table 2, p. 15](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/appendices/a10-gas-development-projections.pdf?rev=e204886dac1c4f01a471e239723fb054&sc_lang=en#page=15) explains new-entrant allocation and aggregate overlap.
# See [gas output tables](output-tables.md) for the daily GJ budget, source reference-year convention, and grouped-ID contract.
