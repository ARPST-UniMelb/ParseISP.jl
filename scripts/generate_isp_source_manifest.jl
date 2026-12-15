using ParseISP

const MANIFEST_DIR = normpath(@__DIR__, "..", "src", "source_manifests")

normalize_manifest_path(path::AbstractString) = replace(normpath(path), '\\' => '/')

function archive_file_members(zip_path::AbstractString)
    entries = ParseISP.ParseISPScrapperUtils.list_zip_entries(zip_path)
    files = sort!(filter(entry -> !endswith(entry, "/"), String.(entries)))
    isempty(files) &&
        error("archive has no materialised file members: $(relpath(zip_path))")
    return files
end

"""
    verify_archive_source(zip_path, extract_root)

Verifies an archive source directly from the ZIP itself: it must exist and its member list
must be listable (`unzip -Z1`, not an extraction). Deliberately does **not** require
`extract_root` to already contain those members — the manifest's `files` field records what
the archive *declares* it contains, not whether this machine has extracted it yet. Whether an
archive is currently extracted is a separate, runtime question (`manifest_entry_present`),
not a precondition for recording its declared contents here. `extract_root` is accepted only
for signature symmetry with the manifest entry this feeds; it plays no part in the check.
"""
function verify_archive_source(zip_path::AbstractString, extract_root::AbstractString)
    isfile(zip_path) || return (ok = false, files = String[], reason = "archive is missing")
    files = try
        archive_file_members(zip_path)
    catch err
        return (ok = false, files = String[], reason = sprint(showerror, err))
    end
    return (ok = true, files = files, reason = "")
end

verify_file_source(path::AbstractString) = isfile(path)

function manifest_entry_signature(entry::ParseISP.ArchiveSourceManifestEntry)
    return (:archive, entry.key, entry.url, entry.archive, entry.extract_root, entry.files)
end

function manifest_entry_signature(entry::ParseISP.FileSourceManifestEntry)
    return (:file, entry.key, entry.url, entry.file)
end

function manifest_entries_equal(a::AbstractVector, b::AbstractVector)
    length(a) == length(b) || return false
    return all(
        manifest_entry_signature(left) == manifest_entry_signature(right) for
        (left, right) in zip(a, b)
    )
end

function build_manifest_entries(sources::AbstractVector, data_root::AbstractString)
    entries = ParseISP.ISPSourceManifestEntry[]
    failures = String[]

    for source in sources
        if source.kind == :archive
            verification = verify_archive_source(source.path, source.extract_path)
            if !verification.ok
                push!(failures, "$(source.key): $(verification.reason)")
                continue
            end
            push!(
                entries,
                ParseISP.ArchiveSourceManifestEntry(
                    String(source.key),
                    String(source.url),
                    normalize_manifest_path(relpath(source.path, data_root)),
                    normalize_manifest_path(relpath(source.extract_path, data_root)) ==
                    "." ? "" :
                    normalize_manifest_path(relpath(source.extract_path, data_root)),
                    verification.files,
                ),
            )
        elseif source.kind == :file
            if !verify_file_source(source.path)
                push!(failures, "$(source.key): direct file is missing")
                continue
            end
            push!(
                entries,
                ParseISP.FileSourceManifestEntry(
                    String(source.key),
                    String(source.url),
                    normalize_manifest_path(relpath(source.path, data_root)),
                ),
            )
        else
            error("unknown source kind $(source.kind) for $(source.key)")
        end
    end

    isempty(failures) || error(
        "verified $(length(sources) - length(failures))/$(length(sources)) sources; incomplete: " *
        join(failures, "; "),
    )
    return entries
end

function validate_no_cross_archive_collisions(
    entries::AbstractVector{<:ParseISP.ISPSourceManifestEntry},
)
    owner = Dict{Tuple{String,String},String}()
    archive_owner = Dict{String,String}()
    for entry in entries
        entry isa ParseISP.ArchiveSourceManifestEntry || continue
        previous_archive = get(archive_owner, entry.archive, nothing)
        previous_archive === nothing || error(
            "two manifest entries claim the same archive path $(entry.archive): $(previous_archive) and $(entry.key)",
        )
        archive_owner[entry.archive] = entry.key
        for file in entry.files
            identity = (entry.extract_root, file)
            previous = get(owner, identity, nothing)
            previous === nothing || error(
                "cross-archive path collision for $(identity): $(previous) and $(entry.key)",
            )
            owner[identity] = entry.key
        end
    end
    return entries
end

function validate_unique_identities(
    entries::AbstractVector{<:ParseISP.ISPSourceManifestEntry},
)
    seen_keys = Set{String}()
    seen_urls = Set{String}()
    for entry in entries
        entry.key in seen_keys && error("duplicate manifest key: $(entry.key)")
        entry.url in seen_urls && error("duplicate manifest URL: $(entry.url)")
        push!(seen_keys, entry.key)
        push!(seen_urls, entry.url)
    end
    return entries
end

function write_entry(io::IO, entry::ParseISP.ArchiveSourceManifestEntry)
    println(io, "    ArchiveSourceManifestEntry(")
    println(io, "        ", repr(entry.key), ",")
    println(io, "        ", repr(entry.url), ",")
    println(io, "        ", repr(entry.archive), ",")
    println(io, "        ", repr(entry.extract_root), ",")
    println(io, "        String[")
    for file in entry.files
        println(io, "            ", repr(file), ",")
    end
    println(io, "        ],")
    println(io, "    ),")
end

function write_entry(io::IO, entry::ParseISP.FileSourceManifestEntry)
    println(io, "    FileSourceManifestEntry(")
    println(io, "        ", repr(entry.key), ",")
    println(io, "        ", repr(entry.url), ",")
    println(io, "        ", repr(entry.file), ",")
    println(io, "    ),")
end

function manifest_constant(edition::Integer)
    edition in (2024, 2026) || error("unsupported ISP edition: $(edition)")
    return Symbol("ISP$(edition % 100)_SOURCE_MANIFEST")
end

function write_manifest_contents(io::IO, edition::Integer, entries)
    println(
        io,
        "# THIS FILE IS MACHINE-GENERATED by scripts/generate_isp_source_manifest.jl. Do not edit by hand.",
    )
    println(io, "# Regenerate with:")
    println(
        io,
        "#   julia --project=. scripts/generate_isp_source_manifest.jl --edition $(edition) --data-root <dir>",
    )
    println(
        io,
        "# See scripts/README.md for what this manifest is and the regeneration/review discipline.",
    )
    println(io)
    println(io, "const $(manifest_constant(edition)) = ISPSourceManifestEntry[")
    for entry in entries
        write_entry(io, entry)
    end
    println(io, "]")
end

function load_manifest_for_roundtrip(path::AbstractString, edition::Integer)
    sandbox = Module(gensym(:ISPSourceManifestRoundTrip))
    Core.eval(sandbox, :(const ISPSourceManifestEntry = $(ParseISP.ISPSourceManifestEntry)))
    Core.eval(
        sandbox,
        :(const ArchiveSourceManifestEntry = $(ParseISP.ArchiveSourceManifestEntry)),
    )
    Core.eval(
        sandbox,
        :(const FileSourceManifestEntry = $(ParseISP.FileSourceManifestEntry)),
    )
    Base.include(sandbox, path)
    constant = manifest_constant(edition)
    return Base.invokelatest(() -> getfield(sandbox, constant))
end

function write_manifest_file(out_path::AbstractString, entries; edition::Integer)
    mkpath(dirname(out_path))
    temp_path, io = mktemp(dirname(out_path))
    try
        write_manifest_contents(io, edition, entries)
        close(io)
        loaded = load_manifest_for_roundtrip(temp_path, edition)
        manifest_entries_equal(loaded, entries) ||
            error("round-trip manifest mismatch for ISP $(edition)")
        mv(temp_path, out_path; force = true)
    catch
        isopen(io) && close(io)
        isfile(temp_path) && rm(temp_path; force = true)
        rethrow()
    end
    return out_path
end

function generate_manifest_from_sources(
    sources::AbstractVector,
    data_root::AbstractString,
    out_path::AbstractString;
    edition::Integer,
)
    entries = build_manifest_entries(sources, data_root)
    validate_no_cross_archive_collisions(entries)
    validate_unique_identities(entries)
    sort!(entries; by = entry -> entry.key)
    write_manifest_file(out_path, entries; edition = edition)
    return entries
end

function trace_manifest_key(text::AbstractString)
    key = lowercase(strip(String(text)))
    key = replace(key, r"[^a-z0-9]+" => "-")
    key = strip(key, '-')
    isempty(key) && error("cannot derive a trace manifest key from an empty label")
    return "trace-" * key
end

function trace_links_2024()
    return ParseISP.ISPTraceDownloader.fetch_trace_links(
        page_url = ParseISP.ISPTraceDownloader.ISP24_PAGE_URL,
    )
end

function trace_links_2026()
    d = ParseISP.ISPTraceDownloader
    return d.fetch_trace_links(
        page_url = d.ISP26_PAGE_URL,
        selector = d.ISP26_TRACE_SELECTOR,
        filter_fn = d.is_isp26_trace_link,
        label_fn = d.anchor_label,
        page_headers = d.ISP26_PAGE_HEADERS,
        base_url = d.ISP26_BASE_URL,
    )
end

function source_records_2024(
    data_root::AbstractString,
    trace_links;
    prior_manifest_by_url = ParseISP.ISP24_SOURCE_MANIFEST_BY_URL,
)
    d = ParseISP.ISPFileDownloader
    records = NamedTuple[]
    for target in d.isp_file_targets()
        if target.key == :isp24_timeslice
            push!(
                records,
                (
                    kind = :archive,
                    key = String(target.key),
                    url = target.url,
                    path = joinpath(
                        data_root,
                        "zip",
                        "Traces",
                        d.destination_filename(target),
                    ),
                    extract_path = joinpath(data_root, "Traces"),
                ),
            )
        elseif target.key in (:isp24_model, :isp24_outlook)
            path = joinpath(data_root, "zip", d.destination_filename(target))
            push!(
                records,
                (
                    kind = :archive,
                    key = String(target.key),
                    url = target.url,
                    path = path,
                    extract_path = data_root,
                ),
            )
        else
            path = joinpath(data_root, d.destination_filename(target))
            push!(
                records,
                (kind = :file, key = String(target.key), url = target.url, path = path),
            )
        end
    end

    width = 2
    for (index, link) in enumerate(trace_links)
        filename = ParseISP.ISPTraceDownloader.stable_filename_for(
            link,
            index,
            prior_manifest_by_url;
            width = width,
        )
        push!(
            records,
            (
                kind = :archive,
                key = trace_manifest_key(link.text),
                url = ParseISP.canonical_trace_url(link.href),
                path = joinpath(data_root, "zip", "Traces", filename),
                extract_path = joinpath(data_root, "Traces"),
            ),
        )
    end
    return records
end

function source_records_2026(
    data_root::AbstractString,
    trace_links;
    prior_manifest_by_url = ParseISP.ISP26_SOURCE_MANIFEST_BY_URL,
)
    d = ParseISP.ISP2026FileDownloader
    records = NamedTuple[]
    for target in d.isp_file_targets()
        path = joinpath(data_root, target.subdir, target.filename)
        if endswith(lowercase(target.filename), ".zip")
            extract_path =
                startswith(target.subdir, "zip/Traces") ? joinpath(data_root, "Traces") :
                data_root
            push!(
                records,
                (
                    kind = :archive,
                    key = String(target.key),
                    url = target.url,
                    path = path,
                    extract_path = extract_path,
                ),
            )
        else
            push!(
                records,
                (kind = :file, key = String(target.key), url = target.url, path = path),
            )
        end
    end

    for (index, link) in enumerate(trace_links)
        filename = ParseISP.ISPTraceDownloader.stable_filename_for(
            link,
            index,
            prior_manifest_by_url;
            width = 3,
        )
        push!(
            records,
            (
                kind = :archive,
                key = trace_manifest_key(link.text),
                url = ParseISP.canonical_trace_url(link.href),
                path = joinpath(data_root, "zip", "Traces", filename),
                extract_path = joinpath(data_root, "Traces"),
            ),
        )
    end
    return records
end

function download_all_sources(edition::Integer, data_root::AbstractString, trace_links)
    if edition == 2024
        d = ParseISP.ISPFileDownloader
        root_options = d.FileDownloadOptions(
            outdir = data_root,
            confirm_overwrite = false,
            skip_existing = false,
        )
        zip_options = d.FileDownloadOptions(
            outdir = joinpath(data_root, "zip"),
            confirm_overwrite = false,
            skip_existing = false,
        )
        d.download_isp_file(
            :isp24_inputs;
            options = root_options,
            overwrite = true,
            data_root = data_root,
        )
        d.download_isp_file(
            :iasr23_ev_workbook;
            options = root_options,
            overwrite = true,
            data_root = data_root,
        )
        d.download_isp_file(
            :isp19_inputs_v13;
            options = root_options,
            overwrite = true,
            data_root = data_root,
        )
        d.download_isp_file(
            :isp24_model;
            options = zip_options,
            overwrite = true,
            data_root = data_root,
        )
        d.download_isp_file(
            :isp24_outlook;
            options = zip_options,
            overwrite = true,
            data_root = data_root,
        )
        d.download_isp_file(
            :isp24_timeslice;
            options = d.FileDownloadOptions(
                outdir = joinpath(data_root, "zip", "Traces"),
                confirm_overwrite = false,
                skip_existing = false,
            ),
            overwrite = true,
            data_root = data_root,
        )
        ParseISP.ISPTraceDownloader.download_traces(
            trace_links;
            options = ParseISP.ISPTraceDownloader.default_trace_download_options(
                outdir = joinpath(data_root, "zip", "Traces"),
                confirm_overwrite = false,
                skip_existing = false,
            ),
            overwrite = true,
            manifest_by_url = ParseISP.ISP24_SOURCE_MANIFEST_BY_URL,
        )
    elseif edition == 2026
        ParseISP.download_isp2026_assets(
            outdir = data_root,
            data_root = data_root,
            overwrite = true,
        )
        ParseISP.ISPTraceDownloader.download_traces(
            trace_links;
            options = ParseISP.ISPTraceDownloader.default_trace_download_options(
                outdir = joinpath(data_root, "zip", "Traces"),
                confirm_overwrite = false,
                skip_existing = false,
            ),
            overwrite = true,
            filename_width = 3,
            manifest_by_url = ParseISP.ISP26_SOURCE_MANIFEST_BY_URL,
        )
    else
        error("unsupported ISP edition: $(edition)")
    end
    return nothing
end

"""
    regenerate_manifest(edition, data_root; out_path, refresh = false)

`refresh = false` (default) skips both the download and extraction passes entirely and
verifies directly against whatever is already on disk under `data_root`: a direct file
source must exist; an archive source must exist and be listable (`unzip -Z1`) — its listed
members are taken directly from the ZIP, not from checking `data_root` for an existing
extraction. No network transfer for the sources themselves, no `unzip -o` write. The
resulting manifest reflects whatever bytes are already on disk (and, for an archive, whatever
that ZIP currently declares as its members), not necessarily AEMO's current upstream copy, and
does not require the archive to have been extracted yet — `manifest_entry_present` is what
answers "is this one actually extracted" at runtime, independent of generation. `refresh =
true` force-downloads every known source and re-extracts before verifying instead — the
freshly-reacquired-from-AEMO guarantee described in `scripts/README.md`, at the cost of a full
re-download/re-extraction of every source every time. This is effectively a "force redownload"
switch, so it defaults off and must be opted into deliberately. Trace-link scraping still
happens either way (it is how trace keys/URLs are identified at all, not part of the
download/extract cost this flag controls).
"""
function regenerate_manifest(
    edition::Integer,
    data_root::AbstractString;
    out_path::AbstractString = joinpath(
        MANIFEST_DIR,
        "ParseISP-$(edition)-source-manifest.jl",
    ),
    refresh::Bool = false,
)
    data_root = normpath(data_root)
    mkpath(data_root)

    trace_links = edition == 2024 ? trace_links_2024() : trace_links_2026()
    if refresh
        download_all_sources(edition, data_root, trace_links)
        ParseISP.extract_downloads(data_root = data_root)
    end

    sources =
        edition == 2024 ? source_records_2024(data_root, trace_links) :
        source_records_2026(data_root, trace_links)
    return generate_manifest_from_sources(sources, data_root, out_path; edition = edition)
end

function usage()
    return """
    Usage:
      julia --project=. scripts/generate_isp_source_manifest.jl --edition 2024 --data-root <dir>
      julia --project=. scripts/generate_isp_source_manifest.jl --edition 2026 --data-root <dir>
      julia --project=. scripts/generate_isp_source_manifest.jl --edition 2024 --data-root <dir> --refresh true

    By default (--refresh false), verifies directly against whatever already exists under
    --data-root: a direct file must exist; an archive must exist and be listable (`unzip
    -Z1`) — no network transfer, no `unzip -o` write, and no requirement that the archive has
    already been extracted. The resulting manifest reflects what is already on disk, not
    necessarily AEMO's current upstream copy; see scripts/README.md.

    --refresh true force-downloads every known source for the edition (even ones already on
    disk) with overwrite=true, extracts, verifies every archive/file independently, validates
    manifest identities and cross-archive paths, then atomically replaces only that edition's
    generated source manifest. This is a real re-download/re-extraction of everything, every
    time — a deliberate "force" switch, not the default. A partial source run never updates
    the committed manifest.
    """
end

function parse_kv_args(args::Vector{String})
    opts = Dict{String,String}()
    i = 1
    while i <= length(args)
        arg = args[i]
        startswith(arg, "--") || error("expected an --option, got `$(arg)`")
        key = arg[3:end]
        i == length(args) && error("missing value for --$(key)")
        opts[key] = args[i+1]
        i += 2
    end
    return opts
end

function main(args::Vector{String} = ARGS)
    if isempty(args) || args[1] in ("-h", "--help")
        println(usage())
        return isempty(args) ? 1 : 0
    end

    opts = try
        parse_kv_args(args)
    catch err
        println(stderr, "error: ", sprint(showerror, err), "\n")
        println(stderr, usage())
        return 1
    end

    try
        haskey(opts, "edition") || error("--edition is required")
        haskey(opts, "data-root") || error("--data-root is required")
        edition = parse(Int, opts["edition"])
        edition in (2024, 2026) || error("--edition must be 2024 or 2026")
        refresh_str = get(opts, "refresh", "false")
        refresh_str in ("true", "false") || error("--refresh must be `true` or `false`")
        regenerate_manifest(edition, opts["data-root"]; refresh = refresh_str == "true")
        return 0
    catch err
        println(stderr, "error: ", sprint(showerror, err))
        return 1
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    exit(main(ARGS))
end
