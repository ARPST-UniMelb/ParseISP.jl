# Documenter.jl site build for ParseISP.jl.
#
# A normal docs build publishes the Markdown already under docs/src/.
# Regenerate executable pages separately with docs/render_literate.jl; the site build does not require local AEMO or ParseISP output data.
using Pkg
Pkg.activate(joinpath(@__DIR__, "."))
Pkg.instantiate()

using Documenter
using ParseISP

include(joinpath(@__DIR__, "utils", "page_registry.jl"))
include(joinpath(@__DIR__, "utils", "navigation.jl"))

const DOCS_DIR = @__DIR__
const SRC = joinpath(DOCS_DIR, "src")
const STAGED_SRC = joinpath(DOCS_DIR, ".documenter-source")
const BUILD = joinpath(DOCS_DIR, "build")
const REGISTRY_PATH = joinpath(DOCS_DIR, "config", "page-registry.toml")
const REPO_ROOT = realpath(dirname(DOCS_DIR))
const ParseISP_REMOTE = Documenter.Remotes.GitHub("ARPST-UniMelb", "ParseISP.jl")
const ParseISP_SOURCE_ROOT = realpath(dirname(dirname(pathof(ParseISP))))

# Preserve source and edit links when the repository or ParseISP package is supplied as an archive rather than a Git checkout.
const DOCUMENTATION_REMOTES = let
    remotes = Dict{String,Any}()
    if !ispath(joinpath(REPO_ROOT, ".git"))
        remotes[REPO_ROOT] = (ParseISP_REMOTE, "main")
    end
    if ParseISP_SOURCE_ROOT != REPO_ROOT
        remotes[ParseISP_SOURCE_ROOT] = (ParseISP_REMOTE, "v$(pkgversion(ParseISP))")
    end
    remotes
end

include(joinpath(DOCS_DIR, "utils", "source_links.jl"))

report_sources = load_registry(joinpath(DOCS_DIR, "config", "source-links.toml"))
report_targets = [
    (edition, target) for (edition, targets) in (
        ("ISP24", ParseISP.ISP2024ReportDownloader.report_targets()),
        ("ISP26", ParseISP.ISP2026ReportDownloader.report_targets()),
    ) for target in targets
]
expected_report_sources = Dict(
    "data/$edition/pisp-reports/$(target.filename)" => (target.title, target.url) for
    (edition, target) in report_targets
)
actual_report_sources = Dict(
    source.local_path => (source.title, source.public_url) for source in report_sources
)
actual_report_sources == expected_report_sources || error(
    "docs/config/source-links.toml must match the ParseISP 2024 and 2026 report catalogues",
)
all(source -> source.publisher == "Australian Energy Market Operator", report_sources) ||
    error("all documentation report sources must name Australian Energy Market Operator")

link_target_name = get(ENV, "ParseISP_DOCS_LINK_TARGET", "local")
link_target_name in ("local", "public") ||
    error("ParseISP_DOCS_LINK_TARGET must be local or public")
link_target = Symbol(link_target_name)
stage_documentation!(
    SRC,
    STAGED_SRC,
    joinpath(DOCS_DIR, "config", "source-links.toml"),
    link_target;
    repo_root = dirname(DOCS_DIR),
)

registry_pages = try
    load_page_registry(REGISTRY_PATH; require_published_outputs = true)
catch
    println(
        stderr,
        "\nERROR: Documenter cannot start because one or more generated pages are missing or invalid.",
    )
    println(stderr, "Run docs/render_literate.jl with the same active Julia project.")
    rethrow()
end

inventory_version =
    get(ENV, "GITHUB_REF_TYPE", "") == "tag" ?
    get(ENV, "GITHUB_REF_NAME", "v$(pkgversion(ParseISP))") : "dev"

format = Documenter.HTML(;
    prettyurls = link_target == :public && get(ENV, "CI", "false") == "true",
    canonical = "https://arpst-unimelb.github.io/ParseISP.jl/stable/",
    inventory_version = inventory_version,
    edit_link = "main",
    size_threshold = 512 * 2^10,
    size_threshold_warn = 256 * 2^10,
    search_size_threshold_warn = 2^20,
)

makedocs(;
    sitename = "ParseISP.jl",
    format = format,
    build = BUILD,
    source = STAGED_SRC,
    linkcheck = false,
    warnonly = link_target == :local ? :cross_references : false,
    pages = documenter_navigation(registry_pages),
    remotes = DOCUMENTATION_REMOTES,
)

if get(ENV, "GITHUB_ACTIONS", "false") == "true"
    repository = get(ENV, "GITHUB_REPOSITORY", "")
    isempty(repository) &&
        error("GITHUB_REPOSITORY is required for GitHub Pages deployment")

    deploydocs(;
        repo = "github.com/$(repository).git",
        devbranch = "main",
        push_preview = false,
    )
end
