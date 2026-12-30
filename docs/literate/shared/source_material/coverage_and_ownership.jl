#src # NOTE: Purpose: Connect workbook, model, and build-out sources to the ParseISP readers and outputs that consume them.
# # 2024 ISP: Sources, parameters, and mappings
#
# The tables cover the 2024 ISP: the sources that ParseISP reads, the parameters and mappings that it adds, and the subject pages that explain them.
# [2026 ISP: Source data](../../isp2026/reference/source-data.md) and [2026 ISP: Parameters and mappings](../../isp2026/reference/parameters-and-mappings.md) describe the 2026 ISP.
# [Trace coverage](../../../editions/trace-coverage.md) describes the time-series traces.

using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())

include(joinpath(working_directory, "docs", "utils", "page_registry.jl"))
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

coverage = ParseISPDocUtils.coverage_document(working_directory)
source_reads = ParseISPDocUtils.coverage_table(coverage, "source_read")
parameter_families = ParseISPDocUtils.coverage_table(coverage, "parameter_family")
mapping_families = ParseISPDocUtils.coverage_table(coverage, "mapping_family")
registry_path = joinpath(working_directory, "docs", "config", "page-registry.toml")
registry_pages = load_page_registry(registry_path; check_generated_outputs = false)
page_titles = Dict(page.id => page.title for page in registry_pages)

length(unique(source_reads.id)) == nrow(source_reads) ||
    error("source-read IDs must be unique")
length(unique(parameter_families.id)) == nrow(parameter_families) ||
    error("parameter-family IDs must be unique")
length(unique(mapping_families.id)) == nrow(mapping_families) ||
    error("mapping-family IDs must be unique")
all(source_reads.status .== "active") || error("the source map contains an inactive entry")
all(.!isempty.(source_reads.owner)) || error("every source selection requires a subject page")
nothing #hide

# ## Types of source
#
# The table counts the selections of each type.
# A selection is one range, table, or file that ParseISP reads for one purpose.
# The type "Excluded trace material" is AEMO's trace files, such as demand, solar, and wind, which [Trace coverage](../../../editions/trace-coverage.md) describes.

source_classifications = combine(groupby(source_reads, :classification), nrow => :items)
sort!(source_classifications, :classification)
source_classifications.classification =
    ParseISPDocUtils.friendly_classification.(source_classifications.classification)
rename(source_classifications, ["Source type", "Selections"])
#-

# ## Selections on each page
#
# The table counts the selections that each page covers, and a range that ParseISP reads for two purposes counts twice.
# Demand-side participation has one selection for each scenario, region, and season, because the 2024 ISP worksheet has a separate block for each combination.

source_owner_summary =
    combine(groupby(source_reads, [:owner, :classification]), nrow => :items)
sort!(source_owner_summary, [:owner, :classification])
source_owner_summary.classification =
    ParseISPDocUtils.friendly_classification.(source_owner_summary.classification)
source_owner_summary.owner =
    [get(page_titles, owner, owner) for owner in source_owner_summary.owner]
rename!(source_owner_summary, :owner => :subject_page, :classification => :source_type)
rename(source_owner_summary, ["Subject page", "Source type", "Selections"])
#-

# ## Files that ParseISP prepares
#
# ParseISP prepares these files from the workbooks of AEMO's generation and storage outlook, and then builds the capacity and storage schedules from them.

auxiliary_reads = select(
    filter(:classification => ==("pisp_generated_intermediate"), source_reads),
    :artefact,
    :worksheet,
    :owner,
    :notes,
)
auxiliary_reads.owner = [get(page_titles, owner, owner) for owner in auxiliary_reads.owner]
rename!(auxiliary_reads, :artefact => :file, :owner => :subject_page)
unique!(auxiliary_reads)
rename(auxiliary_reads, ["File", "Worksheet", "Subject page", "Use"])
#-

# ## Parameter files
#
# The table pairs each 2024 ISP parameter file with the subject page that explains it.

parameter_owners = select(parameter_families, :source_path, :family, :owner, :notes)
parameter_owners.owner =
    [get(page_titles, owner, owner) for owner in parameter_owners.owner]
rename!(parameter_owners, :owner => :subject_page)
rename(parameter_owners, ["Package file", "Parameter family", "Subject page", "Use"])
#-

# ## Mappings and default values
#
# The table lists the mappings, such as EV scenario names to scenario IDs, and the default values, such as the inertia of each technology, that ParseISP uses for the 2024 ISP.
# Most of them have one of two source types:
#
# - **ParseISP package convention:** ParseISP defines the names or values.
# - **Parsed representation:** a build creates the mapping from the source files.

mapping_owners = select(mapping_families, :family, :classification, :owner, :source_path)
mapping_owners.classification =
    ParseISPDocUtils.friendly_classification.(mapping_owners.classification)
mapping_owners.owner = [get(page_titles, owner, owner) for owner in mapping_owners.owner]
rename!(mapping_owners, :classification => :source_type, :owner => :subject_page)
rename(mapping_owners, ["Mapping", "Source type", "Subject page", "Package file"])
#-
