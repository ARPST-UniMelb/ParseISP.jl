abstract type ISPSourceManifestEntry end

struct ArchiveSourceManifestEntry <: ISPSourceManifestEntry
    key::String
    url::String
    archive::String
    extract_root::String
    files::Vector{String}
end

struct FileSourceManifestEntry <: ISPSourceManifestEntry
    key::String
    url::String
    file::String
end

manifest_entry_present(entry::ArchiveSourceManifestEntry, data_root::AbstractString) =
    all(f -> isfile(joinpath(data_root, entry.extract_root, f)), entry.files)

manifest_entry_present(entry::FileSourceManifestEntry, data_root::AbstractString) =
    isfile(joinpath(data_root, entry.file))

"""Path of archive member `file` relative to the data root, with `/` separators on every OS to
match manifest and source-spec patterns."""
_manifest_path(entry::ArchiveSourceManifestEntry, file::AbstractString) =
    replace(joinpath(entry.extract_root, file), '\\' => '/')

function canonical_trace_url(url::AbstractString)
    without_fragment = split(String(url), '#'; limit = 2)[1]
    return split(without_fragment, '?'; limit = 2)[1]
end

include("source_manifests/ParseISP-2024-source-manifest.jl")
include("source_manifests/ParseISP-2026-source-manifest.jl")

const ISP24_SOURCE_MANIFEST_BY_KEY = Dict(e.key => e for e in ISP24_SOURCE_MANIFEST)
const ISP24_SOURCE_MANIFEST_BY_URL = Dict(e.url => e for e in ISP24_SOURCE_MANIFEST)
const ISP26_SOURCE_MANIFEST_BY_KEY = Dict(e.key => e for e in ISP26_SOURCE_MANIFEST)
const ISP26_SOURCE_MANIFEST_BY_URL = Dict(e.url => e for e in ISP26_SOURCE_MANIFEST)
