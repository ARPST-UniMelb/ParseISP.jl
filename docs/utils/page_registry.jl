using TOML


const VALID_KINDS = Set(["reference", "tutorial", "validation", "analysis"])
const VALID_DATA_LAYERS =
    Set(["package-workflow", "source-data", "pisp-dataset", "cross-layer"])
const VALID_STATUSES = Set(["draft", "published", "archived"])
const VALID_TRACKS = Set(["shared", "isp2024", "isp2026"])
const VALID_EDITIONS = Set(["2024", "2026"])
const VALID_REQUIREMENT_ROOTS = Set(["repo", "report", "download", "output"])
const VALID_REQUIREMENT_TYPES = Set(["file", "directory", "path"])
const VALID_CONSUMPTIONS = Set(["static", "schedule", "static+schedule", "out-of-flow"])
const VALID_PAGE_FIELDS = Set([
    "id",
    "title",
    "kind",
    "track",
    "editions",
    "data_layer",
    "source",
    "output",
    "status",
    "nav_order",
    "snapshot",
    "data_requirements",
    "related_reference_pages",
    "notes",
    "workbook_id",
    "consumption",
])

struct DataRequirement
    root::String
    edition::Union{Nothing,String}
    path::String
    type::String
end

Base.@kwdef struct PageSpec
    id::String
    title::String
    kind::String
    track::String
    editions::Vector{String}
    data_layer::String
    source::String
    output::String
    status::String
    nav_order::Int
    snapshot::Bool
    data_requirements::Vector{DataRequirement} = DataRequirement[]
    related_reference_pages::Vector{String} = String[]
    notes::Union{Nothing,String} = nothing
    workbook_id::Union{Nothing,String} = nothing
    consumption::Union{Nothing,String} = nothing
end

is_published(page::PageSpec) = page.status == "published"
is_draft(page::PageSpec) = page.status == "draft"
is_renderable(page::PageSpec) = is_published(page) || is_draft(page)

const TRACK_ORDER = Dict("shared" => 1, "isp2024" => 2, "isp2026" => 3)
const KIND_ORDER =
    Dict("reference" => 1, "tutorial" => 2, "validation" => 3, "analysis" => 4)

function select_pages(registry_pages)
    explicit_ids = strip(get(ENV, "ParseISP_LITERATE_PAGES", ""))
    source_set = lowercase(strip(get(ENV, "ParseISP_LITERATE_SET", "published")))
    requested_track = lowercase(strip(get(ENV, "ParseISP_DOCS_TRACK", "")))

    if !isempty(explicit_ids)
        source_set == "published" || error(
            "ParseISP_LITERATE_PAGES cannot be combined with ParseISP_LITERATE_SET=$source_set; " *
            "use the default published set when selecting explicit page IDs",
        )
        isempty(requested_track) || error(
            "ParseISP_LITERATE_PAGES cannot be combined with ParseISP_DOCS_TRACK=$requested_track",
        )
        requested_ids =
            String.(filter(id -> !isempty(id), strip.(split(explicit_ids, ","))))
        isempty(requested_ids) &&
            error("ParseISP_LITERATE_PAGES must name at least one page ID")
        length(requested_ids) == length(unique(requested_ids)) ||
            error("ParseISP_LITERATE_PAGES contains duplicate page IDs")

        pages_by_id = Dict(page.id => page for page in registry_pages)
        unknown_ids = filter(id -> !haskey(pages_by_id, id), requested_ids)
        isempty(unknown_ids) ||
            error("unknown page IDs in ParseISP_LITERATE_PAGES: $(join(unknown_ids, ", "))")
        selected = [pages_by_id[id] for id in requested_ids]
        archived_ids = [page.id for page in selected if !is_renderable(page)]
        isempty(archived_ids) || error(
            "ParseISP_LITERATE_PAGES cannot render archived page IDs: $(join(archived_ids, ", "))",
        )
        return sort(
            selected;
            by = page ->
                (TRACK_ORDER[page.track], KIND_ORDER[page.kind], page.nav_order, page.id),
        )
    end

    selected = if source_set == "published"
        filter(is_published, registry_pages)
    elseif source_set == "draft" || source_set == "eda-drafts"
        filter(is_draft, registry_pages)
    elseif source_set == "all"
        filter(is_renderable, registry_pages)
    else
        error(
            "unsupported ParseISP_LITERATE_SET=\"$source_set\"; " *
            "use \"published\", \"draft\", or \"all\", or set ParseISP_LITERATE_PAGES",
        )
    end

    if !isempty(requested_track)
        requested_track in keys(TRACK_ORDER) || error(
            "unsupported ParseISP_DOCS_TRACK=\"$requested_track\"; " *
            "use \"shared\", \"isp2024\", or \"isp2026\"",
        )
        selected = filter(page -> page.track == requested_track, selected)
    end

    isempty(selected) && error(
        "no renderable pages matched ParseISP_LITERATE_SET=$source_set and " *
        "ParseISP_DOCS_TRACK=$(isempty(requested_track) ? "all" : requested_track)",
    )
    return sort(
        selected;
        by = page ->
            (TRACK_ORDER[page.track], KIND_ORDER[page.kind], page.nav_order, page.id),
    )
end

function required_string(entry, key, page_number)
    value = get(entry, key, nothing)
    value isa String || error("page $page_number requires string field \"$key\"")
    isempty(strip(value)) && error("page $page_number has an empty \"$key\" field")
    return value
end

function optional_string(entry, key, page_number)
    value = get(entry, key, nothing)
    value === nothing && return nothing
    value isa String || error("page $page_number field \"$key\" must be a string")
    isempty(strip(value)) && error("page $page_number has an empty \"$key\" field")
    return value
end

function string_vector(entry, key, page_number)
    value = get(entry, key, Any[])
    value isa AbstractVector || error("page $page_number field \"$key\" must be an array")
    all(item -> item isa String && !isempty(strip(item)), value) ||
        error("page $page_number field \"$key\" must contain non-empty strings")
    return String.(value)
end

function relative_path(value, field, page_id)
    isabspath(value) && error("page \"$page_id\" field \"$field\" must be relative: $value")
    normalized = replace(normpath(value), '\\' => '/')
    any(part -> part == "..", splitpath(normalized)) &&
        error("page \"$page_id\" field \"$field\" escapes its root: $value")
    normalized == "." &&
        error("page \"$page_id\" field \"$field\" cannot be current directory")
    return normalized
end

function validate_page_fields(entry, page_number)
    unsupported =
        sort!(filter(key -> !(key in VALID_PAGE_FIELDS), String.(collect(keys(entry)))))
    isempty(unsupported) ||
        error("page $page_number has unsupported field(s): $(join(unsupported, ", "))")
end

function validate_track_editions(track, editions, page_id)
    track in VALID_TRACKS || error("page \"$page_id\" has unsupported track \"$track\"")
    length(editions) == length(unique(editions)) ||
        error("page \"$page_id\" has duplicate editions")
    all(edition -> edition in VALID_EDITIONS, editions) ||
        error("page \"$page_id\" has an unknown edition")

    if track == "isp2024"
        editions == ["2024"] ||
            error("page \"$page_id\" in track isp2024 must use editions = [\"2024\"]")
    elseif track == "isp2026"
        editions == ["2026"] ||
            error("page \"$page_id\" in track isp2026 must use editions = [\"2026\"]")
    end
end

function parse_data_requirement(entry, page_id, requirement_number, page_editions)
    entry isa AbstractDict || error(
        "page \"$page_id\" data requirement $requirement_number must be an inline table",
    )

    root =
        required_string(entry, "root", "\"$page_id\" data requirement $requirement_number")
    path = relative_path(
        required_string(entry, "path", "\"$page_id\" data requirement $requirement_number"),
        "data_requirements.path",
        page_id,
    )
    requirement_type =
        required_string(entry, "type", "\"$page_id\" data requirement $requirement_number")
    root in VALID_REQUIREMENT_ROOTS || error(
        "page \"$page_id\" data requirement $requirement_number has unsupported root \"$root\"",
    )
    requirement_type in VALID_REQUIREMENT_TYPES || error(
        "page \"$page_id\" data requirement $requirement_number has unsupported type \"$requirement_type\"",
    )

    edition = get(entry, "edition", nothing)
    if root == "repo"
        edition === nothing || error(
            "page \"$page_id\" data requirement $requirement_number may not set edition for root repo",
        )
    else
        edition isa String && !isempty(strip(edition)) || error(
            "page \"$page_id\" data requirement $requirement_number requires an edition for root $root",
        )
        edition in VALID_EDITIONS || error(
            "page \"$page_id\" data requirement $requirement_number has unknown edition \"$edition\"",
        )
        edition in page_editions || error(
            "page \"$page_id\" data requirement $requirement_number uses edition \"$edition\" outside the page edition scope",
        )
    end

    return DataRequirement(root, edition, path, requirement_type)
end

function parse_data_requirements(entry, page_id, page_number, page_editions)
    requirements = get(entry, "data_requirements", Any[])
    requirements isa AbstractVector ||
        error("page $page_number field \"data_requirements\" must be an array")
    return [
        parse_data_requirement(requirement, page_id, requirement_number, page_editions) for
        (requirement_number, requirement) in enumerate(requirements)
    ]
end

function parse_page(entry, page_number)
    validate_page_fields(entry, page_number)

    id = required_string(entry, "id", page_number)
    title = required_string(entry, "title", page_number)
    kind = required_string(entry, "kind", page_number)
    track = required_string(entry, "track", page_number)
    editions = string_vector(entry, "editions", page_number)
    data_layer = required_string(entry, "data_layer", page_number)
    source = relative_path(required_string(entry, "source", page_number), "source", id)
    output = relative_path(required_string(entry, "output", page_number), "output", id)
    status = required_string(entry, "status", page_number)

    kind in VALID_KINDS || error("page \"$id\" has unsupported kind \"$kind\"")
    data_layer in VALID_DATA_LAYERS ||
        error("page \"$id\" has unsupported data_layer \"$data_layer\"")
    status in VALID_STATUSES || error("page \"$id\" has unsupported status \"$status\"")
    validate_track_editions(track, editions, id)
    consumption = optional_string(entry, "consumption", page_number)
    consumption === nothing ||
        consumption in VALID_CONSUMPTIONS ||
        error("page \"$id\" has unsupported consumption \"$consumption\"")
    startswith(source, "literate/") ||
        error("page \"$id\" source must be under docs/literate/")
    endswith(source, ".jl") || error("page \"$id\" source must be a Julia Literate file")
    endswith(output, ".md") || error("page \"$id\" output must be Markdown")

    nav_order = get(entry, "nav_order", nothing)
    nav_order isa Integer || error("page \"$id\" requires integer field \"nav_order\"")
    nav_order > 0 || error("page \"$id\" nav_order must be positive")

    snapshot = get(entry, "snapshot", nothing)
    snapshot isa Bool || error("page \"$id\" requires boolean field \"snapshot\"")

    related_reference_pages = [
        relative_path(path, "related_reference_pages", id) for
        path in string_vector(entry, "related_reference_pages", page_number)
    ]

    return PageSpec(
        id = id,
        title = title,
        kind = kind,
        track = track,
        editions = editions,
        data_layer = data_layer,
        source = source,
        output = output,
        status = status,
        nav_order = Int(nav_order),
        snapshot = snapshot,
        data_requirements = parse_data_requirements(entry, id, page_number, editions),
        related_reference_pages = related_reference_pages,
        notes = optional_string(entry, "notes", page_number),
        workbook_id = optional_string(entry, "workbook_id", page_number),
        consumption = consumption,
    )
end

function reject_duplicates(pages, field, label)
    seen = Dict{Any,String}()
    for page in pages
        value = getfield(page, field)
        haskey(seen, value) && error(
            "duplicate $label \"$value\" for pages \"$(seen[value])\" and \"$(page.id)\"",
        )
        seen[value] = page.id
    end
end

function reject_duplicate_titles(pages)
    seen_flat = Dict{String,String}()
    seen_scoped = Dict{Tuple{String,String,String},String}()
    for page in pages
        if page.workbook_id === nothing
            haskey(seen_flat, page.title) && error(
                "duplicate page title \"$(page.title)\" for pages \"$(seen_flat[page.title])\" and \"$(page.id)\"",
            )
            seen_flat[page.title] = page.id
        else
            key = (page.track, page.workbook_id, page.title)
            haskey(seen_scoped, key) && error(
                "duplicate page title \"$(page.title)\" in workbook \"$(page.workbook_id)\" for pages " *
                "\"$(seen_scoped[key])\" and \"$(page.id)\"",
            )
            seen_scoped[key] = page.id
        end
    end
end

function validate_navigation_positions(pages)
    seen = Dict{Tuple{String,String,Int},String}()
    for page in pages
        is_renderable(page) || continue
        key = (page.track, page.kind, page.nav_order)
        haskey(seen, key) && error(
            "duplicate navigation position $(page.nav_order) in $(page.track)/$(page.kind) pages " *
            "\"$(seen[key])\" and \"$(page.id)\"",
        )
        seen[key] = page.id
    end
end

function validate_files(
    pages,
    registry_path;
    require_published_outputs,
    check_generated_outputs,
)
    docs_dir = normpath(joinpath(dirname(registry_path), ".."))
    src_root = joinpath(docs_dir, "src")
    registered_outputs = Set(page.output for page in pages)

    for page in pages
        source_path = joinpath(docs_dir, page.source)
        isfile(source_path) ||
            error("page \"$(page.id)\" source does not exist: $source_path")

        for reference_page in page.related_reference_pages
            reference_path = joinpath(src_root, reference_page)
            (isfile(reference_path) || reference_page in registered_outputs) || error(
                "page \"$(page.id)\" related reference does not exist: $reference_path",
            )
        end

        if require_published_outputs && is_published(page)
            output_path = joinpath(src_root, page.output)
            isfile(output_path) ||
                error("published page \"$(page.id)\" output does not exist: $output_path")
        end
    end

    registered_sources = Set(page.source for page in pages)
    discovered_sources = Set{String}()
    literate_root = joinpath(docs_dir, "literate")
    for (directory, _, files) in walkdir(literate_root)
        for filename in files
            endswith(filename, ".jl") || continue
            path = joinpath(directory, filename)
            push!(discovered_sources, replace(relpath(path, docs_dir), '\\' => '/'))
        end
    end
    unregistered_sources = sort(collect(setdiff(discovered_sources, registered_sources)))
    isempty(unregistered_sources) ||
        error("unregistered Literate sources: $(join(unregistered_sources, ", "))")

    if check_generated_outputs
        discovered_generated_outputs = Set{String}()
        generated_root = joinpath(src_root, "generated")
        if isdir(generated_root)
            for (directory, _, files) in walkdir(generated_root)
                for filename in files
                    endswith(filename, ".md") || continue
                    path = joinpath(directory, filename)
                    push!(
                        discovered_generated_outputs,
                        replace(relpath(path, src_root), '\\' => '/'),
                    )
                end
            end
        end
        orphan_generated_outputs =
            sort(collect(setdiff(discovered_generated_outputs, registered_outputs)))
        isempty(orphan_generated_outputs) || error(
            "generated Markdown without a page-registry entry: $(join(orphan_generated_outputs, ", "))",
        )
    end
end

function resolve_requirement_path(requirement; repo_root, profile_for)
    root = if requirement.root == "repo"
        repo_root
    else
        profile = profile_for(requirement.edition)
        candidate = if requirement.root == "report"
            getproperty(profile, :report_root)
        elseif requirement.root == "download"
            getproperty(profile, :download_root)
        else
            getproperty(profile, :output_root)
        end
        candidate === nothing && error(
            "edition $(requirement.edition) does not define a $(requirement.root) root for requirement $(requirement.path)",
        )
        candidate
    end

    resolved = normpath(joinpath(root, requirement.path))
    containment = replace(relpath(resolved, root), '\\' => '/')
    any(part -> part == "..", splitpath(containment)) &&
        error("data requirement path escapes its configured root: $(requirement.path)")
    return resolved
end

function validate_data_requirements(page; repo_root, profile_for)
    resolved_paths = String[]
    for requirement in page.data_requirements
        resolved = resolve_requirement_path(requirement; repo_root, profile_for)
        exists = if requirement.type == "file"
            isfile(resolved)
        elseif requirement.type == "directory"
            isdir(resolved)
        else
            ispath(resolved)
        end
        exists || error(
            "page \"$(page.id)\" requires $(requirement.type) at \"$resolved\" " *
            "(root=$(requirement.root), edition=$(something(requirement.edition, "none")))",
        )
        push!(resolved_paths, resolved)
    end
    return resolved_paths
end

function load_page_registry(
    registry_path;
    require_published_outputs = false,
    check_generated_outputs = true,
)
    isfile(registry_path) || error("page registry does not exist: $registry_path")
    document = TOML.parsefile(registry_path)
    registry_files = get(document, "files", nothing)
    registry_files isa AbstractVector ||
        error("page registry must contain an explicit \"files\" array")
    isempty(registry_files) && error("page registry must list at least one file")
    all(file -> file isa String && !isempty(strip(file)), registry_files) ||
        error("page registry files must be non-empty strings")

    entries = Any[]
    for registry_file in registry_files
        relative_registry_file = relative_path(registry_file, "files", "registry")
        leaf_registry_path = joinpath(dirname(registry_path), relative_registry_file)
        isfile(leaf_registry_path) ||
            error("page registry file does not exist: $leaf_registry_path")
        leaf_document = TOML.parsefile(leaf_registry_path)
        leaf_entries = get(leaf_document, "page", nothing)
        leaf_entries isa AbstractVector || error(
            "page registry file must contain one or more [[page]] tables: $leaf_registry_path",
        )
        isempty(leaf_entries) && error(
            "page registry file must contain at least one [[page]] table: $leaf_registry_path",
        )
        append!(entries, leaf_entries)
    end

    pages = [parse_page(entry, page_number) for (page_number, entry) in enumerate(entries)]
    reject_duplicates(pages, :id, "page id")
    reject_duplicate_titles(pages)
    reject_duplicates(pages, :output, "output path")
    validate_navigation_positions(pages)
    validate_files(
        pages,
        registry_path;
        require_published_outputs = require_published_outputs,
        check_generated_outputs = check_generated_outputs,
    )
    return pages
end
