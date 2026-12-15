#src # NOTE: Purpose: Define the edition's scenario, location, terminology, and source mappings.
# # 2024 ISP: Parameters and mappings
#
# ParseISP combines values published by AEMO with package-defined identifiers, defaults, aliases, and source-to-output mappings.

using ParseISP
using DataFrames
using Dates

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

coverage = ParseISPDocUtils.coverage_document(working_directory)
parameter_families = ParseISPDocUtils.coverage_table(coverage, "parameter_family")
mapping_families = ParseISPDocUtils.coverage_table(coverage, "mapping_family")

length(unique(parameter_families.id)) == nrow(parameter_families) ||
    error("parameter-family IDs must be unique")
length(unique(mapping_families.id)) == nrow(mapping_families) ||
    error("mapping-family IDs must be unique")
nothing #hide

# ## AEMO values and ParseISP conventions
#
# AEMO source values remain attributable to the workbook, model archive, report, or CSV that publishes them.
# ParseISP conventions are maintained in package parameter files, parser-local mappings, or user-controlled build-out inputs.
# Parsed representations are mechanical normalisations or runtime joins derived from those sources rather than independent external facts.

classification_roles = DataFrame([
    (
        classification = ParseISPDocUtils.friendly_classification("aemo_raw_source"),
        authority = "AEMO publication",
        meaning = "A value or record read directly from an AEMO workbook, model CSV, or report-backed source.",
    ),
    (
        classification = ParseISPDocUtils.friendly_classification("parsed_representation"),
        authority = "ParseISP transformation",
        meaning = "A normalised label, runtime lookup, or join derived from source records.",
    ),
    (
        classification = ParseISPDocUtils.friendly_classification(
            "pisp_generated_intermediate",
        ),
        authority = "ParseISP preprocessing",
        meaning = "An Auxiliary workbook generated from AEMO outlook workbooks and consumed by the parser.",
    ),
    (
        classification = ParseISPDocUtils.friendly_classification("package_convention"),
        authority = "ParseISP package",
        meaning = "A maintained identifier, default, alias, allocation rule, or source-file convention.",
    ),
    (
        classification = ParseISPDocUtils.friendly_classification("user_input"),
        authority = "ParseISP user",
        meaning = "An optional build-out or other value supplied when the workflow is run.",
    ),
    (
        classification = ParseISPDocUtils.friendly_classification("pisp_output"),
        authority = "ParseISP data model",
        meaning = "A generated table, field, or schema contract exposed to dataset users.",
    ),
])
classification_roles
#-

# ## Parameter-file ownership
#
# `ParseISPparameters.jl` includes six parameter files.
# The table pairs each file with the subject page that explains how its values and conventions affect the package workflow.

parameter_owners = select(
    parameter_families,
    :source_path => ByRow(basename) => :parameter_file,
    :family,
    :classification,
    :owner => :canonical_page_id,
    :notes,
)
parameter_owners.classification =
    ParseISPDocUtils.friendly_classification.(parameter_owners.classification)
parameter_owners
#-

# ## Mapping-family ownership
#
# The mapping ledger covers source downloads, scenarios, geography, generation, storage, retirement, reliability, renewable energy zones, demand-side participation, electric vehicles, hydro, optional build-outs, and output schemas.
# Package conventions and parsed representations are listed separately because only the former are maintained as project choices.

mapping_owner_summary =
    combine(groupby(mapping_families, [:classification, :owner]), nrow => :mapping_families)
sort!(mapping_owner_summary, [:classification, :owner])
mapping_owner_summary.classification =
    ParseISPDocUtils.friendly_classification.(mapping_owner_summary.classification)
mapping_owner_summary
#-

mapping_inventory = select(
    mapping_families,
    :family,
    :classification,
    :owner => :canonical_page_id,
    :source_path,
)
sort!(mapping_inventory, [:classification, :canonical_page_id, :family])
mapping_inventory.classification =
    ParseISPDocUtils.friendly_classification.(mapping_inventory.classification)
mapping_inventory
#-

# ## Scenario identifiers and source labels
#
# The problem-table and build-out paths iterate `ParseISP.ISP24_SCENARIO_NAME_BY_ID` to create rows for the package's three scenario IDs.
# The hydro parser uses `ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO` to select PLEXOS hydro labels, while the 4006 demand builder uses `ParseISP.ISP24_DEMAND_LABEL_BY_SCENARIO` in source and output filenames.
# These mappings therefore affect generated data rather than serving only as display labels.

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
# The bus constants provide the package's stable spatial identifiers, display names, area assignments, and representative coordinates.
# Source rows are assigned to these identifiers during parsing, so the aliases are part of the ParseISP data contract rather than AEMO workbook values.

bus_aliases = collect(keys(ParseISP.NAME_BY_BUS))
bus_area_mappings = DataFrame([
    (
        bus_id = index,
        alias = alias,
        name = ParseISP.NAME_BY_BUS[alias],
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
# The composite trace maps each financial-year interval to a historical reference year.
# Repeated historical years are part of the mapping and should be considered when comparing planning periods.
#
# AEMO explains the rolling-reference-year method in the [2024 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5).
# The Reference Year and VRE Reference Year sequence is in Table 1 of the [2024 ISP PLEXOS Model Instructions, p. 6](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=6); the table's Hydrological Reference Year is a distinct sequence.
# ParseISP stores the ending year of each report range: AEMO's `2018-19` reference year, for example, is represented as `2019` for the interval from 1 July 2024 through 30 June 2025.
#
# `ParseISP.ISP24_REFTRACE4006_SEQUENCE` holds the sequence, and `ParseISP.ISP24_REFTRACE4006_FAMILIES` sets which trace families ParseISP composes from historical traces.
# [Creating RefYear4006](../../../editions/isp2024-preprocessing.md#Creating-RefYear4006) gives the family rules.

schedule_start, schedule_end = ParseISP._isp_schedule_bounds(Val(2024))
weather_year_mapping = DataFrame([
    (
        financial_year_start = Date(y, 7, 1),
        financial_year_end = Date(y + 1, 6, 30),
        reference_year_ending = ParseISP._isp_reftrace_selector(
            2024,
            Date(y, 7, 1),
            :reference,
        ),
    ) for y = year(schedule_start):(year(schedule_end)-1)
])
weather_year_mapping
#-

# ## Reliability fields represented in static schemas
#
# ParseISP's static schemas distinguish full outages, partial outages, derating, repair time, and state-dependent output where the asset table supports them.
# The AEMO reliability and retirement source records that populate these fields are described in [Generator reliability and retirement](../../shared/source-material/generator-reliability-and-retirement.md) and [Network and transmission assumptions](../../shared/source-material/network-and-transmission.md).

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
# Scenario labels, source-specific aliases, bus assignments, weather-year mappings, technology groupings, retirement schedules, and build-out templates are modelling inputs rather than incidental filenames.
# Changes to these mappings can change generated datasets without any change to the downloaded source files.
#
# Optional build-out technology labels select complete ParseISP generator or storage templates.
# See [2024 ISP build-out defaults](buildout-defaults.md) for the field-level values, calculated fields, placeholders, and override rules.
#
# Rooftop PV and utility-scale renewable capacity fields require special care.
# The time-varying schedule is the relevant maximum-output series for solar and wind; the static `pmax` field is not a universal capacity-factor denominator.
# See [Assumptions and scope](@ref).
#
# Shared [AEMO ISP source coverage and ownership](../../shared/source-material/coverage-and-ownership.md) pages describe the workbook selections for operating capacity, storage, renewable energy zones, and other source subjects.
# This page covers package-defined parameters and mappings.
