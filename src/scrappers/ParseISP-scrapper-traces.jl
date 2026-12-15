module ISPTraceDownloader

import ParseISP

using HTTP
using Gumbo
using Cascadia
using ParseISP.ParseISPScrapperUtils:
    DEFAULT_FILE_HEADERS,
    FileDownloadOptions,
    download_file,
    interactive_overwrite_prompt,
    prompt_skip_existing

export TraceLink,
    FileDownloadOptions, fetch_trace_links, download_traces, download_isp24_traces

const ISP24_PAGE_URL = "https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2024-integrated-system-plan-isp"
const ISP24_DEFAULT_OUTDIR = "scrapped/ISP_2024_traces"
const ISP24_TRACE_SELECTOR = Selector("div.field-link a")
const ISP24_PAGE_HEADERS = ["User-Agent" => "JuliaISPDownloader/1.0"]
const ISP24_BASE_URL = "https://aemo.com.au"

const ISP26_PAGE_URL = "https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp"
const ISP26_TRACE_SELECTOR = Selector("a")
const ISP26_PAGE_HEADERS = DEFAULT_FILE_HEADERS
const ISP26_BASE_URL = "https://www.aemo.com.au"

# Preserve the existing names for callers that customise the 2024 downloader.

struct TraceLink
    text::String
    href::String
end

default_trace_download_options(; outdir = ISP24_DEFAULT_OUTDIR, kwargs...) =
    FileDownloadOptions(; outdir = outdir, kwargs...)

function fetch_trace_links(;
    page_url::AbstractString = ISP24_PAGE_URL,
    selector::Selector = ISP24_TRACE_SELECTOR,
    filter_fn = is_isp24_trace_link,
    label_fn = inner_html,
    page_headers::Vector{Pair{String,String}} = ISP24_PAGE_HEADERS,
    base_url::AbstractString = ISP24_BASE_URL,
)
    return extract_trace_links(
        fetch_html(page_url; headers = page_headers);
        selector = selector,
        filter_fn = filter_fn,
        label_fn = label_fn,
        base_url = base_url,
    )
end

function extract_trace_links(
    html::AbstractString;
    selector::Selector = ISP24_TRACE_SELECTOR,
    filter_fn = is_isp24_trace_link,
    label_fn = inner_html,
    base_url::AbstractString = ISP24_BASE_URL,
)
    parsed = parsehtml(html)
    anchors = collect(eachmatch(selector, parsed.root))
    links = TraceLink[]

    for anchor in anchors
        href = get(anchor.attributes, "href", nothing)
        href === nothing && continue
        absolute = normalize_href(String(href); base_url = base_url)
        filter_fn(absolute) || continue
        push!(links, TraceLink(strip(label_fn(anchor)), absolute))
    end

    return links
end

"""Download trace ZIPs and return local filenames; manifest entries retain filenames and may satisfy sources from verified extracted members under `data_root`.
Warn and omit failed/invalid ZIPs; `overwrite=true` forces downloads."""
function download_traces(
    trace_links::Vector{TraceLink};
    options::FileDownloadOptions = default_trace_download_options(),
    overwrite::Bool = false,
    data_root::Union{Nothing,AbstractString} = nothing,
    manifest_by_url::Union{Nothing,AbstractDict} = nothing,
    download_function::Function = download_file,
    overwrite_policy::Function = interactive_overwrite_prompt,
    filename_width::Integer = 2,
)
    isempty(trace_links) && return String[]
    filename_width > 0 || throw(ArgumentError("filename_width must be positive."))
    mkpath(options.outdir)
    filenames = String[]
    skip_existing = options.skip_existing
    skip_prompted = false
    nonreplace_count = 0

    for (i, tl) in enumerate(trace_links)
        filename = stable_filename_for(tl, i, manifest_by_url; width = filename_width)
        dest = joinpath(options.outdir, filename)

        println("[$i/$(length(trace_links))] Downloading")
        println("  Filename    : ", tl.text)
        println("  Source URL  : ", tl.href)
        println("  Destination : ", dest, "\n")

        if !overwrite && isfile(dest)
            if skip_existing
                println("  ↺ Skipping (required file is already downloaded).\n")
                push!(filenames, filename)
                continue
            elseif options.confirm_overwrite && !overwrite_policy(dest)
                nonreplace_count += 1
                if nonreplace_count > 2 && !skip_prompted
                    skip_existing = prompt_skip_existing()
                    skip_prompted = true
                    if skip_existing
                        println(
                            "  ↺ Global no-replace enabled. Existing files will be kept.\n",
                        )
                        push!(filenames, filename)
                        continue
                    end
                end
                println("  ↺ Keeping existing file.\n")
                push!(filenames, filename)
                continue
            end
        end


        if !overwrite &&
           !isfile(dest) &&
           data_root !== nothing &&
           manifest_by_url !== nothing
            source_url = ParseISP.canonical_trace_url(tl.href)
            entry = get(manifest_by_url, source_url, nothing)
            if entry !== nothing && (
                ParseISP.manifest_entry_present(entry, data_root) ||
                ParseISP._trace_archive_parquet_present(entry, data_root)
            )
                println("  ↺ Skipping (manifest contents are already present).\n")
                push!(filenames, filename)
                continue
            end
        end

        try
            download_function(tl.href, dest; headers = options.file_headers)
            push!(filenames, filename)
            println("  ✅ Done\n")
        catch err
            @warn "  ❌ Failed to download $(tl.href)" exception = err
        end

        options.throttle_seconds === nothing || sleep(options.throttle_seconds)
    end

    return filenames
end

function download_isp24_traces(;
    page_url::AbstractString = ISP24_PAGE_URL,
    options::FileDownloadOptions = default_trace_download_options(),
    overwrite::Bool = false,
    data_root::Union{Nothing,AbstractString} = nothing,
)
    links = fetch_trace_links(page_url = page_url)
    println("Kept $(length(links)) ISP trace links after filtering.")
    isempty(links) && return String[]
    return download_traces(
        links;
        options = options,
        overwrite = overwrite,
        data_root = data_root,
        manifest_by_url = ParseISP.ISP24_SOURCE_MANIFEST_BY_URL,
    )
end

# --- helpers -----------------------------------------------------------------

function fetch_html(
    url::AbstractString;
    headers::Vector{Pair{String,String}} = ISP24_PAGE_HEADERS,
)
    resp = HTTP.get(url; headers = headers)
    resp.status == 200 || error("Failed to fetch $(url); status=$(resp.status)")
    return String(resp.body)
end

function normalize_href(href::AbstractString; base_url::AbstractString = ISP24_BASE_URL)
    return startswith(href, "http") ? String(href) : String(base_url) * href
end

function inner_html(node)
    io = IOBuffer()
    for child in node.children
        print(io, child)
    end
    return String(take!(io))
end

function anchor_label(node)
    title = get(node.attributes, "title", nothing)
    if title !== nothing
        label = strip(String(title))
        isempty(label) || return label
    end
    return strip(inner_html(node))
end

function is_isp24_trace_link(href::AbstractString)
    h = lowercase(href)
    return occursin("isp_demand_traces_", h) ||
           occursin("isp_solar_traces_", h) ||
           occursin("isp_wind_traces_", h)
end


# NOTE: 2026 ISP provides demand archives for both states and subregions.
# We use the subregion archives, so state aggregates are excluded.
# State aggregates are identified by `-POE<digits>` because `TAS` can refer to
# either a state or a subregion.
function is_isp26_trace_link(href::AbstractString)
    h = lowercase(href)
    is_demand_link = occursin("/2026-06-isp-demand-traces/isp-demand-traces-", h)
    is_state_level_aggregate = is_demand_link && occursin(r"-poe\d+(\.zip)?$", h)
    return (is_demand_link && !is_state_level_aggregate) ||
           occursin("/2026-06-isp-solar-traces/isp-solar-traces-", h) ||
           occursin("/2026-06-isp-wind-traces/isp-wind-traces-", h) ||
           occursin("2026-isp-timeslice-traces.zip", h)
end

function sanitize_filename(s::AbstractString)
    cleaned = replace(s, ' ' => '_')
    cleaned = replace(cleaned, r"[\/\\:\*\?\"<>\|]" => "_")
    return strip(cleaned)
end

function filename_for(tl::TraceLink, idx::Integer; width::Integer = 2)
    width > 0 || throw(ArgumentError("width must be positive."))
    raw = isempty(strip(tl.text)) ? split(tl.href, "/")[end] : tl.text
    base = sanitize_filename(raw)
    endswith(lowercase(base), ".zip") || (base *= ".zip")
    return base
end

# Manifest filenames remain stable when AEMO link text changes.
function stable_filename_for(
    tl::TraceLink,
    idx::Integer,
    manifest_by_url::Union{Nothing,AbstractDict};
    width::Integer = 2,
)
    if manifest_by_url !== nothing
        entry = get(manifest_by_url, ParseISP.canonical_trace_url(tl.href), nothing)
        entry isa ParseISP.ArchiveSourceManifestEntry && return basename(entry.archive)
    end
    return filename_for(tl, idx; width = width)
end

end
