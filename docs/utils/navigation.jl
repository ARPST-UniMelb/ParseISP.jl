#! format: off
const KIND_LABELS = Dict(
    "isp2024" => [
        "tutorial" => "Tutorials",
        "reference" => "Reference and inputs",
        "validation" => "Data validation",
        "analysis" => "Analyses and case studies",
    ],
    "isp2026" => [
        "tutorial" => "Tutorials",
        "reference" => "Reference and inputs",
        "validation" => "Data validation",
        "analysis" => "Analyses and case studies",
    ],
)

const WORKBOOK_LABELS = Dict(
    "inputs_and_assumptions" => "Inputs and assumptions workbook",
    "iasr_ev" => "IASR EV workbook",
)

#! format: on

# Documenter parses navigation labels as Markdown, so source sheet names such as
# `BEV_PHEV_Consumption (GWh)` would otherwise render with italics.
nav_label(title) = replace(title, "_" => "\\_")

# Registry titles carry an edition prefix to stay unique across the site; inside an
# edition section the section name already gives the edition.
section_label(title) = nav_label(replace(title, r"^(2024 ISP|2026 ISP): " => ""))

function workbook_grouped_entries(pages)
    # `pages` is sorted by nav_order, and each workbook's pages occupy a
    # contiguous nav_order band (its overview plus that workbook's sheets),
    # so same-workbook_id pages are always adjacent here.
    entries = Any[]
    open_workbook_id = nothing
    open_group = Any[]
    function close_group!()
        isempty(open_group) && return
        label = get(WORKBOOK_LABELS, open_workbook_id, open_workbook_id)
        push!(entries, label => open_group)
        open_group = Any[]
    end
    for page in pages
        if page.workbook_id === nothing
            close_group!()
            open_workbook_id = nothing
            push!(entries, section_label(page.title) => page.output)
        else
            page.workbook_id == open_workbook_id || close_group!()
            open_workbook_id = page.workbook_id
            push!(open_group, section_label(page.title) => page.output)
        end
    end
    close_group!()
    return entries
end

function track_sections(registry_pages, track)
    sections = Any[]
    for (kind, label) in KIND_LABELS[track]
        pages = sort(
            filter(
                page -> is_published(page) && page.track == track && page.kind == kind,
                registry_pages,
            );
            by = page -> (page.nav_order, page.id),
        )
        isempty(pages) || push!(sections, label => workbook_grouped_entries(pages))
    end
    return sections
end

function track_navigation(registry_pages, track, overview_title, overview_path)
    #! format: off
    navigation = Any[overview_title => overview_path]
    #! format: on
    append!(navigation, track_sections(registry_pages, track))
    return navigation
end

function shared_pages(registry_pages, data_layer)
    pages = sort(
        filter(
            page ->
                is_published(page) &&
                page.track == "shared" &&
                page.data_layer == data_layer,
            registry_pages,
        );
        by = page -> (page.nav_order, page.id),
    )
    return Any[nav_label(page.title) => page.output for page in pages]
end

function shared_lifecycle_navigation(registry_pages)
    #! format: off
    source_pages = Any["AEMO ISP source material" => "editions/source-material.md"]
    append!(source_pages, shared_pages(registry_pages, "source-data"))
    push!(source_pages, "Trace coverage" => "editions/trace-coverage.md")
    push!(
        source_pages,
        "Seasonal ratings and timeslices" => "editions/seasonal-ratings-and-timeslices.md",
    )

    return Any[
        "ISP source data" => source_pages,
        "ParseISP datasets" => Any[
            "Domain concepts" => "concepts.md",
            "Output data model" => "editions/output-data-model.md",
            "Assumptions and scope" => "assumptions.md",
            shared_pages(registry_pages, "pisp-dataset")...,
        ],
    ]
    #! format: on
end

function edition_navigation(registry_pages, edition)
    track = "isp$(edition)"
    navigation = track_navigation(registry_pages, track, "Overview", "editions/$(track).md")
    pages = Any["Preprocessing workflow"=>"editions/$(track)-preprocessing.md"]
    edition == "2024" ||
        pushfirst!(pages, "New in $(edition) ISP" => "editions/$(track)-new.md")
    for (offset, page) in enumerate(pages)
        insert!(navigation, 1 + offset, page)
    end
    return navigation
end

function registry_navigation(registry_pages)
    #! format: off
    navigation = Any[
        "Home" => "index.md",
        "Quickstart" => "quickstart.md",
    ]
    #! format: on

    push!(
        navigation,
        "Understand ParseISP and ISP data" => shared_lifecycle_navigation(registry_pages),
    )
    isp2026_navigation = edition_navigation(registry_pages, "2026")
    tutorials = only(entry for entry in isp2026_navigation if entry.first == "Tutorials")
    insert!(
        tutorials.second,
        1,
        "Tutorials and data setup" => "editions/isp2026-tutorials.md",
    )
    reference =
        only(entry for entry in isp2026_navigation if entry.first == "Reference and inputs")
    insert!(
        reference.second,
        3,
        "ParseISP demand schedules" => "editions/isp2026-demand-schedules.md",
    )
    insert!(reference.second, 4, "Demand reductions in DER" => "editions/isp2026-der.md")
    push!(navigation, "2026 ISP" => isp2026_navigation)
    # The latest edition comes first; earlier editions sit under "Older editions".
    push!(
        navigation,
        "Older editions" => Any["2024 ISP"=>edition_navigation(registry_pages, "2024")],
    )
    #! format: off
    push!(navigation, "Maintainers" => Any[
        "2026 ISP pipeline map" => "maintainers/isp2026-pipeline.md",
        "2024 ISP pipeline map" => "maintainers/isp2024-pipeline.md",
    ])
    #! format: on
    push!(navigation, "Contributing" => "contributing.md")
    push!(navigation, "API reference" => "api.md")
    return navigation
end

function documenter_navigation(registry_pages)
    navigation = registry_navigation(registry_pages)
    outputs = Set{String}()
    function collect_outputs!(entries)
        for (_, value) in entries
            if value isa AbstractString
                push!(outputs, value)
            else
                collect_outputs!(value)
            end
        end
    end
    collect_outputs!(navigation)

    missing = sort([
        page.output for
        page in registry_pages if is_published(page) && !(page.output in outputs)
    ])
    isempty(missing) || error(
        "published documentation pages are not reachable from navigation: " *
        join(missing, ", "),
    )
    return navigation
end
